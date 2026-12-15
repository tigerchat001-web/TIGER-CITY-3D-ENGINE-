import os,json,time,hashlib,urllib.request,urllib.parse,re
from pathlib import Path
ROOT=Path("asset-staging/aviation"); OUT=ROOT/"models"; OUT.mkdir(parents=True,exist_ok=True)
TOKEN=os.getenv("SKETCHFAB_API_TOKEN",""); GH=os.getenv("GITHUB_TOKEN","")
ASSETS=[
("AIR-001","TIGER T70 Regional","regional passenger turboprop aircraft"),("AIR-002","TIGER T100 CityJet","regional passenger jet"),
("AIR-003","TIGER T220 SkyLiner","single aisle passenger airliner"),("AIR-004","TIGER T380 GrandAir","widebody passenger airliner"),
("AIR-005","TIGER T160 Velocity","supersonic passenger aircraft"),("CAR-001","TIGER C120 CargoLift","regional cargo turboprop"),
("CAR-002","TIGER C250 HeavyFreight","widebody cargo freighter"),("CAR-003","TIGER C400 MegaTransport","heavy strategic transport aircraft"),
("MIL-001","TIGER M01 FalconStrike","military fighter jet"),("MIL-002","TIGER M02 ShadowWing","stealth fighter aircraft"),
("MIL-003","TIGER M03 IronCarrier","military transport aircraft"),("MIL-004","TIGER M04 EagleWatch","AWACS radar aircraft"),
("FAC-001","Passenger Aircraft Factory","passenger aircraft assembly factory"),("FAC-002","Cargo Aircraft Factory","cargo aircraft manufacturing factory"),
("FAC-003","Military Aircraft Factory","military aircraft factory"),("FAC-004","Engine Factory","aircraft jet engine factory"),
("FAC-005","Fuselage Factory","aircraft fuselage manufacturing"),("FAC-006","Wing Factory","aircraft wing manufacturing"),
("FAC-007","Avionics Factory","aircraft avionics factory"),("FAC-008","Aircraft Parts Factory","aircraft spare parts factory"),
("BLD-001","International Passenger Terminal","international airport terminal"),("BLD-002","Domestic Passenger Terminal","domestic airport terminal"),
("BLD-003","Cargo Terminal","airport cargo terminal warehouse"),("BLD-004","Air Traffic Control Tower","airport control tower"),
("BLD-005","Aircraft Maintenance Hangar","aircraft maintenance hangar"),("BLD-006","Passenger Apron Facility","airport passenger apron"),
("BLD-007","Aviation Fuel Depot","airport fuel depot"),("BLD-008","Airport Fire Rescue Station","airport fire station"),
("BLD-009","Airport Security Centre","airport security building"),("BLD-010","Airport Multi Storey Parking","airport parking garage"),
("BLD-011","Airport Administration Building","airport administration building"),("BLD-012","Military Airbase Headquarters","military airbase building"),
("RUN-001","International Runway","international airport runway"),("RUN-002","Regional Runway","regional airport runway"),
("RUN-003","Military Runway","military airbase runway"),("RUN-004","Taxiway","airport taxiway"),("RUN-005","Aircraft Apron","airport aircraft apron"),
("RUN-006","Runway Lighting","airport runway edge lights"),("RUN-007","Approach Lighting","airport approach lighting"),
("RUN-008","Runway Markings","airport runway markings"),("RUN-009","Blast Deflector","jet blast deflector"),("RUN-010","Airport Perimeter System","airport perimeter fence"),
("VEH-001","Aircraft Pushback Tug","aircraft pushback tug"),("VEH-002","Aircraft Baggage Tractor","airport baggage tractor"),
("VEH-003","Baggage Cart Train","airport baggage cart"),("VEH-004","Aircraft Catering Truck","airport catering truck"),
("VEH-005","Passenger Shuttle Bus","airport shuttle bus"),("VEH-006","Airport Fuel Bowser","aircraft fuel tanker"),
("VEH-007","Aircraft De-Icing Truck","airport deicing truck"),("VEH-008","Airport Fire Engine","airport crash tender"),
("VEH-009","Airport Ambulance","airport ambulance"),("VEH-010","Aircraft Maintenance Truck","airport maintenance truck"),
("VEH-011","Airport Cargo Loader","airport cargo loader"),("VEH-012","Ground Operations Van","airport ground operations van"),
("EQP-001","Passenger Boarding Bridge","airport passenger boarding bridge"),("EQP-002","Aircraft Baggage Conveyor","airport baggage conveyor"),
("EQP-003","Aircraft Cargo Loading System","aircraft cargo loader system"),("EQP-004","Airport Radar Antenna","airport radar antenna"),
("EQP-005","Airport Weather Station","airport weather station"),("EQP-006","Navigation Beacon","airport navigation beacon"),
("EQP-007","Runway Wind Sock","airport windsock"),("EQP-008","Ground Power Unit","aircraft ground power unit"),
("EQP-009","Aircraft Maintenance Platform","aircraft maintenance platform"),("EQP-010","Aircraft De-Icing Unit","aircraft deicing unit"),
("ENV-001","Passenger Drop-Off Canopy","airport dropoff canopy"),("ENV-002","Airport Service Road","airport service road"),
("ENV-003","Airport Drainage System","airport drainage system"),("ENV-004","Stormwater Retention Pond","airport retention pond"),
("ENV-005","Perimeter Access Gate","airport security gate"),("ENV-006","Cargo Loading Yard","airport cargo yard"),
("ENV-007","Aircraft Wash Facility","aircraft wash hangar"),("ENV-008","Engine Test Stand","aircraft engine test stand"),
("HUM-001","Airline Pilot","airline pilot 3d character"),("HUM-002","Cabin Crew","airline cabin crew 3d character"),
("HUM-003","Airport Ground Staff","airport ground staff 3d character"),("HUM-004","Maintenance Engineer","aircraft maintenance engineer 3d character"),
("HUM-005","Airport Security Officer","airport security officer 3d character"),("HUM-006","Air Traffic Controller","air traffic controller 3d character")]
def get(url,headers={}):
 h={"User-Agent":"TIGER-CITY-AssetBot/1.0"};h.update(headers)
 try:
  with urllib.request.urlopen(urllib.request.Request(url,headers=h),timeout=40) as r:return r.read()
 except urllib.error.HTTPError as e:
  body=e.read().decode("utf-8","replace")[:1200]
  reset=e.headers.get("X-RateLimit-Reset","")
  remaining=e.headers.get("X-RateLimit-Remaining","")
  retry=e.headers.get("Retry-After","")
  raise RuntimeError(f"HTTP {e.code}; remaining={remaining}; reset={reset}; retry_after={retry}; body={body}") from e
