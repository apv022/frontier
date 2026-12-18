extends Node3D
const VERSION = 1
var map_seed=814
var rng=RandomNumberGenerator.new()
var noise=FastNoiseLite.new()
var batches={}
var obstacles=[]
var trees=[]
var world=Node3D.new()
var canopy=SurfaceTool.new()
var sails=Node3D.new()
var bridge:float
var ford:float
var near_town:Vector2
var market:Vector2
var tower:Vector2
var ruins:Vector2
var meander:float
var phase:float
var foundations=[]
var routes=[]
var doors=[]
var logs=[]
var beds=[]
var active
var sun=DirectionalLight3D.new()
var start=Vector2(0,30)
var lift=Node3D.new()
var stalls=Node3D.new()
var shore=Node3D.new()
var inside=Node3D.new()
var env=Environment.new()
var play
func r(a,b):
	return rng.randf_range(a,b)
func pick(a):
	return a[rng.randi()%a.size()]
func river(x):
	return 1.53*sin(x*.105+phase)+.63*sin(x*.23+phase)
func stream(x):
	return 2.74+.36*sin(x*.22+phase)
func landing(x,side):
	return Vector2(x,river(x)+side*4.4)
func plan():
	rng.seed=map_seed
	noise.seed=map_seed
	noise.frequency=.043
	noise.fractal_octaves=3
	mainland.seed=map_seed+102
	mainland.frequency=.009
	phase=r(0,TAU)
	meander=pick([-1,1])
	bridge=r(-7,7)
	ford=meander*r(21,30)
	near_town=Vector2(bridge+meander*r(5,11),r(13,16))
	market=Vector2(bridge-meander*r(4,10),r(-17,-13))
	tower=Vector2(meander*r(15,24),r(-30,-24))
	ruins=Vector2(-meander*r(23,31),r(15,22))
	for road in [[start,near_town,landing(bridge,1),landing(bridge,-1),market,tower],[near_town,landing(ford,1),landing(ford,-1),market],[start,ruins,landing(bridge,1)],[landing(ford,-1),tower],[near_town,ruins]]:
		for i in road.size()-1: routes.append([road[i],road[i+1]])
	for center in [near_town,market]:
		var s=signf(center.y)
		for off in [Vector2(-6.8,5*s),Vector2(6.8,5*s),Vector2(14*meander,-2.8*s)]:
			var q=center+off
			if q.distance_to(start)>5 and q.distance_to(ruins)>6 and q.distance_to(tower)>7:
				doors.append(q)
				routes.append([center,q+Vector2(0,4.32)])
	for home in doors: foundations.append(Vector3(home.x,base_y(home.x,home.y),home.y))
	for q in [start+Vector2(3,-3),start+Vector2(-4,-5),landing(bridge,1)+Vector2(4,1),landing(ford,1),ruins+Vector2(4,0),market+Vector2(0,-4)]:
		logs.append(q)
	for j in 19:
		var q=Vector2(r(-37,37),r(-31,31))
		if abs(q.y-river(q.x))>6 and height(q.x,q.y)>1 and road_dist(q)>2: logs.append(q)
func road_dist(q):
	var result=100.
	for segment in routes:
		result=minf(result,q.distance_to(Geometry2D.get_closest_point_to_segment(q,segment[0],segment[1])))
	return result
func height(x,z):
	var result=base_y(x,z)
	if abs(x)<43 and abs(z)<36 and abs(z-river(x))>4.6:
		for center in foundations:
			var d=(center.x-x)*(center.x-x)+(center.z-z)*(center.z-z)
			if d<51.84:
				return lerpf(center.y,result,smoothstep(4.41,7.2,sqrt(d)))
	return result
func base_y(x,z):
	if maxf(abs(x),abs(z))>=51: return sampled_height(x,z)
	var q=Vector2(x,z)
	var bank=abs(z-river(x))-stream(x)
	var ridge=2.47+noise.get_noise_2d(x,z)*3.5+6.7*exp(-q.distance_squared_to(start)/106)+7*exp(-q.distance_squared_to(tower)/115)+3.5*exp(-q.distance_squared_to(ruins)/96)
	for town in [near_town,market]:
		ridge=lerpf(2.5,ridge,smoothstep(6,15,q.distance_to(town)))
	var edge=44+noise.get_noise_2d(z+60,x-28)*4-q.length()
	return maxf(-5.6,minf(edge*1.23,lerpf(clampf(bank*(1.92 if bank<0 else .71),-5.4,.91),maxf(1.23,ridge),smoothstep(1.3,9,bank))))
func pos(x,z):
	return Vector3(x,height(x,z),z)
func point(q):
	# Rejoining the game reconstructs every build before the first tile
	# streams in. Recreate its triangle without loading the whole tile.
	if maxf(absf(q.x),absf(q.y))>55.:
		var k=grid(q)
		if not samples.has(k):
			var at=Vector2(k)*TILE
			var kind=sector(k)
			var uv=(q-at+Vector2(55,55))/STEP
			var f=uv-uv.floor()
			var a=at-Vector2(55,55)+uv.floor()*STEP
			var dx=Vector2(STEP,0)
			var dz=Vector2(0,STEP)
			var east=out_height(a+dx,at,kind)
			var south=out_height(a+dz,at,kind)
			var y=0.
			if f.x+f.y<=1.:
				y=out_height(a,at,kind)*(1.-f.x-f.y)+east*f.x+south*f.y
			else:
				y=out_height(a+dx+dz,at,kind)*(f.x+f.y-1.)+east*(1.-f.y)+south*(1.-f.x)
			return Vector3(q.x,y,q.y)
	return pos(q.x,q.y)
func _ready():
	var f=FileAccess.open("user://last.txt",FileAccess.READ)
	if f: map_seed=f.get_as_text().to_int()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="): map_seed=clampi(int(arg.substr(7)),1,999999)
	if get_tree().has_meta("next_seed"): map_seed=get_tree().get_meta("next_seed")
	plan()
	add_child(world)
	add_child(inside)
	inside.visible=false
	light()
	land()
	for j in 78:
		var x=-38+j*.97
		var z=river(x)+sin(j*2.4)*1.63
		for i in 4:
			var p=pos(x+.14*i,z)
			part("rock",p+Vector3.UP*.39,Vector3(.18,.87+.4*sin(i),.21),"27917c" if j%4 else "ed6744",Vector3(0,0,.33*sin(i)))
	horizon()
	scenery()
	villages()
	wheel()
	flush(world)
	deck(bridge,lift,"754833")
	deck(ford,world,"aa7951",true)
	market_stands()
	room()
	machine_room()
	play=preload("res://Journey.gd").new()
	add_child(play)
func part(k,p,s,c,rot=Vector3.ZERO):
	if not batches.has(k): batches[k]=[]
	batches[k].append([Transform3D(Basis.from_euler(rot).scaled_local(s),p),Color(c)])
func ball_without_rng(p,s,c):
	part("rock",p,s,c)
func ball(p,s,c):
	part("rock",p,s,c,Vector3(r(-.25,.25),r(0,6),r(-.21,.21)))
func mesh_for(k):
	var m
	match k:
		"rock","petal","leaf":
			m=SphereMesh.new()
			m.radial_segments=8
			m.rings=4
		"box","foam": m=BoxMesh.new()
		_:
			m=CylinderMesh.new()
			m.radial_segments=14
			m.rings=0
			m.height=1
			m.top_radius={"peak":.115,"cone":0.0,"needle":0.0,"wall":.34}.get(k,.5)
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=1
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
	m.material=mat
	return m
