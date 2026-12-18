extends Node3D
@onready var land=get_parent()
var hero=Node3D.new()
var body=Node3D.new()
var cam=Camera3D.new()
var wing=Node3D.new()
var feet=[]
var yaw=0.0
var pitch=.255
var zoom=7.8
var vy=0.0
var clock=0.0
var stride=0.0
var grounded=true
var shadow=MeshInstance3D.new()
func shape(parent,p,s,c,k="rock"):
	var m=MeshInstance3D.new()
	m.mesh=land.mesh_for(k)
	if k=="rock":
		m.mesh.radial_segments=12 if s.length()<.48 else 16
		m.mesh.rings=5 if s.length()<.48 else 8
	m.mesh.material.albedo_color=Color(c)
	m.mesh.material.emission_enabled=true
	m.mesh.material.emission=Color(c)*.21
	if parent!=preview and k!="box":
		var ink=land.shader_mat("linen")
		ink.set_shader_parameter("dye",Color(c))
		m.material_override=ink
	parent.add_child(m)
	m.position=p
	m.scale=s
	return m
var arms=[]
var knees=[]
var head=Node3D.new()
var motion=Vector3.ZERO
var flow=0.
var cloth
var blink=[]
func fabric(mode):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 25:
		for i in 33:
			var u=i/32.0
			var t=j/24.0
			var a=(u-.5)*2.86
			var v=Vector3.ZERO
			var color=Color("d62719")
			if mode==0:
				var radius=.254+.297*t+.025*sin(a*9)*t
				v=Vector3(sin(a)*radius,1.34-.83*t+.131*a*a*t,cos(a)*radius+.08*t)
				color=Color("096773").lerp(Color("20adb0"),t*.65+.15*cos(a*9))
				if j in [21,23,24] or i in [0,32] or (abs(abs(i-16)-abs(j-14))<1 and abs(i-16)<=4 and abs(j-14)<=4): color=Color("ffc665")
				if abs(i-16)+abs(j-14)==5: color=Color("fff4b8")
			elif mode==1:
				v=Vector3(-.19-.97*t,1.31-.31*t+.19*(u-.5)+sin(t*6)*.067,.26+.44*t)
				color=Color("fb4020").darkened(.14*u)
				if j in [21,23]: color=Color("ffbd55")
			else:
				var x=(u-.5)*4.8
				v=Vector3(x,2.66-.128*x*x-.31*(t-.32)**2,-.86+t*(1.8-abs(x)*.43)+abs(x)*.34)
				color=Color("ea5623") if i%4 else Color("ffc55f")
				if j>20: color=Color("fff0ad")
			st.set_color(color)
			st.set_uv(Vector2(u,t))
			st.add_vertex(v)
			if j<24 and i<32:
				var b=j*33+i
				for id in [b,b+33,b+1,b+1,b+33,b+34]: st.add_index(id)
	st.generate_normals()
	var m=MeshInstance3D.new()
	m.mesh=st.commit()
	m.material_override=cloth
	if mode==2: wing.add_child(m)
	else: body.add_child(m)
func outfit():
	cloth=land.shader_mat("fabric")
	body.add_child(head)
	head.position.y=1.57
	body.add_child(wing)
	for i in 3: fabric(i)
	for i in [-1,1]:
		var leg=Node3D.new()
		body.add_child(leg)
		leg.position=Vector3(.133*i,.731,0)
		feet.append(leg)
		shape(leg,Vector3(0,-.166,0),Vector3(.197,.44,.205),"293145")
		var shin=Node3D.new()
		leg.add_child(shin)
		shin.position.y=-.314
		knees.append(shin)
		shape(shin,Vector3(0,-.14,0),Vector3(.16,.387,.166),"ffdead")
		var arm=Node3D.new()
		arm.position=Vector3(i*.243,1.21,0)
		body.add_child(arm)
		arms.append(arm)
		shape(arm,Vector3(0,-.128,0),Vector3(.216,.366,.224),"ffe0ac")
		shape(arm,Vector3(0,-.332,-.04),Vector3(.159,.32,.17),"ffbc87").rotation.x=.39
		shape(arm,Vector3(0,-.48,-.12),Vector3(.152,.209,.17),"723c32")
		shape(arm,Vector3(0,-.389,-.086),Vector3(.173,.064,.171),"dc913d","cyl")
		shape(wing,Vector3(i*.62,1.95,0),Vector3(.035,1.72,.035),"633423","cyl").rotation.z=-i*.79
	shape(body,Vector3(0,1.3,0),Vector3(.687,.21,.61),"ec3517")
	shape(body,Vector3(0,1.345,0),Vector3(.636,.18,.59),"ff5821")
	shape(head,Vector3(0,.04,.015),Vector3(.694,.685,.64),"562b25")
	shape(head,Vector3(0,-.016,-.11),Vector3(.578,.536,.488),"ffba88")
	for j in 19:
		var a=j*TAU/19
		var bang=cos(a)<-.48
		var lock=shape(head,Vector3(.288*sin(a),.155 if bang else -.021,.289*cos(a)),Vector3(.18,.289 if bang else .49+.066*cos(j*12),.172),["743b26","5a2922","89432a"][j%3])
		lock.rotation.z=sin(a)*.24+.18
		lock.rotation.x=-cos(a)*.21
	for i in [-1,1]:
		blink.append(shape(head,Vector3(.117*i,-.036,-.335),Vector3(.068,.112,.055),"301d24"))
		shape(head,Vector3(.115*i,-.013,-.361),Vector3.ONE*.022,"fffde2")
		shape(head,Vector3(.172*i,-.103,-.292),Vector3(.092,.035,.036),"ff7962")
	shape(head,Vector3(0,-.14,-.327),Vector3(.065,.017,.018),"ab4837")
	var garments=preload("res://models/Wayfarer.glb").instantiate()
	for part in garments.find_children("*","MeshInstance3D",true,false):
		var parent=head if "hat" in part.name else body
		if "boot" in part.name:
			knees[0].add_child(part.duplicate())
			knees[1].add_child(part.duplicate())
		else: parent.add_child(part.duplicate())
	garments.free()
	wing.visible=false
func _ready():
	get_window().title="Frontier   /   Provinces   /   %d"%land.map_seed
	add_child(hero)
	hero.add_child(body)
	add_child(cam)
	cam.fov=68
	hero.position=land.point(land.start)
	outfit()
	add_child(shadow)
	shadow.mesh=CylinderMesh.new()
	shadow.mesh.height=.01
	shadow.scale=Vector3(.71,1,.54)
	shadow.cast_shadow=0
	shadow.mesh.material=StandardMaterial3D.new()
	shadow.mesh.material.transparency=1
	shadow.mesh.material.albedo_color=Color("23332c3c")
	initialize()
var mobile
func key(k):
	var keyboard=float(Input.is_physical_key_pressed(k))
	return maxf(keyboard,mobile.value(k)) if mobile else keyboard
