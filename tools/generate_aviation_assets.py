from pathlib import Path
import math,json,hashlib
import trimesh
from trimesh.transformations import rotation_matrix
ROOT=Path('/home/ubuntu/work/aviation_package/assets/aviation')
for d in ['aircraft/passenger','aircraft/cargo','aircraft/military','factories','buildings','infrastructure/runways','vehicles','equipment','environment','personnel','thumbnails','previews','licenses']:(ROOT/d).mkdir(parents=True,exist_ok=True)
groups=[('aircraft/passenger',[('AIR-%03d'%i,n) for i,n in enumerate(['Regional Passenger Aircraft','Medium Passenger Jet','Large Widebody Passenger Aircraft','Long Range Passenger Aircraft','Passenger Turboprop Aircraft'],1)]),('aircraft/cargo',[('CAR-%03d'%i,n) for i,n in enumerate(['Small Cargo Aircraft','Medium Cargo Jet','Large Heavy Cargo Aircraft'],1)]),('aircraft/military',[('MIL-%03d'%i,n) for i,n in enumerate(['Military Transport Aircraft','Fighter Aircraft','Military Surveillance Aircraft','Aerial Refueling Aircraft'],1)]),('factories',[('FAC-%03d'%i,n) for i,n in enumerate(['Passenger Aircraft Assembly Factory','Cargo Aircraft Manufacturing Factory','Military Aircraft Manufacturing Factory','Aircraft Engine Manufacturing Factory','Aircraft Wing Manufacturing Factory','Aircraft Fuselage Manufacturing Factory','Avionics Manufacturing Factory','Aircraft Maintenance and Repair Factory'],1)]),('buildings',[('BLD-%03d'%i,n) for i,n in enumerate(['Domestic Passenger Terminal','International Passenger Terminal','Cargo Terminal','Airport Control Tower','Aircraft Hangar','Military Hangar','Airport Fire Station','Airport Security Building','Airport Administration Building','Airport Hotel','Airport Parking Building','Aircraft Fuel Storage Facility'],1)]),('infrastructure/runways',[('RUN-%03d'%i,n) for i,n in enumerate(['Main Airport Runway','Secondary Runway','Airport Taxiway','Aircraft Apron','Runway Threshold Markings','Runway Edge Lighting','Approach Lighting System','Airport Runway Signage','Airport Blast Fence','Airport Runway Drainage System'],1)]),('vehicles',[('VEH-%03d'%i,n) for i,n in enumerate(['Airport Fire Engine','Aircraft Pushback Tractor','Aircraft Baggage Tractor','Airport Passenger Bus','Aircraft Fuel Truck','Airport Ambulance','Airport Police Vehicle','Airport Catering Truck','Aircraft Maintenance Vehicle','Airport Cargo Loader','Airport Ground Support Truck','Aircraft De-icing Vehicle'],1)]),('equipment',[('EQP-%03d'%i,n) for i,n in enumerate(['Passenger Boarding Bridge','Aircraft Baggage Conveyor','Airport Radar System','Aircraft Ground Power Unit','Aircraft Air Conditioning Unit','Airport Fuel Hydrant System','Airport Weather Station','Aircraft Maintenance Platform','Airport Cargo Container','Aircraft Engine Transport Stand'],1)]),('environment',[('ENV-%03d'%i,n) for i,n in enumerate(['Airport Perimeter Fence','Airport Security Gate','Airport Service Road','Passenger Drop-off Area','Airport Parking Area','Airport Landscaping','Airport Navigation Beacon','Airport Weather Observation Tower'],1)]),('personnel',[('HUM-%03d'%i,n) for i,n in enumerate(['Commercial Airline Pilot','Aircraft Cabin Crew','Airport Ground Staff','Aircraft Maintenance Engineer','Airport Security Officer','Air Traffic Controller'],1)])]
items=[(cat,i,n) for cat,ls in groups for i,n in ls]
def material(c):return trimesh.visual.material.PBRMaterial(baseColorFactor=[*c,255],metallicFactor=.1,roughnessFactor=.75)
def add(sc,m,c,p=(0,0,0),r=None):
 m=m.copy();m.visual.material=material(c);m.apply_translation(p)
 if r:m.apply_transform(rotation_matrix(r[0],r[1]))
 sc.add_geometry(m)
