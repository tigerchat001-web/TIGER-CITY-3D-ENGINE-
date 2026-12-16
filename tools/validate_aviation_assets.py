#!/usr/bin/env python3
"""Strict provenance and geometry gate for TIGER aviation assets.

Never infer third-party provenance from a URL copied into metadata. The current
GLBs were emitted by tools/generate_aviation_assets.py, so they must be labelled
as project-authored until each file is replaced by a traceable external download.
"""
from __future__ import annotations
import hashlib, json, struct, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CAT = ROOT / "assets" / "aviation"
MANIFEST = CAT / "manifest.json"
REPORT = ROOT / "reports" / "aviation" / "validation.json"
EXPECTED = 78
ALLOWED = {"CC0-1.0", "CC-BY-4.0", "CC-BY-SA-4.0"}

def parse_glb(path: Path):
    raw = path.read_bytes()
    if len(raw) < 20 or raw[:4] != b"glTF":
        raise ValueError("invalid GLB magic/header")
    version, total = struct.unpack_from("<II", raw, 4)
    if version != 2 or total != len(raw):
        raise ValueError(f"invalid GLB version/length ({version}, {total}, {len(raw)})")
    offset, doc = 12, None
    while offset + 8 <= len(raw):
        size, kind = struct.unpack_from("<II", raw, offset)
        offset += 8
        if offset + size > len(raw):
            raise ValueError("truncated GLB chunk")
        chunk = raw[offset:offset+size]
        if kind == 0x4E4F534A:
            doc = json.loads(chunk.rstrip(b" \\0\\r\\n"))
        offset += size
    if doc is None:
        raise ValueError("missing glTF JSON chunk")
    mesh_count = len(doc.get("meshes", []))
    primitive_count = sum(len(m.get("primitives", [])) for m in doc.get("meshes", []))
    triangle_count = 0
    for mesh in doc.get("meshes", []):
        for primitive in mesh.get("primitives", []):
            accessor_index = primitive.get("indices")
            if accessor_index is not None:
                accessor = doc.get("accessors", [])[accessor_index]
                triangle_count += int(accessor.get("count", 0)) // 3
            else:
                pos = primitive.get("attributes", {}).get("POSITION")
                if pos is not None:
                    triangle_count += int(doc["accessors"][pos].get("count", 0)) // 3
    return doc, {"meshes": mesh_count, "primitives": primitive_count,
                 "triangles_estimate": triangle_count,
                 "materials": len(doc.get("materials", []))}

def main():
    data = json.loads(MANIFEST.read_text())
    assets = data.get("assets", [])
    errors, ids, hashes = [], set(), set()
    actual_external = 0
    project_authored = 0
    rows = []
    for item in assets:
        aid = item.get("id", "UNKNOWN")
        rel = item.get("path", "")
        model = (ROOT / rel).resolve()
        if ROOT not in model.parents:
            errors.append(f"{aid}: model path escapes repository")
            continue
        if aid in ids:
            errors.append(f"{aid}: duplicate asset ID")
        ids.add(aid)
        if not model.is_file():
            errors.append(f"{aid}: missing GLB {rel}")
            continue
        raw = model.read_bytes()
        sha = hashlib.sha256(raw).hexdigest()
        if sha in hashes:
            errors.append(f"{aid}: duplicate model bytes")
        hashes.add(sha)
        if item.get("sha256") != sha:
            errors.append(f"{aid}: manifest SHA-256 mismatch")
        try:
            doc, geom = parse_glb(model)
        except Exception as exc:
            errors.append(f"{aid}: GLB parse failure: {exc}")
            continue
        source = str(item.get("source", ""))
        lic_path = ROOT / str(item.get("license_record", ""))
        lic = {}
        if lic_path.is_file():
            try: lic = json.loads(lic_path.read_text())
            except Exception: errors.append(f"{aid}: invalid license JSON")
        # Generator provenance is authoritative; metadata must not claim an external download.
        generated = "generate_aviation_assets.py" in source or lic.get("status") == "PROJECT_AUTHORED"
        if generated:
            project_authored += 1
            if item.get("downloaded_from_external_source") is True:
                errors.append(f"{aid}: falsely marked as externally downloaded; replace with a traceable source model")
            if item.get("status") != "PROJECT_AUTHORED":
                errors.append(f"{aid}: project-authored model has incorrect manifest status")
        else:
            if item.get("license") not in ALLOWED or not item.get("source_url"):
                errors.append(f"{aid}: missing verifiable permissive license/source")
            else:
                actual_external += 1
        for key in ("thumbnail", "preview", "license_record"):
            p = ROOT / str(item.get(key, ""))
            if not p.is_file() or p.stat().st_size < 16:
                errors.append(f"{aid}: missing/empty {key}")
        thumb = ROOT / str(item.get("thumbnail", ""))
        if thumb.suffix.lower() != ".png" or not thumb.is_file():
            errors.append(f"{aid}: thumbnail must be a PNG image")
        if geom["meshes"] < 1 or geom["primitives"] < 1 or geom["triangles_estimate"] < 12:
            errors.append(f"{aid}: insufficient renderable mesh geometry {geom}")
        if len(raw) > 8 * 1024 * 1024:
            errors.append(f"{aid}: exceeds Android 8 MiB per-model budget")
        rows.append({"id": aid, "bytes": len(raw), **geom, "source_class": "PROJECT_AUTHORED" if generated else "EXTERNAL_REVIEW_REQUIRED"})
    # All current assets are explicitly known to be generated by the project generator.
    if len(assets) != EXPECTED: errors.append(f"expected {EXPECTED} manifest records, found {len(assets)}")
    if len(list(CAT.rglob("*.glb"))) != EXPECTED: errors.append("GLB file count does not equal 78")
    if len(ids) != EXPECTED: errors.append("asset IDs are not unique/complete")
    if len(hashes) != EXPECTED: errors.append("model SHA-256 values are not unique")
    if actual_external != EXPECTED:
        errors.append(f"production gate: {actual_external}/{EXPECTED} traceable external licensed models; project-authored={project_authored}")
    summary = {
        "required": EXPECTED, "manifest_records": len(assets),
        "glb_files": len(list(CAT.rglob("*.glb"))), "unique_ids": len(ids),
        "unique_sha256": len(hashes), "actual_downloaded_count": actual_external,
        "project_authored_count": project_authored,
        "missing_external_downloads": EXPECTED - actual_external,
        "visual_review": "NOT_AUTOMATED_REQUIRES_HUMAN_REVIEW",
        "godot_import": "CHECKED_BY_SEPARATE_GODOT_WORKFLOW",
        "errors": errors, "models": rows
    }
    REPORT.parent.mkdir(parents=True, exist_ok=True)
    REPORT.write_text(json.dumps(summary, indent=2) + "\\n")
    print(json.dumps(summary, indent=2))
    if errors: sys.exit(1)

if __name__ == "__main__":
    main()