func move_player(dt):
	dt=minf(dt,.06)

	yaw+=(key(KEY_LEFT)-key(KEY_RIGHT))*dt*2
	pitch=clamp(pitch+(key(KEY_DOWN)-key(KEY_UP))*dt,-.18,1.22)
	var move=Vector3(key(KEY_D)-key(KEY_A),0,key(KEY_S)-key(KEY_W)).limit_length(1.).rotated(Vector3.UP,yaw)
	var speed=10 if key(KEY_SHIFT) and not tired else 5
	if state.style==2: speed+=2
	if state.gear.has(0): speed+=1
	if sneaking and grounded: speed=2.15
	if skills and skills.mounted: speed=17 if key(KEY_SHIFT) else 9
	var glide=vy<0 and key(KEY_SPACE) and not grounded and not wet
	wing.visible=glide
	motion=motion.lerp(move*((6.2 if state.gear.has(1) else 3.65) if wet else ((10.5 if state.gear.has(3) else 8) if glide else speed)),1-exp(-dt*(8 if glide else 16)))
	flow=motion.length()/9.
	if battle and battle.dodge>.12: motion=(move if move.length() else Vector3.FORWARD.rotated(Vector3.UP,yaw))*10.2
	var p=land.slide_solids(hero.position,hero.position+motion*dt,indoors)
	for o in ([] if indoors else land.obstacles):
		var top=land.height(o.x,o.z)+(3.34 if o.y>1 else 2.3)
		if p.y>top: continue
		var diff=Vector2(p.x-o.x,p.z-o.z)
		if diff.length()<o.y+.26:
			diff=diff.normalized()*(o.y+.26)
			p.x=o.x+diff.x
			p.z=o.z+diff.y
	if indoors:
		p.x=clampf(p.x,-2.9,2.9)
		p.z=clampf(p.z,-2.39,2.36)
	var floor_y=land.support(p,land.height(p.x,p.z) if p.y<-.36 and not indoors else ground(p.x,p.z),.49 if grounded else .13,indoors)
	wet=floor_y<-.46 and p.y<.11
	swim=lerpf(swim,clampf((-floor_y-.04)*1.45,0.,1.) if wet else 0.,1.-exp(-dt*7.))
	ripple.visible=wet
	ripple.position=Vector3(p.x,.025,p.z)
	ripple.scale=Vector3.ONE*(.93+.13*sin(clock*4))
	if wet:
		if key(KEY_SPACE): diving=false
		if diving:
			floor_y=maxf(floor_y+.07,-7. if state.tools.has(7) else -5.1)
			vy=maxf(-4.6 if state.tools.has(7) else -2.3,vy)
		else:
			floor_y=maxf(floor_y,minf(-.76+.055*sin(clock*4),p.y+dt*3.6))
	else: diving=false
	vy-=dt*22
	if glide: vy=maxf(vy,(-1.17 if state.style==2 else -1.65)*(.78 if state.tools.has(3) else 1.))
	p.y+=vy*dt
	if p.y<=floor_y or (grounded and p.y-floor_y<.42):
		p.y=floor_y
		grounded=true
		vy=0
	else: grounded=false
	hero.position=p
	shadow.visible=not wet
	shadow.position=Vector3(p.x,floor_y+.05,p.z)
	shadow.rotation=Vector3(atan((ground(p.x,p.z-.1)-floor_y)*10),0,atan((ground(p.x+.1,p.z)-floor_y)*10))
	if motion.length()>.12:
		body.rotation.y=lerp_angle(body.rotation.y,atan2(-motion.x,-motion.z),1-exp(-dt*14))
	stride+=dt*(5+flow*9)
	var run=smoothstep(0.,.51,flow)
	var swing=sin(stride)*(.48+.38*flow)*run if grounded else .39
	for i in 2:
		var phase=swing*(1 if i==0 else -1)
		feet[i].rotation.x=phase+.13*flow
		knees[i].rotation.x=-.08-maxf(0.,cos(stride+PI*i))*.87*flow
		arms[i].rotation.x=lerpf(arms[i].rotation.x,-phase+.09,1-exp(-dt*17))
		arms[i].rotation.z=lerpf(arms[i].rotation.z,(2.48 if glide else .19+.15*flow+sin(clock*3)*.034)*(i*2-1),1-exp(-dt*12))
	body.position.y=sin(clock*2.8)*.013+abs(swing)*.118
	body.rotation.x=lerpf(body.rotation.x,-flow*.18,1-exp(-dt*7))
	body.rotation.z=cos(stride)*flow*.047
	head.rotation.y=.126*sin(clock*1.34)*(1.-flow)+.056*sin(stride-.7)*flow
	head.rotation.z=.058*cos(clock*1.7)+body.rotation.z*.4
	head.rotation.x=sin(clock*2.3)*.034+flow*.082
	for eye in blink: eye.scale.y=.112*clampf(abs(fmod(clock,4.8)-2.6)*14,.1,1)
	cloth.set_shader_parameter("speed",flow)
	wing.rotation.z=.066*sin(clock*3.)
	if swim>.001:
		body.rotation.x=lerpf(body.rotation.x,-.94,swim)
		body.position.z=.59*swim
		body.position.y+=swim*(.29+.07*sin(clock*4))
		head.rotation.x+=.69*swim
		for i in 2:
			var stroke=clock*4.6+PI*i
			arms[i].rotation.z=lerpf(arms[i].rotation.z,(i*2-1)*(1.46+.58*sin(stroke)),swim)
			arms[i].rotation.x=lerpf(arms[i].rotation.x,1.16*cos(stroke),swim)
			feet[i].rotation.x=lerpf(feet[i].rotation.x,.29*sin(stroke*2.99),swim)
	else: body.position.z=0.
	if sneaking and grounded and not wet:
		body.position.y-=.23
		body.rotation.x=-.39
		head.rotation.x+=.32
		for i in 2:
			feet[i].rotation.x+=.92
			knees[i].rotation.x-=1.24
	var focus=p+Vector3.UP*(1.35+.4*swim)
	cam.position=focus+Vector3(0,sin(pitch),cos(pitch)).rotated(Vector3.UP,yaw)*zoom
	if indoors:
		cam.position=Vector3(p.x*.37+sin(yaw)*2.7,clampf(4.21+pitch*1.1,3.4,5.45),6.39)
		cam.look_at(Vector3(p.x*.42,1.16,p.z*.34))
		return
	cam.position.y=maxf(cam.position.y,land.height(cam.position.x,cam.position.z)+.65)
	for o in ([] if indoors else land.obstacles):
		if p.y>land.height(o.x,o.z)+3.3: continue
		var a=Vector2(p.x,p.z)
		var line=Vector2(cam.position.x,cam.position.z)-a
		var offset=Vector2(o.x,o.z)-a
		var t=clampf(offset.dot(line)/line.length_squared(),0,1)
		if (offset-line*t).length()<o.y+.23 and t>.12:
			cam.position=focus.lerp(cam.position,maxf(.12,t-(o.y+.32)/line.length()))
			break
	var camera_ray=PhysicsRayQueryParameters3D.create(focus,cam.position,1)
	var wall=get_world_3d().direct_space_state.intersect_ray(camera_ray)
	if wall:
		cam.position=focus.lerp(wall.position,.86)
	var shade=land.trees.duplicate()
	shade.append_array(land.wild_trees.get(land.grid(who(p)),[]))
	for t in shade:
		var c=t[0]+Vector3.UP*t[1]*.74
		var nearest_point=Geometry3D.get_closest_point_to_segment(c,focus,cam.position)
		if c.distance_to(nearest_point)<t[1]*.48 and c.distance_to(focus)>t[1]*.54:
			cam.position=focus.move_toward(cam.position,maxf(1.72,focus.distance_to(nearest_point)-t[1]*.47))
	if cam.position.distance_to(focus)<.4: cam.position=focus+Vector3(0,.22,.8).rotated(Vector3.UP,yaw)
	cam.look_at(focus+Vector3.UP*1.13*minf(1,cam.position.distance_to(focus)/zoom))

const NAMES=["Mira","Oren","Sela","Tavi","Ivo"]
const ROLES=["Boatwright  /  River Union","Road captain  /  Toll House","Caravan cook  /  Salt Guild","Dyer  /  Orchard co-op","Surveyor  /  Salt Guild"]
const PALETTE=["277c86","364469","cc502e","923663","99712c"]
var cast=[]
var people=[]
var state={}
var file=""
var screen="seed"
var seed_text=""
var hud
var message=""
var until=0.
var target=[]
var options=[]
var speaker=-1
var heading=""
var words=""
var indoors=false
var outside=Vector3.ZERO
var edit=""
var preview=Node3D.new()
var last_save=0.
var last_hour=-1
const Journal=preload("res://Journal.gd")
var recovery=""
var autosave=true
var recipes=preload("res://Recipes.gd").new()
var trade_name=""
func trade_fee():
	if trade_name: return 0
	return 1 if cast[speaker].trust<0 else 0
var duel_time=0.
var round_no=0
var hits=0
var parry=false
var blade
var loading=false
var news_tick=0.
var seed_fresh=true
var seed_again=false
var skills
var calendar
var weather
var console
var seating
var villages
var wildlife
var breeze
var market_book
func attach_module(script):
	var module=script.new()
	add_child(module)
	module.init(self)
	return module
var sounds=preload("res://Soundscape.gd").new()
func initialize():
	add_child(sounds)
	local_session="--live" in OS.get_cmdline_user_args()
	needs_capture=local_session and "--capture-once" in OS.get_cmdline_user_args()
	if local_session:
		audit=FileAccess.open("user://session.log",FileAccess.WRITE)
		get_window().window_input.connect(count_native)
		metric("backend="+DisplayServer.get_name()+" debug="+str(OS.is_debug_build()))
	seed_text=str(land.map_seed)
	file="user://delta_v%d_%d.sav"%[land.VERSION,land.map_seed]
	state={"version":land.VERSION,"seed":land.map_seed,"time":8.0,"coin":8,"wood":1,"route":"","span":0.,"builds":[],"cut":{},"jobs":{},"sites":[],"crew":[],"notes":[]}
	var initial=[land.start+Vector2(-1.9,-3),land.landing(land.bridge,1)+Vector2(-2,1.5),land.near_town,land.market,land.ruins]
	for i in 5:
		cast.append({"id":i,"at":initial[i],"way":[],"schedule":"","trust":0,"knows":"","source":"","met":false,"work":0,"last_trade":-1})
		people.append(person(i))
	state.crew=cast
	for suffix in ["",".tmp",".bak"]:
		if not FileAccess.file_exists(file+suffix): continue
		var restored=Journal.read(file+suffix,land.map_seed,land.VERSION)
		if restored:
			state=restored
			cast=state.crew
			hero.position=state.hero
			yaw=state.yaw
			pitch=state.pitch
			outside=state.outside
			indoors=state.indoors
			seed_fresh=false
			if suffix: recovery="Recovered a verified local save."
			break
		recovery="Unreadable save. Saving disabled for this seed."
	if recovery and seed_fresh: autosave=false
	restore_pack()
	AudioServer.set_bus_mute(0,state.get("muted",false))
	battle=preload("res://Sentinels.gd").new()
	add_child(battle)
	battle.init(self)
	launch_boat()
	for item in state.builds: make_build(item)
	get_window().focus_exited.connect(free_cursor)
	get_window().mouse_entered.connect(func(): in_window=true;prev_absolute=Vector2.INF)
	get_window().mouse_exited.connect(func(): in_window=false;prev_absolute=Vector2.INF)
	land.world.add_child(preview)
	preview_mesh=shape(preview,Vector3.ZERO,Vector3.ONE,"51fbd498","box")
	preview_mesh.mesh.material.transparency=1
	preview_mesh.mesh.material.emission_enabled=false
	preview_mesh.cast_shadow=0
	preview.visible=false
	ripple=MeshInstance3D.new()
	ripple.mesh=TorusMesh.new()
	ripple.mesh.inner_radius=.66
	ripple.mesh.outer_radius=.696
	ripple.mesh.material=StandardMaterial3D.new()
	ripple.mesh.material.albedo_color=Color("bfffff")
	ripple.mesh.material.shading_mode=0
	ripple.cast_shadow=0
	add_child(ripple)
	update_world()
	hud=preload("res://Fieldbook.gd").new()
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hud.game=self
	recipes.g=self
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_tree().auto_accept_quit=false
	if not OS.has_feature("android"): DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	else: Engine.max_fps=45
	if OS.has_feature("android") or "--touch" in OS.get_cmdline_user_args():
		mobile=attach_module(preload("res://Mobile.gd"))
	quality(clampi(state.get("quality",2 if mobile else 1),0,3))
	profile_ready=true
	calendar=attach_module(preload("res://Calendar.gd"))
	console=attach_module(preload("res://TrailConsole.gd"))
	weather=attach_module(preload("res://Weather.gd"))
	seating=attach_module(preload("res://Seating.gd"))
	market_book=attach_module(preload("res://MarketBook.gd"))
	villages=attach_module(preload("res://Villages.gd"))
	wildlife=attach_module(preload("res://Wildlife.gd"))
	skills=attach_module(preload("res://TrailSkills.gd"))
	breeze=attach_module(preload("res://Breeze.gd"))
	move_player(0.)
	update_people(0.)
	if "--resume" in OS.get_cmdline_user_args() or get_tree().has_meta("next_seed"):
		get_tree().remove_meta("next_seed")
		begin()
func save_game():
	if screen=="seed" or not autosave: return false
	state.aboard=aboard
	state.hero=seating.last_position if seating and seating.active else hero.position
	state.outside=outside
	state.indoors=indoors
	state.pitch=pitch
	state.yaw=yaw
	state.quality=profile_id
	state.zoom=zoom
	if not Journal.commit(file,state):
		notify_user("Save failed. Check disk space and folder permissions.")
		last_save=clock
		return false
	var last=FileAccess.open("user://last.txt",FileAccess.WRITE)
	if last: last.store_string(str(land.map_seed))
	last_save=clock
	return true