func flush(parent):
	if parent!=sails and parent!=mill_room and parent not in gears: solid_batch(batches,parent)
	for k in batches:
		var m=MultiMesh.new()
		m.transform_format=MultiMesh.TRANSFORM_3D
		m.use_colors=true
		m.mesh=mesh_for(k)
		if k in ["leaf","needle"]: m.mesh.material=shader_mat("wild_canopy")
		m.instance_count=batches[k].size()
		for i in m.instance_count:
			m.set_instance_transform(i,batches[k][i][0])
			m.set_instance_color(i,batches[k][i][1])
		var item=MultiMeshInstance3D.new()
		item.multimesh=m
		if cells.values().has(parent):
			lod(item,[246.,127.,92.])
			if k in ["rock","leaf","petal"]:
				m.mesh.radial_segments=6
				m.mesh.rings=2
			elif m.mesh is CylinderMesh: m.mesh.radial_segments=8
			item.cast_shadow=0
		elif parent==world:
			lod(item,[206.,121.,90.])
			if k=="rock": item.cast_shadow=0
		if k in ["foam","petal"]: item.cast_shadow=0
		parent.add_child(item)
	batches.clear()
func tree(p,h):
	trees.append([p,h])
	for i in 3:
		var a=i*TAU/3
		var branch=p+Vector3(cos(a)*h*.164,h*(.37+i*.125),sin(a)*h*.164)
		part("wall",branch,Vector3(.61,h*.37,.59),"714530",Vector3(0,-a,1.69))
		ball_without_rng(branch+Vector3(cos(a),.075,sin(a))*.46,Vector3(1.74,.48,1.52),"655137")
	obstacles.append(Vector3(p.x,h*.072,p.z))
	part("wall",p+Vector3.UP*h*.31,Vector3(.105,.71,.105)*h,"563432")
	var autumn=r(0,1)<.22
	var palette=["214f45","3f7746","77a63d","c7cf51"] if not autumn else ["943328","da4b21","ee7520","ffb539"]
	for j in 12:
		var a=j*2.4
		var offset=Vector3(cos(a)*.31,.5+j*.035,sin(a)*.31)*h
		if j>9: offset*=Vector3(.26,1,.26)
		var branch=offset-Vector3.UP*.3*h
		part("wall",p+offset-branch*.5,Vector3(.041*h,branch.length(),.042*h),"603730",Vector3(0,-a,-atan2(Vector2(branch.x,branch.z).length(),branch.y)))
		for k in (95 if p.distance_to(Vector3(0,6,30))<19 else 44):
			var v=Vector3(r(-1,1),r(-1,1),r(-1,1)).normalized()
			var d=Vector3(.211,.119,.194)*h
			var light=clampf(.34+v.y*.26+v.x*.14+j*.026+r(-.1,.1),0,1)
			var c=Color(palette[int(light*2.99)]).lerp(Color(palette[int(light*2.99)+1]),fmod(light*2.99,1.))
			var center=p+offset+v*d*r(.76,1.13)
			var size=h*r(.022,.056)
			var dx=Vector3(.97,r(-.5,.5),r(-1,1))*size
			var dy=Vector3(r(-.5,.5),.63,r(-.72,.72))*size
			canopy.set_color(c)
			for point in [center-dx,center+dy*.7,center+dx,center+dx,center-dy*.7,center-dx]:
				canopy.add_vertex(point)
			if k%41==0:
				ball(p+offset+v*d*.53,Vector3(.25,.155,.21)*h,c.darkened(.23))
func shader_mat(file):
	var m=ShaderMaterial.new()
	m.shader=load("res://"+file+".gdshader")
	return m
func surface(st,material):
	st.set_material(material)
	var item=MeshInstance3D.new()
	item.mesh=st.commit()
	lod(item,[300.,118.,82.])
	world.add_child(item)
	return item
func horizon():
	world.add_child(backdrop)
	var water=MeshInstance3D.new()
	water.mesh=PlaneMesh.new()
	water.cast_shadow=0
	water.mesh.size=Vector2(940,940)
	water.mesh.material=shader_mat("sea")
	backdrop.add_child(water)
	for layer in 3:
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var mat=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.shading_mode=0
		mat.cull_mode=2
		var noise=FastNoiseLite.new()
		noise.frequency=.021
		noise.seed=layer+map_seed
		var colors=["345578","586490","786fac"]
		for i in 321:
			var a=i*TAU/320
			var d=Vector3(sin(a),0,-cos(a))
			var radius=[294,344,391][layer]
			var n=noise.get_noise_2d(d.x*radius,d.z*radius)
			var peak=(.43+n*.47+.22*sin(a*8+layer*2)+.18*sin(a*17+layer))*[47,87,161][layer]
			for j in 13:
				var t=j/12.0
				var p=d*(radius+t*31+8*n+3*sin(a*25+t))
				p.y=-3+t*peak+noise.get_noise_3d(p.x,p.z,t*30)*t*12
				var col=Color(colors[layer]).lightened(.09*sin(a*55+t*3)+n*.06)
				if p.y>54+sin(a*53)*6: col=col.lerp(Color("ffe3ce"),.65)
				st.set_color(col.lerp(Color("d2c7b8"),.44*(1-t)))
				st.add_vertex(p)
				if i<320 and j<12:
					var v=i*13+j
					for k in [v,v+1,v+13,v+1,v+14,v+13]: st.add_index(k)
		var distant=surface(st,mat)
		distant.cast_shadow=0
		distant.remove_meta("distance")
		distant.visibility_range_end=0
		distant.reparent(backdrop)
func sprig(st,p,v,w,c,petal=false):
	var top=p+v
	st.set_color(c.darkened(.32))
	# A petal rides on its stem, so the entire triangle moves at tip speed.
	st.set_uv(Vector2(0,1) if petal else Vector2.ZERO)
	st.add_vertex(p-w)
	st.add_vertex(p+w)
	st.set_color(c)
	st.set_uv(Vector2(0,1))
	st.add_vertex(top)
func garden():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9100:
		var x=r(-42,42)
		var z=r(-42,42)
		if i<4200:
			x=r(-10,10)
			z=r(19,36)
		if height(x,z)<.92 or road_dist(Vector2(x,z))<1.08: continue
		var patch=sin(x*.84+z*.6)+cos(z*.92-x*.35)
		var c=Color("64953a").lerp(Color("d5c943"),.48+patch*.23)
		var h=r(.13,.39)
		for j in 7:
			var p=pos(x+r(-.29,.29),z+r(-.28,.28))-Vector3.UP*.035
			var a=j*2.4
			sprig(st,p,Vector3(r(-.19,.19),h*r(.58,1.23),r(-.14,.14)),Vector3(cos(a),0,sin(a))*.044,c)
		if i%5==0 and patch>-.7:
			var f=Color(pick(["fff1b3","fffbe2","f55827","ffb329"]) if patch<1 else pick(["8070f9","eeacff"]))
			var p=pos(x,z)
			sprig(st,p,Vector3.UP*h*1.44,Vector3.RIGHT*.022,Color("29623e"))
			p.y+=h*1.32
			for j in 6:
				var a=j*1.047
				var v=Vector3(cos(a),.42+sin(a)*.48,sin(a))
				sprig(st,p+v*.105,-v*.123,Vector3(-sin(a),0,cos(a))*.05,f,true)
	surface(st,shader_mat("meadow")).cast_shadow=0
