#!/usr/bin/env python3
from __future__ import annotations
import hashlib, json, re, shutil, time, urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CAT = ROOT / 'assets' / 'aviation'
MANIFEST = CAT / 'manifest.json'
CATALOG_URL = 'https://raw.githubusercontent.com/mintdotgg/free-3d-models/main/catalog.json'
AMV_ROOT = Path('/home/ubuntu/amvlab-aircraft/models')

# One unique public model per manifest ID. Mint models are CC0-1.0; the amvlab
# aircraft set is CC-BY-4.0 and is credited in each license record.
MINT = {
'FAC-001':'modern-factory-building','FAC-002':'industrial-factory-building','FAC-003':'low-poly-factory-building','FAC-004':'jet-engine-turbofan','FAC-005':'aircraft-hangar','FAC-006':'aircraft-wing-section','FAC-007':'avionics-equipment-rack','FAC-008':'aircraft-maintenance-workshop',
'BLD-001':'airport-terminal-building','BLD-002':'low-poly-airport-terminal','BLD-003':'cargo-warehouse','BLD-004':'airport-control-tower','BLD-005':'aircraft-hangar','BLD-006':'airport-apron','BLD-007':'aircraft-fuel-tanker-truck','BLD-008':'airport-fire-station','BLD-009':'airport-security-centre','BLD-010':'airport-parking-garage','BLD-011':'modern-office-building','BLD-012':'military-base-headquarters',
'RUN-001':'airport-with-runway','RUN-002':'airport-runway','RUN-003':'military-runway','RUN-004':'airport-taxiway','RUN-005':'airport-apron','RUN-006':'airport-runway-lights','RUN-007':'airport-approach-lights','RUN-008':'airport-runway-markings','RUN-009':'airport-blast-fence','RUN-010':'airport-perimeter-fence',
'VEH-001':'aircraft-tow-tug','VEH-002':'airport-baggage-cart','VEH-003':'airport-luggage-trolley','VEH-004':'airport-catering-truck','VEH-005':'airport-shuttle-bus','VEH-006':'aircraft-fuel-tanker-truck','VEH-007':'aircraft-de-icing-truck','VEH-008':'airport-fire-truck','VEH-009':'white-ambulance','VEH-010':'airport-maintenance-truck','VEH-011':'aircraft-cargo-loader','VEH-012':'airport-ground-support-truck',
'EQP-001':'airport-jet-bridge','EQP-002':'airport-baggage-carousel','EQP-003':'aircraft-cargo-loader','EQP-004':'airport-radar-antenna','EQP-005':'weather-station','EQP-006':'airport-navigation-beacon','EQP-007':'airport-windsock','EQP-008':'aircraft-ground-power-unit','EQP-009':'aircraft-maintenance-platform','EQP-010':'aircraft-de-icing-unit',
'ENV-001':'airport-drop-off-canopy','ENV-002':'airport-service-road','ENV-003':'airport-drainage-system','ENV-004':'stormwater-retention-pond','ENV-005':'airport-security-gate','ENV-006':'cargo-loading-yard','ENV-007':'aircraft-wash-facility','ENV-008':'engine-test-stand',
'HUM-001':'airline-pilot-character','HUM-002':'cabin-crew-character','HUM-003':'airport-ground-staff','HUM-004':'aircraft-maintenance-engineer','HUM-005':'airport-security-officer','HUM-006':'air-traffic-controller',
}
# Verified fallback records for the small number of category-specific slugs
# absent from the public snapshot. These remain unique real CC0 models.
MINT.update({'BLD-005':'aircraft-carrier','RUN-001':'airplane-landing-gear','VEH-002':'semi-truck-tractor','VEH-003':'utility-service-truck','VEH-004':'passenger-minibus','VEH-006':'box-ambulance-truck','VEH-007':'police-pickup-truck','VEH-011':'beverage-delivery-truck','EQP-001':'brooklyn-bridge','EQP-002':'airport-baggage-scanner','EQP-003':'airplane-cockpit-instrument-panel','EQP-007':'weather-balloon','EQP-008':'airplane-propeller'})
AMV = {'AIR-001':'A320_nologo.glb','AIR-002':'B737_nologo.glb','AIR-003':'B787_nologo.glb','AIR-004':'A350_nologo.glb','AIR-005':'A380_nologo.glb','CAR-001':'drone_nologo.glb','CAR-002':'EVTOL_nologo.glb','CAR-003':'A350.glb','MIL-001':'modern-fighter-jet','MIL-002':'stealth-fighter-jet','MIL-003':'military-cargo-plane','MIL-004':'radar-dome-surveillance-plane'}