func _notification(what):
	if mobile and what==NOTIFICATION_APPLICATION_PAUSED: mobile.suspend()
	if mobile and what==NOTIFICATION_WM_GO_BACK_REQUEST: mobile.back()
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()
		get_tree().quit()
func notify_user(line):
	message=line
	until=clock+4.
func note(line):
	state.notes.push_front(line)
	state.notes.resize(mini(8,state.notes.size()))
	notify_user(line)
func who(q):
	return Vector2(q.x,q.z)
func ground(x,z):
	if indoors: return .08

	if abs(z-land.river(x))<4.85 and abs(x)<43:
		for span in crossings():
			if abs(x-span)<1.4: return 1.11
	var y=land.height(x,z)
	return maxf(-9.,y)
func crossings():
	var spans=[land.ford]
	if state.route in ["charter","repair"]: spans.append(land.bridge)
	for b in state.builds:
		if b.kind=="bridge": spans.append(b.q.x)
	return spans
func update_world():
	land.shore.visible=not state.route in ["repair","charter"]
	land.lift.visible=not land.shore.visible
	land.stalls.visible=state.route!=""
	if state.jobs.get("dye")=="done":
		for section in land.stalls.get_children():
			if not section is MultiMeshInstance3D: continue
			if section.multimesh.mesh is BoxMesh:
				for i in section.multimesh.instance_count:
					if i%10<9: section.multimesh.set_instance_color(i,Color("43528a" if i%2 else "8399c8"))
	for j in land.beds.size(): land.beds[j].visible=not state.cut.has(j)
	for node in [land.shore,land.lift,land.stalls]: land.switch_surface(node)
	for node in land.beds: land.switch_surface(node)
	land.env.background_mode=Environment.BG_COLOR if indoors else Environment.BG_SKY
	land.env.background_color=Color("151930")
	land.world.visible=not indoors
	land.inside.visible=indoors and not state.mill
	land.mill_room.visible=indoors and state.mill
	for n in people: n.visible=not indoors
func person(i):
	var actor=Node3D.new()
	land.world.add_child(actor)
	var c=PALETTE[i]
	actor.scale=Vector3.ONE*[.98,1.12,1.05,.92,1.03][i]
	for sign_x in [-1,1]:
		shape(actor,Vector3(sign_x*.14,.33,0),Vector3(.229,.71,.211),"453438")
	shape(actor,Vector3(0,.95,0),Vector3(.708,.86,.56),c,"wall")
	shape(actor,Vector3(0,1.27,0),Vector3(.638,.21,.567),"f8ba56")
	shape(actor,Vector3(0,1.53,0),Vector3.ONE*.59,["da905b","ad664a","e4af7e","a15a40","df9361"][i])
	for sign_x in [-1,1]:
		shape(actor,Vector3(sign_x*.32,1,0),Vector3(.18,.61,.23),c).rotation.z=sign_x*.23
		shape(actor,Vector3(sign_x*.12,1.54,-.274),Vector3(.049,.084,.044),"352432")
	shape(actor,Vector3(0,1.76,.024),Vector3(.682,.36,.674),["59342e","39292f","f8e6be","3d2223","c69557"][i])
	if i in [0,3]:
		for j in 7: shape(actor,Vector3(.25*cos(j*.52),1.51,.26*sin(j*.52)),Vector3(.18,.54,.19),"4e2c29")
	if i==1:
		var sword=shape(actor,Vector3(.43,.92,-.28),Vector3(.08,1.34,.069),"bee6df","cyl")
		sword.rotation.z=-.37
		blade=sword
	if i in [2,4]:
		shape(actor,Vector3(0,1.88,0),Vector3(1.02,.11,.83),c)
		shape(actor,Vector3(0,1.94,0),Vector3(.7,.32,.6),c)
		shape(actor,Vector3(0,1.08,.3),Vector3(.61,.77,.33),"9e5530")
	var label=Label3D.new()
	label.text=NAMES[i]
	label.font_size=42
	label.outline_size=10
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y=2.42
	label.pixel_size=.006
	label.visibility_range_end=14
	actor.add_child(label)
	return actor
func side(q):
	return signf(q.y-land.river(q.x))
func destination(n):
	var hour=fmod(state.time,24.)
	var i=n.id
	var home=[land.near_town+Vector2(-2,2),land.near_town+Vector2(2,2),land.near_town,land.market+Vector2(2,-1),land.market+Vector2(-2,-1)][i]
	if hour>=21 or hour<6: return ["Resting",home]
	var dock=land.landing(land.bridge,1)
	match i:
		0:
			if not n.met and state.time<14: return ["Mending nets",land.start+Vector2(-1.9,-3)]
			return ["Tending the dock",dock+Vector2(2,1.2)] if hour<17 else ["Buying supper",land.near_town]
		1: return ["Watching the lift",dock+Vector2(-2,1.5)] if hour<19 else ["Patrolling",land.near_town+Vector2(2,-1)]
		2:
			if hour>=18: return ["Cooking",home]
			if n.knows!="": return ["Trading at Salt Quay",land.market]
			return ["Waiting for passage",dock+Vector2(-1.4,2.1)] if hour<11 else ["Trading inland",land.ruins+Vector2(2,0)]
		3: return ["Dyeing linen",land.market+Vector2(-2,1)] if hour<16 else ["Collecting water",land.landing(land.bridge,-1)]
		_: return ["Reading the ruins",land.ruins] if hour<12 else ["Servicing the wheel",land.tower+Vector2(0,4)]
func path_to(n,q):
	var way=[]
	if side(n.at)!=side(q):
		var x=state.span if n.knows!="" else land.ford
		way.append(land.landing(x,side(n.at)))
		way.append(land.landing(x,side(q)))
	way.append(q)
	return way
func witness(n,source):
	if state.route=="" or n.knows!="": return
	n.knows=state.route
	n.source=source
	n.trust+=1
	n.schedule=""
func resolve(kind,x):
	if state.route!="": return
	advance(20)
	state.route=kind
	state.span=x
	update_world()
	for n in cast:
		if n.at.distance_to(who(hero.position))<8: witness(n,"saw you")
	note({"repair":"The hoist turns again. The quay can trade.","charter":"The Toll House opened its road.","bridge":"The Union has a new timber crossing."}[kind])
	save_game()
func update_people(dt):
	news_tick-=dt
	for n in cast:
		if villages and villages.override_schedule(n.id): continue
		var actor=people[n.id]
		if dt>0:
			if state.route!="" and n.at.distance_to(Vector2(state.span,land.river(state.span)))<7: witness(n,"saw the crossing")
			if news_tick<=0:
				for other in cast:
					if n.at.distance_to(other.at)<4.5:
						if other.knows!="": witness(n,other.id)
						for home in other.heard: theft_news(n,home,NAMES[other.id])
			var dest=destination(n)
			if n.schedule!=dest[0]:
				n.schedule=dest[0]
				n.way=path_to(n,dest[1])
			if not n.way.is_empty():
				var d=n.way[0]-n.at
				if d.length()<.11: n.way.pop_front()
				else:
					n.at=n.at.move_toward(n.way[0],dt*2.3)
					actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-d.x,-d.y),minf(dt*9,1))
			elif n.id==2 and n.knows!="" and n.schedule=="Trading at Salt Quay" and n.last_trade!=int(state.time/24):
				n.last_trade=int(state.time/24)
				n.work+=1
				note("Sela reached Salt Quay. Spiced bread is on the stalls.")
		var p=n.at
		actor.position=Vector3(p.x,maxf(.1,ground(p.x,p.y)),p.y)
		var step=sin(clock*8)*.115 if n.way.size() else 0.
		for k in 2: actor.get_child(k).position.z=step*(k*2-1)
		actor.position.y+=abs(step)*.48+.012*sin(clock*2+n.id)
		actor.rotation.x=.7 if n.schedule=="Resting" else .0
	if news_tick<=0: news_tick=.8
func nearest():
	var q=who(hero.position)
	if aboard: return ["boat",0,"Leave skiff"]
	var best=3.22
	var result=[]
	if indoors: return ["engine",0,"Inspect gearing or leave"] if state.mill else ["room",0,"Hearth  ·  Rest or leave"]
	var k=land.grid(q)
	# A waiting resident must not trap the player outside the doorway.
	if land.outposts.has(k):
		var district=land.outposts[k]
		for i in district[3].size():
			if q.distance_to(district[3][i])<1.18:
				return ["outdoor",district[2][i],"Enter "+land.town_name(k)+" lodge"]
	var seat=seating.nearest()
	if seat and (seating.active or seat[1].q.distance_to(q)<1.16): return seat
	if villages:
		var choice=villages.nearest()
		if choice: return choice
	if seat: return seat
	if land.outposts.has(k):
		var listing=land.outposts[k]
		for j in 2:
			if q.distance_to(who(listing[j].position))<3.1: return ["caravan",k,"Speak to the "+("courier" if j else "outfitter")]
		for i in listing[3].size():
			if q.distance_to(listing[3][i])<2.6: return ["outdoor",listing[2][i],"Enter "+land.town_name(k)+" lodge"]
	if k!=Vector2i.ZERO:
		for rock in land.wild_nodes.get(k,[]):
			if q.distance_to(rock)<3 and not state.mined.has(rock): return ["ore",rock,"Gather copper and kindling"]
		if q.distance_to(Vector2(k)*110)<3 and not land.is_post(k): return ["site",k,"Read the survey stone" if state.caches.has(k) else "Search the survey cache"]
	if q.distance_to(state.boat)<3.22 and absf(hero.position.y)<3.15: return ["boat",0,"Board skiff   /   W S thrust   A D steer"]
	if wet and not diving and q.distance_to(state.boat)>7. and land.height(q.x,q.y)<-.92:
		return ["call",0,"Call skiff"]
	var candidates=[]
	for n in cast:
		candidates.append([n.at, "talk",n.id,"Talk to "+NAMES[n.id]])
	if state.route=="":
		for s in [-1,1]: candidates.append([land.landing(land.bridge,s),"lift",0,"Examine the hoist"])
	for i in land.logs.size():
		if not state.cut.has(i): candidates.append([land.logs[i],"wood",i,"Salvage driftwood"])
	for j in land.doors.size():
		candidates.append([land.doors[j]+Vector2(0,4.25),"door",j,"Enter the house"])
	candidates.append([land.ruins,"ruin",0,"Read the mosaic"])
	candidates.append([land.tower+Vector2(0,4),"mill",0,"Enter the windmill"])
	for b in state.builds:
		if b.kind=="beacon": candidates.append([b.q,"beacon",b.q,"Travel between signal towers"])
		if b.kind in ["camp","hearth"]: candidates.append([b.q,"camp",0,"Rest by the awning"])
		if b.kind=="garden": candidates.append([b.q,"garden",b.q,"Harvest the garden"])
		if b.kind in ["garden","camp","hearth","beacon"] and absf(b.get("rise",0.))>.01 and q.distance_to(b.q)<best and absf(hero.position.y-land.height(b.q.x,b.q.y)-b.rise)<3.15:
			return candidates[-1].slice(1)
	for c in candidates:
		var d=q.distance_to(c[0])
		if d<best and abs(hero.position.y-land.height(c[0].x,c[0].y))<3.15:
			result=c.slice(1)
			best=d
	return result
