import bpy, random, json, os
from math import *
from mathutils import Vector, Euler
random.seed(12)
bpy.ops.wm.read_factory_settings(use_empty=True)
root=os.path.dirname(os.path.realpath(__file__))
kit={}
stone='e5cc9f'; trim='fff0c6'; dark='30344b'; wood='864734'; gold='ffb733'; team='team'; steel='8ea5b6'
def part(c,x,y,z,r,h,t=None,n=8,d=None,rot=(0,0,0)):
    t=r if t is None else t
    base=len(v)
    for a,b in [(r,0),(t,h)]:
        for i in range(n):
            ang=(i+.5)*tau/n
            p=Vector((a*cos(ang),b,a*sin(ang)*(d/r if d else 1)))
            p.rotate(Euler(rot))
            v.append(tuple(round(q,4) for q in p+Vector((x,y,z))))
    for i in range(n):
        j=(i+1)%n
        face(c,[base+i,base+n+i,base+n+j,base+j])
    face(c,list(range(base,base+n)))
    face(c,list(reversed(range(base+n,base+2*n))))
def face(c,ids):
    f.append(ids); cols.append(c)
def box(c,x,y,z,w,h,d,rot=(0,0,0)):
    part(c,x,y,z,w/sqrt(2),h,n=4,d=d/sqrt(2),rot=rot)
def flag(x,y,z):
    part(gold,x,y,z,.05,1.65)
    part(gold,x,y+1.65,z,.14,.32,.01)
    box(team,x+.58,y+.78,z,1.18,.8,.07)
    box(gold,x+.55,y+1.14,z,.34,.34,.09,(0,0,.785))
def tower(x,z,r,h):
    part(stone,x,0,z,r,h)
    for a in [0,h-.36]:
        part(trim,x,a,z,r*1.14,.36)
    for i in range(8):
        b=i*pi/4
        box(dark,x+r*.92*sin(b),h*.54,z+r*.92*cos(b),.22,h*.26,.08,(0,b,0))
    part(team,x,h,z,r*1.35,r*1.8,.13)
    part(gold,x,h+r*1.8,z,.2,.55,.01)
def person(x,y,z,k):
    for i in [-1,1]:
        box(dark,x+i*.19,y,z,.26,.62,.32)
        part(gold if k in ['king','warrior'] else steel,x+i*.44,y+.9,z,.24,.29,.19,6)
    part(team,x,y+.46,z,.48,.72,.36,6)
    part(wood,x,y+.64,z,.47,.12,n=6)
    part('c58154',x,y+1.18,z,.31,.46,n=8)
    box(dark,x,y+1.35,z+.28,.46,.1,.08)
    part(dark if k=='shooter' else steel,x,y+1.52,z,.35,.21,.23)
    if k=='king':
        part(gold,x,y+1.56,z,.36,.31,.43)
        for i in range(6): part(gold,x+.34*cos(i*tau/6),y+1.85,z+.34*sin(i*tau/6),.13,.35,.01)
    if k=='wizard':
        part(team,x,y+1.52,z,.61,.87,.035)
        part(wood,x+.6,y,z+.28,.055,2)
        part('69fff4',x+.6,y+2,z+.28,.23,.42,.01,5)
    elif k in ['archer','shooter']:
        box(dark,x+.29,y+.95,z+.58,.18,.22,1.38)
        box(wood,x+.29,y+.9,z+.38,.21,.24,.54)
    elif k!='villager':
        box(trim,x+.59,y+.85,z+.35,.16,1.05,.09)
        box(gold,x+.59,y+.82,z+.35,.45,.1,.14)
        box(team,x-.48,y+.43,z+.34,.64,.91,.16)
        box(gold,x-.48,y+.74,z+.44,.39,.16,.06)
