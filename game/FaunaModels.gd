extends RefCounted

# One indexed mesh per species. Part tags in UV2 select deformations in fauna.gdshader.
# Feet sit at y=0. Fish and permanent fliers have their origins at body center.
const ROSTER=[
	"Hare","Field mouse","Roe deer","Quail","Pronghorn","Gray wolf","Red fox","Kestrel","Badger","Grassland lion",
	"Marsh rabbit","Muskrat","Teal","Frog","Grass carp","Marsh harrier","Water snake","Otter","Alligator","Giant heron",
	"Jerboa","Rock hyrax","Sand grouse","Desert tortoise","Giant scorpion","Horned viper","Caracal","Monitor lizard",
	"Pika","Marmot","Mountain goat","Chamois","Snow leopard","Golden eagle","Mountain wolf","Giant centipede",
	"Moose","Red squirrel","Snowshoe hare","Grouse","Lynx","Brown bear","Great gray owl","Wolverine"]
const SCALE=[
	.49,.32,.93,.54,1.,1.,.74,1.,.85,1.2,
	.45,.49,.68,.51,.88,1.28,1.,.84,1.3,1.24,
	.41,.49,.57,.83,1.16,1.,.84,1.12,
	.38,.63,.95,.93,1.09,1.53,1.13,1.14,
	1.41,.43,.46,.67,.87,1.49,1.24,1.]
const COATS=[
	"cf8e51","92583d","bd642d","95492a","d7853b","58647b","e05b20","c2592a","6c656a","e29646",
	"a56443","735044","296669","69a33a","7c9861","835032","287669","8e5034","4b7348","517b98",
	"eaa061","9b6644","d29149","91602c","943831","d99b57","cf622e","66553f",
	"c98d53","a5643f","f6ebd0","b57638","cdd8e4","54362c","a2adcc","844334",
	"80513b","c34820","e6f1ff","714338","d39458","70402f","687485","422c30"]
const CREAM="ffebbe"
const INK="221d2e"
const IVORY="fff7ed"
const GOLD="ffb029"
const ROSE="ee9482"
const SIDES=[-1,1]
var meshes={}
var forms=[]
var positions=PackedVector3Array()
var normals=PackedVector3Array()
var colors=PackedColorArray()
var joints=PackedVector2Array()
var indices=PackedInt32Array()
var height
var scale
var coat
var kind
var dip
var neck_z

func _init():
	var oval=SphereMesh.new()
	oval.rings=3
	oval.radial_segments=7
	forms.append(oval.get_mesh_arrays())
	for top in [.5,0.]:
		var tube=CylinderMesh.new()
		tube.radial_segments=6
		tube.rings=0
		tube.height=1.
		tube.top_radius=top
		forms.append(tube.get_mesh_arrays())
	var bead=SphereMesh.new()
	bead.radial_segments=5
	bead.rings=1
	forms.append(bead.get_mesh_arrays())

func model(species):
	if meshes.has(species): return meshes[species]
	kind={"Wolf":"Gray wolf","Fox":"Red fox","Kite":"Kestrel","Stag":"Roe deer"}.get(species,species)
	var n=ROSTER.find("Roe deer" if kind=="Doe" else kind)
	if n<0: return model("Hare")
	scale=SCALE[n]
	coat=COATS[n]
	dip=.86
	neck_z=-.42
	match kind:
		"Roe deer","Doe","Pronghorn","Mountain goat","Chamois","Moose": ungulate()
		"Kestrel","Marsh harrier","Golden eagle","Great gray owl","Quail","Sand grouse","Grouse","Teal","Giant heron": bird()
		"Water snake","Horned viper","Giant centipede": longbody()
		"Alligator","Monitor lizard","Desert tortoise","Frog","Giant scorpion": lowbody()
		"Grass carp": carp()
		"Gray wolf","Mountain wolf","Red fox","Grassland lion","Caracal","Lynx","Snow leopard","Brown bear","Wolverine","Badger","Otter": hunter()
		_: small()
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=positions
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_TEX_UV2]=joints
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	meshes[species]=[mesh,Vector2(height,neck_z)*scale]
	positions=PackedVector3Array()
	normals=PackedVector3Array()
	colors=PackedColorArray()
	joints=PackedVector2Array()
	indices=PackedInt32Array()
	return meshes[species]

