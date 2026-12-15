#!/usr/bin/env python3
"""Discover and download license-checked aviation assets; never invent missing models.

Sources:
- Poly Haven public API (CC0; models and PBR textures).
- Sketchfab Data API v3 (downloadable models; optional SKETCHFAB_API_TOKEN).
Only GLB/GLTF model files are assigned to model slots. Textures are recorded separately.
"""
from __future__ import annotations
import hashlib, json, os, re, sys, time
from pathlib import Path
from urllib.parse import quote
import requests

ROOT = Path("assets/aviation")
MANIFEST = Path("assets/aviation/asset_manifest.json")
HEADERS = {"User-Agent": "TIGER-CITY-AviationAssetHarvester/1.0 (GitHub Actions)"}
TIMEOUT = 45
ASSETS = [
("AIR-001","TIGER T70 Regional","aircraft","regional passenger turboprop"),
("AIR-002","TIGER T100 CityJet","aircraft","regional passenger jet"),
("AIR-003","TIGER T220 SkyLiner","aircraft","single aisle passenger airliner"),
("AIR-004","TIGER T380 GrandAir","aircraft","widebody passenger airliner"),
("AIR-005","TIGER T160 Velocity","aircraft","supersonic passenger aircraft"),
("CAR-001","TIGER C120 CargoLift","aircraft","regional cargo aircraft freighter"),
("CAR-002","TIGER C250 HeavyFreight","aircraft","widebody cargo freighter"),
("CAR-003","TIGER C400 MegaTransport","aircraft","heavy strategic transport aircraft"),
("MIL-001","TIGER M01 FalconStrike","aircraft","fighter jet"),
("MIL-002","TIGER M02 ShadowWing","aircraft","stealth fighter aircraft"),
("MIL-003","TIGER M03 IronCarrier","aircraft","military transport aircraft"),
("MIL-004","TIGER M04 EagleWatch","aircraft","airborne early warning radar aircraft"),
("FAC-001","Passenger Aircraft Factory","building","aircraft assembly factory"),
("FAC-002","Cargo Aircraft Factory","building","cargo aircraft manufacturing factory"),
("FAC-003","Military Aircraft Factory","building","aircraft manufacturing hangar"),
("FAC-004","Engine Factory","building","jet engine manufacturing factory"),
("FAC-005","Fuselage Factory","building","aircraft fuselage factory"),
("FAC-006","Wing Factory","building","aircraft wing manufacturing factory"),
("FAC-007","Avionics Factory","building","avionics electronics factory"),
("FAC-008","Aircraft Parts Factory","building","aircraft spare parts factory"),
("BLD-001","International Passenger Terminal","building","international airport terminal"),
("BLD-002","Domestic Passenger Terminal","building","domestic airport terminal"),
("BLD-003","Cargo Terminal","building","airport cargo terminal warehouse"),
("BLD-004","Air Traffic Control Tower","building","airport control tower"),
("BLD-005","Aircraft Maintenance Hangar","building","aircraft maintenance hangar"),
("BLD-006","Passenger Aircraft Apron Facility","building","airport passenger apron terminal"),
("BLD-007","Aviation Fuel Depot","building","airport aviation fuel storage depot"),
("BLD-008","Airport Fire and Rescue Station","building","airport fire rescue station"),
("BLD-009","Airport Security Centre","building","airport security building"),
("BLD-010","Airport Multi-Storey Parking","building","airport parking garage"),
("BLD-011","Airport Administration Building","building","airport administration building"),
("BLD-012","Military Airbase Headquarters","building","military airbase headquarters"),
("RUN-001","International Runway","infrastructure","airport runway"),
("RUN-002","Regional Runway","infrastructure","regional airport runway"),
("RUN-003","Military Runway","infrastructure","military airbase runway"),
("RUN-004","Taxiway","infrastructure","airport taxiway"),
("RUN-005","Aircraft Apron","infrastructure","airport aircraft apron"),
("RUN-006","Runway Lighting","prop","airport runway edge lights"),
("RUN-007","Approach Lighting","prop","airport approach lighting system"),
("RUN-008","Runway Markings","prop","runway threshold markings"),
("RUN-009","Blast Deflector","prop","jet blast deflector"),
("RUN-010","Airport Perimeter System","infrastructure","airport perimeter fence"),
("VEH-001","Aircraft Pushback Tug","vehicle","aircraft pushback tug"),
("VEH-002","Aircraft Baggage Tractor","vehicle","airport baggage tractor"),
("VEH-003","Baggage Cart Train","vehicle","airport baggage cart train"),
("VEH-004","Aircraft Catering Truck","vehicle","airport catering truck"),
("VEH-005","Passenger Shuttle Bus","vehicle","airport passenger shuttle bus"),
("VEH-006","Airport Fuel Bowser","vehicle","airport fuel tanker truck"),
("VEH-007","Aircraft De-Icing Truck","vehicle","airport deicing truck"),
("VEH-008","Airport Fire Engine","vehicle","airport crash tender fire truck"),
("VEH-009","Airport Ambulance","vehicle","airport ambulance"),
("VEH-010","Aircraft Maintenance Truck","vehicle","aircraft maintenance service truck"),
("VEH-011","Airport Cargo Loader","vehicle","airport cargo high loader"),
("VEH-012","Airport Ground Operations Van","vehicle","airport ground support van"),
("EQP-001","Passenger Boarding Bridge","prop","airport passenger boarding bridge"),
("EQP-002","Aircraft Baggage Conveyor","prop","airport baggage conveyor belt"),
("EQP-003","Aircraft Cargo Loading System","prop","aircraft cargo loading system"),
("EQP-004","Airport Radar Antenna","prop","airport radar antenna"),
("EQP-005","Airport Weather Station","prop","airport weather station"),
("EQP-006","Aircraft Navigation Beacon","prop","airport navigation beacon"),
("EQP-007","Runway Wind Sock","prop","airport windsock"),
("EQP-008","Airport Ground Power Unit","prop","aircraft ground power unit"),
("EQP-009","Aircraft Maintenance Platform","prop","aircraft maintenance access platform"),
("EQP-010","Aircraft De-Icing Unit","prop","aircraft deicing equipment"),
("ENV-001","Airport Passenger Drop-Off Canopy","building","airport drop off canopy"),
("ENV-002","Airport Service Road Network","infrastructure","airport service road"),
("ENV-003","Airport Drainage System","infrastructure","airport storm drainage"),
("ENV-004","Airport Stormwater Retention Pond","infrastructure","stormwater retention pond"),
("ENV-005","Airport Perimeter Access Gate","prop","airport security access gate"),
("ENV-006","Airport Cargo Loading Yard","infrastructure","airport cargo loading yard"),
("ENV-007","Airport Aircraft Wash Facility","building","aircraft wash hangar"),
("ENV-008","Airport Aircraft Engine Test Stand","prop","jet engine test stand"),
("HUM-001","Airline Pilot","character","airline pilot character"),
("HUM-002","Cabin Crew","character","airline cabin crew character"),
("HUM-003","Airport Ground Staff","character","airport ground crew character"),
("HUM-004","Aircraft Maintenance Engineer","character","aircraft mechanic character"),
("HUM-005","Airport Security Officer","character","airport security officer character"),
("HUM-006","Air Traffic Controller","character","air traffic controller character"),
]

