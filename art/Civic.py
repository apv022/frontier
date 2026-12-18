"""Town silhouettes. Blender coordinates in metres. The front points toward -Y."""
from pathlib import Path
exec((Path(__file__).parent/'studio.py').read_text())
bpy.context.preferences.filepaths.save_version=0
dark='452738';walnut='673131';cedar='a65332';ochre='d68239';gold='ffbe47';cream='ffe8ac';plaster='ffdfa5'
slate='3a4668';stone='826475';brick='c66837';jade='287478';green='254941';ink='263149';glow='ffb147'
X=[-1,1];O=(0,0,0)
def done(i):
 bake('Detail')
 objs=list(bpy.context.scene.objects)
 print('REPORT',i,[(ob.name,sum(len(f.vertices)-2 for f in ob.data.polygons)) for ob in objs])
 for axis in range(3):
  coords=[v.co[axis]+ob.location[axis] for ob in objs for v in ob.data.vertices]; print('bounds',axis,round(min(coords),2),round(max(coords),2))
 bpy.context.preferences.filepaths.save_version=0
 save('Civic'+str(i))
 bpy.ops.wm.read_factory_settings(use_empty=True)
 mats.clear()
def rad(a,d,z,x=0):return (x*cos(a)+d*sin(a),x*sin(a)-d*cos(a),z)
def beam(a,d,z,x,dim,c,t=0):box(rad(a,d,z,x),dim,c,(0,t,a))
def band(z,d,h,c,n=16):lathe(O,[(z,d),(z+h,d)],c,n)
def tube(x,y,z,d,h,c,n=10):lathe((x,y,z),[(0,d),(h,d)],c,n)
def panel(a,d,z,x,w,h,c=gold,trim=dark):
 beam(a,d,z,x,(w+.24,.21,h+.26),trim)
 beam(a,d+.096,z,x,(w,.089,h),c)
 beam(a,d+.16,z,x,(.081,.068,h),trim)
 beam(a,d+.16,z+h*.08,x,(w,.086,.084),trim)
 beam(a,d+.081,z-h/2-.1,x,(w+.43,.36,.13),cedar)
def entry(d,c,trim,h=2.62):
 box((0,-d,h/2),(2.44,.47,h+.16),trim)
 for i in range(8):box(((i-3.5)*.245,-d-.232,h/2),(.239,.07,h),c if i%3 else walnut)
 for s in X:
  box((s*1.087,-d-.21,h/2),(.205,.22,h),trim)
  box((s*1.087,-d-.232,.19),(.285,.305,.4),stone)
  box((s*1.087,-d-.21,h-.24),(.3,.26,.113),gold)
  for z in [.54,h-.52]:
   box((s*.66,-d-.28,z),(.712,.062,.108),dark)
  ball((s*.19,-d-.32,1.24),(.16,.14,.16),gold,6)
 box((0,-d-.23,h+.082),(2.64,.31,.227),trim)
 box((0,-d-.261,h+.21),(2.96,.38,.088),gold)
def gable(w,d,z,h,c,edge,y=0,t=.22):
 # A pair of sloping planes, raised ridgeline and bottom beams
 a=atan2(h,w)
 for s in X:
  box((s*w/2,y,z+h/2),(hypot(w,h)+.09,2*d,t),c,(0,s*a,0))
  for q in X:box((s*w/2,y+q*d,z+h/2),(hypot(w,h)+.21,.21,t+.146),edge,(0,s*a,0))
  box((s*w,y,z),(.18,d*2+.28,t+.12),edge)
 box((0,y,z+h),(.234,d*2+.396,t*1.5),edge)
def face(w,d,z,h,c):
 for s in X:
  mesh([(-w,d*s,z),(w,d*s,z),(0,d*s,z+h)],[(0,1,2) if s==-1 else (2,1,0)],c)
def rect(z,w,d,h,c):box((0,0,z+h/2),(2*w,2*d,h),c)
def base(c):
 rect(-1.5,3.93,3.43,1.92,stone)
 rect(.35,4,3.5,.19,dark)
 rect(.53,3.9,3.4,3.32,c)
 for a in [0,pi/2,pi,3*pi/2]:
  dd,width=(3.4,3.9) if a in [0,pi] else (3.9,3.4)
  for s in X:
   panel(a,dd,2.05,(width-1.26)*s,1.17,1.46)
   beam(a,dd+.046,2.124,s*(width-.127),(.25,.22,3.42),walnut)
   beam(a,dd,2.124,s*1.51,(.17,.23,3.42),cedar)
   beam(a,dd+.12,3.28,s*(width-.58),(.176,.18,1.122),walnut,s*.78)
  if a!=0:panel(a,dd,2.03,0,1.58,1.91)
 rect(3.69,4.03,3.52,.19,walnut)
 rect(3.87,4.112,3.62,.101,ochre)
