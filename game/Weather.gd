extends Node3D
# One batched shower per viewport. A coarse roof map is updated in small
# slices. A separate ray above the player makes stepping inside immediate.
const LEVELS=[2450,1840,1220,860]
const SAMPLES=16
const DRY=Color("afbed7")
var g
var l
var rain=MultiMesh.new()
var shader=ShaderMaterial.new()
var roof=Image.create(SAMPLES,SAMPLES,false,Image.FORMAT_RF)
var texture
var lookup=PhysicsRayQueryParameters3D.new()
var anchor=Vector2i(-80000,-80000)
var dirty=true
var cursor=0
var refresh=0.
var previous_builds=-1
var wetness=0.
var storm=0.
var sheltered=false
var canopy=0.
var next_rumble=0.
var delay=-1.
var lightning=0.
var elapsed=0.
var rumble_count=0
var noise=RandomNumberGenerator.new()
var shower
var rumble
var wet_fog=false

func init(game):
	g=game
	l=g.land
	noise.seed=l.map_seed+9245
	shader.shader=preload("res://shower.gdshader")
	texture=ImageTexture.create_from_image(roof)
	shader.set_shader_parameter("roof_map",texture)
	var quad=QuadMesh.new()
	quad.material=shader
	rain.mesh=quad
	rain.transform_format=MultiMesh.TRANSFORM_3D
	rain.use_custom_data=true
	rain.instance_count=LEVELS[0]
	rain.custom_aabb=AABB(Vector3(-15,-15,-15),Vector3(30,32,30))
	for i in rain.instance_count:
		rain.set_instance_transform(i,Transform3D.IDENTITY)
		rain.set_instance_custom_data(i,Color(noise.randf(),noise.randf(),noise.randf(),noise.randf()))
	var node=MultiMeshInstance3D.new()
	node.multimesh=rain
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	lookup.collision_mask=1
	visible=false
	if AudioServer.get_driver_name()!="Dummy":
		shower=AudioStreamPlayer.new()
		shower.stream=preload("res://sound/rainfall.wav")
		shower.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		shower.stream.loop_end=int(shower.stream.get_length()*shower.stream.mix_rate)
		shower.volume_db=-68.
		add_child(shower)
		rumble=AudioStreamPlayer.new()
		rumble.stream=preload("res://sound/thunder.wav")
		add_child(rumble)
	elapsed=float(l.map_seed%450)
	next_rumble=elapsed+3.
func _cover(p,bottom):
	lookup.from=Vector3(p.x,bottom+24,p.y)
	lookup.to=Vector3(p.x,bottom,p.y)
	var hit=l.get_world_3d().direct_space_state.intersect_ray(lookup)
	if hit: return maxf(bottom,hit.position.y)
	return bottom

func _scan(dt):
	var q=g.who(position)
	var cell=Vector2i((q*.5).floor())-Vector2i(8,8)
	var count=g.state.builds.size()
	sheltered=_cover(q,position.y+1.58)>position.y+1.59
	canopy=move_toward(canopy,1. if sheltered else 0.,dt*8.)
	refresh-=dt
	var reset=anchor.distance_squared_to(cell)>9 or count!=previous_builds
	if reset:
		anchor=cell
		previous_builds=count
		cursor=0
		dirty=true
		roof.fill(Color(0,0,0))
		shader.set_shader_parameter("patch_min",Vector2(anchor)*2.)
	if not dirty and (refresh<=0. or anchor.distance_squared_to(cell)>1):
		refresh=1.2
		dirty=true
		cursor=0
		if anchor!=cell:
			anchor=cell
			shader.set_shader_parameter("patch_min",Vector2(anchor)*2.)
	if not dirty: return
	var limit=mini(cursor+(48 if reset else 28),SAMPLES*SAMPLES)
	for i in range(cursor,limit):
		# Start in the two central rows, then alternate towards the fringes.
		var x=i%SAMPLES
		var row=floori(i/float(SAMPLES))
		var y=8+floori(row*.5) if row%2==0 else 7-floori(row*.5)
		var point=Vector2(anchor+Vector2i(x,y))*2.+Vector2.ONE
		var surface=maxf(0.,l.height(point.x,point.y))
		var height=_cover(point,surface)
		roof.set_pixel(x,y,Color(height,0,0))
	cursor=limit
	dirty=cursor<SAMPLES*SAMPLES
	texture.update(roof)

func _atmosphere():
	# Journey applies baseline lighting before this pass.
	var light=l.sun
	var e=l.env
	var day=clampf((light.light_energy-.16)*1.9,0.,1.)
	e.sky.sky_material.set_shader_parameter("overcast",wetness*.5+storm*.38)
	if g.submerged: return
	if not visible:
		if wet_fog:
			e.fog_sky_affect=.13
			e.fog_light_color=DRY
			e.fog_density=.0045
			wet_fog=false
		return
	wet_fog=true
	var cloud=sin(position.x*.036+position.z*.017-elapsed*.39)+sin(position.z*.072-elapsed*.22)*.7
	var shade=smoothstep(-.8,.84,cloud)
	var depth=wetness*(.28+.18*shade)+.29*storm
	light.light_energy*=1.-depth
	light.light_color=light.light_color.lerp(Color("a9c3e6"),wetness*.64)
	e.ambient_light_energy*=1.-depth*.18
	e.background_energy_multiplier*=1.-depth*.19
	e.fog_sky_affect=.13+.09*wetness+.05*storm
	e.fog_light_color=DRY.lerp(Color("344465").lerp(Color("94aec2"),day),wetness)
	e.fog_density=.0045+wetness*.0055+storm*.006
	# Distant sheet lightning is a single soft light swell, never a strobe.
	var glow=sin(lightning*PI)
	e.ambient_light_energy+=glow*.068
	e.background_energy_multiplier+=glow*.074
	shader.set_shader_parameter("warm",day)

func _sound(dt):
	var damp=g.indoors or g.submerged or sheltered
	if shower:
		var target=wetness*(.077+storm*.068)*(.27 if damp else 1.)
		if target>.001:
			if not shower.playing: shower.play()
			shower.volume_db=lerpf(shower.volume_db,linear_to_db(target),1.-exp(-dt*7.))
		elif shower.playing: shower.stop()
		if rumble.playing: rumble.volume_db=-24. if damp else -11.
	lightning=maxf(0.,lightning-dt*1.05)
	if storm>.7 and elapsed>=next_rumble:
		next_rumble=elapsed+noise.randf_range(12.,24.)
		delay=noise.randf_range(.95,2.7)
		lightning=1.
	if delay>=0:
		delay-=dt
		if delay<0:
			rumble_count+=1
			if rumble and wetness>.2:
				rumble.pitch_scale=noise.randf_range(.84,1.04)
				rumble.volume_db=-24. if damp else -11.
				rumble.play()

func tick(dt):
	var mode=g.state.get("weather","clear")
	elapsed+=dt
	wetness=move_toward(wetness,1. if mode in ["rain","storm"] else 0.,dt*.48)
	storm=move_toward(storm,1. if mode=="storm" else 0.,dt*.41)
	visible=wetness>.001 and not g.indoors and not g.submerged
	sheltered=g.indoors
	if visible:
		position=g.hero.position
		_scan(dt)
		rain.visible_instance_count=int(LEVELS[g.profile_id]*(.62+.38*storm))
		shader.set_shader_parameter("storm",storm)
		shader.set_shader_parameter("wetness",wetness)
		shader.set_shader_parameter("clock",elapsed)
		shader.set_shader_parameter("canopy",canopy)
	_sound(dt)
	_atmosphere()