def get(url, headers=None, **kw):
    r = requests.get(url, headers=headers or HEADERS, timeout=TIMEOUT, **kw)
    r.raise_for_status()
    return r

def safe_name(s):
    return re.sub(r"[^a-z0-9]+", "_", s.lower()).strip("_")

def digest(data):
    return hashlib.sha256(data).hexdigest()

def load_manifest():
    if MANIFEST.exists():
        try: return json.loads(MANIFEST.read_text())
        except Exception: pass
    return {"schema_version":1,"policy":"Only source-verified, license-checked files may be VERIFIED; no asset reuse across IDs.","assets":[],"texture_assets":[],"source_errors":[]}

def download_polyhaven(record, used_hashes):
    # Poly Haven model catalogue is CC0. It may not contain an exact match for every aviation item.
    assets = get("https://api.polyhaven.com/assets", params={"type":"models"}).json()
    terms = set(re.findall(r"[a-z0-9]+", record["search"].lower()))
    ranked=[]
    for aid, meta in assets.items():
        hay=(aid+" "+str(meta.get("name",""))+" "+str(meta.get("categories",[]))).lower()
        score=sum(1 for t in terms if len(t)>2 and t in hay)
        if score: ranked.append((score,aid))
    for _, aid in sorted(ranked, reverse=True):
        try:
            files = get(f"https://api.polyhaven.com/files/{quote(aid)}").json()
            # Prefer glTF; do not substitute a texture or a non-3D file for a model.
            candidates=[]
            def walk(node, trail=""):
                if isinstance(node,dict):
                    for k,v in node.items(): walk(v, trail+"/"+str(k))
                elif isinstance(node,list):
                    for v in node: walk(v,trail)
                elif isinstance(node,str) and node.startswith("http") and re.search(r"\.(glb|gltf)(\?|$)",node,re.I):
                    candidates.append(node)
            walk(files)
            for url in candidates:
                data=get(url).content
                h=digest(data)
                if h in used_hashes: continue
                ext=".glb" if ".glb" in url.lower() else ".gltf"
                dest=ROOT/"models"/(record["id"].lower()+ext)
                dest.parent.mkdir(parents=True,exist_ok=True); dest.write_bytes(data)
                used_hashes.add(h)
                return {"status":"DOWNLOADED","source":"Poly Haven","source_asset_id":aid,"license":"CC0","url":url,"path":str(dest),"sha256":h}
        except Exception as e:
            continue
    return None