# SAFFRON • flared cream lime kilned tower with a thatched copper cap
lathe(O,[(-1.5,3.47),(.49,3.47),(.76,3.36)],stone,20)
lathe(O,[(.67,3.36),(4.5,2.84),(9.55,2.19),(10.72,2.29)],plaster,20)
for z,d in [(.68,3.41),(3.7,3.04),(6.72,2.61),(9.46,2.35),(10.43,2.41)]:
 band(z,d,.185,walnut,20);band(z+.168,d+.045,.065,ochre,20)
for j in range(10):
 a=tau*j/10;b=tau*(j+1)/10
 rod(rad(a,3.36,.68),rad(a,2.16,9.45),.095,cedar,.11,6)
 if j%2:panel(a,3.18,2.3,0,.83,1.33)
 if j%2==0:panel(a,2.77,5.08,0,.714,1.19,'4f8788')
 rod(rad(a,2.264,9.4),rad(b,2.584,6.895),.1,walnut,.1,6)
 rod(rad(a,2.69,5.88),rad(a,3.47,6.925),.13,walnut,.12,7)
 for jz in [7.46,7.99]:
  rod(rad(a,3.47,jz),rad(b,3.47,jz),.065,cedar,.068,6)
 rod(rad(a,3.47,6.92),rad(a,3.47,8.12),.079,walnut,.08,6)
 band_z=3.38
entry(3.4,jade,walnut)
for j in range(28):
 a=tau*j/28
 beam(a,3.4,7.04,0,(.56,.387,.12),ochre if j%3 else brick)
bake('Detail')
band(6.875,3.65,.151,walnut,24)
gable(1.78,.755,2.93,.66,'ab3931',walnut,-3.642)
lathe(O,[(10.52,2.98),(10.86,2.95),(11.79,2.21),(12.69,1.21),(13.09,.37)],'cd542a',20)
for z,d in [(10.51,3.05),(11.036,2.884),(11.55,2.473),(12.08,1.996),(12.62,1.405)]:
 lathe(O,[(z,d),(z+.13,d-.09)],ochre,20)
lathe(O,[(12.98,.52),(13.26,.39),(14.66,.046)],jade,10)
bake('Roof')
rod((0,-1.96,10.2),(0,-4.19,10.2),.29,walnut,.29,12)
bake('Detail')
def blade(a,p,y,x):return (p*sin(a)+x*cos(a),y,p*cos(a)-x*sin(a))
for j in range(4):
 a=tau*(j+.51)/4
 box(blade(a,3.25,0,0),(.182,.215,6.13),walnut,(0,a,0))
 box(blade(a,3.92,0,1.198),(.111,.133,4.73),cedar,(0,a,0))
 for i in range(9):
  p=1.586+.521*i
  box(blade(a,p,.014,.62),(1.097,.071,.503),cream if i<7 else ('ca5231' if i==8 else gold),(0,a,0))
  box(blade(a,p-.255,-.061,.623),(1.368,.079,.075),ochre,(0,a,0))
rod((0,-.27,0),(0,.154,0),.582,walnut,.58,12)
rod((0,-.362,0),(0,-.251,0),.403,gold,.395,12)
ob=bake('Rotor');ob.location=(0,-4.15,10.2)
done(0)
# BLUEGLASS • coastal pilot's house with tips curling up like breaking waves
def sweep(z,d,h):
 n=64
 rings=[(1,0),(.997,.065),(.78,.19),(.54,.385),(.38,.617),(.27,.95)]
 def loc(i,ring):
  a=tau*i/n
  # roof curls out toward the corners
  f,t=rings[ring]
  flare=(.5+.5*cos(a*8))**3
  return rad(a,d*f*(.94+.06*flare*f),z+t*h+.223*h*flare*f**3)
 for j in range(len(rings)-1):
  for i in range(n):
   col=gold if j==0 else ['236471','2e8188','297583','328d91'][(i+2*j)%4]
   mesh([loc(i,j),loc(i+1,j),loc(i+1,j+1),loc(i,j+1)],[(0,1,2),(0,2,3)],col)
 mesh([loc(i,0) for i in range(n)]+[(0,0,z+.035)],[(n,(i+1)%n,i) for i in range(n)],'314958')
 for i in range(0,n,8):
  for j in range(1,5):rod(loc(i,j),loc(i,j+1),.064,'66bfa2',.056,5)
  p=Vector(loc(i,1))
  rod(p,p+Vector((0,0,.425)),.119,gold,.009,6)
 band(z+.93*h,d*.272,.097,jade)
