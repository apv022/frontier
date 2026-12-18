extends RefCounted

# x, south, clockwise turn from facing south. Market square stays accessible
# from the centre of each tile, independent of the street network.
const PLANS=[
 # Farm green with two staggered crofts and an open mill yard.
 [[-8,-10,18],[9,-8,-27],[-18,-4,66],[17,0,-64],[-17,11,118],[15,14,-124],[-6,20,160],[2,-19,4]],
 # Twin rows of fishing houses flanking a boardwalk.
 [[-11,-11,80],[11,-11,-80],[-11,0,90],[11,0,-90],[-17,10,92],[17,10,-92],[-10,20,135],[10,20,-135]],
 # Enclosed ochre souk with a twisting western alley.
 [[-9,-6,90],[9,-6,-90],[-9,-15,90],[9,-15,-90],[-18,1,2],[17,1,-5],[17,12,-90],[-17,13,85],[8,18,180],[-7,18,180]],
 # Chalets fan out on a diagonal below the clocktower.
 [[-10,-7,46],[2,-13,22],[-17,0,39],[13,0,-48],[-19,10,85],[20,7,-40],[14,17,-133],[-9,18,159]],
 # Two clearings linked at the meeting hall, one small logging camp.
 [[-13,-4,66],[12,-10,-38],[20,-2,-86],[-20,6,110],[19,12,-118],[8,19,-152],[-8,14,176],[-18,16,145],[4,-20,-17]]
]
const LANDMARKS=[[-14,-19,32],[0,-22,0],[0,-23,0],[13,-15,-28],[-8,-17,22]]
const GREEN=[
 [[-21,-13],[8,17],[8,9],[-9,8],[19,-12],[21,8],[-3,-14],[12,-20]],
 [[-6,11],[6,12],[-18,-17],[18,-17],[19,2],[-19,3],[-9,-21],[10,-21]],
 [[-12,6],[11,7],[-18,-10],[18,-10],[-12,17],[14,19],[-6,10],[5,12]],
 [[-18,-11],[-7,-16],[19,-6],[11,10],[-12,9],[21,14],[5,21],[-17,17]],
 [[-19,-12],[-2,-10],[10,-18],[-14,3],[10,1],[15,6],[7,11],[14,18],[-14,-16],[20,-11]]
]
const COLORS=["eac37c","b97e56","eead68","988887","a98054"]
var models={}
var inks={}
var rotors=[]
var lane_cache={}
func ink(name):
 var motion=1 if name.begins_with("Crown") else 0
 if not inks.has(motion):
  var m=ShaderMaterial.new()
  m.shader=preload("res://province.gdshader")
  m.set_shader_parameter("sway",float(motion))
  inks[motion]=m
 return inks[motion]
func model(code):
 if not models.has(code):
  models[code]=load("res://models/"+code+".glb")
 return models[code]
func woods(l,node,b,trees,bushes):
 for data in [["Grove",trees,157.],["Shrub",bushes,74.]]:
  if data[1].is_empty(): continue
  var obj=model(data[0]+str(b)).instantiate()
  for m in obj.find_children("*","MeshInstance3D",true,false):
   var item=MultiMeshInstance3D.new()
   var mm=MultiMesh.new()
   mm.transform_format=MultiMesh.TRANSFORM_3D
   mm.mesh=m.mesh
   mm.instance_count=data[1].size()
   for i in mm.instance_count: mm.set_instance_transform(i,data[1][i]*m.transform)
   item.multimesh=mm
   item.material_override=ink(m.name)
   item.cast_shadow=0
   item.lod_bias=.34
   l.lod(item,[data[2],data[2]*.78,data[2]*.59])
   node.add_child(item)
  obj.free()
func pose(p,h,a):
 return Transform3D(Basis(Vector3.UP,a).scaled(Vector3.ONE*h),p)
func spinner(dt):
 for i in range(rotors.size()-1,-1,-1):
  if is_instance_valid(rotors[i]): rotors[i].rotate_z(dt*.42)
  else: rotors.remove_at(i)
func structure(l,node,code,q,angle,s,span):
 var obj=model(code).instantiate()
 node.add_child(obj)
 obj.position=l.point(q)
 obj.rotation.y=angle
 obj.scale=Vector3.ONE*s
 var major=code.begins_with("Civic")
 for m in obj.find_children("*","MeshInstance3D",true,false):
  m.material_override=ink(m.name)
  m.lod_bias=.35
  l.lod(m,[273.,208.,163.] if major else [151.,107.,83.])
  if m.name.begins_with("Roof"): l.solid_model(m)
  if m.name.begins_with("Rotor"): rotors.append(m)
 var body=StaticBody3D.new()
 var hit=CollisionShape3D.new()
 if code in ["Civic0","Civic1"]:
  hit.shape=CylinderShape3D.new()
  hit.shape.radius=3.35
  hit.shape.height=span.y
 else:
  hit.shape=BoxShape3D.new()
  hit.shape.size=span
 hit.position.y=span.y*.5-.08
 body.add_child(hit)
 obj.add_child(body)
 return obj