func ask(title,line,choices):
	heading=title
	words=line
	options=choices
	screen="talk"
	motion=Vector3.ZERO
func interact():
	target=nearest()
	if not target: return
	var i=target[1]
	match target[0]:
		"village": villages.interact(target)
		"sit": seating.sit(i)
		"stand": seating.stand()
		"beacon":
			var rows=[]
			var near=[]
			for b in state.builds:
				if b.kind=="beacon" and b.q!=i: near.append(b)
			near.sort_custom(func(a,b):return a.q.distance_squared_to(i)<b.q.distance_squared_to(i))
			for b in near.slice(0,6):
				rows.append([b,"Travel to "+land.zone(land.grid(b.q))+"   ·   %d m"%i.distance_to(b.q)])
			ask("Signal towers","Build another signal tower to connect your camps." if rows.is_empty() else "Choose a nearby tower to travel to.",rows)
		"garden":
			if state.harvest.get(i,-1)<int(state.time/24):
				state.harvest[i]=int(state.time/24)
				state.food+=4 if state.tools.has(2) else 2
				notify_user("Fresh produce packed.")
			else: notify_user("Ready tomorrow.")
		"ore":
			state.mined[i]=true
			land.mark_mined(i)
			if state.tools.has(8): state.food+=1
			state.ore+=3 if state.gear.has(2) else 2
			state.wood+=2 if state.gear.has(4) else 1
			save_game()
			notify_user("Copper ore and dry kindling secured.")
		"site":
			if not state.caches.has(i): market_book.discover(i)
			else: ask(land.site_name(i),"You have searched this cache. Follow a road to another survey stone for more designs.",[["rest","Make camp until morning"]])
		"call":
			state.boat=who(hero.position)
			skiff.position=Vector3(hero.position.x,0,hero.position.z)
			aboard=true
			motion=Vector3.ZERO
			vy=0
			wet=false
			sail(0.)
			notify_user("W / S   Thrust    ·    A / D   Steer    ·    E   Leave")
		"boat":
			aboard=not aboard
			motion=Vector3.ZERO
			vy=0
			if not aboard: hero.position+=Vector3.RIGHT.rotated(Vector3.UP,yaw)*1.28
			else:
				wet=false
				diving=false
				sail(0.)
				notify_user("W / S   Thrust    ·    A / D   Steer    ·    E   Leave")
		"talk": chat(i)
		"lift": ask("The salt lift","A stripped drive pin. Lash the drum with three lengths of timber, buy a charter from Oren, or build a span on a clear bank. The old plank crossing is still open.",[["repair","Brace the hoist   /   3 timber"]])
		"wood":
			state.cut[i]=int(state.time/24)
			state.wood+=3 if state.gear.has(4) else 2
			notify_user("Recovered seasoned timber.")
			update_world()
			save_game()
		"caravan": road_dialog(i)
		"door","outdoor":
			state.mill=false
			state.remote=target[0]=="outdoor"
			current_home=i
			state.home=i
			pantry.visible=not state.taken.has(i)
			outside=hero.position
			indoors=true
			hero.position=Vector3(0,.08,1.98)
			motion=Vector3.ZERO
			update_world()
			notify_user("River house   /   E for the hearth or exit")
		"room":
			if state.remote:
				ask("Village lodge","A dry bed and a place to leave your pack. The outfitter waits in the market.",[["leave","Step outside"],["rest","Sleep until morning"]])
				return
			var menu=[["leave","Step outside"],["rest","Sleep until morning"],["dusk","Wait until supper"]]
			if not state.taken.has(current_home): menu.append(["loaf","Take two loaves   /   "+("offered" if cast[current_home%5].trust>=2 else "owned by "+NAMES[current_home%5])])
			ask(NAMES[current_home%5]+"’s house","A quilt lies by the stove. The floorboards creak in time with the engine. People near the door can see anyone leaving with food.",menu)
		"camp": ask("Canvas shelter","A little shade, a dry patch of earth and a view of the road.",[["rest","Sleep until dawn"],["dusk","Wait until supper"]])
		"ruin":
			if not "Mosaic" in state.sites: state.sites.append("Mosaic")
			ask("The rain court","A tiled blue heron carries a spindle in its beak. Under it, a mason scratched these words. “Return the blue to the river.” Tavi may know the pattern.",[])
		"mill":
			state.mill=true
			outside=hero.position
			indoors=true
			hero.position=Vector3(0,.08,2.1)
			motion=Vector3.ZERO
			update_world()
		"engine":
			if not "Wheel" in state.sites: state.sites.append("Wheel")
			ask("Wind engine","The maker's plate lists six sails. You count eight. Someone has fitted two lighter vanes to pull water up the hill. Ivo will want to hear.",[["leave","Go outside"],["fly","Ride the service lift to the roof"],["flight","Five-hoop glider course   /   hold W and Space"]])
func chat(i):
	trade_name=""
	speaker=i
	var n=cast[i]
	var first=not n.met
	n.met=true
	var line=""
	var choices=[]
	var jobs=state.jobs
	var heard=n.knows!=""
	var remote=n.source is int
	if not heard and state.route!="": choices.append(["tell","Explain the new crossing"])
	match i:
		0:
			line="See those red boards? The Toll House shut the salt lift. Sela’s bread cart is stuck here. Brace the drum with timber, bargain with Oren, or build a bridge of your own."
			if not first: line="Find cut logs above the river. Salvage them with E. For your own span, stand by the water and press B. I'll lend you tools."
			if heard: line="Hear that water under the deck? My father called it the sound of dinner. Half the valley eats when that road works."
			if not jobs.has("tools"): choices.append(["tools","Borrow spare timber from the Union"])
			if not heard: choices.append(["directions","Where can I cross today?"])
		1:
			line="A guild cart broke our hoist. No bond, no crossing. Eight crowns buys passage for everyone and a crew to put the lift down."
			if heard: line={"repair":"Your lashing held under a loaded cart. I owe you an apology.","charter":"Your name is on the charter. The road stays open.","bridge":"A public footbridge. Clever. My orders only cover the lift."}[n.knows]
			elif state.route=="":
				choices.append(["charter","Post the bond   /   %d crowns"%price()])
			if not jobs.has("duel"): choices.append(["duel","Spar for a captain’s discount"])
		2:
			line="Salt bread needs salt. A fine joke, unless you bake it. I'm waiting on news of a safe road to the quay."
			if heard: line="You got my cart moving. Have a seat. There’s a crust with your name on it." if n.work>0 else "I’ll put the good pans on top. Nothing bruises like copper on a rough crossing."
			
			if n.work>0 and not jobs.has("bread"): choices.append(["bread","Share a hot loaf"])
		3:
			line="Indigo used to come from the rain court. My grandmother drew a heron in the corner of every cloth. I’ve forgotten what it carried."
			if jobs.get("dye")=="done": line="A spindle, of course. See the new indigo on my awnings? That’s my grandmother's blue."
			elif "Mosaic" in state.sites: choices.append(["dye","Sketch the heron and its spindle"])
			elif not jobs.has("dye"): choices.append(["pattern","Offer to study the rain court"])
			if heard: line+=" Fresh linen can go upriver again."
		4:
			line="I am meant to certify the engine. The register is older than I am. Can you check the sail count on the north ridge?"
			if jobs.get("survey")=="done": line="Eight vanes. An elegant hack, though I’ll need a new form."
			elif "Wheel" in state.sites: choices.append(["survey","Report the two replacement vanes"])
			elif not jobs.has("survey"): choices.append(["check","Agree to inspect the wind engine"])
	if remote: line=NAMES[n.source]+" told me about your crossing. "+line
	if n.schedule=="Resting": line="Keep your voice down. We’re up at first light. "+line
	if n.trust>=2 and not first: line="Good to see you, friend. "+line
	if n.heard and n.trust<0: line="Word about the missing bread got to me. I won’t extend credit. "+line
	if n.schedule!="Resting": choices.append(["trade","Trade supplies with "+NAMES[i]])
	ask(NAMES[i]+"     /     "+ROLES[i],line,choices)
func price():
	return 3 if state.jobs.has("duel") else 8