lathe(O,[(-1.5,3.42),(.51,3.42),(.82,3.23)],'577086',16)
for z,d,h,c in [(.72,3.28,3.065,'f5ce91'),(4.39,2.286,3.57,'85c8b7'),(8.36,1.543,3.894,'ffce68')]:
 band(z,d,h,c)
 for j in range(8):
  a=tau*j/8
  rod(rad(a,d,z),rad(a,d,z+h+.23),.153,walnut,.117,8)
  if z>7:
   rod(rad(a,d,z+2),rad(a+pi/4,d,z+2),.071,walnut,.071,6)
  elif j%2: panel(a,d,z+1.374,0,d*.416,1.32,ink if z>4 else gold)
  rod(rad(a,d,z+h-.89),rad(a,d*1.302,z+h-.064),.139,cedar,.127,6)
  if z<7:
   p=rad(a,d*1.288,z+h-.26)
   ball(p,(.414,.414,.642),'f36637')
   tube(*rad(a,d*1.288,z+h-.69),.074,.18,gold,6)
 band(z,d+.1,.18,dark)
 band(z+h-.382,d+.154,.24,walnut)
 band(z+h-.128,d+.277,.15,ochre)
entry(3.4,jade,walnut)
for i in range(12):
 a=tau*i/12
 rod(rad(a,2.134,9),rad(a,2.134,9.878),.072,walnut,.072,6)
 rod(rad(a,2.134,9.77),rad(a+tau/12,2.134,9.77),.065,brick,.065,6)
band(12.166,1.74,.197,walnut)
lathe(O,[(13.92,.63),(14.21,.49),(14.41,.219),(15.73,.047)],gold,12)
ball((0,0,14.767),(.56,.56,.65),brick)
bake('Detail')
sweep(3.61,4.86,2.456);sweep(7.73,3.533,2.09);sweep(12.21,2.852,2.126)
band(8.995,2.28,.18,cedar)
done_roof=bake('Roof')
done(1)
# CINDER • courtyard astronomer's house with split copper dome
clay='c35c37';sun='e28d51';aqua='296679'
rect(-1.5,3.89,3.39,5.736,sun)
rect(.12,3.96,3.46,.4,clay)
rect(3.576,3.955,3.445,.22,aqua)
rect(3.794,4,3.5,.123,gold)
rect(4.009,4.05,3.54,.27,clay)
for a in [0,pi/2,pi,3*pi/2]:
 d=3.4 if a in (0,pi) else 3.9
 for i in range(-3,4):
  beam(a,d-.08,4.502,i*.96,(.621,.451,.673),sun)
  beam(a,d-.08,4.863,i*.96,(.686,.49,.104),plaster)
  beam(a,d+.064,3.381,i*.96,(.264,.142,.264),plaster,pi/4)
 for x in [-2.51,2.51]+([0] if a!=0 else []):
  beam(a,d,1.883,x,(1.045,.105,1.45),ink)
  rod(rad(a,d+.054,2.60,x),rad(a,d-.067,2.60,x),.522,ink,.522,14)
  for i in range(9):
   t=pi*i/8
   beam(a,d+.049,2.6+.557*sin(t),x+.557*cos(t),(.193,.2,.211),cream if i%2 else clay,-t)
  for s in X:
   beam(a,d+.031,1.869,x+s*.547,(.18,.211,1.49),cream)
   beam(a,d+.064,1.912,x+s*.161,(.063,.084,1.482),ochre)
  beam(a,d+.069,1.129,x,(1.481,.312,.184),clay)
  beam(a,d+.067,2.589,x,(1.059,.087,.08),ochre)
entry(3.4,aqua,clay,2.72)
for s in X:
 tube(1.54*s,-4.396,0,.122,2.872,walnut)
 tube(1.54*s,-4.396,0,.272,.291,clay)
