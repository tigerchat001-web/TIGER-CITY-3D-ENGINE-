#!/usr/bin/env python3
from __future__ import annotations
import hashlib, json, struct, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CAT = ROOT / "assets" / "aviation"
MANIFEST = CAT / "manifest.json"

def valid_glb(path: Path):
    raw = path.read_bytes()
    if len(raw) < 20 or raw[:4] != b"glTF": return False, "bad header"
    version, total = struct.unpack_from("<II", raw, 4)
    if version != 2 or total != len(raw): return False, f"version={version} total={total} bytes={len(raw)}"
    off, json_seen = 12, False
    while off + 8 <= len(raw):
        n, kind = struct.unpack_from("<II", raw, off); off += 8
        if off + n > len(raw): return False, "truncated chunk"
        if kind == 0x4E4F534A: json.loads(raw[off:off+n].rstrip(b" \0\r\n")); json_seen = True
        off += n
    return (True, "") if json_seen else (False, "no JSON chunk")

def main():
    data = json.loads(MANIFEST.read_text())
    assets = data.get("assets", [])
    errors, seen_ids, seen_sha = [], set(), set()
    for item in assets:
        aid, rel = item["id"], item["path"]
        if aid in seen_ids: errors.append(f"duplicate id {aid}")
        seen_ids.add(aid)
        model = ROOT / rel
        if not model.is_file(): errors.append(f"missing model {aid}: {rel}"); continue
        ok, why = valid_glb(model)
        if not ok: errors.append(f"invalid GLB {aid}: {why}")
        sha = hashlib.sha256(model.read_bytes()).hexdigest()
        if sha in seen_sha: errors.append(f"duplicate sha {aid}")
        seen_sha.add(sha)
        if item.get("sha256") != sha: errors.append(f"stale sha in manifest {aid}")
        for key in ("thumbnail", "preview", "license_record"):
            p = ROOT / item[key]
            if not p.is_file() or p.stat().st_size == 0: errors.append(f"missing {key} {aid}: {item[key]}")
        if model.stat().st_size > 8 * 1024 * 1024: errors.append(f"Android budget exceeded {aid}: {model.stat().st_size}")
    expected = 78
    summary = {
        "required": expected, "manifest_records": len(assets), "glb_files": len(list(CAT.rglob("*.glb"))),
        "unique_ids": len(seen_ids), "unique_sha256": len(seen_sha),
        "actual_downloaded_count": data.get("actual_downloaded_count", 0),
        "project_authored_count": data.get("project_authored_count", 0),
        "missing_external_downloads": data.get("missing_external_downloads", 0),
        "errors": errors,
    }
    out = ROOT / "reports" / "aviation" / "validation.json"; out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps(summary, indent=2))
    if errors or len(assets) != expected or summary["glb_files"] != expected: sys.exit(1)

if __name__ == "__main__": main()