func piece(p,r,c,j=0,tag=0.,shape=0,rot=Basis.IDENTITY):
	var src=forms[shape]
	var base=positions.size()
	var dye=Color(c)
	var uv=Vector2(j,dip if j==2 else tag)
	var pts=src[0]
	var ns=src[1]
	for i in src[Mesh.ARRAY_INDEX]: indices.append(base+i)
	for i in pts.size():
		positions.append((p+rot*(pts[i]*r))*scale)
		normals.append((rot*(ns[i]/r)).normalized())
		colors.append(dye)
		joints.append(uv)

func orb(p,x,y,z,c,j=0,tag=0.):
	piece(p,Vector3(x,y,z),c,j,tag)

func dot_at(p,d,c,j=0,tag=0.):
	piece(p,Vector3.ONE*d,c,j,tag,3)

func link(a,b,r,c,j=0,shape=1,tag=0.,flat=1.):
	var v=b-a
	piece((a+b)*.5,Vector3(r,v.length(),r*flat),c,j,tag,shape,Basis(Quaternion(Vector3.UP,v.normalized())))

func eyes(h,x,y,z,d=.127,j=2,glint=IVORY):
	for s in SIDES:
		var p=h+Vector3(x*s,y,z)
		orb(p,d,d*1.097,d,INK,j)
		dot_at(p+Vector3(.12*s,.19,-.38)*d,d*.367,glint,j)

func legs(x,z,r,color,tip,hoof=false):
	for side in SIDES:
		for end in SIDES:
			var a=Vector3(x*side,height,end*z)
			var knee=Vector3(a.x,height*.43,a.z+(r*.38 if end>0 else -.08*r))
			var heel=Vector3(a.x,r*.36,a.z)
			var j=side*end
			link(a+Vector3.UP*r*.47,knee-Vector3.UP*r*.35,r*1.32,coat,j,0,a.z*scale)
			if not hoof: orb(a-Vector3.UP*r*.48,r*1.46,r*2.224,r*1.62,coat,j,a.z*scale)
			link(knee+Vector3.UP*r*.47,heel,r*.76,color,j,1,a.z*scale)
			orb(heel+Vector3.FORWARD*r*.24,r*1.06,r*.78,r*(1.23 if hoof else 1.43),tip,j,a.z*scale)