for i in range(-4,5):
 c='b32a37' if i%2==0 else cream
 box((i*.398,-4,3.016),(.399,1.354,.087),c,(.253,0,0))
 box((i*.398,-4.636,2.72),(.398,.071,.27),c)
 box((i*.398,-4.639,2.585),(.268,.068,.264),c,(0,pi/4,0))
band(4.176,2.92,2.75,plaster,24)
for i in range(12):
 a=tau*i/12
 beam(a,2.919,5.703,0,(.738,.09,1.401),aqua)
 beam(a,2.97,5.703,0,(.156,.073,1.404),gold)
 beam(a,2.985,5.703,0,(.732,.086,.153),gold)
band(6.553,3.05,.19,clay,24);band(6.733,3.09,.158,gold,24)
x=2.75;y=2.21
tube(x,y,-1.5,1.271,10.445,clay,8)
tube(x,y,8.718,1.583,.38,plaster,8)
tube(x,y,9.078,1.539,.144,aqua,8)
tube(x,y,9.189,1.064,2.54,sun,8)
for i in range(8):
 a=tau*i/8
 box(Vector(rad(a,1.059,10.518))+Vector((x,y,0)),(.381,.097,1.654),aqua,(0,0,a))
tube(x,y,11.63,1.318,.269,plaster)
tube(x,y,13.17,.077,1.156,gold)
ball((x,y,13.693),(.424,.424,.424),gold)
# brass telescope
axis=Vector((-.64,-.52,.62)).normalized()
for offset,length,w,c in [(0,4.38,.439,walnut),(3.215,1.545,.51,ochre),(4.591,.324,.591,cream),(4.78,.164,.46,ink)]:
 p=Vector((0,0,7.124))+axis*offset
 rod(p,p+axis*length,w,c,w,16)
bake('Detail')
rect(4.153,3.94,3.455,.112,clay)
for ox,oy,z,d,h,c in [(0,0,6.881,3.094,3.634,'278582'),(x,y,11.832,1.271,1.561,'e08635')]:
 lathe((ox,oy,z),[(h*sin(pi*i/16),max(.023,d*cos(pi*i/16))) for i in range(9)],c,24)
 for i in range(12):
  a=tau*i/12
  def point(t):return Vector(rad(a,d*cos(t),h*sin(t)))+Vector((ox,oy,z))
  for j in range(6):
   rod(point(pi*j/12),point(pi*(j+1)/12),.056,gold,.049,5)
 tube(ox,oy,z+h-.102,d*.141,.24,gold)
bake('Roof')
done(2)
# CLOUDSTEP • ski lodge and four-sided quartz timepiece
snow='fff5e6';frost='9bc8db';azure='34568c'
base('edc5ad')
entry(3.4,cedar,dark)
rect(3.887,3.8,3.318,.865,plaster)
rect(4.667,3.964,3.37,.193,walnut)
face(4,3.329,4.83,3.59,plaster)
for a in (0,pi):
 for side in X:
  beam(a,3.39,5.74,side*2.487,(.221,.164,2.190),walnut,side*.77)
  beam(a,3.45,5.49,side*1.786,(.18,.201,1.514),cedar)
rect(3.7,1.649,1.649,7.365,plaster)
for x in X:
 for y in X:box((x*1.597,y*1.597,9.166),(.24,.24,4.219),walnut)
for z,c in [(7.9,walnut),(8.114,ochre),(10.944,walnut),(11.166,brick)]:
 rect(z,1.82,1.82,.185,c)
for j in range(4):
 a=j*pi/2
 for radius,d,c in [(1.292,1.748,walnut),(1.172,1.799,gold),(1.113,1.845,azure),(.958,1.874,cream),(.135,2.009,brick)]:
  rod(rad(a,1.634,9.584),rad(a,d,9.584),radius,c,radius,24)
 for k in range(12):
  t=tau*k/12
  beam(a,1.889,9.584+.851*cos(t),.851*sin(t),(.086,.068,.18),dark,t)
 for t,size in [(-1,.607),(.61,.829)]:beam(a,1.917,9.584+.5*size*cos(t),.5*size*sin(t),(.112,.084,size),dark,t)
 for s in X:
  beam(a,1.71,10.75,s*1.37,(.162,.17,.32),gold,pi/4)
  beam(a,1.71,8.404,s*1.37,(.162,.17,.32),gold,pi/4)
# front projecting diamond window
panel(0,3.395,6.042,0,1.58,1.197,glow)
for s in X:
 box((s*1.51,-3.928,1.51),(.182,.18,3.018),walnut)
 box((s*1.51,-3.928,.25),(.39,.39,.5),stone)
 box((s*1.51,-3.928,2.428),(.236,.236,.132),gold)
