"""Build the five regional houses. Run in Blender background mode."""
from pathlib import Path
exec((Path(__file__).parent/'studio.py').read_text())
bpy.context.preferences.filepaths.save_version=0
oak='85472d'; cedar='b8663c'; mahogany='5c3030'; ink='392d3f'; gold='ffa844'
ivory='ffe3af'; wheat='e7b880'; window='ffbd58'; teal='236175'; lime='fff2cc'
sides=(-1,1)
def beam(a,b,w,c,d=None):
 v=Vector(b)-Vector(a)
 box((Vector(a)+Vector(b))*.5,(w,d or w,v.length+.015),c,v.to_track_quat('Z','Y').to_matrix())
def facades(x,y,z,w,h,c):
 box((x,y,z),(w,.095,h),c)
def front(a,x,y,z):
 return (x*cos(a)-y*sin(a),x*sin(a)+y*cos(a),z)
def flowerpot(x,y,z):
 lathe((x,y,z),[(0,.175),(.185,.25),(.31,.22),(.385,.14),(.41,.18),(.48,.18)],pick(['bb5037','c07536','96634b']),9)
 lathe((x,y,z),[(.23,.246),(.285,.235)],ivory,9)
 for j in range(7):
  a=j*tau/7
  rod((x,y,z+.4),(x+.3*sin(a),y+.3*cos(a),z+r(.56,.88)),.088,pick(['6e9147','96bc45','4b8959']),.008,4)
def sash(a,d,x,z,w=1,h=1.14,frame=mahogany,shutter=None,flowers=False):
 def part(dx,dz,sy,dim,col):
  box(front(a,x+dx,-d-sy,z+dz),dim,col,(0,0,a))
 part(0,0,.025,(w+.17,.105,h+.18),frame)
 part(0,0,.091,(w,.044,h),pick([window,'fea148','ffd377']))
 for dx in [-.25,0,.25]:
  part(dx*w,0,.125,(.047,.046,h),frame)
 part(0,.04,.128,(w+.02,.053,.058),frame)
 for s in sides:
  part(0,s*(h/2+.081),.099,(w+.3,.23,.087),oak)
  if shutter:
   part(s*(w/2+.235),0,.056,(.308,.105,h+.08),shutter)
   for i in sides: part(s*(w/2+.235),i*h*.303,.132,(.285,.051,.048),frame)
 if flowers:
  part(0,-h/2-.16,.206,(w+.23,.424,.251),cedar)
  part(0,-h/2-.083,.219,(w+.31,.454,.069),oak)
  for j in range(8):
   p=Vector(front(a,x+w*(j/7-.5),-d-r(.305,.416),z-h/2+r(-.065,.045)))
   lathe(p,[(-.13,.08),(.024,.156),(.15,.048)],pick(['528d46','47855d','84a64b']),5)
   lathe(p+Vector((0,0,.15)),[(-.086,.055),(.035,.093),(.1,.04)],pick(['ff632c','f88668','ffbb22','fffee1']),5)
def arch(d,z,colors,frame=mahogany,arched=True):
 # Split oak door with brass escutcheon, material lintel and lamps.
 h=1.79 if arched else 2.22
 for j in range(9):
  x=(j-4)*.15
  v=h+(sqrt(.691**2-x*x) if arched else 0)
  box((x,-d-.055,z+.5*v),(.153,.13,v),pick(colors))
 for s in sides:
  box((.744*s,-d-.095,z+h/2),(.166,.246,h+.09),frame)
  box((0,-d-.145,z+1.07+.601*s),(1.327,.069,.091),frame)
  for t in sides:
   rod((t*.56,-d-.174,z+1.07+.6*s),(t*.56,-d-.211,z+1.07+.6*s),.043,gold,n=6)
 if arched:
  for j in range(13):
   a=pi*(j+.5)/13
   box((.749*cos(a),-d-.112,z+h+.749*sin(a)),(.2,.256,.184),frame,(0,pi/2-a,0))
 else: box((0,-d-.147,z+h+.116),(1.92,.345,.238),frame)
 rod((.404,-d-.101,z+1.02),(.404,-d-.249,z+1.02),.092,gold,n=8)
 facades(0,-d-.164,z+1.76,.321,.327,frame)
 box((0,-d-.226,z+1.76),(.201,.045,.201),window,(0,pi/4,0))
 for s in sides:
  x=1.015*s
  box((x,-d-.206,z+1.963),(.119,.45,.116),frame)
  lathe((x,-d-.381,z+1.77),[(-.339,.111),(-.221,.151),(-.024,.15),(.03,.09)],window,6)
  for i in sides:lathe((x,-d-.381,z+1.648+.186*i),[(-.045,.125),(.03,.19),(.069,.097)],ink,6)