func lanes(b):
 if lane_cache.has(b): return lane_cache[b]
 var roads=[[Vector2(0,-3),Vector2(0,31)]]
 for site in PLANS[b]+[LANDMARKS[b]]:
  var a=Vector2(site[0],site[1])
  var c=a+Vector2.DOWN.rotated(-deg_to_rad(site[2]))*4
  var e=Vector2(0,clampf(c.y,-2,16))
  if b in [1,2]: e.y=c.y
  if b==3: e=Vector2(-.5*c.y,c.y).limit_length(7)
  roads.append([a,c])
  roads.append([c,e])
 if b in [1,2]: roads.append([Vector2(0,-24),Vector2.ZERO])
 lane_cache[b]=roads
 return roads
func distance_to_road(b,p):
 var d=p.length()-4.
 for line in lanes(b):
  d=minf(d,p.distance_to(Geometry2D.get_closest_point_to_segment(p,line[0],line[1])))
 return d
func village(l,k,node):
 var at=l.post_center(k)
 var b=l.sector(k)
 var homes=[]
 var entrances=[]
 var shrubs=[]
 var trees=[]
 var rand=RandomNumberGenerator.new()
 rand.seed=hash(Vector3i(k.x,l.map_seed,k.y))
 var sign_x=-1 if l.variant(k)==1 else 1
 var first=true
 for plan in [LANDMARKS[b]]+PLANS[b]:
  var q=at+Vector2(plan[0]*sign_x,plan[1])
  var angle=deg_to_rad(plan[2]*sign_x)
  var f=Vector2.DOWN.rotated(-angle)
  var s=1. if first else rand.randf_range(.83,1.055)
  var code=("Civic" if first else "Dwelling")+str(b)
  var radius=5.9 if first else 4.
  var blocked=false
  for item in l.play.state.builds:
   if q.distance_to(item.q)<radius: blocked=true
  if not blocked:
   structure(l,node,code,q,angle,s,Vector3(7.68,5.2,6.65) if first else Vector3(5.27,3.12,4.45))
   homes.append(q)
   entrances.append(q+f*(4.33 if first else 3.21*s))
   for side in [-1,1]:
    var flower=q+(f*(3.25 if first else 2.65)+f.orthogonal()*side*(3.69 if first else 2.5))*s
    shrubs.append(pose(l.point(flower),rand.randf_range(.71,1.12),angle))
  first=false
 var market=at+[Vector2(-2,-4),Vector2(4.7,-5),Vector2(-3,-7),Vector2(-4,-2.9),Vector2(3,-5)][b]*Vector2(sign_x,1)
 structure(l,node,"Market"+str(b),market,0.,1.,Vector3(4.5,1.05,2.73))
 for pair in GREEN[b]:
  var p=l.point(at+Vector2(pair[0]*sign_x,pair[1]))
  var size=rand.randf_range(.78,1.26)
  trees.append(pose(p,size,rand.randf_range(0,TAU)))
  l.wild_trees[k].append([p,8.*size,true])
  l.part("wall",p+Vector3.UP*1.37,Vector3(.4,2.78,.4),"5f3928")
  for j in 3:
   var loc=Vector2(p.x,p.z)+Vector2.from_angle(2.4*j)*rand.randf_range(1.1,2.2)
   shrubs.append(pose(l.point(loc),rand.randf_range(.68,1.17),j))
 woods(l,node,b,trees,shrubs)
 for j in [-1,1]:
  var p=l.point(at+Vector2(j*[7,4,6,7,5][b], [6,9,4,7,5][b]))
  l.part("cyl",p+Vector3.UP*3.25,Vector3(.17,6.75,.17),"643929")
  l.part("cyl",p+Vector3.UP*.36,Vector3(.55,.74,.55),"83584a")
  preload("res://Banners.gd").mount(node,p+Vector3.UP*6.5,j,b,true)
 var center=l.point(at)
 # Timber boardwalks in the fen, brick and stone edging elsewhere.
 if b==1:
  for j in range(-42,55):
   l.part("box",center+Vector3(0,.005,.47*j),Vector3(4.8,.085,.45),"aa6e45" if j%3 else "c88b58")
  for i in [-1,1]:
   for j in range(-5,7):
    var p=center+Vector3(i*2.5,.18,j*3.8)
    l.part("cyl",p,Vector3(.31,.69,.31),"6b4132")
    l.part("cyl",p+Vector3.UP*.27,Vector3(.35,.095,.35),"ecc487")
 else:
  for i in [-1,1]:
   for j in range(4,23):
    l.part("box",center+Vector3(i*2.,.005,j),Vector3(.4,.11,.91),["d9ae6f","976344","b7663f","929397","b29272"][b],Vector3(0,rand.randf_range(-.1,.1),0))
 return [homes,entrances,market]