func land():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=1
	st.set_material(mat)
	var n=220
	for i in n+1:
		for j in n+1:
			var p=pos((i-n*.5)*.5,(j-n*.5)*.5)
			var t=.5+.23*sin(p.x*.39+p.z*.5)+.22*cos(p.z*.72)+r(-.08,.08)
			var c=Color("46895e").lerp(Color("c5bd56"),t)
			c=c.lerp(Color("ce9960").lightened(.095*sin(p.x*12+p.z*22)+r(-.09,.09)),1-smoothstep(.83,1.63,road_dist(Vector2(p.x,p.z))+r(-.18,.18)))
			c=Color("ffe297").lerp(c,smoothstep(.4,1.18,p.y))
			st.set_color(c)
			st.add_vertex(p)
			if i<n and j<n:
				var a=i*(n+1)+j
				for b in [a,a+n+1,a+1,a+1,a+n+1,a+n+2]: st.add_index(b)
	st.generate_normals()
	var m=MeshInstance3D.new()
	m.mesh=st.commit()
	m.material_override=shader_mat("brush")
	m.cast_shadow=0
	lod(m,[248.,153.,126.])
	world.add_child(m)
func light():

	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	env.sky.sky_material=shader_mat("daylight")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c0cbff")
	env.ambient_light_energy=.57
	env.fog_enabled=true
	env.fog_sky_affect=.13
	env.fog_light_color=Color("afbed7")
	env.fog_density=.0045
	var we=WorldEnvironment.new()
	we.environment=env
	world.add_child(we)
	canopy.begin(Mesh.PRIMITIVE_TRIANGLES)
	sun.rotation_degrees=Vector3(-30,143,0)
	sun.light_color=Color("ffdfa3")
	sun.light_energy=.67
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=65
	sun.shadow_bias=.05
	add_child(sun)
func scenery():
	for i in 100:
		var q=Vector2(r(-43,43),r(-39,39))
		var p=point(q)
		if p.y<1 or road_dist(q)<3 or q.distance_to(start)<8 or q.distance_to(market)<10 or q.distance_to(near_town)<10 or q.distance_to(ruins)<5 or abs(q.y-river(q.x))<7 or (abs(q.x)<11 and q.y>15): continue
		var obstructs=false
		for door in doors:
			if q.distance_to(door+Vector2(0,7))<5.5: obstructs=true
		if not obstructs: tree(p,r(3.6,7.2))
	for pair in [[pos(-9,25),8.4],[pos(8,26),7.5]]:
		var v=pair[0]
		trees.append(pair)
		obstacles.append(Vector3(v.x,pair[1]*.067,v.z))
		orchard(v,pair[1],world,v.x>0)
	surface(canopy,shader_mat("foliage")).cast_shadow=0
	rng.seed=map_seed+1351
	for i in 280:
		var q=Vector2(r(-42,42),r(-42,42))
		if road_dist(q)>2 and abs(q.y-river(q.x))>4: ball(point(q),Vector3(1,.79,.92)*r(.33,1.6),pick(["7f7372","718071","ac9570"]))
	garden()
	for j in 9:
		var a=TAU*j/11
		var p=point(ruins+Vector2(cos(a),sin(a))*3.8)
		var n=7 if j<4 else rng.randi_range(1,5)
		for i in n:
			part("cyl",p+Vector3.UP*(i*.62+.23),Vector3(.88,.616,.88),"958b79" if i<n-1 else "788357")
		if j<3: part("box",p+Vector3.UP*4.4+Vector3(-sin(a+.285),0,cos(a+.285))*1.06,Vector3(1,.57,2.5),"c1ae8d",Vector3(0,-a-.285,0))
	for i in 12:
		var a=TAU*i/12
		part("box",point(ruins)+Vector3(cos(a),.09,sin(a))*1.2,Vector3(.55,.23,.62),"d6a349",Vector3(0,-a,0))
	for j in logs.size():
		var node=Node3D.new()
		world.add_child(node)
		node.position=point(logs[j])
		beds.append(node)
		if j==0: flush(world)
		for k in 3:
			part("cyl",Vector3(0,.16+k*.15,0),Vector3(.235,1.42,.235),"92502d",Vector3(0,.21*k,PI*.5))
			part("cyl",Vector3(0,.16+k*.15,0),Vector3(.174,1.44,.174),"f2c285",Vector3(0,.21*k,PI*.5))
		flush(node)
func villages():
	for j in doors.size():
		var q=doors[j]
		var p=point(q)
		obstacles.append(Vector3(q.x,3.76,q.y))
		var house=preload("res://models/Hearthouse.glb").instantiate()
		world.add_child(house)
		house.position=p
		house.scale=Vector3(1.39,1.18,1.39)
		finish_model(house,j,true)
		silhouette(q,69.,283.)
		# Preserve deterministic random draws from the first generation.
		pick(["ac422b","ad5436","3c506a","384161"])
	for center in [near_town,market]:
		for j in [-1,1]:
			var p=point(center+Vector2(3*j,-1))
			part("cyl",p+Vector3.UP*2,Vector3(.13,4.8,.13),"684131")
			for i in 5: pick(["ae492d","ffc259","364778"])
			preload("res://Banners.gd").mount(world,p+Vector3.UP*4.32,j,0 if center==near_town else 1,true)
func wheel():
	var p=point(tower)
	obstacles.append(Vector3(tower.x,3,tower.y))
	part("box",p+Vector3(0,1.31,3.11),Vector3(1.85,2.94,.34),"344b5f")
	part("box",p+Vector3(0,2.84,3.21),Vector3(2.25,.23,.73),"c57a39")
	part("box",p+Vector3(.61,1.24,3.31),Vector3(.19,.22,.19),"ffce42")
	part("wall",p+Vector3.UP*6,Vector3(6.5,15,6.5),"c0915c")
	for y in [1,6,9,11,13]:
		part("cyl",p+Vector3.UP*y,Vector3(6,.44,6),"394757")
	part("cone",p+Vector3.UP*15,Vector3(6,5,6),"ad452d")
	flush(world)
	world.add_child(sails)
	sails.position=p+Vector3(0,10,3.5)
	for i in 40:
		var a=i*TAU/40
		var rot=Vector3(0,0,a)
		part("box",Vector3(0,6,0).rotated(Vector3.BACK,a),Vector3(1,.35,.53),"47373c",rot)
		if i%5==0:
			part("box",Vector3(0,3,0).rotated(Vector3.BACK,a),Vector3(.25,6,.24),"703728",rot)
			part("box",Vector3(.66,4.61,0).rotated(Vector3.BACK,a),Vector3(1.27,3.68,.16),"f1cd85" if i%10 else "b73a1f",rot)
	ball(Vector3.ZERO,Vector3.ONE*2,"d68935")
	flush(sails)
	for k in [-1,1]:
		for i in 5:
			var h=17+r(0,14)
			var q=Vector3(47*k+i*4,0,-51+i*3)
			part("wall",q+Vector3.UP*h*.5,Vector3(6,h,6),"5a5c70")
			for t in [.75,.96]: part("cyl",q+Vector3.UP*t*h,Vector3(6,.84,6),"994c38")