def step(d,n,h,c):
 for j in range(n):
  box((0,-d-.19-.244*j,h*(n-1-j)-.1),(1.91+.185*j,.41,.2),c)
def shaft(x,y,start,top,w,c):
 box((x,y,(start+top)/2),(w,w,top-start),c)
 for i in range(8):
  box((x+r(-.29,.29)*w,y-.5*w,r(start,top)),(.182,.037,.088),pick([cedar,oak]))
 box((x,y,top-.155),(w+.064,w+.064,.106),ink)
 box((x,y,top),(w+.16,w+.16,.146),mahogany)
 for s in sides:
  lathe((x+s*.217*w,y,top),[(.041,.13),(.328,.102),(.355,.15),(.431,.15)],cedar,8)
  lathe((x+s*.217*w,y,top),[(.429,.102),(.435,.102)],ink,8)
def strip(x1,x2,y1,y2,h,thick,col):
 v=[(x,y,h(x,y)+z) for z in (-thick,0) for y in (y1,y2) for x in (x1,x2)]
 mesh(v,[(0,2,3,1),(4,5,7),(4,7,6),(0,1,5,4),(3,2,6,7),(1,3,7,5),(2,0,4,6)],col)
def roof(w,d,H,colors,n,m,thickness=.19,trim=mahogany):
 # Two main continuous slabs carry collision, oversailing shingle courses for detail.
 for s in sides:
  for i in range(n):
   a=w*i/n*s;b=w*(i+1)/n*s
   for j in range(4):
    strip(min(a,b),max(a,b),d*(j/2-1),d*((j+1)/2-1),H,thickness,trim)
 bake('Roof')
 for s in sides:
  for i in range(n):
   a=w*i/n*s;b=(w*(i+1)/n+.049)*s
   for j in range(m):
    y1=-d+2*d*j/m
    y2=y1+2*d/m
    up=r(.056,.086)
    def layer(x,y):return H(x,y)+up+.061*(x-a)/(b-a)
    strip(min(a,b),max(a,b),y1,y2,layer,.133,pick(colors))
   for q in sides:
    y=q*(d+.019)
    beam((a,y,H(a,y)-thickness+.06),(b,y,H(b,y)-thickness+.06),.166,trim)
    beam((a,y*1.015,H(a,y)-thickness+.1),(b,y*1.015,H(b,y)-thickness+.1),.042,wheat)
  beam((s*w,-d,H(w,-d)-thickness),(s*w,d,H(w,d)-thickness),.145,trim)
def shell(w,d,base,high,wall,plinth,frame,angle,top):
 box((0,0,(base-1.49)/2),(2*w+.038,2*d+.04,base+1.49),plinth)
 box((0,0,(base+high)/2),(w*2,d*2,high-base),wall)
 for s in sides:
  mesh([(-w,s*d,high-.01),(w,s*d,high-.01),(0,s*d,top)],[(0,1,2) if s<0 else (2,1,0)],wall)
  for t in sides:
   box((w*s,d*t,(base+high)/2),(.189,.195,high-base+.17),frame)
  box((s*w,0,(base+high)/2),(.129, .175,high-base),frame)
  for z in [base,high-.16]:
   box((0,d*s,z),(w*2+.25,.18,.16),frame)
   box((s*w,0,z),(.18,d*2+.195,.171),frame)