for k in 'palace stable academy armory tower tree gold water mountain wall warrior shooter wizard king soldier guard villager archer cavalry scout siege treant'.split():
    v=[];f=[];cols=[]
    if k=='palace':
        box(stone,0,0,0,5,3.8,4.6)
        box(trim,0,3.6,0,5.4,.45,5)
        tower(0,0,1.88,5.5)
        flag(0,9,0)
        for i in [-1,1]:
            for j in [-1,1]: tower(i*2.15,j*2,1,4.15)
            box(team,i*1.25,1.55,2.35,.56,2.1,.12)
            box(gold,i*1.25,1.68,2.43,.56,.19,.1)
        box(wood,0,0,2.34,1.65,2.45,.2)
        for i in range(7): box(dark,(i-3)*.23,0,2.46,.06,2.4,.06)
        box(gold,0,2.72,2.42,.64,.64,.15,(0,0,.785))
    elif k=='tower': tower(0,0,1,3.3)
    elif k in ['stable','academy','armory']:
        box(stone,0,0,0,3.8,2.35,3)
        box(wood,0,0,1.51,1.52,1.9,.1)
        part(team,0,2.32,0,3.13,1.55,.38,4,d=2.6)
        flag(0,3.8,0)
        if k=='academy': tower(1.5,0,.83,3.9)
        if k=='armory': box(dark,-1,2,0,.64,2.33,.64)
        if k=='stable': box(wood,0,1.89,1.74,3,.22,1)
    elif k in ['tree','treant']:
        part(wood,0,0,0,.43,2,.29,6)
        for j,c in enumerate(['155049','20735a','479452','91b943']):
            part(c,0,1.22+j*.87,0,1.65-j*.28,2.32,.05,7)
        if k=='treant':
            box(wood,0,1,0,3,.33,.37)
            box(gold,0,1.54,1.43,.68,.19,.14)
    elif k=='water':
        part('39d5de',0,.04,0,2,.13,n=12)
        for i in range(10): part(steel,1.85*sin(i*.63),0,1.85*cos(i*.63),.49,.43,.28,6)
    elif k in ['gold','mountain','wall']:
        for i in range(9):
            a=i*2.4; h=random.uniform(.9,2.55)*(1.6 if k!='gold' else 1)
            part(random.choice([gold,'ffe374','ed8b27'] if k=='gold' else [dark,steel,'606682']),sin(a)*i*.17,0,cos(a)*i*.17,.76,h,.17,5,rot=(.12,0,.12))
    elif k=='siege':
        box(wood,0,.34,0,1.35,.72,2.5)
        box(dark,0,.91,1,.55,.54,2)
        for i in [-1,1]:
            for j in [-1,1]: part(dark,i*.88,.5,j*.78,.5,.24,n=10,rot=(0,0,1.57))
    elif k in ['cavalry','scout']:
        box(wood,0,.66,0,.78,.69,1.95)
        box(wood,0,1.15,.9,.48,.84,.57)
        for i in [-1,1]:
            for j in [-1,1]: box(dark,i*.26,0,j*.64,.21,.82,.23)
        person(0,.86,0,k)
    else: person(0,0,0,k)
    mesh=bpy.data.meshes.new(k)
    mesh.from_pydata([(x,-z,y) for x,y,z in v],[],f)
    obj=bpy.data.objects.new(k,mesh); bpy.context.collection.objects.link(obj)
    obj.location=(len(kit)%5*10,len(kit)//5*10,0)
    pal=list(dict.fromkeys(cols))
    for c in pal:
        m=bpy.data.materials.get(c) or bpy.data.materials.new(c)
        m.diffuse_color=tuple((q/255)**2.2 for q in bytes.fromhex('138fa8' if c=='team' else c))+(1,)
        mesh.materials.append(m)
    for p,c in zip(mesh.polygons,cols): p.material_index=pal.index(c)
    mesh.calc_loop_triangles()
    kit[k]=[v,[[cols[t.polygon_index],*t.vertices] for t in mesh.loop_triangles if t.area>0]]
bpy.ops.wm.save_as_mainfile(filepath=root+'/Crownfall.blend',compress=True)
json.dump(kit,open(root+'/../kit.json','w'),separators=(',',':'))