func ungulate():
	var elk=kind=="Moose"
	var goat=kind=="Mountain goat"
	var spotted=kind in ["Doe","Roe deer"]
	var dark="45313a"
	height=1.15 if elk else (.82 if goat else 1.01)
	dip=1.43
	var c=Vector3.UP*height
	var h=c+Vector3(0,.74 if elk else .66,-.91)
	orb(c,.82 if elk else .68,.9 if elk or goat else .67,1.63,coat)
	orb(c+Vector3(0,-.13,-.29),.56,.48,.89,CREAM if not elk else dark)
	orb(c+Vector3(0,.11,.71),.31,.36,.29,CREAM if not elk else dark,3)
	legs(.216,.49,.186 if elk or goat else .138,dark,INK,true)
	link(c+Vector3(0,-.26,-.37),h+Vector3(0,.093,-.044),.61 if elk or goat else .484,coat,2,0)
	orb(c+Vector3(0,.05,-.46),.59 if elk or goat else .472,.742,.704,coat)
	orb(h,.54,.541,.63,coat,2)
	if elk:
		orb(c+Vector3(0,.28,-.413),.72,.823,.764,coat)
		orb(h+Vector3(0,-.068,-.231),.51,.478,.51,coat,2)
	if kind=="Pronghorn":
		for y in [.2,.36]:
			link(c+Vector3(0,y,-.64),c+Vector3(0,y+.069,-.733),.44,IVORY,2,1)

	orb(h+Vector3(0,-.11,-.29),.48 if elk else .33,.38 if elk else .26,.56 if elk else .33,"633c31" if elk else CREAM,2)
	orb(h+Vector3(0,-.093,-.54 if elk else -.43),.26 if elk else .15,.11,.12,INK,2)
	eyes(h,.174,.037,-.202,.104)
	for s in SIDES:
		var tip=h+Vector3(.46*s,.32,.126)
		link(h+Vector3(.153*s,.127,.045),tip,.16,coat,2,0)
		if spotted:
			for i in 5: dot_at(c+Vector3(.31*s,.084+.057*(i%2),i*.099),.089,CREAM)
		if kind=="Doe": continue
		var root=h+Vector3(s*.135,.18,.06)
		if elk:
			var palm=root+Vector3(.59*s,.39,.13)
			link(root,palm,.14,"b97d44",2)
			link(palm-Vector3(.27*s,.14,0),palm+Vector3(.38*s,.08,0),.38,"dfa663",2,0,0.,.28)
			for i in 4:
				var p=palm+Vector3(s*(.144*i-.155),i*.048-.022,0)
				link(p,p+Vector3(s*(.048*i+.031),.37-.036*i,.042),.135,CREAM,2,2)
		elif kind=="Roe deer":
			link(root,root+Vector3(.31*s,.82,.27),.09,"6c3827",2)
			for i in 3:
				var base=root+Vector3((.052+.09*i)*s,.13+.221*i,.039+.07*i)
				link(base,base+Vector3(.185*s,.29,-.18),.092,"eac89b",2,2)
		else:
			var mid=root+Vector3(.146*s,.45,.16 if goat else .0)
			link(root,mid,.113,dark,2)
			link(mid,mid+Vector3(.04*s,.09,.3),.119,INK,2,2)
			if kind=="Pronghorn":
				link(mid-Vector3.UP*.135,mid+Vector3(.05*s,-.06,-.2),.112,dark,2,2)
				link(c+Vector3(s*.328,-.09,-.14),c+Vector3(s*.288,-.06,.46),.092,IVORY,0,0)
			elif goat:
				for n in 3: orb(c+Vector3(.23*s,.22,.38*n-.39),.48,.55,.58,coat)
			else:
				link(h+Vector3(s*.205,.115,-.134),h+Vector3(s*.151,-.093,-.334),.094,INK,2)
	if goat: link(h-Vector3.UP*.14,h+Vector3(0,-.64,-.13),.25,CREAM,2,2)
	if elk: link(h-Vector3.UP*.11,h+Vector3(0,-.66,.075),.23,dark,2,0)