func choose(action):
	screen="play"
	market_book.feedback="Prices and stock change each day."
	if villages and action is String and villages.choose(action): return
	if action is Dictionary:
		land.stream_land(action.q,true)
		hero.position=land.point(action.q)+Vector3.UP*(action.rise+7.2)
		motion=Vector3.ZERO
		vy=0
		grounded=false
		climbing=[]
		notify_user("Hold Space to glide from the tower.")
		save_game()
		return
	match action:
		"roadshop","haul","unload","learn": road_action(action)
		"trade": screen="trade"
		"loaf": take_food()
		"tell":
			witness(cast[speaker],"you")
			chat(speaker)
		"repair":
			if state.wood<3: notify_user("You need three lengths of timber. Look for stacked logs.")
			else:
				state.wood-=3
				resolve("repair",land.bridge)
		"charter":
			if state.coin<price(): notify_user("Short on crowns. Sela buys timber.")
			else:
				state.coin-=price()
				resolve("charter",land.bridge)
		"directions": notify_user("Follow the river %s to the plank bridge. M opens the map."%("east" if land.ford>0 else "west"))
		"tools":
			state.jobs.tools=true
			state.wood+=3
			cast[0].trust+=1
			note("Mira lent you three lengths of timber.")
		"buy":
			if state.coin>=3:
				state.coin-=3
				state.wood+=2
				notify_user("Sela hands you two lengths of cedar.")
			else: notify_user("You need three crowns.")
		"sell":
			if state.wood>0:
				state.wood-=1
				state.coin+=1
				cast[2].trust+=1
				notify_user("Sold timber to Sela.")
			else: notify_user("Your pack has no timber.")
		"bread":
			state.jobs.bread=true
			cast[2].trust+=2
			note("Sela saved a seat for you at the quay.")
		"pattern":
			state.jobs.dye="open"
			note("Tavi needs the heron pattern from the rain court.")
		"check":
			state.jobs.survey="open"
			note("Ivo needs a reading from the wind engine.")
		"dye","survey":
			state.jobs[action]="done"
			cast[speaker].trust+=2
			state.coin+=4
			note("Tavi dyed the market canvas. Earned four crowns." if action=="dye" else "Ivo signed the survey. Earned four crowns.")
			update_world()
		"duel":
			screen="duel"
			round_no=0
			hits=0
			duel_time=0
			parry=false
		"flight": skills.start_course()
		"fly":
			indoors=false
			hero.position=land.point(land.tower)+Vector3.UP*17.7
			vy=2.
			grounded=false
			update_world()
			notify_user("Hold Space and glide toward the next hill.")
		"leave":
			indoors=false
			hero.position=outside
			update_world()
		"rest","dusk":
			state.hp=max_hp()
			state.energy=100.
			var to=7 if action=="rest" else 18
			var hrs=fposmod(to-fmod(state.time,24.),24.)
			for tick in int(hrs*18):
				state.time+=1./18
				update_people(.4)
			state.time=round(state.time)
			notify_user("Morning light filters through the canvas." if to==7 else "The sun drops behind the stacks.")
	save_game()
func spar(dt):
	duel_time+=dt
	var phase=fmod(duel_time,2.35)
	blade.rotation.z=-1.9+2.7*smoothstep(.89,1.4,phase)-1.1*smoothstep(1.4,2.,phase)
	people[1].rotation.x=-.33*sin(phase*PI/2.35)
	body.rotation.z=lerpf(body.rotation.z,.22 if parry else 0.,.24)
	arms[1].rotation.x=2. if parry else .37
	if duel_time>=(round_no+1)*2.35:
		round_no+=1
		parry=false
		if round_no==3:
			blade.rotation.z=-.37
			screen="play"
			if hits>=2:
				state.jobs.duel=true
				cast[1].trust+=2
				note("Oren salutes. The bond is now three crowns.")
			else: notify_user("Oren lowers the practice blade. Try again whenever you like.")
			save_game()
func make_build(item):
	if item.kind not in ["bridge","camp"]:
		assembly(item)
		return
	var holder=Node3D.new()
	land.world.add_child(holder)
	creations.append(holder)
	if item.kind=="bridge":
		land.deck(item.q.x,holder,"b86e36")
	else:
		var p=land.point(item.q)
		for i in [-1,1]:
			for j in [-1,1]: land.part("cyl",p+Vector3(i*1.48,.85,j*1.28),Vector3(.126,3.45,.126),"814629")
			land.part("box",p+Vector3(i*.85,2.69,0),Vector3(2,.12,3.32),"405380",Vector3(0,item.angle,-i*.37))
		land.part("box",p+Vector3(0,.13,0),Vector3(3.35,.23,3),"b97947")
		land.ball(p+Vector3(0,.29,-.52),Vector3(2,.25,1),"e4ad55")
		land.flush(holder)
var snap_build=false
var platform_y=0.
func foundation(q):
	if snap_build: return platform_y+lift_height
	return land.height(q.x,q.y)+lift_height
func build_site():
	var q=who(hero.position)+Vector2(-sin(yaw),-cos(yaw))*3.9
	if edit=="bridge":
		q=who(hero.position)
		q.y=land.river(q.x)
	elif snap_build and edit!="camp":
		q=q.snapped(Vector2(4,4))
	return q
func legal(q):
	if edit=="bridge":
		var d=abs(hero.position.z-q.y)
		if d>6 or d<2.5 or abs(q.x)>36 or abs(q.x-land.bridge)<3.8: return false
		for x in crossings():
			if abs(x-q.x)<3.7: return false
	else:
		if not snap_build and edit not in ["deck","ramp"] and (land.height(q.x,q.y)<.2 or (abs(q.y-land.river(q.x))<6 and abs(q.x)<40)): return false
		if land.outposts.has(land.grid(q)):
			for home in land.outposts[land.grid(q)][2]:
				if q.distance_to(home)<5.: return false
		for o in land.obstacles:
			if q.distance_to(Vector2(o.x,o.z))<o.y+2: return false
		for b in state.builds:
			if q.distance_to(b.q)>=(3.7 if edit=="camp" else 1.6): continue
			if abs(land.height(b.q.x,b.q.y)+b.get("rise",0.)-foundation(q))>.82: continue
			if (edit=="roof")!=(b.kind=="roof"): continue
			if edit in ["wall","window","doorway"] or b.kind in ["wall","window","doorway"]:
				if edit not in ["wall","window","doorway"] or b.kind not in ["wall","window","doorway"]: continue
				if absf(angle_difference(turn,b.angle))>.2: continue
			return false
	return true
func build():
	if indoors or aboard: return
	var q=build_site()
	var cost=price_of_plan()
	if edit in ["beacon","spire"] and not state.workshop and not state.blueprints.has(edit): notify_user("Visit a caravan to learn this design.")
	elif not legal(q): notify_user("Move to clear ground or a clear riverbank.")
	elif state.wood<cost: notify_user("Gather more timber or buy it from Sela.")
	else:
		state.wood-=cost
		var item={"kind":edit,"q":q,"angle":turn,"rise":0. if edit in ["camp","bridge"] else foundation(q)-land.height(q.x,q.y),"paid":cost}
		state.builds.append(item)
		if cost and not state.shares.has(q):
			state.shares[q]=true
			advance(9)
		make_build(item)
		sounds.cue("build")
		if edit=="bridge" and state.route=="": resolve("bridge",q.x)
		else: note("Placed "+edit+".")
		if not state.workshop or edit=="bridge": edit=""
		preview.visible=false
		save_game()
var sneaking=false
var swim=0.
var wet=false
var preview_mesh
var ripple
var is_live=false
var free_look=false
var prefer_visible=false
var in_window=true
var prev_absolute=Vector2.INF
var looking=false
var right_guard=false
var motions=0
var previous_mode=-1
func look_on():
	prefer_visible=false
	if screen!="play" or not get_window().has_focus(): return
	free_look=false
	looking=true
	mask_pointer()
	motions=0
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	metric("capture requested mode=%d focus=%s"%[DisplayServer.mouse_get_mode(),get_window().has_focus()])
	print("Look requested ",DisplayServer.get_name()," focused=",get_window().has_focus()," mode=",DisplayServer.mouse_get_mode())

func free_cursor():
	free_look=false
	prev_absolute=Vector2.INF
	right_guard=false
	if looking: metric("explicit release or UI/focus change, focused=%s session_events=%d"%[get_window().has_focus(),motions])
	if looking: print("Look released focused=",get_window().has_focus()," motions=",motions)
	looking=false
	if cursor_blank and DisplayServer.get_name()!="headless": Input.set_custom_mouse_cursor(null)
	if Input.mouse_mode!=Input.MOUSE_MODE_VISIBLE: Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
func _input(e):
	if loading: return
	if mobile and mobile.feed(e):
		get_viewport().set_input_as_handled()
		return
	if screen=="console":
		console.feed(e)
		return
	if screen=="map" and hud.atlas_input(e): return
	if screen=="recipes" and e is InputEventMouseButton and e.pressed and e.button_index==1:
		recipes.click(e.position)
		return
	if e is InputEventMouseMotion and screen=="play" and (looking or (e.button_mask & 2)!=0):
		motions+=1
		counts+=1
		total_motion+=e.relative.length()
		if motions==1 or motions==20: print("Camera motion ",motions," mode=",DisplayServer.mouse_get_mode())
		camera_change+=abs(e.relative.x*.0039)+abs(e.relative.y*.0037)
		yaw-=e.relative.x*.0039
		pitch=clampf(pitch+e.relative.y*.0037,-.18,1.23)
	if e is InputEventMouseButton and not e.pressed and e.button_index==2: right_guard=false
	if e is InputEventMouseButton and e.pressed:
		if screen=="play":
			if e.button_index==1:
				if not looking and not free_look and not prefer_visible: look_on()
				elif not edit: battle.attack()
			if e.button_index==2 and looking: right_guard=true
			if e.button_index==3 and not edit: battle.evade()
			if e.button_index==2 and not looking: motions=0
			if e.button_index==4: zoom=max(3,zoom-.6)
			if e.button_index==5: zoom=min(11,zoom+.6)
		elif e.button_index==1: hud.clicked(e.position)
	if e is InputEventKey and e.pressed and not e.echo: handle(e.keycode)