for s in X:
 for j in range(18):
  y=j*.454-3.86
  rod((s*4.536,y,4.35),(s*4.536,y,r(3.57,4.206)),.106,frost,.01,5)
bake('Detail')
gable(4.532,4.021,4.317,4.63,azure,walnut,t=.396)
gable(4.681,4.105,4.511,4.74,snow,snow,t=.169)
gable(1.858,.679,2.98,1.115,azure,cedar,-3.873)
gable(1.934,.725,3.101,1.164,snow,snow,-3.873,.14)
# square spire
for z,d,h,w,c in [(11.29,3.29,.276,3.183,azure),(11.544,3.351,.185,3.11,snow),(11.688,3.091,1.569,1.47,azure),(12.081,2.925,1.188,1.604,snow),(13.246,1.512,2.878,.082,azure),(14.005,1.304,2.099,.087,snow)]:
 lathe(O,[(z,d),(z+h,w)],c,4,Matrix.Rotation(pi/4,3,'Z'))
ball((0,0,16.01),(.438,.438,.551),gold)
bake('Roof')
done(3)
# PINE MARCH • layered forest hall, stag and pine motifs
moss='3f7d53';bark='783e2a';dawn='db873d'
base('994e2a')
entry(3.4,bark,dark,2.924)
rect(3.86,2.53,3.402,3.086,bark)
rect(6.67,2.645,3.462,.226,walnut)
face(2.55,3.389,6.88,3.642,cedar)
rect(6.845,1.522,1.436,3.821,bark)
face(1.53,1.436,10.614,2.45,bark)
for a in (0,pi):
 for s in X:
  beam(a,3.414,6.03,s*1.946,(.21,.241,1.636),dark)
  beam(a,3.43,7.697,s*1.375,(.24,.204,1.996),walnut,s*.531)
  panel(a,3.409,6.063,1.342*s,.487,.888)
 beam(a,3.422,7.942,0,(.35,.266,2.233),dark)
 for z in (5.567,6.915,7.321,7.742):
  for s in X:beam(a,3.564,z,.398*s,(1,.124,.176),dawn,-s*.551)
 panel(a,1.449,10.155,0,1.08,1.226)
for a in (pi/2,3*pi/2):
 for i in range(-2,3):
  panel(a,2.536,6.271,i*1.372,.707,.791)
 for x in [-.942,.942]:panel(a,1.516,10.109,x,.483,1.215)
for x in X:
 for y in X:
  tube(x*3.8,y*3.328,-.22,.218,4.302,walnut)
  for z in [.289,.547,3.26,3.51]:tube(x*3.8,y*3.328,z,.265,.126,dawn)
 # stag
 for y,z,f in [(-4.19,9.96,1),(4.19,9.96,1),(-2.378,13.172,.71),(2.378,13.172,.71)]:
  def ant(a,b,w=.163,t=.107,c=cream):
   rod((a[0]*x*f,y,z+a[1]*f),(b[0]*x*f,y,z+b[1]*f),w*f,c,t*f,7)
  ant((0,0),(.48,.713))
  ant((.48,.713),(1.47,1.183))
  ant((1.47,1.183),(1.81,2.019),.134,.017)
  ant((1.047,.964),(1.057,1.722),.113,.023)
  ant((.532,.731),(.447,1.235),.101,.021)
  ant((.155,.398),(.646,.191),.116,.019,dawn)
for s in X:
 tube(1.478*s,-4.376,-.156,.184,3.419,bark)
 for z in [.321,.588,2.655,2.957]:tube(1.478*s,-4.376,z,.21,.112,dawn)
bake('Detail')
for w,d,z,h in [(4.808,4.12,3.536,3.617),(3.469,4.062,6.328,4.231),(2.165,2.24,9.94,3.564)]:
 gable(w,d,z,h,green,dark,t=.354)
 for i in range(6):
  span=w*(1-i/6)
  rise=h*(1-i/6)
  gable(span,d-.112,z+h-rise+.224+i*.042,rise,moss if i%2 else '376949',ochre if i==0 else walnut,t=.106)
 for s in X:
  for q in X:
   rod((s*w,q*d,z),(s*(w+.375),q*(d+.131),z+.609),.209,ochre,.054,7)
gable(2.107,.726,3.226,1.877,moss,ochre,-4.032,t=.273)
bake('Roof')
done(4)