func small():
	var rabbit=kind in ["Hare","Snowshoe hare","Marsh rabbit"]
	var jerboa=kind=="Jerboa"
	var mouse=kind=="Field mouse"
	var squirrel=kind=="Red squirrel"
	var muskrat=kind=="Muskrat"
	var pika=kind=="Pika"
	var upright=kind=="Marmot" or squirrel or jerboa
	height=.57 if upright else (.48 if rabbit else .4)
	dip=1.16 if upright else (1.05 if rabbit else .69)
	neck_z=-.15 if upright else -.31
	var c=Vector3.UP*height
	var h=c+Vector3(0,.51 if upright else (.35 if rabbit or pika else .19),-.34 if upright else -.57)
	var light=IVORY if kind=="Snowshoe hare" else CREAM
	orb(c,.74,1.07 if upright else .78,.94 if upright else 1.22,coat)
	orb(c+Vector3(0,-.03,-.24),.58,.81 if upright else .63,.58,light)
	orb(h,.72,.64,.68,coat,2)
	orb(h+Vector3(0,-.109,-.231),.451,.27,.34,light,2)
	orb(h+Vector3(0,-.046,-.392),.119,.094,.103,ROSE if mouse or jerboa else INK,2)
	eyes(h,.193,.035,-.266,.142)
	for s in SIDES:
		var ear=h+Vector3(s*.156,.155,.062)
		if rabbit or squirrel:
			var length=.97 if kind=="Hare" else (.66 if kind=="Snowshoe hare" else .405)
			var tip=ear+Vector3(.173*s,length,.21)
			link(ear,tip,.245,coat,2,0,0.,.65)
			link(ear+Vector3(0,.065,-.06),tip+Vector3(0,-.065,-.06),.121,ROSE,2,0,0.,.55)
			if kind=="Hare" or squirrel:
				link(tip-Vector3.UP*.156,tip+Vector3.UP*.07,.144,INK,2,2)
		else:
			var d=.406 if mouse or jerboa else (.3 if pika else .19)
			ear+=Vector3(.121*s,.086,.042)
			orb(ear,d,d,.131,coat,2)
			orb(ear+Vector3.FORWARD*.048,d*.7,d*.69,.085,ROSE if mouse or jerboa else "7b4732",2)
		var back=Vector3(.225*s,height*.57,.229)
		orb(back,.37,.54,.47,coat,s,.229*scale)
		orb(Vector3(.225*s,.088,.084),.222,.184,.49 if rabbit or jerboa else .33,light,s,.229*scale)
		var arm=Vector3(.203*s,height,-.284)
		var foot=Vector3(.19*s,height*.92 if upright else .092,-.48)
		link(arm+Vector3.UP*.22,foot-Vector3.UP*.04,.202,coat,-s,0,-.31*scale)
		orb(foot,.17,.18,.229,light,-s,-.31*scale)
	if squirrel:
		orb(c+Vector3(0,.21,.608),.45,.96,.43,"92361c",3)
		orb(c+Vector3(0,.68,.64),.606,.943,.57,coat,3)
		orb(c+Vector3(0,1.01,.458),.43,.38,.56,"ffac57",3)
	elif mouse or jerboa or muskrat:
		var tip=Vector3(0,.116,1.415 if not jerboa else 1.773)
		link(c+Vector3.BACK*.45,tip,.187 if muskrat else .078,"86554a" if not mouse else ROSE,3,2 if muskrat else 1)
		if jerboa: orb(tip,.234,.251,.39,INK,3)
		if mouse: dot_at(tip,.077,ROSE,3)
	elif rabbit: dot_at(c+Vector3(0,.169,.545),.342,IVORY,3)
	if kind=="Rock hyrax":
		orb(c+Vector3(0,.36,.12),.31,.113,.46,"4a2c28")
		for s in SIDES: dot_at(h+Vector3(s*.188,.127,-.218),.144,CREAM,2)

