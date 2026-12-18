import bpy,random,math,os
from math import *
from mathutils import Vector,Matrix,Euler
from pathlib import Path
root=Path(__file__).resolve().parent
random.seed(56)
r=random.uniform
pick=random.choice
bpy.ops.wm.read_factory_settings(use_empty=True)
mats={}
def mat(col):
 if col not in mats:
  m=bpy.data.materials.new(col)
  m.diffuse_color=tuple(((int(col[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4))+(1,)
  m.roughness=.91
  mats[col]=m
 return mats[col]
verts=[];faces=[];paints=[]
def mesh(v,f,col):
 a=len(verts);verts.extend(v);faces.extend(tuple(a+x for x in face) for face in f);paints.extend([col]*len(f))
def bake(name,edge=0,smooth=False):
 if not faces:return
 m=bpy.data.meshes.new(name)
 m.from_pydata(verts,[],faces);m.update()
 ob=bpy.data.objects.new(name,m);bpy.context.collection.objects.link(ob)
 colors=list(dict.fromkeys(paints))
 for c in colors:m.materials.append(mat(c))
 for i,p in enumerate(m.polygons):
  p.material_index=colors.index(paints[i]);p.use_smooth=smooth
 if edge:
  b=ob.modifiers.new('Worn edges','BEVEL');b.width=edge;b.segments=2;b.limit_method='ANGLE';b.angle_limit=.46;b.harden_normals=True
  w=ob.modifiers.new('Craft normals','WEIGHTED_NORMAL');w.keep_sharp=True
 verts.clear();faces.clear();paints.clear()
 return ob
def box(center,dim,col,rot=(0,0,0)):
 M=Euler(rot).to_matrix() if type(rot)==tuple else rot
 p=Vector(center)
 mesh([p+M@Vector((x*dim[0]/2,y*dim[1]/2,z*dim[2]/2)) for z in [-1,1] for y in [-1,1] for x in [-1,1]],[(0,2,3,1),(4,5,7,6),(0,1,5,4),(3,2,6,7),(2,0,4,6),(1,3,7,5)],col)
def lathe(p,profile,c,n=24,M=None,flatten=1):
 if M is None:M=Matrix.Identity(3)
 v=[];f=[]
 for j,(z,rad) in enumerate(profile):
  for i in range(n):
   a=tau*i/n
   v.append(Vector(p)+M@Vector((sin(a)*rad,-cos(a)*rad*flatten,z)))
   k=j*n+i;t=j*n+(i+1)%n
   if j:f.append((k-n,t-n,t,k))
 f.append(tuple(reversed(range(n))));f.append(tuple(range(len(v)-n,len(v))))
 mesh(v,f,c)
def ball(p,d,c,n=8):
 lathe(p,[(d[2]*sin(i*pi/6)*.5,d[0]*max(.025,cos(i*pi/6))*.5) for i in range(-3,4)],c,n,flatten=d[1]/d[0])
def rod(a,b,w,c,end=None,n=9):
 v=Vector(b)-Vector(a)
 lathe(a,[(0,w),(v.length,end if end!=None else w)],c,n,v.to_track_quat('Z','Y').to_matrix())
def save(name):
 bpy.ops.wm.save_as_mainfile(filepath=str(root/(name+'.blend')),compress=True)
 bpy.ops.export_scene.gltf(filepath=str(root.parent/'game'/'models'/(name+'.glb')),export_format='GLB',export_apply=True,export_cameras=False,export_lights=False,export_yup=True)
 print(name,len(bpy.data.objects),len(mats))