def download_sketchfab(record, used_hashes):
    token=os.environ.get("SKETCHFAB_API_TOKEN","").strip()
    if not token: return None
    headers={**HEADERS,"Authorization":f"Token {token}"}
    # Only downloadable CC0/CC-BY/CC-BY-SA assets are eligible for commercial game use.
    for license_id in ("cc0","by","by-sa"):
        try:
            payload=get("https://api.sketchfab.com/v3/search",params={"type":"models","q":record["search"],"downloadable":"true","license":license_id,"count":12},headers=headers).json()
            for item in payload.get("results",[]):
                uid=item.get("uid")
                if not uid: continue
                dl=requests.get(f"https://api.sketchfab.com/v3/models/{uid}/download",headers=headers,timeout=TIMEOUT)
                if dl.status_code!=200: continue
                files=dl.json(); url=files.get("glb",{}).get("url") or files.get("gltf",{}).get("url")
                if not url: continue
                data=get(url).content; h=digest(data)
                if h in used_hashes: continue
                ext=".glb" if files.get("glb") else ".gltf"
                dest=ROOT/"models"/(record["id"].lower()+ext)
                dest.parent.mkdir(parents=True,exist_ok=True); dest.write_bytes(data); used_hashes.add(h)
                return {"status":"DOWNLOADED","source":"Sketchfab","source_asset_id":uid,"title":item.get("name"),"license":license_id,"author":item.get("user",{}).get("displayName"),"url":item.get("viewerUrl"),"path":str(dest),"sha256":h}
        except Exception:
            continue
    return None

def main():
    ROOT.mkdir(parents=True,exist_ok=True)
    m=load_manifest()
    old={x.get("id"):x for x in m.get("assets",[])}
    used={x.get("sha256") for x in m.get("assets",[]) if x.get("sha256")}
    out=[]
    for aid,name,kind,query in ASSETS:
        rec={"id":aid,"name":name,"kind":kind,"search":query}
        prior=old.get(aid,{})
        if prior.get("status")=="DOWNLOADED" and prior.get("path") and Path(prior["path"]).exists():
            out.append({**rec,**prior}); continue
        found=None
        for source in (download_sketchfab,download_polyhaven):
            try:
                found=source(rec,used)
                if found: break
            except Exception as e:
                m.setdefault("source_errors",[]).append({"id":aid,"source":source.__name__,"error":str(e)[:400]})
        out.append({**rec,**(found or {"status":"MISSING","reason":"No matching downloadable, license-eligible unique model found from enabled sources."})})
        time.sleep(0.15)
    m["assets"]=out
    m["summary"]={"required_models":len(ASSETS),"downloaded_models":sum(x["status"]=="DOWNLOADED" for x in out),"missing_models":sum(x["status"]=="MISSING" for x in out)}
    MANIFEST.parent.mkdir(parents=True,exist_ok=True)
    MANIFEST.write_text(json.dumps(m,indent=2,ensure_ascii=False)+"\n")
    print(json.dumps(m["summary"],indent=2))
    print(f"Manifest: {MANIFEST}")
    # Missing models are reported, not treated as successful downloads; the discovery job can still publish its report.
    return 0

if __name__=="__main__": sys.exit(main())