def farm():
 w=2.636;d=2.222
 shell(w,d,.42,3.28,lime,'a2745b',mahogany,0,5.492)
 for s in sides:
  for t in sides:
   box((s*.911,t*d,1.83),(.141,.165,2.88),mahogany)
   beam((s*.911,t*d,3.211),(s*1.925,t*d,3.901),.141,mahogany)
   beam((s*w,t*1.279,.421),(s*w,t*2.194,1.11),.139,mahogany)
   beam((s*w,t*.073,2.41),(s*w,t*.902,3.15),.13,mahogany)
   sash(s*pi/2,w,t*1.136,1.861,1.06,1.133,mahogany,teal)
   sash((t+1)*pi/2,d,s*1.777,1.734,.876,1.206,mahogany,None,t<0)
   for i in range(6):box((s*(i+.473)*.429,t*(d+.043),.189),(.401,.131,.297),pick(['94644e','bd8a5c','a47259']))
  sash((s+1)*pi/2,d,0,3.937,.728,.866,mahogany,teal)
  box((0,s*d,4.895),(.15,.135,1.072),mahogany)
 arch(d,.041,['367f7c','245a68','246a6f'])
 step(d,1,.1,'b39870')
 flowerpot(-1.09,-2.63,.022)
 shaft(-1.488,.834,3.121,5.902,.651,'c67444')
 def H(x,y):return 5.752-.79*abs(x)-.084*(abs(x)/3.3)**4+.124*(y/2.819)**4
 bake("Detail")
 roof(3.28,2.819,H,['e9a53c','e2a038','e9aa41','d98f32','db9437'],5,16,.295,oak)
 for s in sides:
  for j in range(44):
   y=(j-21.5)*.126
   z=H(3.28,y)-.27
   box((s*3.275,y,z),(.103,.133,r(.252,.413)),pick(['cc7c24','e2972f','eda536']),(0,s*.27,0))
 for i in range(13):
  y=(i-6)*.442
  rod((0,y-.232,H(0,y)-.048),(0,y+.232,H(0,y)-.048),.236,'bd6726',n=7)
  for s in sides: beam((.345*s,y,H(0,y)-.11),(-s*.12,y,H(0,y)+.233),.054,oak)
