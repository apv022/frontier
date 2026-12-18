"""Province market stalls, counters, awnings, brass lamps and trade goods."""
from pathlib import Path
exec((Path(__file__).parent/'studio.py').read_text())
wood='773d2a';shadow='472a2a';pine='bb7345';gold='f7b44c';milk='ffe9bc'
for b,cloth in enumerate(['da5132','13777e','b03347','415888','315944']):
 if b:
  bpy.ops.wm.read_factory_settings(use_empty=True);mats.clear()
 deep=['99382d','284264','723354','313156','1d3834'][b]
 for x in [-2.45,2.45]:
  for y in [-1.24,1.24]:
   lathe((x,y,0),[(-.22,.22),(.22,.22),(.37,.137),(2.88,.118),(3.14,.19)],wood,8)
   for h in [.28,2.4,2.95]:lathe((x,y,h),[(0,.159),(.084,.159)],gold,8)
   rod((x,y,2.02),(x*.66,y,2.93),.082,pine,n=6)
   rod((x,y,2.14),(x,y*.38,2.94),.084,wood,n=6)
 for y in [-1.24,1.24]:box((0,y,2.98),(5.58,.22,.2),shadow)
 for i in range(15):
  x=(i-7)*.4
  dye=milk if (i%3==1 if b==2 else i%2==0) else cloth
  for j in range(8):
   def pt(u,v):
    t=v/4-1
    h=[1.28*(1-abs(t)),1.61*(1-abs(t))**2,.38*t+.33,1.56*(1-abs(t)),1.88*(1-abs(t))][b]
    return (x+u,t*2.,2.57+h+.025*abs(u)*4+(.32*(abs(x+u)/3)**4 if b==1 else 0))
   vs=[pt(-.2,j),pt(.2,j),pt(.2,j+1),pt(-.2,j+1)]
   mesh(vs,[(0,1,2,3),(3,2,1,0)],dye if b<3 else (deep if i%2 else cloth))
   if j==0:
    z=vs[0][2]
    box((x,-2,z-.09),(.399,.05,.23),dye)
    if b in (0,1,2):
     mesh([(x-.2,-2,z-.2),(x+.2,-2,z-.2),(x,-2,z-.42)],[(0,2,1),(0,1,2)],dye)
     ball((x,-2,z-.41),(.086,)*3,gold,5)
 if b in [3,4]:
  box((0,0,4.19 if b==3 else 4.49),(6.37,.32,.28),milk if b==3 else pine)
  for x in [-2.9,2.9]:
   for y in [-2,2]:rod((x,y,2.61),(x,0,4.15 if b==3 else 4.5),.135,milk if b==3 else pine)
 for y in [-1.04,1.03]:
  box((0,y,.43),(4.48,.72,.9),wood)
  for j in range(15): box(((j-7)*.295,y-.373,.46),(.27,.049,.77),pine if j%2 else 'a95a32')
  box((0,y,.92),(4.7,.9,.13),shadow)
  for i in range(5):
   x=(i-2)*.88
   if (i+b)%3==0 or y>0:
    h=r(.58,1.02)
    lathe((x,y,.97),[(0,.19),(.17,.29),(.62*h,.32),(.86*h,.144),(h,.193)],pick([cloth,deep,'e4944f','be5539']),10)
    lathe((x,y,.97+h),[(0,.196),(.06,.196)],milk,10)
   else:
    box((x,y,1.06),(.83,.75,.21),pine)
    for j in range(9):
     c=pick([['eda731','ffdb69'],['679ba2','89cdc6'],['df442a','ff9121'],['c44452','fac293'],['8ea548','d35b35']][b])
     ball((x+.25*(j%3-1),y+.232*(j//3-1),r(1.16,1.27)),(.26,.23,.29),c,6)
 for x in [-1.94,1.94]:
  rod((x,-1.54,2.93),(x,-1.54,2.11),.027,wood)
  lathe((x,-1.54,1.82),[(0,.125),(.11,.204),(.4,.204),(.5,.12)],'ffbe48',8)
  for z in [1.8,2.31]:lathe((x,-1.54,z),[(0,.16),(.06,.16)],shadow,8)
 bake('Market')
 save('Market'+str(b))
