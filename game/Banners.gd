extends RefCounted
# The brass bindings, walnut spar and flexible textile share a draw call.
const DYES=["b23e22","116575","8d2444","304883","19553e"]
const BRASS=Color("ffbf54")
const WOOD=Color("633629")
const COLS=12
const ROWS=18
static var pattern:ArrayMesh
static var materials={}

static func mount(parent,position:Vector3,side:int,kind:int,small:bool=false):
	if pattern==null: pattern=loom()
	kind=posmod(kind,5)
	if not materials.has(kind):
		var m=ShaderMaterial.new()
		m.shader=preload("res://pennon.gdshader")
		m.set_shader_parameter("pigment",Color(DYES[kind]))
		m.set_shader_parameter("sigil",kind)
		materials[kind]=m
	var signpost=MeshInstance3D.new()
	signpost.mesh=pattern
	signpost.material_override=materials[kind]
	parent.add_child(signpost)
	signpost.position=position
	signpost.rotation.y=PI if side<0 else 0.
	signpost.scale=Vector3.ONE*(.79 if small else 1.)
	signpost.extra_cull_margin=1.
	signpost.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	signpost.visibility_range_end=96.
	return signpost

static func spindle(st,base:Vector3,axis:Vector3,radius,tip,col):
	var right=Vector3.BACK
	var depth=axis.normalized().cross(right)
	st.set_color(col)
	st.set_uv(Vector2(-1,0))
	for j in 8:
		for ix in [0,2,1,1,2,3]:
			var a=(j+ix%2)*TAU/8.
			var rim=right*cos(a)+depth*sin(a)
			st.add_vertex(base+rim*radius if ix<2 else base+axis+rim*tip)

static func loom():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color.WHITE)
	for y in ROWS:
		for x in COLS:
			for ix in [0,2,1,1,2,3]:
				var u=float(x+ix%2)/COLS
				var v=float(y+int(ix/2))/ROWS
				var point=(1.-absf(2.*u-1.))*maxf(0.,v-.75)*1.95
				st.set_uv(Vector2(u,v))
				st.add_vertex(Vector3(.34+u*1.89,-.095-2.74*v-point,0.))
	spindle(st,Vector3(-.28,0,0),Vector3(2.82,0,0),.083,.083,WOOD)
	spindle(st,Vector3(2.42,0,0),Vector3(.34,0,0),.133,0.,BRASS)
	spindle(st,Vector3(-.36,0,0),Vector3(.16,0,0),.04,.123,BRASS)
	spindle(st,Vector3(0,-.25,0),Vector3(0,.48,0),.168,.168,BRASS)
	spindle(st,Vector3(0,.23,0),Vector3(0,.28,0),.168,.163,WOOD)
	spindle(st,Vector3(0,.51,0),Vector3(0,.14,0),.163,.235,BRASS)
	spindle(st,Vector3(0,.65,0),Vector3(0,.36,0),.235,0.,BRASS)
	for x in [.35,.79,1.22,1.66,2.09]:
		spindle(st,Vector3(x,0,0),Vector3(.13,0,0),.118,.118,BRASS)
	return st.commit()