def fen():
 d=1.735;w=2.496
 for s in sides:
  for t in sides:
   for x in [s*w,s*1.511]:
    lathe((x,t*2.115,0),[(-1.52,.213),(.419,.191),(.894,.202)],mahogany,8)
    beam((x,t*2.115,.101),(x-.5*s,t*2.115,.81),.154,cedar)
 box((0,0,.758),(5.59,4.754,.225),oak)
 for j in range(14):box(((j-6.5)*.395,0,.891),(.39,4.761,.071),pick(['ae6e4b','b88058','ca8961']))
 box((0,0,2.36),(w*2,d*2,2.963),'e9bf84')
 for s in sides:
  a=(s+1)*pi/2
  for t in sides:
   box((s*w,t*d,2.375),(.184,.18,3.063),teal)
   sash(s*pi/2,w,t*.853,2.559,1.242,1.19,mahogany)
   box((s*1.018,t*d,2.389),(.14,.144,3.021),teal)
   sash(a,d,t*1.774,2.597,1.04,1.299,teal)
   for j in range(6):box((s*(1.184+j*.254),t*2.314,1.229),(.078,.078,.664),oak)
   box((s*1.835,t*2.314,1.593),(1.649,.129,.121),cedar)
   box((s*2.601,t*2.314,2.38),(.151,.141,3.133),mahogany)
   beam((s*2.601,t*2.314,2.876),(s*1.769,t*2.314,3.628),.126,cedar)
  for z in [1.102,1.299,1.497,1.693,3.471,3.672]:
   box((0,d*s,z),(2*w,.108,.188),oak if z<2 else teal)
   box((s*w,0,z),(.11,2*d,.188),oak if z<2 else teal)
 arch(d,.947,['984534','b35333','aa4125'],teal,False)
 for j in range(5): box((0,-2.318-.194*j,.781-.178*j),(1.92,.232,.177),cedar)
 for s in sides:
  # Colored fishing buoys
  for j in range(4):
   x=s*(1.251+.352*j)
   h=r(.21,.492)
   rod((x,-2.412,1.591),(x,-2.412,1.591-h),.022,ivory,n=4)
   lathe((x,-2.412,1.59-h),[(-.1,.047),(0,.098),(.109,.058)],pick([teal,ivory,'d64b35']),7)
 bake("Detail")
 # Pyramidal tiled roof rises with the tips of a wave.
 def hp(t,a,b):return (a*(.92+2.437*t),b*(.073+2.88*t),5.967-3.41*t+1.064*t*t+.687*t**3*abs(a*b)**2)
 for j in range(7):
  for k in range(4):
   for i in range(14):
    def corner(u,v):
     a=(i+u)/7-1
     x,y,z=hp((j+v)/7,*[(a,-1),(1,a),(-a,1),(-1,-a)][k])
     return x,y,z+v*.054
    v=[corner(u,f) for u,f in [(0,0),(0,1),(1,1),(1,0)]]
    mesh(v+[(x,y,z-.169) for x,y,z in v],[(0,1,2),(0,2,3),(7,6,5,4),(4,5,1,0),(5,6,2,1),(6,7,3,2),(7,4,0,3)],pick(['246779','298a8e','237283','287e83','2f9191']))
 bake('Roof')
 for s in sides:
  for t in sides:
   for j in range(7):
    beam(hp(j/7,s,t),hp((j+1)/7,s,t),.135,gold)
   a=hp(1,s,t)
   rod(a,(s*3.462,t*3.101,a[2]+.365),.121,gold,.018,7)
 for s in sides:
  for i in range(14):
   for a,b in [((s,i/7-1),(s,(i+1)/7-1)),((i/7-1,s),((i+1)/7-1,s))]:
    p,q=hp(1,*a),hp(1,*b)
    beam((*p[:2],p[2]-.131),(*q[:2],q[2]-.131),.151,mahogany)
 rod((-1.095,0,5.96),(1.095,0,5.96),.169,teal,n=9)
 for s in sides:
  rod((s*.801,0,5.972),(s*1.425,0,6.253),.138,gold,.037)