func deck(x,parent,wood,old=false):
	if not parent.get_parent(): world.add_child(parent)
	var p=Vector3(x,1.02,river(x))
	for j in range(-10,11):
		part("box",p+Vector3(0,0,j*.46),Vector3(2.66,.17,.442),Color(wood).lightened(.066*(j%3)),Vector3(0,.016*sin(j*14.),0))
	for side in [-1,1]:
		for j in range(-2,3):
			part("cyl",p+Vector3(1.28*side,-.33,j*2.2),Vector3(.19,2.9,.19),"583d32")
		part("box",p+Vector3(1.28*side,.87,0),Vector3(.13,.12,9.2),"76472e")
		if not old:
			part("cyl",p+Vector3(1.4*side,1,4.2),Vector3(.27,5,.27),"4f3941")
			preload("res://Banners.gd").mount(parent,p+Vector3(1.4*side,3.5,4.2),side,3,true)
	flush(parent)
func market_stands():
	world.add_child(stalls)
	market_props(near_town+Vector2(2,-2),world)
	market_props(market+Vector2(1,2),stalls)
	for i in [-1,1]:
		var p=point(market+Vector2(i*3,2.3))
		for a in [-1,1]:
			part("cyl",p+Vector3(a*1.44,1,0),Vector3(.13,3.2,.13),"714630")
		for j in 9:
			part("box",p+Vector3((j-4)*.38,2.56,0),Vector3(.38,.18,2.6),"e88942" if j%2 else "ffd781",Vector3(.14,0,0))
		part("box",p+Vector3(0,.6,.5),Vector3(3.2,1,1.1),"9e553a")
		for j in 18: ball(p+Vector3(r(-1.4,1.4),1.22,r(.11,.9)),Vector3.ONE*r(.2,.42),pick(["d9361c","efab24","86b33b"]))
	flush(stalls)
	world.add_child(shore)
	for i in [-1,1]:
		var p=point(landing(bridge,i))
		part("box",p+Vector3.UP*.71,Vector3(3.5,.33,.23),"bd3822")
		for j in [-1,1]: part("box",p+Vector3(j,.53,0),Vector3(.21,1.55,.21),"633932")
	flush(shore)
var hulls={}
func solid_model(node):
	var mesh=node.mesh
	if not hulls.has(mesh): hulls[mesh]=mesh.create_trimesh_shape()
	var block=StaticBody3D.new()
	var shape=CollisionShape3D.new()
	shape.shape=hulls[mesh]
	block.add_child(shape)
	node.add_child(block)

func finish_model(model,variant,solid):
	for node in model.find_children("*","MeshInstance3D",true,false):
		if solid:
			lod(node,[128.,97.,72.])
			node.lod_bias=.25
		if solid and ("Scalloped" in node.name or "Kiln" in node.name):
			solid_model(node)
		elif solid and "Lime plaster" in node.name:
			# Simplify the eighty-thousand-triangle plaster, trim and joinery.
			var body=StaticBody3D.new()
			var shape=CollisionShape3D.new()
			shape.shape=CylinderShape3D.new()
			shape.shape.radius=2.76
			shape.shape.height=5.1
			shape.position.y=.96
			body.add_child(shape)
			node.add_child(body)
		for j in node.mesh.get_surface_count():
			var source=node.mesh.surface_get_material(j)
			if not source: continue
			var shade=source.albedo_color
			if "Scalloped" in node.name and variant%3==1: shade=Color("304c70").lightened((shade.r-.5)*.4)
			if "Scalloped" in node.name and variant%3==2: shade=Color("b2642f").lightened((shade.r-.5)*.6)
			var brush=shader_mat("wash")
			brush.set_shader_parameter("pigment",shade)
			node.set_surface_override_material(j,brush)
func room():
	var model=preload("res://models/RiverRoom.glb").instantiate()
	inside.add_child(model)
	model.scale=Vector3(1.39,1.18,1.39)
	finish_model(model,0,false)
	for i in [-1,1]:
		var light=OmniLight3D.new()
		inside.add_child(light)
		light.position=Vector3(1.1*i,2.4,-2.1)
		light.light_color=Color("ffcc85")
		light.light_energy=.74
		light.omni_range=6.
	# Steppable bed top and the counter
	var save=batches
	batches={}
	part("box",Vector3(-2.17,.365,-.45),Vector3(1.54,.73,3.04),"50332a")
	part("box",Vector3(2.24,.53,-.78),Vector3(1.45,1.06,1.99),"50332a")
	solid_batch(batches,inside)
	batches=save

# All solid batches use their rendered triangle surfaces. A downward ray starts
# at ankle height so another floor overhead cannot pull a walker up to it.
var face_cache={}
func solid_batch(batch,parent):
	var faces=PackedVector3Array()
	for k in batch:
		if k not in ["box","wall","cyl","cone","rock","peak"]: continue
		if not face_cache.has(k): face_cache[k]=mesh_for(k).get_faces()
		var triangles=face_cache[k]
		for entry in batch[k]:
			var t=entry[0]
			var s=t.basis.get_scale().abs()
			if s.length()<.53 or minf(s.x,s.z)<.078: continue
			if k=="rock" and (s.length()<.76 or (s.length()>3 and t.origin.y>height(t.origin.x,t.origin.z)+2.5)): continue
			faces.append_array(t*triangles)
	if faces.is_empty(): return
	var block=StaticBody3D.new()
	var shape=CollisionShape3D.new()
	var hull=ConcavePolygonShape3D.new()
	hull.set_faces(faces)
	shape.shape=hull
	block.add_child(shape)
	parent.add_child(block)
	block.collision_layer=2 if parent==inside else 1
func switch_surface(parent):
	for child in parent.get_children():
		if child is StaticBody3D: child.collision_layer=1 if parent.visible else 0
func support(p,base,slack=.38,room_view=false):
	var from=p+Vector3.UP*slack
	if from.y<base: return base
	var ray=PhysicsRayQueryParameters3D.create(from,Vector3(p.x,base-.1,p.z),2 if room_view else 1)
	var result=get_world_3d().direct_space_state.intersect_ray(ray)
	if result and result.normal.y>.31: return maxf(base,result.position.y)
	return base


const TILE=110.
var cells={}
var waiting=[]
var origin=Vector2i(999,999)
var mainland=FastNoiseLite.new()
var backdrop=Node3D.new()
var wild_trees={}
var wild_nodes={}
var wild_rocks={}
var grass_patches={}
func grid(q):
	return Vector2i((q/TILE).round())
func sector(k):
	var v=hash(Vector3i(k.x,map_seed,k.y))
	return absi(v)%5
func zone(k):
	if k==Vector2i.ZERO: return "Saltwater Vale"
	var code=sector(k)
	return ["Saffron Downs","Blueglass Fen","Cinder Orchard","Cloudstep","Pine March"][code]+"  /  "+str(k.x)+", "+str(-k.y)
const RES=40
const STEP=TILE/RES
const STRIDE=RES+1
const TERRAIN=["b4ad49","4a9884","c27443","95a5ac","457451"]
const PLACES=[
	["Sunwheel Rise","The Painted Colonnade"],
	["Waterlily Court","Reed Lantern Pier"],
	["The Ochre Kilns","Orchard Press"],
	["Split Peak","The Wind Arch"],
	["Cedar Pavilion","Firewatch Bluff"]
]
func variant(k):
	return absi(hash(Vector3i(map_seed+233,k.x,k.y)))%2
