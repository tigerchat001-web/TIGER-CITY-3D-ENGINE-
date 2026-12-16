#!/usr/bin/env python3
"""Normalize provenance for generated TIGER aviation assets without altering GLBs."""
import hashlib, json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
CAT=ROOT/"assets"/"aviation"
m=json.loads((CAT/"manifest.json").read_text())
for a in m.get("assets",[]):
    aid=a["id"]; model=ROOT/a["path"]
    sha=hashlib.sha256(model.read_bytes()).hexdigest() if model.is_file() else None
    lic_rel=a.get("license_record",f"assets/aviation/licenses/{aid.lower()}.json")
    preview_rel=a.get("preview",f"assets/aviation/previews/{aid.lower()}.json")
    a.update({"status":"PROJECT_AUTHORED","source":"tools/generate_aviation_assets.py",
              "license":"NO-THIRD-PARTY-ASSET","downloaded_from_external_source":False,
              "source_url":None,"sha256":sha,"bytes":model.stat().st_size if model.is_file() else 0,
              "godot_import":"PENDING","license_record":lic_rel,"preview":preview_rel})
    lp=ROOT/lic_rel; lp.parent.mkdir(parents=True,exist_ok=True)
    lp.write_text(json.dumps({"id":aid,"status":"PROJECT_AUTHORED","downloaded_from_external_source":False,
        "source":"tools/generate_aviation_assets.py","license":"NO-THIRD-PARTY-ASSET",
        "license_text":"Original low-poly mesh generated within this repository; not a third-party asset.",
        "model_sha256":sha,"bytes":model.stat().st_size if model.is_file() else 0},indent=2)+"\\n")
    pp=ROOT/preview_rel; pp.parent.mkdir(parents=True,exist_ok=True)
    pp.write_text(json.dumps({"id":aid,"model":a["path"],"thumbnail":a.get("thumbnail"),
        "preview_type":"geometry-derived-thumbnail; project-authored-model; visual-review-required"},indent=2)+"\\n")
m.update({"actual_downloaded_count":0,"project_authored_count":len(m.get("assets",[])),
          "missing_external_downloads":len(m.get("assets",[])),
          "source_note":"Current GLBs are generated low-poly project-authored meshes. They are not external production-quality downloads."})
(CAT/"manifest.json").write_text(json.dumps(m,indent=2)+"\\n")
print("Normalized provenance for",len(m.get("assets",[])),"assets; external downloads=0.")