def orchard():
 def block(x,y,w,d,base,top,wall):
  box((x,y,(base+top)/2),(w,d,top-base),wall)
  for j in range(ceil(w/.716)):
   for s in sides: box((x+w*((j+.5)/ceil(w/.716)-.5),y+s*(d/2+.145),top-.366),(.16,.323,.195),mahogany)
  for j in range(ceil(d/.716)):
   for s in sides: box((x+s*(w/2+.145),y+d*((j+.5)/ceil(d/.716)-.5),top-.366),(.323,.16,.195),mahogany)
  box((x,y,top-.593),(w+.047,d+.047,.165),'bd5937')
  for s in sides:
   box((x+s*(w/2-.094),y,top+.169),(.206,d,.477),wall)
   box((x,y+s*(d/2-.094),top+.169),(w,.206,.477),wall)
   for t in sides:
    box((x+s*(w/2-.173),y+t*(d/2-.173),top+.352),(.381,.381,.449),wall)
    box((x+s*(w/2-.173),y+t*(d/2-.173),top+.612),(.401,.401,.081),ivory)
 block(0,0,5.452,4.409,-1.5,3.578,'e7995d')
 block(-1.057,.555,3.101,2.949,3.492,6.22,'ffcb87')
 box((0,0,-.47),(5.508,4.483,1.815),'b65233')
 arch(2.22,.1,['34657e','246587','235873'],ivory)
 step(2.24,2,.13,'a15c3e')
 for s in sides:
  sash(0,2.21,1.792*s,1.664,.813,1.221,mahogany,teal)
  sash(pi,2.21,1.792*s,1.664,.903,1.03,mahogany,teal)
  for t in sides:sash(s*pi/2,2.73,t*1.116,1.55,.839,1.286,mahogany,teal)
  for j in range(9):
   box(((j-4)*.56,s*2.226,2.776),(.154,.071,.154),ivory,(0,pi/4,0))
  sash(0,.923,-1.057+s*.604,4.86,.652,.907,teal)
 sash(-pi/2,2.608,-.54,4.839,1.416,.922,teal)
 for j in range(13):
  x=(j-6)*.334
  c=ivory if j%2 else 'c63925'
  box((x,-2.68,2.798),(.336,1.074,.061),c,(.32,0,0))
  box((x,-3.179,2.576),(.333,.05,.206),c)
  rod((x,-3.151,2.466),(x,-3.189,2.466),.165,c,n=8)
 for s in sides:
  rod((2.175*s,-3.151,-.752),(2.175*s,-3.151,2.786),.067,mahogany,n=7)
  lathe((s*2.175,-3.151,2.771),[(0,.095),(.071,.132),(.232,.022)],gold,7)
 for i in range(4):
  flowerpot(1.351+i*.355,-2.492-r(.01,.32),.037)
 for j in range(9):
  box((1.662,-1.955+j*.244,3.652),(1.149,.241,.038),'b14133' if j not in [0,1,7,8] else ivory)
 for s in sides: flowerpot(.977,s*.765,3.621)
 lathe((-1.175,.507,6.263),[(0,.883),(.274,.855),(.571,.641),(.91,.278),(.974,.021)],teal,18)
 lathe((-1.175,.507,7.19),[(0,.141),(.105,.191),(.177,.066),(.638,.01)],gold,9)
 bake('Detail')
 box((0,0,3.537),(5.601,4.524,.159),ivory)
 box((-1.057,.555,6.208),(3.211,3.065,.14),ivory)
 bake('Roof')
def chalet():
 d=2.235;w=2.636
 shell(w,d,.525,2.464,ivory,'8d7773',mahogany,0,6.952)
 for s in sides:
  a=(s+1)*pi/2
  for j in range(14):
   z=2.483+.293*j
   span=(6.95-z)*1.17
   box((0,s*d,z),(span,.167,.28),pick([oak,cedar,'9e5432']))
  for t in sides:
   sash(s*pi/2,w,t*1.131,1.408,.992,.866,mahogany,teal)
   sash(a,d,t*1.63,1.419,.824,.944,mahogany)
   beam((s*.856,t*(d+.128),2.321),(s*1.757,t*(d+.128),3.063),.161,mahogany)
   box((s*1.019,t*(d+.124),3.712),(.162,.171,2.035),mahogany)
  box((0,s*(d+.12),3.073),(4.758,.267,.198),mahogany)
  sash(a,d+.121,0,4.089,1.517,1.451,mahogany)
  # Three-petalled ice flower carving
  for i in range(6):
   th=tau*i/6
   box((sin(th)*.204,s*(d+.118),5.652+cos(th)*.204),(.083,.08,.473),ivory,(0,th,0))
  box((0,s*(d+.101),3.207),(3.412,1.558,.165),cedar)
  for i in range(13):
   box(((i-6)*.27,s*3.034,3.586),(.118,.122,.681),mahogany)
   box(((i-6)*.27,s*3.034,3.596),(.135,.152,.135),wheat,(0,pi/4,0))
  for j in range(2):box((0,s*3.024,3.888+j*.101),(3.457,.168,.127),mahogany if not j else 'f7ffff')
  for t in sides: box((t*1.611,s*2.66,3.854),(.14,.78,.194),mahogany)
 arch(d,.148,['8a3223','ae4332','ab352e'],mahogany,False)
 step(d,2,.176,'a17c62')
 shaft(1.443,.996,3.863,7.163,.657,'ab725d')
 bake('Detail')
 def H(x,y):return 7.37-1.653*abs(x)
 roof(3.267,3.183,H,['456389','435a7c','344d71','546f96'],8,12,.227)
 for s in sides:
  for i in range(16):
   y=-3.184+i*.398
   extent=r(2.612,3.28)
   def snow(x,y):return H(x,y)+.316
   strip(min(0,s*extent),max(0,s*extent),y,y+.398,snow,.196,pick(['f8fcff','eef7fc','dceefc']))
   if i%2==0:
    z=H(extent,y)
    rod((s*extent,y,z+.19),(s*extent,y,z-r(.11,.4)),.089,'cce7ff',.009,5)
 rod((0,-3.193,7.51),(0,3.193,7.51),.205,'e2f4ff',n=8)