func site_name(k):
	if k==Vector2i.ZERO: return zone(k)
	if is_post(k): return town_name(k)
	return PLACES[sector(k)][variant(k)]
var samples={}
# Walk the same triangles the renderer uses. Pre-compute this lattice once
# per loaded tile. Distant map queries do not allocate or retain tiles.
func sampled_height(x,z):
	var k=grid(Vector2(x,z))
	if k==Vector2i.ZERO: return -5.6
	if not samples.has(k): return out_height(Vector2(x,z),Vector2(k)*TILE,sector(k))
	var uv=(Vector2(x,z)-Vector2(k)*TILE+Vector2(55,55))/STEP
	var i=clampi(floori(uv.x),0,RES-1)
	var j=clampi(floori(uv.y),0,RES-1)
	var u=uv.x-i
	var v=uv.y-j
	var a=i*STRIDE+j
	var h:PackedFloat32Array=samples[k]
	if u+v<=1.: return h[a]*(1.-u-v)+h[a+STRIDE]*u+h[a+1]*v
	return h[a+STRIDE+1]*(u+v-1.)+h[a+STRIDE]*(1.-v)+h[a+1]*(1.-u)

func out_height(q,pad,kind):
	var x=q.x
	var z=q.y
	var n=mainland.get_noise_2d(x,z)
	var ridge=noise.get_noise_2d(x*.37,z*.37)
	var scatter=noise.get_noise_2d(x,z)
	var d=maxf(abs(x),abs(z))
	var delta=(q-pad).abs()
	var weight=smoothstep(0.,19.+5.*ridge,55.-maxf(delta.x,delta.y))
	var common=8+n*19+ridge*6+scatter*.92
	var relief=common
	match kind:
		0: relief=6+n*11+ridge*4+sin(x*.11+z*.052)*1.55
		1: relief=1.25+n*7+ridge*4+scatter*.61
		2: relief=9+n*16+absf(ridge)*9+scatter*1.44
		3: relief=14+n*24+15*(1.-absf(ridge*1.5))+scatter*2.3
		4: relief=10+n*22+ridge*14+scatter
	relief=lerpf(common,relief,weight)
	var lake=absf(23*sin(z*.019+phase)+x-310*roundf(x/310.))
	var bed=lerpf(relief,-5.9,smoothstep(15.4,.4,lake))
	var coast=lerpf(-5.6,bed,smoothstep(55,78,d))
	var distance=delta.length()
	if distance>=53.: return coast
	var offset=[6.,2.1,10.,23.,11.][kind]
	var core=maxf(2.,offset+mainland.get_noise_2d(pad.x,pad.y)*(4 if kind==1 else 13))
	if is_post(grid(pad)): return lerpf(core,coast,smoothstep(30.,53.,distance))
	return lerpf(core,coast,smoothstep(16.,36.,distance))
var pending={}
func stream_land(q,force=false):
	backdrop.position=Vector3(q.x,0,q.y)
	var g=grid(q)
	var reach=1 if OS.has_feature("android") else 2
	if origin!=g:
		origin=g
		backdrop.position=Vector3(q.x,0,q.y)
		waiting.clear()
		pending.clear()
		for k in cells.keys():
			if maxi(abs(k.x-g.x),abs(k.y-g.y))>reach:
				cells[k].queue_free()
				cells.erase(k)
				samples.erase(k)
				wild_trees.erase(k)
				wild_nodes.erase(k)
				outposts.erase(k)
				wild_rocks.erase(k)
		for i in range(-reach,reach+1):
			for j in range(-reach,reach+1):
				var k=g+Vector2i(i,j)
				if k==Vector2i.ZERO or cells.has(k): continue
				waiting.append(k)
		waiting.sort_custom(func(a,b):return a.distance_squared_to(g)>b.distance_squared_to(g))
	for k in grass_patches.keys():
		if q.distance_to(Vector2(k)*TILE)>168 or not cells.has(k):
			if is_instance_valid(grass_patches[k]): grass_patches[k].queue_free()
			grass_patches.erase(k)
	for k in cells:
		if not grass_patches.has(k) and q.distance_to(Vector2(k)*TILE)<139:
			var stash=rng.state
			rng.seed=hash(Vector3i(k.x,k.y,map_seed))
			wild_grass(k,cells[k])
			grass_patches[k]=cells[k].get_child(-1)
			rng.state=stash
			if not force and (g==Vector2i.ZERO or cells.has(g)): return
			break
	var count=waiting.size() if force else 1
	for i in count:
		if waiting.is_empty(): break
		var next=waiting.back()
		if force or Vector2(next).distance_to(Vector2(g))<1.5:
			grow(next)
			waiting.pop_back()
		elif pending.get("row",0)<STRIDE:
			prepare_rows(next,11)
		else:
			grow(next)
			waiting.pop_back()
# Far tiles build in short slices. Keep the stream independent of the RNG
# used for grass and player-built objects between those slices.
func prepare_rows(k,budget):
	var at=Vector2(k)*TILE
	var kind=sector(k)
	var tint=Color(TERRAIN[kind])
	if pending.is_empty():
		var surface_tool=SurfaceTool.new()
		surface_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var heights=PackedFloat32Array()
		heights.resize(STRIDE*STRIDE)
		var local_rng=RandomNumberGenerator.new()
		local_rng.seed=hash(Vector3i(map_seed,k.x,k.y))
		pending={"row":0,"heights":heights,"st":surface_tool,"rng":local_rng}
	var st=pending.st
	var field:PackedFloat32Array=pending.heights
	var local=pending.rng
	var n=RES
	var town=is_post(k)
	var mirror=-1 if variant(k)==1 else 1
	var last=mini(STRIDE,pending.row+budget)
	for i in range(pending.row,last):
		for j in n+1:
			var q=at+Vector2(i*TILE/n-55,j*TILE/n-55)
			var p=Vector3(q.x,out_height(q,at,kind),q.y)
			field[i*STRIDE+j]=p.y
			var path=minf(abs(p.x-at.x-4*sin((p.z-at.y)*PI/55)),abs(p.z-at.y-3*sin((p.x-at.x)*PI/55)))
			var margin=55.-maxf(absf(q.x-at.x),absf(q.y-at.y))
			var mottling=sin(p.x*.24+p.z*.16)+.5*cos(p.z*.28)
			var col=Color("86995a").lerp(tint,smoothstep(0.,16.+mottling*3,margin))
			col=col.lightened(.091*mottling+local.randf_range(-.043,.043)*minf(1.,margin))
			col=col.lerp(Color("d0ab71"),1-smoothstep(.6,2.8,path))
			col=Color("dec287").lerp(col,smoothstep(.25,1.31,p.y))
			if p.y>19: col=col.lerp(Color("f1eee0"),smoothstep(19,31,p.y+mottling*1.3))
			if town and q.distance_squared_to(at)<900:
				var lane=province.distance_to_road(kind,(q-at)*Vector2(mirror,1))
				col=col.lerp(Color(province.COLORS[kind]).lightened(.055*mottling),1.-smoothstep(.8,2.45,lane))
			st.set_color(col)
			st.add_vertex(p)
			if i<n and j<n:
				var v=i*(n+1)+j
				for a in [v,v+n+1,v+1,v+1,v+n+1,v+n+2]: st.add_index(a)
	pending.heights=field
	pending.row=last