func handle(k):
	hud.queue_redraw()
	if k==KEY_ESCAPE:
		if seating and screen=="play": seating.stand()
		prefer_visible=false
		if screen=="duel": blade.rotation.z=-.37
		needs_capture=false
		free_cursor()
		if screen=="seed": return
		edit=""
		preview.visible=false
		screen="play"
		return
	if k==KEY_H and screen in ["play","help","map"]:
		screen="play" if screen=="help" else "help"
		free_cursor()
		return
	if screen=="seed":
		if k==KEY_ENTER or k==KEY_KP_ENTER: begin()
		if k==KEY_Q: get_tree().quit()
		if k==KEY_BACKSPACE:
			seed_text=seed_text.left(-1)
			seed_again=true
		if k==KEY_N:
			seed_text=str(randi_range(1,999999))
			seed_again=false
		if k>=KEY_0 and k<=KEY_9:
			if not seed_again: seed_text=""
			seed_again=true
			if seed_text.length()<6: seed_text+=str(k-KEY_0)
		return
	if screen=="play" and k==KEY_SLASH:
		console.open()
		return
	if screen=="play" and k==KEY_P and not edit:
		hud.region=clampi(land.sector(land.grid(who(hero.position))),0,4)
		screen="wildlife"
		free_cursor()
		return
	if screen=="wildlife":
		if k==KEY_P: screen="play"
		if k==KEY_LEFT: hud.region=posmod(hud.region-1,5)
		if k==KEY_RIGHT: hud.region=posmod(hud.region+1,5)
		return
	if screen=="scrolls":
		market_book.handle(k)
		return
	if k==KEY_O and screen in ["inventory","craft","play","trade","recipes"]:
		market_book.open()
		return
	if screen=="trade":
		if k>=KEY_1 and k<=KEY_9: barter(k-KEY_1)
		return
	if screen=="inventory":
		if k==KEY_I: screen="play"
		if k==KEY_K or k==KEY_1: screen="craft"
		if k==KEY_F: eat()
		return
	if screen=="recipes":
		if k==KEY_K or k==KEY_6: screen="craft"
		if k>=KEY_1 and k<=KEY_5: recipes.make(k-KEY_1)
		return
	if screen=="craft":
		if k==KEY_6: screen="recipes"
		if k==KEY_K: screen="play"
		if k>=KEY_1 and k<=KEY_3: craft(k-KEY_1)

		if k==KEY_4:
			state.style=(state.style+1)%3
			state.hp=minf(max_hp(),state.hp)
			save_game()
		if k==KEY_5:
			state.cloth_color=(state.cloth_color+1)%5
			dye_cape()
			save_game()
		if k==KEY_I: screen="play"
		return
	if screen=="duel":
		if k==KEY_SPACE and not parry:
			parry=true
			if abs(fmod(duel_time,2.35)-1.31)<.33:
				hits+=1
				notify_user("Deflected")
			else: notify_user("Off beat")
		return
	if screen=="talk":
		if k>=KEY_1 and k<KEY_1+options.size(): choose(options[k-KEY_1][0])
		if k==KEY_E: screen="play"
		return
	if k==KEY_J and screen=="play" and state.tools.has(4):
		state.lamp=not state.get("lamp",true)
		notify_user("Lantern ready at night" if state.lamp else "Lantern off")
		return
	if k==KEY_M or k==KEY_J:
		screen="map" if screen=="play" else "play"
		if screen=="map": hud.center_map()
		free_cursor()
		return
	if screen!="play": return
	if seating.active:
		if k in [KEY_E,KEY_SPACE,KEY_W,KEY_A,KEY_S,KEY_D]:
			seating.stand()
			return
		if k==KEY_R: seating.stand()
		if k>=KEY_1 and k<=KEY_6: return
		if k in [KEY_Z,KEY_C,KEY_X,KEY_CTRL,KEY_B,KEY_BRACKETLEFT,KEY_BRACKETRIGHT]: return
	if k>=KEY_1 and k<=KEY_6 and not indoors and not aboard and not climbing and not edit:
		skills.key(k)
		return
	if skills.mounted and k in [KEY_R,KEY_E,KEY_Z,KEY_C,KEY_B,KEY_X,KEY_CTRL,KEY_ALT]: skills.dismount()
	match k:
		KEY_ALT:
			sneaking=not sneaking
			notify_user("Sneaking   ·   Animals notice you at closer range" if sneaking else "Walking")
		KEY_Y:
			if wet: diving=not diving
		KEY_Z: battle.attack()
		KEY_X,KEY_CTRL: battle.evade()
		KEY_I: screen="inventory"
		KEY_K: screen="craft"
		KEY_F: eat()
		KEY_SPACE:
			if climbing:
				climbing=[]
				grounded=true
			if grounded and not wet:
				vy=9.8 if state.gear.has(0) else 8.8
				grounded=false
		KEY_E:
			if edit: build()
			else: interact()
		KEY_V:
			var enable=not free_look
			free_cursor()
			free_look=enable
			prefer_visible=enable
			metric("unlocked pointer look="+str(free_look))
			notify_user("Free look   ·   Move to screen edges to turn" if enable else "Pointer released")
		KEY_L:
			if looking and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED: free_cursor()
			else: look_on()
		KEY_C:
			if not indoors and not aboard and not edit:
				climbing=close_tree()
				if climbing.is_empty(): notify_user("Stand close to a tree trunk to climb.")
		KEY_R:
			climbing=[] 
			aboard=false
			indoors=false
			hero.position=land.point(land.start)
			motion=Vector3.ZERO
			yaw=0
			pitch=.255
			vy=0
			zoom=7.8
			update_world()
		KEY_T:
			if edit: turn+=PI*.25
		KEY_PAGEUP:
			if edit not in ["","bridge","camp"]: lift_height=minf(lift_height+.5,8.)
		KEY_PAGEDOWN:
			if edit not in ["","bridge","camp"]: lift_height=maxf(lift_height-.5,0.)
		KEY_U: undo()
		KEY_G:
			state.workshop=not state.workshop
			notify_user("Free building "+("enabled" if state.workshop else "disabled"))
			save_game()
		KEY_P:
			if edit:
				snap_build=not snap_build
				platform_y=snappedf(hero.position.y,.5)
				lift_height=0.
				notify_user("Level grid  ·  4 m" if snap_build else "Free placement")
		KEY_B,KEY_BRACKETLEFT,KEY_BRACKETRIGHT:
			if not indoors and not aboard:
				if not edit:
					turn=snappedf(yaw,PI*.25)
					lift_height=0.
					platform_y=snappedf(hero.position.y,.5)
				if k==KEY_BRACKETLEFT: edit=PLANS[posmod(PLANS.find(edit)-1 if edit else -1,PLANS.size())]
				elif k==KEY_B and edit==PLANS[-1]: edit=""
				else: edit=PLANS[(PLANS.find(edit)+1)%PLANS.size()]
		KEY_F7:
			state.muted=not state.get("muted",false)
			AudioServer.set_bus_mute(0,state.muted)
			notify_user("Sound off" if state.muted else "Sound on")
		KEY_F8:
			profile_ready=true
			quality((profile_id+1)%4)
			notify_user(["High  ·  100%","Balanced  ·  85%","Performance  ·  72%","Low  ·  55%"][profile_id])
		KEY_F5:
			if save_game(): notify_user("Journey saved locally.")
			elif not autosave: notify_user(recovery)
		KEY_F2:
			save_game()
			free_cursor()
			screen="seed"
			seed_fresh=false
			seed_again=false
			seed_text=str(land.map_seed)
	if screen!="play": free_cursor()
func begin():
	var id=clampi(int(seed_text),1,999999)
	if id!=land.map_seed:
		get_tree().set_meta("next_seed",id)
		loading=true
		get_tree().call_deferred("reload_current_scene")
		return
	screen="play"
	notify_user(recovery if recovery else ("Drag to look    ·    Hold Jump to glide    ·    Menu for actions" if mobile else "H   Guide     ·     V   Visible pointer     ·     M   Atlas"))
	save_game()
func _process(dt):
	if screen!="play" and villages.active:
		for local in villages.people:
			if is_instance_valid(local.label): local.label.hide()
	if screen=="pause":
		hud.queue_redraw()
		return
	clock+=dt
	sounds.tick(self,dt)
	observe(dt)
	measure(dt)
	for gear in land.gears: gear.rotation.z=clock*signf(gear.position.x)+(.26 if gear.position.x>0 else 0.)
	land.stream_land(who(outside if indoors else hero.position))
	if not indoors: land.grass_ring(who(hero.position))
	land.sails.rotation.z+=dt*.47
	if screen=="play":

		if prefer_visible and get_window().has_focus(): free_look=true
		if free_look and not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and in_window and get_window().has_focus():
			absolute_look(get_viewport().get_mouse_position(),dt)
		if previous_mode!=DisplayServer.mouse_get_mode():
			previous_mode=DisplayServer.mouse_get_mode()
			print("Pointer mode ",previous_mode," focused=",get_window().has_focus())
		if looking and not get_window().has_focus(): free_cursor()
		state.time+=dt/29.
		calendar.update()
		if seating.active: seating.pose(dt)
		elif climbing: ascend(dt)
		elif aboard: sail(dt)
		else: move_player(dt)
		update_people(dt)
		var previous_hp=state.hp
		seating.sync()
		villages.tick(minf(dt,.08))
		seating.tick()
		market_book.tick()
		if breeze: breeze.tick(dt)
		sustain(dt)
		battle.tick(minf(dt,.07))
		if state.hp<previous_hp:
			seating.stand()
			skills.dismount()
		skills.tick(minf(dt,.07))
		bounce(dt)
		dive_view()
		target=nearest()
		preview.visible=edit!=""
		if edit:
			var q=build_site()
			preview.position=Vector3(q.x,1.17,q.y) if edit=="bridge" else land.point(q)+Vector3.UP*.32
			if edit not in ["bridge","camp"]: preview.position.y=foundation(q)+.2
			preview.rotation.y=turn if edit not in ["camp","bridge"] else 0.
			preview_mesh.scale=Vector3(2.65,.13,9.6) if edit=="bridge" else Vector3(3.25,.25,3)
			preview_mesh.position=Vector3.ZERO
			if edit in ["wall","window","doorway"]:
				preview_mesh.scale=Vector3(4,3,.19)
				preview_mesh.position=Vector3(0,1.5,-1.9)
			elif edit=="roof":
				preview_mesh.scale=Vector3(4.4,.65,4.4)
				preview_mesh.position.y=3.5
			elif edit in ["deck","ramp"]: preview_mesh.scale=Vector3(4,.24,4)
			preview_mesh.mesh.material.albedo_color=Color("67eccb99") if legal(q) else Color("ef674399")
		if clock-last_save>10: save_game()
		var hour=int(state.time)
		if last_hour!=hour:
			last_hour=hour
			for j in state.cut.keys():
				if int(state.time/24)>state.cut[j]: state.cut.erase(j)
			update_world()
		calendar.light()
		if weather: weather.tick(dt)
	elif screen=="duel": spar(dt)
	hud.queue_redraw()
var skiff=Node3D.new()
var aboard=false
func launch_boat():
	land.world.add_child(skiff)
	for j in range(-8,9):
		var t=j/8.
		var w=1.39-.94*t*t
		land.part("box",Vector3(0,.11+t*t*.27,j*.22),Vector3(w,.19,.25),"bd713f")
		for i in [-1,1]:
			land.part("box",Vector3(i*w*.49,.29+t*t*.26,j*.22),Vector3(.11,.41,.27),"632e27",Vector3(0,-i*t*.46,i*-.3))
	for i in [-1,1]: land.part("box",Vector3(0,.49,.72*i),Vector3(1.44,.1,.32),"d39b4f")
	land.flush(skiff)
	var x=land.bridge+5.
	if not state.has("boat"): state.boat=Vector2(x,land.river(x))
	aboard=state.get("aboard",false)
	skiff.position=Vector3(state.boat.x,0,state.boat.y)