def pine():
 d=2.168;w=2.566
 shell(w,d,.445,3.027,'9d3b26','766158',mahogany,0,5.76)
 for s in sides:
  a=(s+1)*pi/2
  for j in range(11):
   z=.479+j*.232
   rod((-2.794,s*d,z),(2.794,s*d,z),.129,pick(['a0412e','873727','b84c2c']),n=7)
   rod((s*w,-2.399,z+.11),(s*w,2.399,z+.11),.129,pick(['953727','9c3d2c','ab4433']),n=7)
   for t in sides:
    rod((s*w,t*2.401,z+.11),(s*w,t*2.413,z+.11),.089,wheat,n=4)
    rod((s*2.794,t*d,z),(s*2.805,t*d,z),.089,wheat,n=4)
  for t in sides:
   sash(s*pi/2,w+.119,t*1.073,1.716,1.089,1.117,ivory,'274f40')
   sash(a,d+.119,t*1.781,1.69,.831,1.008,ivory,'274f40',s<0)
  for z in [3.068,3.44]:
   box((0,s*(d+.084),z),((5.414 if z<3.2 else 4.377),.193,.132),ivory)
  sash(a,d+.042,0,4.168,.912,.866,ivory,'274f40')
  for t in sides:
   beam((t*1.017,s*(d+.123),3.464),(0,s*(d+.123),4.999),.102,ivory)
   beam((t*1.121,s*2.941,-.718),(t*1.121,s*2.941,2.72),.156,mahogany)
   beam((t*1.121,s*2.941,2.239),(t*.536,s*2.941,2.786),.121,wheat)
  box((0,s*2.673,2.825),(2.681,.993,.207),'305247',(s*-.214,0,0))
  box((0,s*3.159,2.724),(2.72,.128,.144),ivory)
 arch(d+.126,.105,['246048','295240','347860'],mahogany,False)
 step(d+.104,2,.129,oak)
 shaft(-1.513,.791,3.535,5.652,.642,'aa8269')
 bake('Detail')
 def H(x,y):return 6.119-abs(x)*1.055+.176*(y/2.8)**4
 roof(3.257,2.794,H,['305948','38674d','497253','3c6552','366047'],9,16,.207)
 for s in sides:
  for t in sides:
   beam((t*1.172,2.868*s,5.083),(-t*.486,2.868*s,6.77),.161,ivory)
  for j in range(12):
   x=s*(.283+.25*j)
   z=H(x,2.794)
   for t in sides: box((x,t*2.816,z-.279),(.127,.094,.127),wheat,(0,pi/4,0))
 rod((0,-2.856,6.123),(0,2.856,6.123),.193,mahogany,n=7)
for i,func in enumerate([farm,fen,orchard,chalet,pine]):
 bpy.ops.wm.read_factory_settings(use_empty=True)
 mats.clear()
 random.seed(8400+i)
 func()
 bake('Detail')
 print('House',i,'base triangles',sum(len(p.vertices)-2 for o in bpy.data.objects for p in o.data.polygons))
 save('Dwelling'+str(i))
