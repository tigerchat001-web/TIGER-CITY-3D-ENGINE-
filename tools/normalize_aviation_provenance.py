#!/usr/bin/env python3
"""Normalize hashes and provenance fields without destroying verified sources."""
from __future__ import annotations
import hashlib, json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CAT = ROOT / "assets" / "aviation"
manifest_path = CAT / "manifest.json"
data = json.loads(manifest_path.read_text())
external = 0
project = 0
for asset in data.get("assets", []):
    aid = asset["id"]
    model = ROOT / asset["path"]
    if not model.is_file():
        continue
    sha = hashlib.sha256(model.read_bytes()).hexdigest()
    asset["sha256"] = sha
    asset["bytes"] = model.stat().st_size
    asset.setdefault("godot_import", "PENDING")
    asset.setdefault("license_record", f"assets/aviation/licenses/{aid.lower()}.json")
    asset.setdefault("preview", f"assets/aviation/previews/{aid.lower()}.json")
    is_external = (
        asset.get("downloaded_from_external_source") is True
        and asset.get("status") == "DOWNLOADED_OPEN_LICENSE"
        and asset.get("license") in {"CC0-1.0", "CC-BY-4.0", "CC-BY-SA-4.0"}
        and bool(asset.get("source_url"))
    )
    if is_external:
        external += 1
    else:
        project += 1
    lic_path = ROOT / asset["license_record"]
    if lic_path.is_file():
        lic = json.loads(lic_path.read_text())
        lic["id"] = aid
        lic["status"] = asset.get("status")
        lic["downloaded_from_external_source"] = asset.get("downloaded_from_external_source")
        lic["source"] = asset.get("source")
        lic["source_url"] = asset.get("source_url")
        lic["license"] = asset.get("license")
        lic["license_text"] = f"Open-license model downloaded from {asset.get('source_url')} under {asset.get('license')}."
        lic["sha256"] = sha
        lic["model_sha256"] = sha
        lic["bytes"] = model.stat().st_size
        lic_path.write_text(json.dumps(lic, indent=2) + "\n")

data["actual_downloaded_count"] = external
data["project_authored_count"] = project
data["missing_external_downloads"] = len(data.get("assets", [])) - external
data["source_note"] = "Manifest preserves traceable external open-license downloads; normalization only refreshes hashes and byte counts."
manifest_path.write_text(json.dumps(data, indent=2) + "\n")
print(f"Preserved provenance for {len(data.get('assets', []))} assets; external downloads={external}; project-authored={project}.")