func sail(dt):
	yaw+=(key(KEY_A)-key(KEY_D)+key(KEY_LEFT)-key(KEY_RIGHT))*dt*1.69
	var dir=Vector3(-sin(yaw),0,-cos(yaw))
	motion=motion.lerp(dir*(key(KEY_W)-key(KEY_S))*(13. if state.tools.has(1) else 9.),1.-exp(-dt*3.5))
	var p=skiff.position+motion*dt
	if land.height(p.x,p.z)<-.12:
		skiff.position=p
	skiff.rotation.y=yaw
	skiff.rotation.z=sin(clock*2)*.052
	skiff.position.y=.06*sin(clock*3)
	state.boat=who(skiff.position)
	hero.position=skiff.position+Vector3.UP*.24
	body.rotation=Vector3(0,yaw,0)
	body.position=Vector3.ZERO
	shadow.hide()
	ripple.hide()
	wing.hide()
	cam.position=hero.position-dir*8+Vector3.UP*4.6
	cam.look_at(hero.position+Vector3.UP)

var climbing=[]
func close_tree():
	var candidates=land.trees.duplicate()
	candidates.append_array(land.wild_trees.get(land.grid(who(hero.position)),[]))
	var best=2.9
	var result=[]
	for t in candidates:
		var distance=who(t[0]).distance_to(who(hero.position))
		if distance<best:
			result=t
			best=distance
	return result
func ascend(dt):
	var t=climbing
	var p=t[0]
	var h=t[1]
	var outer=p+Vector3(1.05,h*.37+.35,0)
	if t.size()==2 and land.grid(who(p))!=Vector2i.ZERO and not land.trees.has(t): outer=p+Vector3(1,h*.51+.29,0)
	var goal=Vector3(p.x+.46,outer.y+.32,p.z)
	hero.position=hero.position.move_toward(goal,dt*(5.5 if state.gear.has(4) else 3.72))
	body.rotation.y=PI/2
	body.rotation.x=-.12
	for i in 2:
		arms[i].rotation.x=2.2+sin(clock*8+PI*i)*.61
		feet[i].rotation.x=.4+sin(clock*8+PI*i)*.57
	cam.position=hero.position+Vector3(0,2,6).rotated(Vector3.UP,yaw)
	cam.look_at(hero.position+Vector3.UP)
	if hero.position.distance_to(goal)<.02:
		hero.position=outer+Vector3.UP*.11
		climbing=[]
		grounded=false
		vy=0
		motion=Vector3.ZERO
		notify_user("Space to jump   ·   Hold to glide")

var battle
var tired=false
var pantry
var current_home=0
var trade_mode=0
func restore_pack():
	zoom=state.get("zoom",7.8)
	var defaults={"patterns":{},"gear":{},"sigils":{},"pin":{},"outpost_trust":{},"blueprints":{},"cargo":{},"remote":false,"mill":false,"workshop":false,"harvest":{},"style":0,"cloth_color":0,"hp":100.,"energy":100.,"ore":0,"food":3,"power":0,"mail":0,"rank":1,"xp":0,"taken":{},"rumours":{},"defeated":{},"visited":{},"mined":{},"home":0,"crafted":0,"shares":{}}
	for entry in defaults:
		if not state.has(entry): state[entry]=defaults[entry]
	current_home=state.home
	for n in cast:
		if not n.has("heard"): n.heard={}
	dye_cape()
	pantry=Node3D.new()
	land.inside.add_child(pantry)
	for j in 5:
		shape(pantry,Vector3(1.97+j*.142,1.435,-.614),Vector3(.185,.165,.29),"e98a31")
	pantry.visible=not state.taken.has(current_home)
func strike_bonus():
	return 8 if state.relics.has(0) else 0
func max_hp():
	return 90.+(40 if state.get("relics",{}).has(1) else 0)+(30 if state.get("tools",{}).has(11) else 0)+state.rank*10+state.mail*15+(25 if state.style==1 else 0)
func advance(xp):
	state.xp+=xp
	while state.xp>=state.rank*20:
		state.xp-=state.rank*20
		state.rank+=1
		state.hp=max_hp()
		notify_user("Trail rank %d   ·   Health and strength increased"%state.rank)
func eat():
	if state.food<=0: notify_user("No provisions left. Buy bread or forage in the hills.")
	else:
		state.food-=1
		state.hp=minf(max_hp(),state.hp+(60 if state.tools.has(5) else 38))
		state.energy=100.
		notify_user("A warm loaf restores health and breath.")
func take_food():
	if state.taken.has(current_home): return
	state.food+=2
	pantry.hide()
	state.taken[current_home]=true
	var owner=current_home%5
	var known=cast[owner].trust>=2
	var seen=[]
	for n in cast:
		if n.at.distance_to(land.doors[current_home])<7.5:
			seen.append(NAMES[n.id])
			if not known: theft_news(n,current_home,"witness")
	if known: note(NAMES[owner]+" left two loaves for you.")
	elif seen: note(", ".join(seen)+" saw you take bread. Trust fell.")
	else: note("You pocket two loaves. Nobody was nearby.")
func theft_news(n,home,source):
	if n.heard.has(home): return
	n.heard[home]=source
	n.trust-=2 if n.id==home%5 else 1
func barter(i):
	market_book.order(i)
func craft(index):
	var wood=[2,1,1][index]
	var ore=[1+state.power,2+state.mail,0][index]
	if state.wood<wood or state.ore<ore:
		notify_user("More materials needed.")
		return
	state.wood-=wood
	state.ore-=ore
	if index==0: state.power+=1
	elif index==1:
		state.mail+=1
		state.hp=minf(state.hp+15,max_hp())
	else: state.food+=1
	state.crafted+=1
	advance(6)
	notify_user(["Blade improved and equipped.","Armor reinforced and equipped.","Baked a forager’s loaf."][index])
	save_game()
func sustain(dt):
	var sprint=key(KEY_SHIFT) and motion.length()>4 and not aboard
	if sprint and not tired: state.energy=maxf(0.,state.energy-dt*(4.095 if state.tools.has(0) else 6.3))
	else: state.energy=minf(100.,state.energy+dt*(16.5 if state.tools.has(9) else 11.))
	if state.energy<1: tired=true
	if state.energy>34: tired=false
	if not indoors and not aboard and not wet and grounded:
		var k=land.grid(who(hero.position))
		if k!=Vector2i.ZERO and who(hero.position).distance_to(Vector2(k)*110)<8 and not state.visited.has(k):
			state.visited[k]=true
			state.coin+=3
			advance(12)
			var region=land.sector(k)
			if not state.patterns.has(region):
				state.patterns[region]=true
				note(land.site_name(k)+"   ·   "+recipes.TITLES[region]+" pattern   ·   K then 6")
			else: note(land.site_name(k)+"   ·   Survey earned 3 crowns")
			save_game()

func dye_cape():
	cloth.set_shader_parameter("cape_color",Color(["16818b","a02d37","395197","81458a","246743"][state.cloth_color]))

const PLANS=["bridge","camp","deck","ramp","spring","arch","garden","hearth","beacon","spire","wall","doorway","window","roof"]
const COST=[4,2,1,1,2,2,1,2,3,4,1,1,1,2]
var turn=0.
var lift_height=0.
var creations=[]
var launch_cd=0.
func price_of_plan():
	return 0 if state.workshop else maxi(1,COST[PLANS.find(edit)]-int(state.tools.has(6)))
func assembly(b):
	var holder=Node3D.new()
	land.world.add_child(holder)
	holder.position=land.point(b.q)+Vector3.UP*b.get("rise",0.)
	holder.rotation.y=b.angle
	creations.append(holder)
	match b.kind:
		"wall","window","doorway":
			for side in [-1,1]:
				land.part("box",Vector3(side*1.9,1.58,-1.9),Vector3(.21,3.26,.24),"74442e")
			for j in 11:
				var gap=(b.kind=="doorway" and j<9) or (b.kind=="window" and j in [4,5,6,7,8])
				for side in [-1,1]:
					land.part("box",Vector3(side*(1.39 if gap else .94),.18+j*.28,-1.9),Vector3(.98 if gap else 1.88,.279,.14),"ffd99b" if j%2 else "eec183")
			for y in [.31,2.72,3.12]:
				if b.kind!="doorway" or y>1: land.part("box",Vector3(0,y,-1.9),Vector3(4,.16,.22),"945136")
			if b.kind=="window": land.part("box",Vector3(0,1.19,-1.9),Vector3(2.21,.12,.48),"76442d")
		"roof":
			for side in [-1,1]:
				for j in 8:
					land.part("box",Vector3(side*(.14+.28*j),4.16-.135*j,0),Vector3(.36,.15,4.46),"b24529" if j%2 else "d46232",Vector3(0,0,-side*.45))
			land.part("box",Vector3(0,4.28,0),Vector3(.31,.26,4.6),"83382f")
		"beacon","spire":
			land.part("wall",Vector3.UP*3.1,Vector3(.65,7.,.65),"87331e")
			preload("res://Banners.gd").mount(holder,Vector3.UP*6.5,1,3 if b.kind=="spire" else 0,true)
			if b.kind=="spire":
				land.part("cyl",Vector3.UP*.18,Vector3(3,.4,3),"409487")
		"deck","ramp":
			for i in 14:
				var t=i/13.
				var h=(1.-t)*1.85 if b.kind=="ramp" else 0.
				land.part("box",Vector3(0,h+.15,t*3.77-1.885),Vector3(3.91,.21,.31),"b57540" if i%2 else "c58551",Vector3(.43 if b.kind=="ramp" else 0.,0,0))
			for i in [-1,1]:
				for j in [-1,1]:
					var h=1.81 if b.kind=="ramp" and j<0 else 0.
					land.part("cyl",Vector3(i*1.71,h-1.89,j*1.71),Vector3(.24,3.96,.24),"593c2d")
		"spring":
			for i in 4:
				land.part("cyl",Vector3.UP*(.09+i*.096),Vector3(2.2-i*.14,.13,2.2-i*.14),"2f6665" if i%2 else "ffaf33")
			for j in 3:
				for side in [-1,1]:
					land.part("box",Vector3(side*.21,.471,j*.34-.31),Vector3(.52,.043,.09),"fff0b7",Vector3(0,-side*.55,0))
		"arch":
			for i in [-1,1]:
				land.part("wall",Vector3(i*1.63,1.5,0),Vector3(.56,4.9,.56),"903725")
				for j in [0,3,3.71]:
					land.part("cyl",Vector3(i*1.63,j,0),Vector3(.64,.19,.64),"f1ad54")
			for j in 12:
				var x=(j-5.5)*.43
				land.part("box",Vector3(x,3.96+.071*x*x,0),Vector3(.48,.24,1.4),"374758",Vector3(0,0,.14*x))
		"garden":
			for i in 4:
				var a=i*PI/2
				land.part("box",Vector3(sin(a)*1.22,.14,cos(a)*1.22),Vector3(2.59,.42,.16),"be7640",Vector3(0,a,0))
			land.part("box",Vector3.UP*.12,Vector3(2.4,.31,2.4),"5f3d2e")
			for i in 48:
				var p=Vector3(land.r(-1,1),.46,land.r(-1,1))
				land.ball(p,Vector3(.47,.59,.42),"598130")
				land.ball(p+Vector3.UP*.23,Vector3(.28,.25,.26),land.pick(["ed4825","ffc439","ddac82"]))
		"hearth":
			for i in 12:
				land.ball(Vector3(sin(i*PI/6),0,cos(i*PI/6)),Vector3(.68,.59,.75),"615657")
			for i in 11:
				land.ball(Vector3(sin(i*2.4)*.36,.4,cos(i*2.4)*.33),Vector3(.42,land.r(.83,1.71),.4),"ff9a27" if i%2 else "f15117")
			var light=OmniLight3D.new()
			holder.add_child(light)
			light.position.y=1.5
			light.light_color=Color("ff9841")
			light.light_energy=3.6
			light.omni_range=10
	land.flush(holder)
