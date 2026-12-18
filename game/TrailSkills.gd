extends Node3D
# One persistent companion. Its instance is separate from the streamed wildlife pool.
var g
var l
var s
var pet
var mounted=false
var phase=0.
var gesture=0.
var waving=false
var rings=[]
var checkpoint=-1
var elapsed=0.
var course=[]
const COMPANIONS=["Roe deer","Pronghorn","Moose","Mountain goat","Chamois"]
func init(game):
	g=game
	s=g.state
	l=g.land
	if not s.has("companion"): s.companion={}
	if s.companion: summon()
	if not s.has("best_flight"): s.best_flight=0.
func summon():
	pet=g.wildlife.actor(s.companion.model,1.)
	pet.position=l.point(s.companion.q)
	pet.material_override.set_shader_parameter("tint",Color("ffdead"))
func crouch_target():
	if not g.sneaking or s.companion or g.indoors or g.wet: return []
	var found=g.wildlife.nearest()
	if found and found[0].name in COMPANIONS: return found
	return []
func tame():
	if s.companion: return g.notify_user(s.companion.name+"   ·   2 stay or follow    3 ride    6 release")
	var found=crouch_target()
	if not found: return g.notify_user("Sneak within 3 m of a deer, goat, moose, pronghorn or chamois.")
	if s.food<2: return g.notify_user("Two meals needed to tame this animal.")
	var m=found[1]
	var h=found[0]
	s.food-=2
	s.companion={"name":h.name,"model":m.kind,"q":m.p,"stay":false}
	s.fauna[m.slot]=int(s.time/24.)
	h.members.erase(m)
	m.a.queue_free()
	summon()
	g.sneaking=false
	g.note(h.name+" joined you.  2 stay or follow    3 ride    6 release")
	g.save_game()
func dismount():
	if not mounted: return
	mounted=false
	g.body.position=Vector3.ZERO
	for foot in g.feet: foot.rotation.z=0
	for arm in g.arms: arm.rotation.z=0
	if pet: pet.position+=Vector3.RIGHT.rotated(Vector3.UP,g.yaw)*1.2
func key(k):
	if k in [KEY_4,KEY_5]:
		waving=k==KEY_4
		gesture=2.1 if waving else 5.
		return
	if k==KEY_1: return tame()
	if not pet: return g.notify_user("Alt to sneak   ·   1 near a deer with two meals to tame")
	match k:
		KEY_2:
			dismount()
			s.companion.stay=not s.companion.stay
			g.notify_user("Waiting here. Press 2 again to recall." if s.companion.stay else "Following you.")
		KEY_3:
			if mounted: dismount()
			elif g.wet or not g.grounded or pet.position.distance_to(g.hero.position)>4.: return g.notify_user("Stand next to your companion on dry ground.")
			else:
				s.companion.stay=false
				mounted=true
				g.sneaking=false
				gesture=0
				g.notify_user("Riding   ·   Shift gallop    3 dismount")
		KEY_6:
			dismount()
			pet.queue_free()
			pet=null
			s.companion={}
			g.notify_user("Companion released into the wild.")
	g.save_game()