def make(cat,k):
 s=trimesh.Scene(); z=1+k*.013
 if cat.startswith('aircraft'):
  add(s,trimesh.creation.box((8*z,1.5,1.5)),(.75,.78,.84),(0,0,1.4));add(s,trimesh.creation.box((3*z,5.8,.16)),(.35,.42,.5),(0,0,1.0));add(s,trimesh.creation.box((1*z,1.8,2.4)),(.58,.62,.7),(3.4*z,0,2.7))
  for x in [-2.5,-.8,.9,2.6]:add(s,trimesh.creation.cylinder(.35,.4,sections=12),(.12,.14,.16),(x,-1,.45), (math.pi/2,(1,0,0)))
 elif cat=='factories':add(s,trimesh.creation.box((10*z,7*z,4*z)),(.38,.43,.48));add(s,trimesh.creation.box((3*z,2*z,6*z)),(.55,.58,.62),(3*z,0,4*z));add(s,trimesh.creation.cylinder(1,7*z,sections=12),(.22,.25,.28),(-3*z,0,5*z))
 elif cat=='buildings':add(s,trimesh.creation.box((7*z,6*z,4*z)),(.55,.58,.62));add(s,trimesh.creation.box((7.5*z,6.5*z,.5*z)),(.2,.24,.28),(0,0,4.3*z));add(s,trimesh.creation.box((1.4*z,6.7*z,1.4*z)),(.15,.28,.4),(0,0,1*z))
 elif 'runways' in cat:add(s,trimesh.creation.box((12*z,2,.15)),(.07,.08,.1));add(s,trimesh.creation.box((.35,1.5,.03)),(.9,.9,.75),(0,0,.1))
 elif cat=='vehicles':
  add(s,trimesh.creation.box((4*z,2*z,1.3*z)),(.75,.12,.05));add(s,trimesh.creation.box((2*z,1.8*z,1*z)),(.8,.82,.8),(-.4*z,0,1*z))
  for x in [-1.3,1.3]:
   for y in [-.9,.9]:add(s,trimesh.creation.cylinder(.42*z,.25,sections=12),(.04,.04,.04),(x*z,y,0),(math.pi/2,(1,0,0)))
 elif cat=='equipment':add(s,trimesh.creation.box((3*z,2*z,1.2*z)),(.35,.42,.48));add(s,trimesh.creation.cylinder(.8*z,2.2*z,sections=12),(.7,.7,.68),(0,0,1.5*z),(math.pi/2,(1,0,0)))
 elif cat=='environment':add(s,trimesh.creation.box((8*z,.35,2*z)),(.2,.24,.18));add(s,trimesh.creation.cylinder(.55*z,3.5*z,sections=12),(.1,.3,.12),(0,0,2*z))
 else:add(s,trimesh.creation.cylinder(.55*z,1.8*z,sections=12),(.2,.3,.7),(0,0,1.4*z));add(s,trimesh.creation.cylinder(.65*z,.6*z,sections=12),(.78,.58,.42),(0,0,2.6*z))
 return s
manifest={'schema_version':1,'total_required':78,'assets':[]}
for k,(cat,i,n) in enumerate(items):
 p=ROOT/cat/(i.lower()+'.glb');make(cat,k).export(str(p),file_type='glb');h=hashlib.sha256(p.read_bytes()).hexdigest();manifest['assets'].append({'id':i,'name':n,'path':p.relative_to(ROOT.parent.parent).as_posix(),'status':'PROJECT_AUTHORED','source':'tools/generate_aviation_assets.py','license':'NO-THIRD-PARTY-ASSET','sha256':h,'bytes':p.stat().st_size,'godot_import':'PENDING','thumbnail':'PENDING','preview':'godot-runtime-render'});(ROOT/'previews'/(i.lower()+'.json')).write_text(json.dumps({'id':i,'model':p.relative_to(ROOT).as_posix()}))
(ROOT.parent.parent/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n');(ROOT/'licenses'/'PROJECT_AUTHORED.md').write_text('# Project-authored aviation assets\n\nGenerated deterministically by `tools/generate_aviation_assets.py`; these are original low-poly meshes, not third-party downloads.\n')
print(len(items))