func hunter():
	var fox=kind=="Red fox"
	var dog=kind in ["Gray wolf","Mountain wolf","Red fox"]
	var cat=kind in ["Caracal","Lynx","Snow leopard","Grassland lion"]
	var bear=kind=="Brown bear"
	var lion=kind=="Grassland lion"
	var lynx=kind=="Lynx"
	var snow=kind=="Snow leopard"
	var otter=kind=="Otter"
	var badger=kind=="Badger"
	var burly=kind=="Wolverine" or bear or kind=="Mountain wolf"
	var dark="313145" if not fox else "6f2b23"
	var light=IVORY if dog or snow or badger else CREAM
	height=.76 if cat or dog else (.82 if bear else .392 if otter or badger else .59)
	var c=Vector3.UP*height
	var h=c+Vector3(0,.411 if cat or dog else (.236 if bear else .16),-.803)
	var w=.95 if bear else (.779 if burly else (.54 if otter else .678))
	orb(c,w,w,1.73 if not lynx else 1.39,coat)
	orb(c+Vector3(0,-.13,-.31),w*.84,w*.83,.823,dark if bear or badger else light)
	legs(w*.284,.47,.315 if bear else (.21 if burly else .171),dark if not cat else coat,light if dog or snow else INK)
	link(c+Vector3(0,.0,-.46),h,.59 if not bear else .81,coat,2,0)
	if dog:
		orb(c+Vector3(0,.148,-.13),.52,.478,1.183,coat if fox else dark)
		orb(c+Vector3(0,.127,-.465),w+.132,w+.195,.784,coat)
		orb(c+Vector3(0,.016,-.65),.56,.638,.5,light)
		link(c+Vector3.BACK*.5,c+Vector3(0,-.216,1.65),.45 if fox else .353,coat,3,0)
		orb(c+Vector3(0,-.19,1.504),.27,.29,.461,light,3)
	elif lion or snow or otter:
		var r=.24 if snow else (.36 if otter else .109)
		var p=c+Vector3(0,-.172,1.362)
		if otter:
			link(c+Vector3.BACK*.528,p+Vector3.BACK*.366,r,coat,3,2)
			for side in SIDES:
				for j in [-1,1]:
					link(h+Vector3(side*.09,-.121,-.274),h+Vector3(side*.443,-.129+j*.062,-.326),.024,IVORY,2)
		else: link(c+Vector3.BACK*.594,p,r,coat,3)
		if not otter:
			link(p,p+Vector3(0,.456,.189),r,coat,3)
			dot_at(p,r,coat,3)
			orb(p+Vector3(0,.458,.194),.256,.279,.248,dark,3)
	else: dot_at(c+Vector3(0,.06,.79),.291,INK if cat else coat,3)
	if bear:
		orb(c+Vector3(0,.272,-.331),1.032,.93,.919,coat)
	if lion:
		for i in 10:
			var angle=TAU*i*.1
			var p=h+Vector3(.388*cos(angle),.401*sin(angle),.155)
			orb(p,.472,.515,.494,"8a3824" if i%2 else "b75323",2)
	if burly or badger: orb(c+Vector3(0,.162,.14),w*.88,w*.67,1.23,coat if bear else dark)
	var mask=INK if badger else coat
	orb(h,.735 if bear or cat else .615,.625,.66,mask,2)
	if snow:
		for s in SIDES:
			for point in [Vector3(.22,.133,-.214),Vector3(.308,.04,-.106),Vector3(.268,-.093,-.128)]:
				dot_at(h+Vector3(point.x*s,point.y,point.z),.089,dark,2)
	if fox:
		link(c+Vector3(0,.19,-.43),c+Vector3(0,-.31,-.716),.521,CREAM,2,2)
	if kind=="Mountain wolf":
		for i in 3:
			var root=c+Vector3(0,.24,-.42+.236*i)
			link(root,root+Vector3(0,.417-.068*i,.182),.275,dark,0,2)
	if kind=="Wolverine":
		link(h+Vector3(0,.083,-.229),h+Vector3(0,.327,.1),.18,"e59d69",2,0)
		for side in SIDES:
			link(c+Vector3(.321*side,.139,-.48),c+Vector3(.494*side,.258,-.189),.296,coat,0,2)
	var jaw=.267 if cat or otter else .393
	orb(h+Vector3(0,-.112,-jaw*.79),.426,.286,jaw*1.158,"bc7539" if bear else light,2)
	orb(h+Vector3(0,-.066,-jaw*1.369),.17,.137,.132,INK,2)
	eyes(h,.178,.036,-.269,.112,2,GOLD if not bear else IVORY)
	for s in SIDES:
		var ear=h+Vector3(.203*s,.166,.033)
		if dog or lynx or kind=="Caracal":
			var high=ear+Vector3(s*.116,.434 if fox else .369,.01)
			link(ear,high,.278,dark if not lynx else coat,2,2)
			link(ear+Vector3(0,.046,-.073),high+Vector3(0,-.093,-.084),.14,ROSE,2,2)
			if cat:
				link(high-Vector3.UP*.067,high+Vector3(.089*s,.176,.048),.096,INK,2,2)
			var cheek=h+Vector3(.215*s,-.027,.011)
			link(cheek,cheek+Vector3(.23*s,-.245,.042),.245,light,2,2)
		else:
			ear+=Vector3(s*.047,.072,.014)
			orb(ear,.263 if bear else .19,.254 if bear else .19,.206,dark,2)
			orb(ear+Vector3.FORWARD*.047,.145,.16,.142,coat,2)
		if snow or lynx:
			for i in 6:
				var z=-.512+.184*i
				dot_at(c+Vector3(s*.323,.116*(i%2),z),.125 if snow else .095,dark)
				if snow: dot_at(c+Vector3(s*.237,.224,z+.087),.108,dark)
			if snow:
				for k in 3: dot_at(c+Vector3(.097*s,-.069-k*.035,.893+k*.152),.126,dark,3)
		if badger or kind=="Wolverine":
			link(h+Vector3(.14*s,.189,-.23),h+Vector3(.31*s,.064,.22),.158,light,2,0)
			link(c+Vector3(s*w*.386,.068,-.642),c+Vector3(s*w*.403,.079,.622),.171,light if badger else "c57f49",0,0)
	if badger: link(h+Vector3(0,.226,-.203),h+Vector3(0,-.047,-.42),.148,IVORY,2)

