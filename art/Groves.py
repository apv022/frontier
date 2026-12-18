"""Frontier village orchard, wetland, mountain and woodlot species.
Run in Blender 4.5 using blender --background --python Groves.py.
Art direction: cool undersides, sunny crown edges and tapered brush-shaped leaves.
"""
from pathlib import Path
exec((Path(__file__).parent/'studio.py').read_text())
up=Vector((0,0,1))
zero=Vector((0,0,0))
def rad(a,d=1,z=0): return Vector((cos(a)*d,sin(a)*d,z))
def unit(a): return rad(a,1)
def reset(i):
 bpy.ops.wm.read_factory_settings(use_empty=True)
 bpy.context.preferences.filepaths.save_version=0
 mats.clear()
 random.seed(31415+i)
def finish(name):
 objects=list(bpy.data.objects)
 points=[v.co for ob in objects for v in ob.data.vertices]
 print('AUDIT',name,sum(len(f.vertices)-2 for ob in objects for f in ob.data.polygons),'tris',tuple(round(max(p[j] for p in points)-min(p[j] for p in points),3) for j in range(3)))
 save(name)
barks=[
 '55333a 774838 915537 b17745','4d383e 605047 80624d 996b48',
 '502837 743235 913e2f b45a35','343049 543d49 775451 916457',
 '42262f 663535 86432e b86838']
greens=[
 '325544 447238 608931 81a436 aabd3a ccd653 f7de6c',
 '174749 236055 307c63 459c69 6ab66a 97cd66 c5e986',
 '77273a 9b3031 c24028 e46026 f27d27 f99d36 ffc04e',
 '172844 1c4056 2f586b 41788a 95b4ca cadcea f4faff',
 '142e39 18483e 28614a 388052 60a053 8abc53 c3d76a']
def tube(path,sizes,n=7,palette=None):
 # Seamless rings normal to the changing axis of a branch.
 palette=palette or bark
 rings=[]; first=Vector((1,0,0))
 for j,(pt,w) in enumerate(zip(path,sizes)):
  axis=(path[min(j+1,len(path)-1)]-path[max(0,j-1)]).normalized()
  if abs(first.dot(axis))>.97: first=Vector((0,1,0))
  side=axis.cross(first).normalized();first=side.cross(axis).normalized()
  rings.append([pt+w*(first*cos(tau*i/n)+side*sin(tau*i/n))*(1+.09*sin(i*4.8)) for i in range(n)])
 cols=[palette[min(len(palette)-1,max(0,int(1.9+.66*sin(tau*i/n-.75)+r(-.78,.78))))] for i in range(n)]
 for i,c in enumerate(cols):
  v=[k for ring in rings for k in [ring[i-1],ring[i]]]
  mesh(v,[(j,j+1,j+3,j+2) for j in range(0,len(v)-2,2)],c)
 mesh(rings[-1],[tuple(range(n))],palette[2])
def trunk(points,widths):
 tube(points,widths,10)
 for j in range(7):
  a=tau*j/7+r(-.17,.17)
  tube([rad(a,.14,r(.58,1.05)),rad(a,.5,.22),rad(a+r(-.3,.3),r(.79,1.36),-.12)],[.208,.187,.05],5)
def leaf(p,end,w,a,c):
 m=p.lerp(end,.42)
 d=rad(a+pi/2,w)
 h=up*(w*.33)
 mesh([p,m-d,end,m+d,m+h],[(0,1,4),(1,2,4),(2,3,4),(3,0,4),(0,3,2),(2,1,0)],c)
def capsule(pos,sx,sy,sz,colors,n=7,seed=0):
 # Three irregular rings with a separate paint layer for each altitude.
 phase=r(0,6)
 low=[pos-up*sz]
 for j,(width,h) in enumerate([(.71,-.62),(1.,.04),(.69,.7),(.0,1.)]):
  if j==3: high=[pos+up*sz]
  else:
   high=[]
   for t in range(n):
    a=t*tau/n+phase+j*.31
    f=width*r(.85,1.13)
    high.append(pos+Vector((sx*cos(a)*f,sy*sin(a)*f,sz*(h+r(-.11,.11)))))
  for t in range(n):
   pts=([low[t-1],low[t]] if len(low)>1 else low)+([high[t],high[t-1]] if len(high)>1 else high)
   c=colors[min(len(colors)-1,max(0,j+seed+(1 if r(0,1)<.22 else 0)))]
   mesh(pts,[tuple(range(len(pts)))],c)
  low=high