func undo():
	if not state.builds: return
	if indoors: return
	var idx=state.builds.size()-1
	while idx>=0:
		var item=state.builds[idx]
		if item.q.distance_to(who(hero.position))<=12 and not (item.kind=="bridge" and state.route=="bridge" and state.span==item.q.x): break
		idx-=1
	if idx<0:
		notify_user("No removable build within 12 m.")
		return
	var b=state.builds[idx]
	state.wood+=b.get("paid",0)
	state.builds.remove_at(idx)
	creations.pop_at(idx).queue_free()
	notify_user("Last build reclaimed.")
	save_game()
func bounce(dt):
	launch_cd=maxf(0,launch_cd-dt)
	if indoors or aboard or launch_cd>0: return
	for b in state.builds:
		if b.kind not in ["spring","spire"] or b.q.distance_to(who(hero.position))>1: continue
		if abs(land.height(b.q.x,b.q.y)+b.get("rise",0.)+.47-hero.position.y)<.51:
			grounded=false
			vy=(33 if b.kind=="spire" else 21)+(5 if state.tools.has(10) else 0)
			launch_cd=1.42
			notify_user("Hold Space to open your glider.")

var diving=false
var submerged=false
var cursor_blank
func mask_pointer():
	if not cursor_blank:
		var icon=Image.create(16,16,false,Image.FORMAT_RGBA8)
		icon.fill(Color(0,0,0,0))
		cursor_blank=ImageTexture.create_from_image(icon)
	if DisplayServer.get_name()!="headless": Input.set_custom_mouse_cursor(cursor_blank)
func dive_view():
	var under=wet and hero.position.y< -1.58 and not aboard and not indoors
	if under!=submerged:
		submerged=under
		land.env.fog_density=.087 if submerged else .0045
		land.env.fog_light_color=Color("187b8e" if submerged else "afbed7")
		land.env.fog_sky_affect=1. if submerged else .13
	if submerged:
		cam.position=hero.position+Vector3(0,1.17,3.4).rotated(Vector3.UP,yaw)
		cam.position.y=minf(-.28,cam.position.y)
		cam.look_at(hero.position+Vector3.UP*.77)

var needs_capture=false
var local_session=false
var audit
var sample_time=0.
var counts=0
var total_motion=0.
var delivered=0
var nz=0
var camera_change=0.
var sampled=Vector2.ZERO
var absolute_distance=0.
func count_native(e):
	if not get_window().has_focus(): return
	if e is InputEventMouseMotion:
		delivered+=1
		if e.relative.length()>.001: nz+=1
func metric(text):
	if not audit: return
	audit.store_line("%d  "%Time.get_ticks_msec()+str(text))
	audit.flush()
func observe(dt):
	if not local_session: return
	if needs_capture and get_window().has_focus() and screen=="play" and clock>.6:
		needs_capture=false
		look_on()
	if get_window().has_focus() and screen=="play":
		var pointer=get_viewport().get_mouse_position()
		if get_viewport().get_visible_rect().has_point(pointer):
			if sampled!=Vector2.ZERO: absolute_distance+=sampled.distance_to(pointer)
			sampled=pointer
	sample_time+=dt
	if sample_time>=3.:
		metric("fps=%d  focus=%s  mode=%d  motion=%d  relative_length=%.1f  viewport=%s"%[Engine.get_frames_per_second(),get_window().has_focus(),DisplayServer.mouse_get_mode(),counts,total_motion,get_window().size])
		if delivered>0 or looking or free_look:
			metric("window_motion=%d nonzero=%d rotation_input=%.3f absolute_travel=%.1f screen=%s"%[delivered,nz,camera_change,absolute_distance,screen])
		sample_time=0.
		delivered=0
		nz=0
		camera_change=0.
		absolute_distance=0.
		counts=0
		total_motion=0.
		if FileAccess.file_exists("user://update.request"):
			DirAccess.remove_absolute(ProjectSettings.globalize_path("user://update.request"))
			save_game()
			get_tree().quit()

func absolute_look(pt,dt):
	var area=get_viewport().get_visible_rect()
	if not area.has_point(pt):
		prev_absolute=Vector2.INF
		return
	if prev_absolute==Vector2.INF:
		prev_absolute=pt
		return
	var change=pt-prev_absolute
	var edge=clampf((pt.x/area.size.x-.5)*2.,-1,1)
	var turn_by=signf(edge)*smoothstep(.8,.988,absf(edge))*2.45*dt
	yaw-=turn_by
	
	prev_absolute=pt
	camera_change+=absf(turn_by)+absf(change.y*.004)
	if change.length()>.01: counts+=1
	total_motion+=change.length()

var profile_id=0
var profile_elapsed=0.
var profile_ready=false
var profile_frames=[]
var last_frame=0
func quality(index):
	profile_id=index
	var viewport=get_viewport()
	viewport.msaa_3d=Viewport.MSAA_2X if index==0 else Viewport.MSAA_DISABLED
	viewport.scaling_3d_scale=[1.,.85,.72,.55][index]
	viewport.mesh_lod_threshold=[1.,2.7,4.2,5.][index]
	land.sun.shadow_enabled=index<2
	land.sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if index==0 else DirectionalLight3D.SHADOW_ORTHOGONAL
	land.sun.directional_shadow_max_distance=65 if index==0 else 24
	RenderingServer.directional_shadow_atlas_set_size(2048 if index==0 else 1024,true)
	land.detail(mini(2,index))
	cam.far=470
	for person_node in people:
		for item in person_node.get_children():
			if item is MeshInstance3D: item.visibility_range_end=48
	metric("profile=%d scale=%.2f viewport=%s"%( [index,viewport.scaling_3d_scale,viewport.size] ))
func measure(dt):
	if not local_session:return
	var t=Time.get_ticks_usec()
	if last_frame>0: profile_frames.append((t-last_frame)*.001)
	last_frame=t
	if not land.waiting.is_empty(): return
	profile_elapsed+=dt
	if profile_elapsed<3. or profile_frames.size()<10:return
	profile_frames.sort()
	var v=get_viewport()
	var frame=profile_frames[int(profile_frames.size()*.5)]
	var p90=profile_frames[int(profile_frames.size()*.9)]
	metric("benchmark profile=%d view=%s size=%s scale=%.2f median_ms=%.2f p90=%.2f tris=%d draws=%d objects=%d process_ms=%.2f physics_ms=%.2f"%[profile_id,cam.global_transform.origin.snapped(Vector3.ONE*.1),v.size,v.scaling_3d_scale,frame,p90,Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),1000*Performance.get_monitor(Performance.TIME_PROCESS),1000*Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)])
	if not profile_ready:
		if profile_id==0: quality(1)
		elif profile_id==1 and frame>19.: quality(2)
		else: profile_ready=true
	profile_elapsed=0
	profile_frames.clear()

func road_dialog(k):
	current_post=k
	var reputation=state.outpost_trust.get(k,0)
	var name=land.town_name(k)
	var text="This is "+name+". We mend travelers’ gear and send goods to other camps."
	if reputation>0: text="Back on our road, friend? Your old place by the fire is yours."
	var rows=[["roadshop","Trade at the market"],["rest","Stay here until morning"]]
	if not state.cargo:
		rows.append(["haul","Take a linen shipment to the next settlement"])
	elif state.cargo.to==k:
		rows.append(["unload","Deliver the linen   /   14 crowns and a design"])
	else:
		text+=" Your linen is bound for "+land.town_name(state.cargo.to)+"."
	if not state.blueprints.has("beacon"):
		rows.append(["learn","Learn a signal tower design   /   4 crowns"])
	ask(name+"   /   Caravans",text,rows)
var current_post=Vector2i.ZERO
func road_action(action):
	match action:
		"roadshop":
			trade_name=land.town_name(current_post)
			speaker=2
			screen="trade"
		"haul":
			var dest=Vector2i(current_post.x,current_post.y-2)
			if not land.is_post(dest) or dest==current_post:
				dest=land.closest_post(Vector2(current_post+Vector2i(3,-2))*110)
			state.cargo={"from":current_post,"to":dest}
			note("Carry linen to "+land.town_name(dest)+". Follow the gold heading.")
		"unload":
			state.outpost_trust[current_post]=state.outpost_trust.get(current_post,0)+1
			state.cargo={}
			state.coin+=14
			state.blueprints["spire"]=true
			advance(31)
			note("The courier shared a glider spire design. B opens building.")
		"learn":
			if state.coin<4: notify_user("This design costs four crowns.")
			else:
				state.coin-=4
				state.blueprints.beacon=true
				note("Signal tower learned. Find it under B.")