func bird():
	var flight=kind in ["Kestrel","Marsh harrier","Golden eagle","Great gray owl"]
	var owl=kind=="Great gray owl"
	var teal=kind=="Teal"
	var heron=kind=="Giant heron"
	var quail=kind=="Quail"
	var dark="353141"
	var head="ce812c" if kind=="Golden eagle" else coat
	if kind=="Marsh harrier": head="fff1ad"
	if teal: head="168177"
	if kind=="Kestrel": head="646e82"
	if kind=="Grouse": head="482e3a"
	if quail: head=INK
	height=0. if flight else (.857 if heron else .44)
	var c=Vector3.UP*height
	var h=c+Vector3(0,.28,-.366)
	if heron: h+=Vector3(0,.566,-.182)
	if flight and not owl: h=c+Vector3(0,.076,-.411)
	if owl: h=c+Vector3(0,.146,-.338)
	dip=1.31 if heron else .97
	neck_z=-.25
	var body="957866" if teal else coat
	orb(c,.49 if flight else .636,.472 if flight else .593,1.104,body)
	orb(c+Vector3(0,-.094,-.101),.431,.405,.813,CREAM if not teal else "91533d")
	link(c+Vector3(0,.027,-.241),h,.192 if heron else .303,IVORY if heron else head,2)
	orb(h,.647 if owl else .431,.56 if owl else .426,.45,head,2)
	var beak=.54 if heron else (.312 if teal else .233)
	link(h+Vector3(0,-.028,-.122),h+Vector3(0,-.077,-.157-beak),.184,GOLD if not teal else dark,2,2,.0,1.4 if teal else .78)
	if flight:
		link(h+Vector3(0,-.067,-.328),h+Vector3(0,-.168,-.299),.081,INK,2,2)
	if heron: link(h+Vector3(0,.116,-.07),h+Vector3(0,.183,.448),.106,INK,2,2)
	if quail:
		link(h+Vector3.UP*.127,h+Vector3(0,.364,-.148),.056,INK,2)
		dot_at(h+Vector3(0,.349,-.171),.132,INK,2)
	for s in SIDES:
		if owl:
			orb(h+Vector3(s*.124,.062,-.178),.286,.383,.116,CREAM,2)
			dot_at(h+Vector3(s*.118,.058,-.242),.151,GOLD,2)
		var wide=owl or kind=="Golden eagle"
		var size=1. if flight else (.974 if heron else .731)
		var tag=4*s if flight else 9*s
		var chord=.72 if wide else .56
		var angle=-s*(.145 if not flight else .048)
		var wing=Basis(Vector3.UP,angle)
		var root=c+Vector3(.51*s,.046,-.086)*size
		piece(root,Vector3(.934,.141,chord)*size,coat,tag,scale,0,wing)
		var wingtip=INK if kind in ["Kestrel","Golden eagle","Grouse","Giant heron"] else dark
		for k in 6:
			var at=c+Vector3((1.016-.084*k)*s,.033,-.174+k*chord*.16)*size
			var feather=Basis(Vector3.UP,-s*(.124+.051*k))
			var tone=wingtip if k<4 else ("15968a" if teal else CREAM if k==4 else coat)
			piece(at,Vector3(.801-.07*k,.073,.146)*size,tone,tag,scale,0,feather)
		var edge="a05a33" if kind=="Golden eagle" else ("e7bf70" if kind=="Kestrel" else coat)
		piece(c+Vector3(.694*s,.091,-.044)*size,Vector3(.684,.102,chord*.843)*size,edge,tag,scale,0,wing)
		if kind=="Kestrel" or kind=="Marsh harrier":
			for k in 3:
				piece(c+Vector3(s*(.481+k*.16),.138,-.069),Vector3(.098,.026,.158),INK,tag,scale,0,wing)
		if not flight:
			orb(c+Vector3(.25*s,.018,.048),.178,.34,.696,coat)
			if kind in ["Quail","Sand grouse"]:
				for k in 4: dot_at(c+Vector3(.344*s,.022*(k%2),-.116+.103*k),.056,CREAM)
			elif teal:
				link(c+Vector3(.324*s,-.054,-.111),c+Vector3(.309*s,.086,.301),.089,IVORY,0,0)
		if not flight:
			var leg=c+Vector3(.136*s,0,.083)
			var ankle=Vector3(.136*s,.039,.092)
			link(leg,ankle,.057 if heron else .082,"bb6a34",s,1,.084*scale)
			orb(ankle+Vector3.FORWARD*.063,.122,.081,.254,GOLD,s,.084*scale)
		for j in 2:
			var fan=kind=="Grouse"
			var tip=c+Vector3((.12+j*.091)*s,.674 if fan else .061,.686 if fan else (.899 if not quail else .566))
			link(c+Vector3.BACK*.242,tip,.177,CREAM if j else dark,3,0,0.,.39)
	if owl: eyes(h,.119,.061,-.26,.131)
	else: eyes(h,.128,.026,-.166,.095,2,GOLD if flight else IVORY)
	if kind=="Grouse":
		for n in 7:
			var f=float(n-3)*.11
			link(c+Vector3.BACK*.29,c+Vector3(f,.792-absf(f)*.51,.704),.148,dark if n%2 else "dcb780",3,0,0.,.53)
	if kind in ["Grouse","Sand grouse"]:
		for i in 3: link(h+Vector3(0,.133,.023),h+Vector3(0,.39-.076*i,.061+.119*i),.128,"cf3325" if kind=="Grouse" else CREAM,2,2)