func tick(dt):
	var pos=g.hero.position
	if gesture>0:
		gesture-=dt
		if g.motion.length()>.5 or g.battle.windup>0 or g.seating.active or g.wet or g.climbing or g.aboard: gesture=0
		elif waving:
			g.arms[1].rotation.z=2.53+.37*sin(gesture*14.)
			g.head.rotation.z=sin(gesture*5.)*.18
		else:
			g.body.rotation.z=sin(gesture*7.)*.27
			g.body.position.y=absf(sin(gesture*7.))*.26
			g.arms[0].rotation.z=-1.72+cos(gesture*7.)*.53
			g.arms[1].rotation.z=1.72+cos(gesture*7.)*.53
	if checkpoint>=0: race(dt)
	if not pet: return
	if g.indoors or g.aboard or g.wet or g.climbing or g.seating.active or g.edit or g.wing.visible: dismount()
	pet.visible=not g.indoors
	if not pet.visible: return
	var speed=0.
	if mounted:
		pet.position=pos
		pet.rotation.y=g.body.rotation.y
		speed=g.motion.length()
		g.body.position.y=pet.material_override.get_shader_parameter("pivot").x-.35+absf(sin(phase))*.05
		g.body.rotation.x=-.13
		for i in 2:
			g.feet[i].rotation=Vector3(.75,0,(i*2-1)*.76)
			g.knees[i].rotation.x=-1.14
			g.arms[i].rotation=Vector3(1.,0,(i*2-1)*.17)
	elif not s.companion.stay and not g.aboard and not g.wet and g.grounded:
		var here=g.who(pos)
		var q=g.who(pet.position)
		var diff=here-q
		if diff.length()>22:
			q=here+Vector2(1.45,1.1)
			if l.point(q).y<.1: q=here
			pet.position=l.point(q)
		elif diff.length()>2.:
			speed=minf(15.,(diff.length()-1.7)*4.)
			var step=q.move_toward(here,speed*dt)
			var goal=l.point(step)
			if goal.y>.08:
				pet.position=l.slide_solids(pet.position,goal,false)
				pet.rotation.y=lerp_angle(pet.rotation.y,atan2(-diff.x,-diff.y),minf(1.,dt*10.))
			else: speed=0.
	s.companion.q=g.who(pet.position)
	phase+=dt*(3.+speed*1.34)
	pet.material_override.set_shader_parameter("pose",Vector4(phase,minf(1.,speed*.25),.42 if speed<.1 and not mounted else 0.,g.clock*2))
func start_course():
	var p=l.point(l.tower)
	var fall=(1.17 if s.style==2 else 1.65)*(.78 if s.tools.has(3) else 1.)
	var travel=10.5 if s.gear.has(3) else 8.
	var correction=1.65/8.-fall/travel
	for node in rings: node.queue_free()
	rings.clear()
	course.clear()
	g.indoors=false
	g.hero.position=p+Vector3.UP*18.2+Vector3.FORWARD*2.
	g.update_world()
	g.motion=Vector3.ZERO
	g.vy=2.
	g.grounded=false
	g.yaw=0
	g.pitch=.12
	g.zoom=6.5
	checkpoint=0
	elapsed=0.
	for i in 5:
		var goal=p+Vector3([0.,0.,-1.,0.,1.][i], [17.,15.,13.,16.,14.][i],-13.-i*10.)
		goal.y+=correction*(11.+i*10.)
		course.append(goal)
		var ring=MeshInstance3D.new()
		ring.mesh=TorusMesh.new()
		ring.mesh.inner_radius=3.24
		ring.mesh.outer_radius=3.47
		ring.mesh.rings=40
		ring.mesh.ring_segments=6
		ring.mesh.material=StandardMaterial3D.new()
		ring.mesh.material.albedo_color=Color("5ef4e4" if i==2 else "ffbc48")
		ring.mesh.material.shading_mode=0
		ring.rotation.x=PI*.5
		ring.position=goal
		ring.cast_shadow=0
		add_child(ring)
		rings.append(ring)
	g.notify_user("Glide north through five hoops. The blue hoop lifts you.")
func race(dt):
	elapsed+=dt
	var goal=course[checkpoint]
	if g.indoors or g.grounded or elapsed>45 or g.hero.position.z<goal.z-5 or g.hero.position.distance_to(goal)>48:
		finish(false)
	elif g.hero.position.distance_to(goal)<3.4 and absf(g.hero.position.z-goal.z)<.72:
		rings[checkpoint].hide()
		if checkpoint==2: g.vy=13.5
		checkpoint+=1
		if checkpoint==5: finish(true)
		else: g.notify_user("%d / 5   ·   %.1f s"%[checkpoint,elapsed])
func finish(won):
	checkpoint=-1
	for item in rings: item.queue_free()
	rings.clear()
	if won:
		var record=s.best_flight<=0 or elapsed<s.best_flight
		if record:
			s.best_flight=elapsed
			s.coin+=8
			g.advance(12)
		g.note("Flight %.2f s  ·  Best %.2f s"%[elapsed,s.best_flight]+("   ·   8 crowns" if record else ""))
		g.save_game()
	else: g.notify_user("Flight ended. Retry at the windmill.")