func grow(k):
	if pending.get("row",0)<STRIDE: prepare_rows(k,STRIDE)
	var node=Node3D.new()
	world.add_child(node)
	cells[k]=node
	wild_trees[k]=[]
	wild_nodes[k]=[]
	wild_rocks[k]={}
	var at=Vector2(k)*TILE
	var kind=sector(k)
	var saved=rng.state
	rng.state=pending.rng.state
	samples[k]=pending.heights
	var st=pending.st
	pending.clear()
	st.generate_normals()
	var patch=MeshInstance3D.new()
	patch.mesh=st.commit()
	patch.material_override=shader_mat("brush")
	node.add_child(patch)
	patch.cast_shadow=0
	lod(patch,[332.,243.,201.])
	var p=point(at)
	if kind in [0,2,4] and not is_post(k):
		var trunk=point(at+Vector2(-9,9))
		wild_trees[k].append([trunk,6.,true])
		orchard(trunk,6,node,kind==2)
	if is_post(k):
		village_outpost(k,node)
	else:
		build_site(k,node,at,p,kind)
	# Use separate veins so a mined node vanishes without removing a
	# supporting boulder. Preserve the same RNG sequence on every visit.
	var veins=[]
	var forest=[]
	var understory=[]
	var colors=["b5b934","479766","dc5c2e","728394","286049"]
	var leaf=Color(colors[kind])
	for j in [66,86,91,61,106][kind]:
		var q=at+Vector2(r(-51,51),r(-51,51))
		var b=point(q)
		if b.y<1 or q.distance_to(at)<(28 if is_post(k) else 11) or abs(q.x-at.x)<4 or abs(q.y-at.y)<4: continue
		if j%4==0:
			wild_nodes[k].append(q)
			ball(b,Vector3(1.71,1.12,1.56),"69586a")
			veins.append([q,b])
		elif j%4==1:
			var size=Vector3(2,1.7,2.1)*r(.6,2.2)
			if kind==3: size.y*=2.4
			ball(b,size,["a38e70","61897d","a95d3b","71839a","697568"][kind])
			if kind==3: ball(b+Vector3.UP*size.y*.39,size*Vector3(.69,.28,.69),"f2efdc")
		else:
			var h=r(3.,7.)*[.84,.95,1.,1.06,1.54][kind]
			h=maxf(h,4.25)
			wild_trees[k].append([b,h,true])
			forest.append(province.pose(b,h/8.,j*2.4))
			part("wall",b+Vector3.UP*h*.235,Vector3(.39,h*.52,.39),"623c2b")
			var under=point(q+Vector2.from_angle(j*2.4)*1.8)
			if under.y>.45: understory.append(province.pose(under,.74+.24*sin(j),j))
	province.woods(self,node,kind,forest,understory)
	flush(node)
	for pair in veins:
		if not play.state.mined.has(pair[0]):
			wild_rocks[k][pair[0]]=batches.get("petal",[]).size()
			for a in 4:
				var b=pair[1]+Vector3(cos(a*2.4)*.36,.55,sin(a*2.4)*.36)
				part("petal",b,Vector3(.31,.75,.35),"ffaa30" if a%2 else "ffce57",Vector3(.21,a*2.4,.56))
	if batches.has("petal"):
		flush(node)
		node.set_meta("veins",node.get_child(-1).multimesh)
	rng.state=saved

func mark_mined(q):
	var k=grid(q)
	if not wild_rocks.has(k) or not wild_rocks[k].has(q): return
	var mm=cells[k].get_meta("veins")
	for i in 4: mm.set_instance_transform(wild_rocks[k][q]+i,Transform3D(Basis.IDENTITY,Vector3(q.x,-100.,q.y)))
	wild_rocks[k].erase(q)