func carp():
	height=0.
	orb(Vector3.ZERO,.465,.628,1.375,coat,6)
	orb(Vector3(0,-.128,-.05),.395,.433,1.1,"fdd692",6)
	link(Vector3(0,.144,-.159),Vector3(0,.514,.174),.346,"405d4a",6,2,0.,.35)
	for s in SIDES:
		link(Vector3(0,0,.57),Vector3(0,s*.399,1.002),.215,"ec973e",6,0,0.,.27)
		link(Vector3(.14*s,-.082,-.11),Vector3(.36*s,-.232,.175),.179,"ec973e",6,0,0.,.38)
		for i in 5: dot_at(Vector3(.211*s,.093*(i%2),-.302+i*.148),.093,"c6c462",6)
	eyes(Vector3.ZERO,.139,.052,-.53,.117,6)

func longbody():
	var bug=kind=="Giant centipede"
	var horn=kind=="Horned viper"
	height=.153
	var j=7 if bug else 5
	var h=Vector3(0,.261 if not bug else .171,-.894)
	for i in 14:
		var z=-.768+i*.143
		var w=(.39 if bug else .306)*(1.-.066*maxi(0,i-4))
		var c=Vector3(0,height-(.051 if not bug else 0.)+.09*maxf(0,-z),z)
		orb(c,w,w*.72,.288,coat if i%3 else "46303a",j)
		if bug:
			for s in SIDES:
				var toe=Vector3(.474*s,.034,z+.131)
				link(c,toe,.078,"ef9429",7,2)
		elif i%2==1:
			dot_at(c+Vector3.UP*w*.299,w*.297,"794936" if horn else CREAM,j)
	orb(h,.476,.343,.474,"b83923" if bug else coat,j)
	eyes(h,.136,.058,-.176,.115,j,GOLD)
	for s in SIDES:
		if bug:
			link(h+Vector3(.124*s,.01,-.066),h+Vector3(.377*s,.309,-.369),.057,GOLD,j,2)
			link(h+Vector3(.178*s,-.067,-.092),h+Vector3(.079*s,-.104,-.411),.116,CREAM,j,2)
		elif horn:
			link(h+Vector3(.121*s,.077,-.127),h+Vector3(.19*s,.271,-.109),.106,CREAM,j,2)
		else:
			link(h+Vector3(0,-.033,-.12),h+Vector3(.042*s,-.088,-.419),.045,ROSE,j,2)