def slug(s):return re.sub(r"[^A-Za-z0-9_.-]+","_",s)[:70]
def save(url,path,headers={}):
 b=get(url,headers)
 if len(b)<20 or len(b)>150*1024*1024:raise ValueError("download size outside limits")
 path.write_bytes(b);return hashlib.sha256(b).hexdigest(),len(b)
def sketchfab(q):
 if not TOKEN:return []
 u="https://api.sketchfab.com/v3/search?"+urllib.parse.urlencode({"q":q,"downloadable":"true","type":"models","count":5})
 data=json.loads(get(u,{"Authorization":"Token "+TOKEN}))
 for m in data.get("results",[]):
  lic=(m.get("license") or {}).get("slug","")
  if lic not in ("cc0","by","by-sa"):continue
  info=json.loads(get("https://api.sketchfab.com/v3/models/"+m["uid"]+"/download",{"Authorization":"Token "+TOKEN}))
  url=(info.get("glb") or {}).get("url")
  if not url:continue
  p=OUT/(slug(m["uid"])+".glb");sha,n=save(url,p)
  return [{"source":"Sketchfab","title":m.get("name"),"license":lic,"source_url":m.get("viewerUrl"),"file":str(p),"sha256":sha,"bytes":n,"status":"REVIEW_REQUIRED"}]
 return []