def fruit(p,w,colors,n=5):
 pts=[p+rad(a*tau/n,w) for a in range(n)]
 for j in range(n):
  mesh([p-up*w,pts[j],pts[j-1]],[(0,1,2)],colors[0])
  mesh([p+up*w,pts[j-1],pts[j]],[(0,1,2)],colors[1+(j%2)])
def broad(k):
 h=[7.96,8.21,7.34][k]; lean=[.3,.7,.51][k]
 path=[Vector(p) for p in [(0,0,-.55),(.02,.01,.13),(-.09,.08,1.02),(-lean*.47,-.07,2.17),(.11,-.12,3.17),(lean,.02,4.4),(lean*.54,.09,5.56),(0,.06,h-1.03)]]
 trunk(path,[.56,.55,.342,.31,.269,.23,.146,.06])
 heads=[]
 for j in range(9):
  a=j*2.4+.38
  start=path[3+j//3]
  dist=r(2.02,2.42) if j<6 else r(1.22,1.72)
  z=(4.13+.28*j if k==0 else 5.08+.197*j if k==1 else 3.59+.283*j)+r(-.25,.25)
  end=rad(a,dist,z)
  mid=start.lerp(end,.49)+rad(a+1.38,r(-.5,.5),r(-.52,.02))
  knuckle=mid.lerp(end,.72)+rad(a,.155,-.34)
  tube([start,mid,knuckle,end],[.208-j*.007,.14,.094,.05],6)
  heads.append((end,a,r(1.11,1.44),j))
  side=knuckle+rad(a+1.39,1.1,r(.03,.85))
  tube([mid,knuckle.lerp(side,.54)-up*.27,side],[.113,.079,.023],5)
  heads.append((side,a+.45,r(.66,.94),j-1))
 heads.extend([(path[-1],0,1.48,10),(path[-2],0,1.73,6)])
 bake('Trunk')
 for p,a,w,j in heads:
  hscale=.69 if k!=1 else .78
  step=0 if j<2 else 1 if j<7 else 2
  capsule(p,w,w*.91,w*hscale,pal,6 if k==1 else 7 if k==2 else 8,step)
  for v in [-1,1]:
   offset=rad(a+v*r(.24,1.29),w*.63,w*r(-.26,.38))
   q=p+offset
   if q.xy.length>3.18:q.xy=q.xy.normalized()*3.18
   capsule(q,w*.55,w*.54,w*.41,pal,5 if k==1 else 6,step+(1 if offset.z>0 else 0))
   for i in range(1 if k==1 else 3):
    d=a+v*.7+r(-.8,.8)
    base=q+rad(d,w*.39,w*r(-.28,.3))
    leaf(base,base+rad(d,w*r(.22,.4),r(-.29,.19)),w*.091,d,pal[min(6,step+random.randint(1,4))])
  if k==2 and j<9:
   for t in range(3):
    d=a+r(-1.26,1.26)
    q=p+rad(d,w*r(.44,.85),-w*r(.37,.63))
    fruit(q,.127,['ba4129','ffba22','ffe366'])
  if k==1:
   # Long, torn weeping sprays hung around the edge of each crown.
   for i in range(3):
    d=a+(i-1)*.64+r(-.23,.23)
    start=p+rad(d,w*.78,.09)
    length=r(1.47,3.75)
    v=[]
    for j2,sw in enumerate([.19,.315,.22,.151,.008]):
     center=start+rad(d,.37*sin(j2*.86)+.07*j2,-length*j2/4)
     cross=rad(d+pi/2,sw)
     v.extend([center-cross,center+cross])
    for t in range(0,8,2):
     mesh(v[t:t+4],[(0,2,3,1),(0,1,3,2)],pal[max(1,step+3-(t//4))])

 bake('Crown')
def pine(k):
 snow=k==3
 h=8.19 if snow else 9.03
 lean=r(-.33,.33)
 trunk([Vector((0,0,-.5)),up*.12,up*.85,up*3.2+rad(1.2,.08),up*5.9+rad(.64,lean),up*(h-.5)],[.5,.49,.294,.231,.166,.052])
 boughs=[]
 for j in range(7):
  z=(2.65 if snow else 3.12)+j*(.77 if snow else .84)
  hub=up*z+rad(.64,lean*sin((z-2)*.5))
  w=(2.31 if snow else 2.91)*(1-j*.113)
  for i in range(7):
   a=tau*i/7+j*1.24+r(-.24,.24)
   w1=w*r(.86,1.08)
   tip=hub+rad(a,w1,r(-.67,-.23)*w1*.61)
   if j<3: tube([hub,tip.lerp(hub,.23)-up*.12,tip],[.095,.05,.02],5)
   boughs.append((hub,tip,a,w1,j))
 bake('Trunk')
 # Individual conifer fans curl down toward the tips. Curved snowy saddle
 # rests on the branches, leaving a dark turquoise underside.
 for hub,tip,a,w,j in boughs:
  width=w*.55+.043
  edge=rad(a+pi/2,width)
  peak=hub+up*(w*.46+.5)
  center=hub.lerp(tip,.55)
  left=center+edge; right=center-edge
  front=tip+rad(a,w*.12,.08)
  lower=center-up*(w*.12+.12)
  ring=[hub,right,tip.lerp(right,.34)-up*.07,front,tip.lerp(left,.34)-up*.12,left]
  shade=min(2,j//3)
  for i in range(6):
   m=ring[i-1];n=ring[i]
   mesh([lower,n,m],[(0,1,2)],pal[min(2,shade+random.randint(0,1))])
   q=m.lerp(peak,.3); t=n.lerp(peak,.3)
   mesh([m,n,t,q],[(0,1,2,3)],pal[2+random.randint(0,1)] if snow else pal[shade+1+random.randint(0,1)])
   mesh([q,t,peak],[(0,1,2)],pal[random.randint(4,6)] if snow else pal[shade+2+random.randint(0,1)])
  if snow:
   for near in [left,right]:
    drift=near.lerp(front,.48)+up*.143
    capsule(drift,.151*w,.156*w,.11*w,pal,4,3)
  else:
   for b in [-1,1]:
    pt=tip.lerp(center,.62)+edge*b*.31
    leaf(pt,tip+edge*b*.62-up*.18,w*.16,a+b*.43,pal[shade+random.randint(2,3)])
 lathe((0,0,h-1.48),[(0,.39),(.26,.32),(1.48,.012)],pal[6] if snow else pal[4],7)
 bake('Crown')
def shrub(k):
 leaves=['2f593b 47763c 75a433 ade04b','17615e 318864 59ac71 a6db72','693b30 8d6434 b29936 e5c05b','1d4349 305c59 458879 77cba1','183f39 2a6549 4d8d43 a7be47'][k].split()
 for j in range(9):
  a=j*2.4
  base=rad(a,r(.04,.18),-.09)
  q=rad(a,r(.24,.52),r(.35,.68) if k!=1 else r(.70,1.04))
  tube([base,q],[.037,.014],4,leaves)
  for i in range(4):
   d=a+(-1 if i%2 else 1)*r(.33,1.41)
   m=base.lerp(q,.29+i*.16)
   leaf(m,m+rad(d,r(.23,.53),r(.25,.54) if k==1 else r(.08,.3)),.068 if k==1 else .145,d,leaves[min(3,(i+1)//2+random.randint(0,1))])
  if k==1:
   lathe(q,[(0,.052),(.18,.062),(.27,.022)],pick(['904b32','b46b34','673a31']),5)
   fruit(q+up*.27,.032,['db9347','f6ce82','fff4bc'],4)
  elif k in [0,2]:
   for t in range(5):
    d=t*tau/5+a
    leaf(q,q+rad(d,.16,.065),.074,d,pick(['fff4cc','ffda60','fff1a1']) if k==0 else pick(['ed451f','ff7138','ffa64b']))
   fruit(q+up*.042,.066,['da6622','ff9926','ffd749'])
  else:
   for d in [0,2.1,4.2]:
    fruit(q+rad(d,.069,r(0,.09)),.071,['9c233d','da3b4b','fa6546'] if k==3 else ['352251','4c5296','7a8ed3'])
 bake('Crown')
for k in range(5):
 reset(k)
 bark=barks[k].split();pal=greens[k].split()
 if k<3:broad(k)
 else:pine(k)
 finish('Grove'+str(k))
 reset(17+k)
 shrub(k)
 finish('Shrub'+str(k))