func lowbody():
	var croc=kind=="Alligator"
	var shell=kind=="Desert tortoise"
	var frog=kind=="Frog"
	var bug=kind=="Giant scorpion"
	height=.263
	var c=Vector3.UP*height
	var h=c+Vector3(0,.078,-.597)
	var moss="4e5234"
	var dark="4a2b39"
	var length=.86 if frog else 1.33
	var joint=0 if shell or frog or bug else 11
	orb(c,.719 if not bug else .569,.502,length,coat,joint)
	if bug:
		for i in 6:
			var p=c+Vector3(0,.129*i,.389+.415*sin(i*.69))
			orb(p,.214,.312,.273,dark if i%2 else coat,8)
		link(c+Vector3(0,.659,.264),c+Vector3(0,.431,-.156),.207,"f3a432",8,2)
		for s in SIDES:
			var arm=c+Vector3(.639*s,.118,-.698)
			link(c+Vector3(0,.0,-.268),arm,.143,coat,2,1)
			orb(arm,.333,.282,.485,"d7521f",2)
			for k in SIDES:
				link(arm+Vector3(.117*k,0,-.104),arm+Vector3(.048*k,.055,-.478),.168,dark,2,2)
			for i in 4:
				var root=c+Vector3(s*.156,0,-.343+i*.201)
				var knee=root+Vector3(.326*s,.102,i*.06)
				var j=s*(1 if i%2 else -1)
				link(root,knee,.094,coat,j,1,root.z*scale)
				link(knee,knee+Vector3(s*.211,-.34,.088),.119,dark,j,2,root.z*scale)
		eyes(c,.117,.137,-.562,.109,0,GOLD)
		return
	if shell:
		orb(c+Vector3.UP*.119,1.02,.749,1.191,"59432f")
		orb(c+Vector3.UP*.468,.449,.11,.472,GOLD)
		for i in 8:
			var a=i*PI*.25
			orb(c+Vector3(.301*sin(a),.298,.372*cos(a)),.331,.279,.331,"d5893b" if i%2 else "e0ad52")
		link(c,h,.254,moss,2)
		orb(h,.384,.32,.462,moss,2)
		eyes(h,.132,.036,-.163,.096)
	elif frog:
		h.z=-.271
		orb(h,.846,.507,.61,coat,2)
		orb(h+Vector3(0,-.119,-.045),.81,.249,.585,"f5d069",2)
		for s in SIDES:
			dot_at(h+Vector3(s*.224,.188,-.112),.342,coat,2)
			dot_at(h+Vector3(s*.224,.196,-.207),.236,GOLD,2)
			orb(c+Vector3(s*.264,.037,.241),.451,.429,.596,coat,s,.241*scale)
		eyes(h,.224,.203,-.284,.154)
	else:
		var length_snout=.744 if croc else .504
		orb(h,.559,.369,.536,coat,11)
		orb(h+Vector3(0,-.076,-.333),.423 if croc else .253,.224,length_snout,coat,11)
		orb(h+Vector3(0,-.143,-.348),.405 if croc else .237,.146,length_snout,CREAM,11)
		eyes(h,.165,.117,-.114,.128,11,GOLD)
		link(c+Vector3.BACK*.319,c+Vector3(0,-.144,1.81),.479,coat,11,2)
		for s in SIDES:
			for i in 6:
				var p=c+Vector3(.145*s,.132,i*.165-.47)
				if croc: link(p,p+Vector3(0,.216,.064),.169,moss,11,2)
				else: dot_at(p+Vector3(.164*s,-.111,0),.102,"ffc745",11)
			if croc:
				for i in 4:
					var p=h+Vector3(s*.164,-.128,-.213-.105*i)
					link(p,p+Vector3(0,.132,0),.074,IVORY,11,2)
	for s in SIDES:
		for k in SIDES:
			var z=k*(.249 if frog else .345)
			var root=c+Vector3(s*.177,0,z)
			var foot=Vector3(s*(.376 if shell else .493),.069,z-.061)
			var j=s*k
			link(root,foot,.21 if shell else .149,moss if shell else coat,j,1,z*scale)
			orb(foot,.177,.149,.263,GOLD if frog else moss,j,z*scale)
