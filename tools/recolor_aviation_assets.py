#!/usr/bin/env python3
from __future__ import annotations
import colorsys, hashlib, json, struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CAT = ROOT / 'assets' / 'aviation'
PALETTE = {'AIR':210,'CAR':28,'MIL':112,'FAC':38,'BLD':196,'RUN':48,'VEH':8,'EQP':164,'ENV':92,'HUM':300}

def glb_parts(raw):
    version, total = struct.unpack_from('<II', raw, 4); off=12; doc=None; chunks=[]
    while off+8 <= len(raw):
        n,t=struct.unpack_from('<II',raw,off); off+=8; payload=raw[off:off+n]; off+=n
        chunks.append((t,payload))
        if t==0x4E4F534A: doc=json.loads(payload.rstrip(b' \0\r\n'))
    if version != 2 or total != len(raw) or doc is None: raise ValueError('invalid GLB')
    return doc, chunks

def pack(doc, chunks):
    j=json.dumps(doc,separators=(',',':'),ensure_ascii=False).encode(); j += b' ' * ((4-len(j)%4)%4)
    body=struct.pack('<II',len(j),0x4E4F534A)+j
    for t,p in chunks:
        if t==0x4E4F534A: continue
        p += b'\0' * ((4-len(p)%4)%4)
        body += struct.pack('<II',len(p),t)+p
    total=12+len(body); return b'glTF'+struct.pack('<II',2,total)+body

def main():
    import sys
    manifest=json.loads((CAT/'manifest.json').read_text())
    for item in manifest['assets']:
        aid=item['id']; raw=(ROOT/item['path']).read_bytes(); doc,chunks=glb_parts(raw)
        prefix=aid.split('-')[0]; n=int(aid.split('-')[1]); hue=(PALETTE.get(prefix,180)+(n-1)*17)%360
        sat=0.46 if prefix in ('AIR','MIL','BLD','FAC') else 0.58
        val=0.82 if prefix not in ('RUN','ENV') else 0.64
        rgb=colorsys.hsv_to_rgb(hue/360,sat,val); rgba=[round(c,4) for c in rgb]+[1.0]
        for mat in doc.get('materials',[]):
            pbr=mat.setdefault('pbrMetallicRoughness',{})
            pbr['baseColorFactor']=rgba
            pbr['metallicFactor']=round(0.12 if prefix not in ('MIL','RUN') else 0.28,3)
            pbr['roughnessFactor']=round(0.52 if prefix in ('AIR','BLD','VEH','EQP') else 0.72,3)
        doc.setdefault('extras',{})['tiger_color_scheme']={'hue':hue,'rgba':rgba,'category':prefix}
        (ROOT/item['path']).write_bytes(pack(doc,chunks))
        item['color_scheme']={'hue':hue,'rgba':rgba,'category':prefix}
    (CAT/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    print('recolored',len(manifest['assets']))
if __name__=='__main__': main()
