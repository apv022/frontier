extends Node
var g
var l
var seats={}
var occupied={}
var active={}
var last_position
func init(game):
	g=game
	l=g.land
	add_row(Vector2i.ZERO,l.world,l.start+Vector2(2.75,.86),0.,false)
	add_row(Vector2i.ZERO,l.world,l.near_town+Vector2(-3.4,2.9),-PI*.42,false)
	add_row(Vector2i.ZERO,l.world,l.market+Vector2(1,-4.7),PI,true)

func add_row(k,parent,at,yaw,tiers):
	var holder=Node3D.new()
	parent.add_child(holder)
	holder.position=l.point(at)
	holder.rotation.y=yaw
	if not seats.has(k): seats[k]=[]
	var span=4.6 if tiers else 2.8
	for row in (3 if tiers else 1):
		var z=row*.91
		var h=.49+.43*row
		for i in [-1,1]:
			l.part("box",Vector3(0,h-.055,z+i*.132),Vector3(span,.11,.253),"be7438" if i==1 else "d49550")
			l.part("box",Vector3(i*(span*.5-.23),h*.5-.25,z),Vector3(.18,h+.5,.36),"693d2c")
			if not tiers:
				l.part("box",Vector3(i*(span*.5-.23),.73,z+.235),Vector3(.13,.75,.12),"69412c")
		if not tiers:
			l.part("box",Vector3(0,.97,.26),Vector3(span,.21,.09),"965232")
			l.part("box",Vector3(0,1.1,.26),Vector3(span,.044,.105),"f9c061")
		for i in ([-1,0,1] if tiers else [-.5,.5]):
			var p=holder.position+Vector3(i*1.26,0,z-.04).rotated(Vector3.UP,yaw)
			seats[k].append({"q":g.who(p),"yaw":yaw,"y":p.y+h-.49,"kind":"bleachers" if tiers else "bench","row":row})
	l.flush(holder)
	for it in holder.get_children():
		if it is GeometryInstance3D: it.visibility_range_end=65

func sync():
	for k in seats.keys():
		if k!=Vector2i.ZERO and not l.outposts.has(k): seats.erase(k)
	for k in l.outposts:
		if not seats.has(k):
			var center=l.post_center(k)
			var side=-1 if l.variant(k)==1 else 1
			add_row(k,l.cells[k],center+Vector2(4*side,1),side*PI*.5,false)
			add_row(k,l.cells[k],center+Vector2(10*side,8),side*PI*.5,true)
	for actor in occupied.keys():
		if not is_instance_valid(actor): occupied.erase(actor)
func free_seat(k):
	for s in seats.get(k,[]):
		if s!=active and s not in occupied.values(): return s
	return {}
func occupy(s,actor):
	if not s or s==active or s in occupied.values(): return false
	occupied[actor]=s
	return true
func vacate(actor):
	if not occupied.has(actor): return
	occupied.erase(actor)
	if is_instance_valid(actor):
		for j in 2:
			var leg=actor.get_child(j)
			leg.position=Vector3((j*2-1)*.14,.33,0)
			leg.rotation.x=0
func nearest():
	if active: return ["stand",0,"Stand up"]
	if g.wet or g.climbing or not g.grounded: return []
	var best=1.85
	var found=[]
	var q=g.who(g.hero.position)
	for s in seats.get(l.grid(q),[]):
		var dist=s.q.distance_to(q)+absf(s.y-g.hero.position.y)*.33
		if dist<best and s not in occupied.values():
			found=["sit",s,"Sit on "+s.kind]
			best=dist
	return found
func sit(s):
	active=s
	last_position=g.hero.position
	g.motion=Vector3.ZERO
	g.vy=0
	g.yaw=s.yaw
	g.pitch=.21
	g.hero.position=Vector3(s.q.x,s.y,s.q.y)
	g.wing.hide()
	g.shadow.hide()
	pose(0)
func stand():
	if not active: return
	g.hero.position=last_position
	active={}
	g.body.position=Vector3.ZERO
	for i in 2:
		g.feet[i].rotation.x=0
		g.knees[i].rotation.x=0
func pose(dt):
	g.yaw+=(g.key(KEY_LEFT)-g.key(KEY_RIGHT))*dt*2
	g.pitch=clampf(g.pitch+(g.key(KEY_DOWN)-g.key(KEY_UP))*dt,.04,1.14)
	g.body.rotation=Vector3(-.07,active.yaw,0)
	g.body.position=Vector3(0,-.14,.0)
	for i in 2:
		g.feet[i].rotation.x=1.58
		g.knees[i].rotation.x=-1.48
		g.arms[i].rotation=Vector3(.64,0,(i*2-1)*.16)
	g.head.rotation.y=.19*sin(g.clock*1.1)
	g.cloth.set_shader_parameter("speed",0.)
	var focus=g.hero.position+Vector3.UP*1.09
	var pos=focus+Vector3(0,sin(g.pitch),cos(g.pitch)).rotated(Vector3.UP,g.yaw)*minf(6,g.zoom)
	var trees=l.trees.duplicate()
	trees.append_array(l.wild_trees.get(l.grid(active.q),[]))
	for t in trees:
		var crown=t[0]+Vector3.UP*t[1]*.73
		var near=Geometry3D.get_closest_point_to_segment(crown,focus,pos)
		if near.distance_to(crown)<t[1]*.56:
			pos=focus.move_toward(pos,maxf(1.62,near.distance_to(focus)-t[1]*.56))
	pos.y=maxf(pos.y,l.height(pos.x,pos.z)+.54)
	var ray=PhysicsRayQueryParameters3D.create(focus,pos,1)
	var hit=g.get_world_3d().direct_space_state.intersect_ray(ray)
	g.cam.position=focus.lerp(hit.position,.89) if hit and focus.distance_to(hit.position)>1 else pos
	g.cam.look_at(focus)
func tick():
	for actor in occupied:
		if not is_instance_valid(actor): continue
		var s=occupied[actor]
		actor.position=Vector3(s.q.x,s.y-.1,s.q.y)
		actor.rotation=Vector3(0,s.yaw,0)
		for j in 2:
			var leg=actor.get_child(j)
			leg.rotation.x=1.04
			leg.position=Vector3((j*2-1)*.14,.45,-.26)