def github(q,aid):
 headers={"Accept":"application/vnd.github+json"}
 if GH:headers["Authorization"]="Bearer "+GH
 def github_get(url):
  for attempt in range(4):
   try:return get(url,headers)
   except Exception as e:
    msg=str(e)
    if "HTTP 401" in msg and "Authorization" in headers:
     print("GitHub Actions token rejected (401); retrying public API without authentication.")
     headers.pop("Authorization",None);continue
    if "HTTP 403" in msg and ("remaining=0" in msg or "secondary rate limit" in msg.lower() or "abuse detection" in msg.lower()):
     m=re.search(r"reset=(\\d+)",msg); wait=max(5,int(m.group(1))-int(time.time())+2) if m else 30
     wait=min(wait,300)
     print(f"GitHub API rate limit; waiting {wait}s before retry {attempt+1}/4.")
     time.sleep(wait);continue
    raise
  raise RuntimeError("GitHub API retry limit reached")
 u="https://api.github.com/search/repositories?q="+urllib.parse.quote(q+" 3D model")+"&sort=stars&per_page=5"
 repos=json.loads(github_get(u)).get("items",[])
 allowed={"CC0-1.0","CC-BY-4.0","CC-BY-SA-4.0","MIT","Apache-2.0","BSD-3-Clause","BSD-2-Clause","0BSD"}
 for repo in repos:
  lic=(repo.get("license") or {}).get("spdx_id")
  if lic not in allowed:continue
  branch=repo.get("default_branch","main")
  tree=json.loads(github_get(f"https://api.github.com/repos/{repo['full_name']}/git/trees/{branch}?recursive=1")).get("tree",[])
  for node in tree:
   if node.get("type")!="blob" or not node.get("path","").lower().endswith(".glb"):continue
   url=f"https://raw.githubusercontent.com/{repo['full_name']}/{branch}/"+urllib.parse.quote(node["path"])
   p=OUT/(aid+"_"+slug(repo["name"]+"_"+Path(node["path"]).name))
   try:
    sha,n=save(url,p)
    if p.read_bytes()[:4]!=b"glTF":p.unlink();continue
    return [{"source":"GitHub","repository":repo["full_name"],"license":lic,"source_url":repo["html_url"],"file":str(p),"sha256":sha,"bytes":n,"status":"REVIEW_REQUIRED"}]
   except Exception as e:print("candidate skipped",str(e)[:160])
 return []
manifest={"generated_utc":time.strftime("%Y-%m-%dT%H:%M:%SZ",time.gmtime()),"required":len(ASSETS),"assets":[],"notes":"Candidates are not game-ready until license, uniqueness, geometry, Godot import and visual QA pass."}
print("Sketchfab token:", "CONFIGURED" if TOKEN else "NOT_CONFIGURED (add repository secret SKETCHFAB_API_TOKEN)")
print("GitHub Actions token:", "AVAILABLE" if GH else "MISSING")
if GH:
 try:
  rl=json.loads(get("https://api.github.com/rate_limit",{"Authorization":"Bearer "+GH,"Accept":"application/vnd.github+json"}))
  print("GitHub API core quota:",rl.get("resources",{}).get("core",{}))
  print("GitHub API search quota:",rl.get("resources",{}).get("search",{}))
 except Exception as e:print("GitHub token diagnostic:",str(e)[:500])
for i,(aid,name,q) in enumerate(ASSETS,1):
 print(f"{i}/{len(ASSETS)} {aid} {name}",flush=True);c=[]
 try:c=sketchfab(q)
 except Exception as e:print("Sketchfab:",str(e)[:150])
 if not c:
  try:c=github(q,aid)
  except Exception as e:print("GitHub:",str(e)[:150])
 manifest["assets"].append({"id":aid,"name":name,"query":q,"status":"FOUND_REVIEW_REQUIRED" if c else "MISSING","candidates":c})
ROOT.mkdir(parents=True,exist_ok=True);(ROOT/"manifest.json").write_text(json.dumps(manifest,indent=2))
print("DISCOVERY_COMPLETE",len(ASSETS),"candidate IDs",sum(bool(x["candidates"]) for x in manifest["assets"]))