func line_clear(a,b):
	var ray=PhysicsRayQueryParameters3D.create(a,b,1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
func slide_solids(old,wanted,interior):
	var diff=(wanted-old)*Vector3(1,0,1)
	if diff.length_squared()<.000001: return wanted
	var dir=diff.normalized()
	var across=Vector3(-dir.z,0,dir.x)
	var space=get_world_3d().direct_space_state
	for y in [.53,1.03,1.55]:
		for off in [0.,-.172,.172]:
			var begin=old+Vector3.UP*y+across*off
			var ray=PhysicsRayQueryParameters3D.create(begin,begin+diff+dir*.214,2 if interior else 1)
			var hit=space.intersect_ray(ray)
			if hit and hit.normal.y<.42:
				var norm=Vector3(hit.normal.x,0,hit.normal.z).normalized()
				if diff.dot(norm)<-.001:
					diff=diff.slide(norm)
					if diff.length_squared()<.000001: return old
					dir=diff.normalized()
	return old+diff
func wild_grass(k,holder):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var at=Vector2(k)*TILE
	var tint=Color(["bdb448","6fab7d","d39044","879d89","60934d"][sector(k)])
	for j in (485 if OS.has_feature("android") else 875):
		var q=at+Vector2(r(-55,55),r(-55,55))
		if abs(q.x-at.x)<2 or abs(q.y-at.y)<2: continue
		if is_post(k) and q.distance_squared_to(at)<750: continue
		var b=point(q)
		if b.y<.55: continue
		var c=tint.lightened(r(-.16,.17))
		for m in 6:
			var d=Vector3(cos(m*2.4),0,sin(m*2.4))
			sprig(st,b+d*.24-Vector3.UP*.11,Vector3(.14,r(.33,.78),.06),d*.079,c)
		if j%7==0: sprig(st,b+Vector3.UP*.49,Vector3(.08,.21,.05),Vector3(.119,.0,.09),Color("ffdda1"),true)
	var item=MeshInstance3D.new()
	item.mesh=st.commit()
	item.material_override=shader_mat("meadow")
	item.cast_shadow=0
	lod(item,[115.,89.,67.])
	holder.add_child(item)

# Close grass follows the traveler in small patches. Each blade is a bent,
# tapered ribbon with a darker root. Distant patches use the simpler meadow mesh.
var tufts={}
func grass_ring(q):
	var home=Vector2i((q/8.).floor())
	for k in tufts.keys():
		if maxi(abs(k.x-home.x),abs(k.y-home.y))>2:
			tufts[k].queue_free()
			tufts.erase(k)
	var missing=[]
	for i in range(-2,3):
		for j in range(-2,3):
			var k=home+Vector2i(i,j)
			if not tufts.has(k): missing.append(k)
	missing.sort_custom(func(a,b): return a.distance_squared_to(home)<b.distance_squared_to(home))
	for i in mini(2,missing.size()): grow_tuft(missing[i])
func grow_tuft(k):
	var holder=Node3D.new()
	world.add_child(holder)
	tufts[k]=holder
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var start_rng=rng.state
	rng.seed=hash(Vector3i(k.y,map_seed,k.x))
	var palette=["bac847","65b073","db9627","92ad83","548349"]
	var total=0
	for i in (64 if OS.has_feature("android") else 106):
		var q=Vector2(k)*8+Vector2(r(0,8),r(0,8))
		var g=grid(q)
		var d=q-Vector2(g)*110
		if g==Vector2i.ZERO:
			if road_dist(q)<1.23: continue
		elif is_post(g) and d.length_squared()<800:
			if province.distance_to_road(sector(g),d*Vector2(-1 if variant(g)==1 else 1,1))<1.76: continue
		elif minf(abs(d.x-4*sin(d.y*PI/55)),abs(d.y-3*sin(d.x*PI/55)))<1.57: continue
		var p=point(q)
		if p.y<.52: continue
		var tint=Color("9fb83c" if g==Vector2i.ZERO else palette[sector(g)]).lightened(r(-.09,.19))
		for j in 5:
			var a=j*2.4
			var span=Vector3(cos(a),0,sin(a))
			var v=p+span*r(0,.25)-Vector3.UP*.115
			var w=span*.047
			var end=Vector3(.13+r(-.24,.21),r(.38,.89),r(-.32,.31))
			var mid=v+end*Vector3(.26,.62,.31)
			for index in [0,1,2,2,1,3,2,3,4]:
				var t=[0.,0.,.55,.55,1.][index]
				st.set_uv(Vector2(0,t))
				st.set_color(tint.darkened(.46*(1.-t)))
				st.add_vertex([v-w,v+w,mid-w*.61,mid+w*.61,v+end][index])
			total+=1
	rng.state=start_rng
	if total>0:
		var item=MeshInstance3D.new()
		item.mesh=st.commit()
		item.material_override=shader_mat("meadow")
		item.cast_shadow=0
		lod(item,[27.,18.,13.])
		holder.add_child(item)
func orchard(p,h,holder,autumn=false):
	var obj=preload("res://models/Orchard.glb").instantiate()
	holder.add_child(obj)
	obj.position=p
	obj.scale=Vector3.ONE*(h/6.)
	for child in obj.find_children("*","MeshInstance3D",true,false):
		child.visibility_range_end=98
		if "trunk" in child.name:
			solid_model(child)
		else:
			child.cast_shadow=0
			for i in child.mesh.get_surface_count():
				var m=shader_mat("orchard")
				var c=child.mesh.surface_get_material(i).albedo_color
				if autumn: c=Color(c.g*1.38,c.g*.64,c.b*.54)
				m.set_shader_parameter("tint",c)
				child.set_surface_override_material(i,m)
func market_props(at,holder):
	var prop=preload("res://models/Wares.glb").instantiate()
	holder.add_child(prop)
	prop.position=point(at)
	finish_model(prop,0,false)

var mill_room=Node3D.new()
var gears=[]
func machine_room():
	add_child(mill_room)
	mill_room.hide()
	part("cyl",Vector3(0,-.18,0),Vector3(8.5,.39,8.5),"b87943")
	for i in range(-6,7):
		var a=i*PI/10
		var p=Vector3(sin(a),0,-cos(a))*4.1
		part("box",p+Vector3.UP*2.93,Vector3(1.47,6.1,.22),"ddaf77",Vector3(0,-a,0))
		part("cyl",p+Vector3.UP*2.93,Vector3(.26,6.1,.26),"5d3529")
		for y in [1.,4.9]:
			part("box",p+Vector3.UP*y,Vector3(1.48,.21,.51),"67352a",Vector3(0,-a,0))
		if i%2==0:
			part("box",p*.94+Vector3.UP*3.48,Vector3(.82,2,.13),"ffce66",Vector3(0,-a,0))
	for i in [-1,1]:
		var p=Vector3(i*2.25,0,-1.5)
		part("cyl",p+Vector3.UP*.52,Vector3(1.49,1.12,1.49),"753622")
		part("cyl",p+Vector3.UP*1.18,Vector3(1.72,.28,1.72),"938a79")
		part("cyl",p+Vector3.UP*3,Vector3(.27,3.6,.27),"603829")
		for j in 3: ball(p+Vector3(j*.38*i,.59,2.3),Vector3(.78,1.12,.78),"d7b26e")
	flush(mill_room)
	for i in [-1,1]:
		var g=Node3D.new()
		mill_room.add_child(g)
		gears.append(g)
		g.position=Vector3(i*1.16,2.65,-2.34)
		for j in 24:
			var a=j*TAU/24.
			part("box",Vector3.UP.rotated(Vector3.BACK,a)*1.03,Vector3(.277,.23,.41),"bf732c",Vector3(0,0,a))
			if j%2: part("box",Vector3.UP.rotated(Vector3.BACK,a)*1.19,Vector3(.21,.21,.35),"95552e",Vector3(0,0,a))
			if j%4==0: part("box",Vector3.UP.rotated(Vector3.BACK,a)*.53,Vector3(.18,1.03,.26),"703b29",Vector3(0,0,a))
		ball(Vector3.ZERO,Vector3.ONE*.61,"c8892e")
		flush(g)
	var light=OmniLight3D.new()
	mill_room.add_child(light)
	light.position=Vector3(0,3.9,1.46)
	light.light_color=Color("ffb970")
	light.light_energy=1.67
	light.omni_range=9

var level=0
func detail(index):
	level=index
	for n in world.find_children("*","GeometryInstance3D",true,false):
		if n.has_meta("start"): n.visibility_range_begin=n.get_meta("start")[index]
		if n.has_meta("distance"):
			n.visibility_range_end=n.get_meta("distance")[index]
func lod(n,values):
	n.set_meta("distance",values)
	n.visibility_range_end=values[level]

var outposts={}
var province=preload("res://Province.gd").new()
func _process(dt):
	if world.visible: province.spinner(dt)

func is_post(k):
	# Keep the nearby compass routes easy to learn. Beyond the first
	# headlands each 3 x 2 cluster has one seed-dependent settlement.
	if maxi(absi(k.x),absi(k.y))>3:
		var block=Vector3i(floori(k.x/3.),map_seed+4021,floori(k.y/2.))
		return posmod(k.x,3)+3*posmod(k.y,2)==absi(hash(block))%6
	return k!=Vector2i.ZERO and ((posmod(k.x,3)==1 and posmod(k.y,2)==0) or (k.x==0 and posmod(k.y,4)==2) or k==Vector2i(-1,0))
func town_name(k):
	var names=["Tamar","Ochre","Velvet","Russet","Flint","Amber","Hush","Indigo","Aspen","Madder","Iris","Juniper"]
	var ends=[" Reach"," Bend"," Hill"," Cross"," Landing"]
	return names[absi(hash(Vector3i(k.x,k.y,map_seed)))%names.size()]+ends[sector(k)]
func post_center(k):
	return Vector2(k)*TILE
func closest_post(q):
	var center=grid(q)
	var best=INF
	var goal=center
	for x in range(-2,3):
		for z in range(-2,3):
			var k=center+Vector2i(x,z)
			if not is_post(k): continue
			var d=post_center(k).distance_to(q)
			if d<best:
				goal=k
				best=d
	return goal
func landmark(model,where,holder):
	holder.add_child(model)
	model.position=point(where)
	finish_model(model,0,false)
	for child in model.find_children("*","MeshInstance3D",true,false):
		child.lod_bias=.35
		lod(child,[154.,112.,81.])
		if child.name.begins_with("Solid"): solid_model(child)
func village_outpost(k,node):
	var at=post_center(k)
	var q=at+Vector2(0,-4)
	var town=province.village(self,k,node)
	var merchant=play.person(2)
	merchant.reparent(node)
	merchant.position=point(town[2]+Vector2(0,2.5))
	merchant.rotation.y=PI
	var nameplate=merchant.get_child(-1)
	nameplate.text=town_name(k)+"   /   Outfitter"
	nameplate.visibility_range_end=26
	var resident=play.person(3)
	resident.reparent(node)
	resident.get_child(-1).text="Courier"
	outposts[k]=[merchant,resident,town[0],town[1],town[2]]
func silhouette(q,near,far):
	var parent=Node3D.new()
	world.add_child(parent)
	var instance=MeshInstance3D.new()
	instance.mesh=mesh_for("wall")
	instance.mesh.material.albedo_color=Color("e3ad78")
	instance.position=point(q)+Vector3.UP*1.65
	instance.scale=Vector3(8.4,4.7,8.4)
	instance.set_meta("start",[126.,95.,near])
	instance.visibility_range_begin=instance.get_meta("start")[level]
	instance.visibility_range_end=far
	instance.cast_shadow=0
	parent.add_child(instance)
	var roof=MeshInstance3D.new()
	roof.mesh=mesh_for("cone")
	roof.mesh.material.albedo_color=Color("ae412b")
	roof.scale=Vector3(10,3.47,10)
	roof.position=point(q)+Vector3.UP*5.4
	roof.set_meta("start",[126.,95.,near])
	roof.visibility_range_begin=roof.get_meta("start")[level]
	roof.visibility_range_end=far
	roof.cast_shadow=0
	parent.add_child(roof)
	return parent

# Leave the south approach and the survey marker clear of encounter geometry.
func build_site(k,node,at,p,kind):
	var alt=variant(k)==1
	var base=p+Vector3(0,0,-6)
	match kind:
		0:
			if alt:
				for side in [-1,1]:
					for i in 5:
						var b=p+Vector3(side*6,0,3-i*3)
						var h=6.7 if i>1 else 2.8+i
						part("wall",b+Vector3.UP*h*.46,Vector3(1.5,h,1.5),"cc9362")
						part("cyl",b+Vector3.UP*h,Vector3(1.74,.58,1.74),"486873")
						if i>1: part("box",b+Vector3.UP*(h+.53),Vector3(1.68,.48,3.07),"d4ac80")
			else:
				for side in [-1,1]:
					part("wall",base+Vector3(side*2,3,0),Vector3(.96,7,.96),"905434",Vector3(0,0,.316*side))
				var hub=base+Vector3(0,6,1)
				for j in 24:
					var angle=j*TAU/24
					var d=Vector3.UP.rotated(Vector3.BACK,angle)
					part("box",hub+d*4.2,Vector3(1.14,.3,.51),"b94b2d",Vector3(0,0,angle))
					if j%3==0:
						part("box",hub+d*2.1,Vector3(.29,4.21,.34),"eca13d",Vector3(0,0,angle))
						part("cone",hub+d*4.7,Vector3(.93,1.61,.49),"ffc456",Vector3(0,0,angle))
				ball(hub,Vector3(2.24,2.24,1.68),"d96429")
		1,4:
			if not alt:
				landmark(preload("res://models/Waystation.glb").instantiate(),at,node)
			elif kind==1:
				for i in 12:
					var center=base+Vector3((i-5.5)*1.34,0,0)
					part("box",center,Vector3(1.31,.56,4),"a87044")
					if i%3==1:
						for side in [-1,1]:
							var b=center+Vector3(0,0,side*1.9)
							part("cyl",b+Vector3.UP*1.8,Vector3(.28,4.5,.28),"4a4640")
							ball(b+Vector3.UP*4,Vector3(.87,1.25,.87),"ffbd70")
							part("cone",b+Vector3.UP*4.66,Vector3(1.31,.58,1.31),"2c5863")
				for i in 5:
					part("box",base+Vector3(0,4+.061*i*i,-i*.87+1.74),Vector3(16,.2,1),"34716c",Vector3(.11*i,0,0))
			else:
				for side in [-1,1]:
					for direction in [-1,1]:
						var b=base+Vector3(side*2,0,direction*2)
						part("wall",b+Vector3.UP*5.4,Vector3(.64,11.8,.64),"704634")
						for i in 2:
							part("box",b+Vector3(-2*side,2+i*4,0),Vector3(.28,5.61,.34),"845032",Vector3(0,0,.785*side))
				for y in [4,8]: part("box",base+Vector3.UP*y,Vector3(5.8,.37,5.8),"b77b42")
				part("cone",base+Vector3.UP*11.7,Vector3(9,3.53,9),"345568")
				part("cone",base+Vector3.UP*13.6,Vector3(.81,2.1,.81),"f2a243")
		2:
			if alt:
				for side in [-1,1]:
					var b=base+Vector3(2.45*side,0,0)
					part("box",b+Vector3.UP*3,Vector3(.7,6.6,.7),"60352a")
					for i in 5:
						part("wall",b+Vector3(side*2,.71,i*1.61),Vector3(1.48,1.55,1.48),"a9673e")
						part("cyl",b+Vector3(side*2,.44,i*1.61),Vector3(1.44,.23,1.44),"43454a")
				part("box",base+Vector3.UP*6.12,Vector3(7,.77,1.21),"88442b")
				part("cyl",base+Vector3.UP*4.32,Vector3(.75,6.38,.75),"ad6433")
				part("cyl",base+Vector3.UP*1.52,Vector3(4,2.92,4),"c66c36")
				for y in [.32,2.62,3.57]: part("cyl",base+Vector3.UP*y,Vector3(4.1,.31,4.1),"533735")
			else:
				for i in 3:
					var b=base+Vector3(5*(i-1),0,abs(i-1)*2)
					var h=8.5-i*2.55
					part("wall",b+Vector3.UP*h*.47,Vector3(4,h,4),"b65836")
					part("wall",b+Vector3.UP*(h+.61),Vector3(2.86,2.58,2.86),"9a442b")
					for t in [.2,.85,1.18]:
						part("cyl",b+Vector3.UP*(t*h),Vector3(4-t*1.49,.42,4-t*1.49),"513745")
					part("box",b+Vector3(0,.86,1.87),Vector3(1.13,1.81,.3),"392730")
					part("box",b+Vector3(0,.41,2.04),Vector3(.82,.64,.06),"ffab48")
		3:
			for side in [-1,1]:
				for i in 4:
					var h=(12 if alt else 17)-i*3.1
					var b=base+Vector3(side*(3.56+i*1.55),0,i*1.55)
					part("wall",b+Vector3.UP*h*.46,Vector3(3.65,h,3.65),"758898",Vector3(0,.41*i,-side*.057))
					part("wall",b+Vector3.UP*h*.95,Vector3(3.35,h*.15,3.35),"ede5d5")
			if alt:
				part("box",base+Vector3.UP*10.49,Vector3(10,2.94,3.37),"667b88")
				part("box",base+Vector3.UP*12.11,Vector3(10.35,.47,3.58),"f3edd8")
	if not alt and kind in [1,4]: return
	for j in 12:
		var a=j*TAU/12.
		part("box",p+Vector3(sin(a),.025,cos(a))*1.77,Vector3(.69,.14,.48),"f8cb77" if j%3==0 else "ad9474",Vector3(0,a,0))
	part("cyl",p+Vector3.UP*.34,Vector3(.98,.77,.98),"5c6a72")
	part("cyl",p+Vector3.UP*.76,Vector3(1.15,.11,1.15),"ffbd50")
