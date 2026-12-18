extends Node3D
# One small, camera-local MultiMesh, with wind and leaf flutter animated on the GPU.
var g
var particles=MultiMesh.new()
var paint=ShaderMaterial.new()
var last_region=-2
var last_quality=-1
const COLORS=["ffcf56","79daa8","ef6324","eefaff","becc56","ffb049"]
const COUNTS=[164,124,88,60]

func init(game):
	g=game
	paint.shader=preload("res://drift.gdshader")
	var strip=SurfaceTool.new()
	strip.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 8:
		for pair in [Vector2(0,-1),Vector2(1,-1),Vector2(1,1),Vector2(1,1),Vector2(0,1),Vector2(0,-1)]:
			strip.set_uv(Vector2((j+pair.x)/8.,pair.y))
			strip.add_vertex(Vector3((j+pair.x)/8.,pair.y,0.))
	strip.set_material(paint)
	particles.mesh=strip.commit()
	particles.transform_format=MultiMesh.TRANSFORM_3D
	particles.use_custom_data=true
	particles.instance_count=COUNTS[0]
	particles.custom_aabb=AABB(Vector3(-22,-10,-22),Vector3(44,30,44))
	var rng=RandomNumberGenerator.new()
	rng.seed=g.land.map_seed+902
	for i in particles.instance_count:
		particles.set_instance_transform(i,Transform3D.IDENTITY)
		particles.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),1. if i%12==0 else rng.randf()*.92))
	var cloud=MultiMeshInstance3D.new()
	cloud.multimesh=particles
	cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cloud)
	position=g.hero.position
	tick(0.)

func tick(dt):
	visible=not (g.indoors or g.submerged)
	if not visible: return
	var point=g.hero.position
	position.x=point.x
	position.z=point.z
	position.y=point.y if absf(point.y-position.y)>7. else lerpf(position.y,point.y,1.-exp(-dt*2.))
	var k=g.land.grid(g.who(point))
	var region=5 if k==Vector2i.ZERO else g.land.sector(k)
	if last_region!=region:
		last_region=region
		paint.set_shader_parameter("tint",Color(COLORS[region]))
		paint.set_shader_parameter("snow",region==3)
	if last_quality!=g.profile_id:
		last_quality=g.profile_id
		particles.visible_instance_count=COUNTS[last_quality]