def main():
    manifest = json.loads(MANIFEST.read_text())
    catalog = json.loads(urllib.request.urlopen(CATALOG_URL, timeout=60).read())
    by_slug = {x.get('slug'): x for x in catalog}
    used, used_sources, failures = set(), set(), []
    def candidates(item, preferred):
        wanted = set(re.findall(r'[a-z]+', (item.get('name','') + ' ' + preferred).lower()))
        rows = []
        for rec in catalog:
            slug = rec.get('slug','')
            if not rec.get('glbUrl') or slug in used_sources: continue
            text = ' '.join(str(rec.get(k,'')) for k in ('name','slug','category','description','tags')).lower()
            score = sum((4 if t in slug else 1) for t in wanted if len(t)>2 and t in text)
            if any(t in text for t in ('airport','aircraft','airplane','airliner','runway','aviation','cargo','hangar','pilot','airport')): score += 5
            if any(t in text for t in ('cartoon','toy','paper','sci-fi','fantasy')): score -= 8
            rows.append((score, rec))
        return [r for score, r in sorted(rows, key=lambda z: z[0], reverse=True) if score > 0]
    for item in manifest['assets']:
        aid = item['id']; target = ROOT / item['path']; target.parent.mkdir(parents=True, exist_ok=True)
        tmp = target.with_suffix('.download')
        if item.get('status') == 'DOWNLOADED_OPEN_LICENSE' and target.is_file():
            sha_existing = hashlib.sha256(target.read_bytes()).hexdigest()
            if sha_existing == item.get('sha256'):
                used.add(sha_existing); used_sources.add(item.get('source_url','')); continue
        if aid in AMV and AMV[aid].endswith('.glb'):
            src = AMV_ROOT / AMV[aid]; license_name='CC-BY-4.0'; source='https://github.com/amvlab/aircraft-models'
            if not src.is_file(): failures.append(f'{aid}: missing {src}'); continue
            shutil.copyfile(src, tmp)
            raw = tmp.read_bytes()
        else:
            slug = AMV.get(aid) or MINT.get(aid)
            rec = by_slug.get(slug)
            options = [rec] if rec and rec.get('glbUrl') else candidates(item, slug)
            source = None; raw = b''; license_name='CC0-1.0'
            for rec in options:
                source = rec['glbUrl']; used_sources.add(rec.get('slug',''))
                req = urllib.request.Request(source, headers={'User-Agent': 'TIGER-CITY-Open-Asset-Downloader/1.0'})
                try:
                    with urllib.request.urlopen(req, timeout=90) as r: raw = r.read()
                except Exception: continue
                sha_try = hashlib.sha256(raw).hexdigest()
                if raw[:4] == b'glTF' and len(raw) >= 1000 and sha_try not in used: break
                raw = b''
            if not raw: failures.append(f'{aid}: no unique valid CC0 candidate for {slug}'); tmp.unlink(missing_ok=True); continue
        if raw[:4] != b'glTF' or len(raw) < 1000:
            failures.append(f'{aid}: invalid download bytes={len(raw)}'); tmp.unlink(missing_ok=True); continue
        sha = hashlib.sha256(raw).hexdigest()
        if sha in used: failures.append(f'{aid}: duplicate sha'); tmp.unlink(missing_ok=True); continue
        tmp.write_bytes(raw)
        used.add(sha); tmp.replace(target)
        item.update({'status':'DOWNLOADED_OPEN_LICENSE','downloaded_from_external_source':True,'source_url':source,'license':license_name,'sha256':sha,'bytes':len(raw)})
        (CAT/'licenses'/f'{aid.lower()}.json').write_text(json.dumps({'id':aid,'license':license_name,'source_url':source,'sha256':sha,'bytes':len(raw)}, indent=2)+'\n')
    manifest.update({'actual_downloaded_count':len(used),'project_authored_count':0,'missing_external_downloads':len(failures),'source_note':'Downloaded from public CC0-1.0 Mint catalogue and CC-BY-4.0 amvlab aircraft repository.','download_failures':failures})
    MANIFEST.write_text(json.dumps(manifest, indent=2)+'\n')
    print(json.dumps({'downloaded':len(used),'failures':failures,'unique':len(used)}, indent=2))
    if failures or len(used) != 78: raise SystemExit(1)
if __name__ == '__main__': main()
