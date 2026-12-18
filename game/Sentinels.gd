extends Node3D
var g
var l
var enemies={}
var blade
var arc
var windup=0.
var dodge=0.
var combo=0
var enemy={}
var struck=false
var hurt=0.
var guard=false
var sparks=[]
var material
var glyphs=[]
func init(game):
	g=game
	l=g.land
	for key in ["sigils","wounds"]:
		if not g.state.has(key): g.state[key]={}
	blade=Node3D.new()
	g.arms[1].add_child(blade)
	blade.position=Vector3(0,-.49,-.1)
	g.shape(blade,Vector3(0,0,-.56),Vector3(.11,.058,1.36),"aee8e8")
	g.shape(blade,Vector3(0,0,-.088),Vector3(.31,.09,.14),"f4a331")
	for i in 5:
		var glyph=g.shape(blade,Vector3(0,.021,-.22-.129*i),Vector3(.083,.07,.101),TRIM[i])
		glyph.visible=g.state.sigils.has(i)
		glyphs.append(glyph)
	arc=MeshInstance3D.new()
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 33:
		var t=i/32.
		for edge in 2:
			var r=1.95+.21*sin(t*PI)*edge
			st.add_vertex(Vector3(sin(t*2.8-1.4)*r,t*.69,-cos(t*2.8-1.4)*r))
		if i<32:
			var b=i*2
			for index in [b,b+2,b+1,b+1,b+2,b+3]: st.add_index(index)
	arc.mesh=st.commit()
	material=StandardMaterial3D.new()
	material.shading_mode=0
	material.cull_mode=2
	material.albedo_color=Color("ffe198")
	arc.material_override=material
	g.body.add_child(arc)
	arc.position.y=.58
	arc.visible=false
	blade.visible=false
	for i in 13:
		var s=g.shape(self,Vector3.ZERO,Vector3(.056,.073,.22),"ffc053")
		s.material_override=material
		s.visible=false
		sparks.append(s)

const SIGILS=["Sun","Reed","Ember","Ice","Thorn"]
const BOONS=["cheaper strikes","heal on victory","stronger finishers","cheaper rolls","guard costs less"]
const KINDS=["Copper kite","Marsh stray","Cinder horn","Pale watcher","Briar hound"]
const LORDS=["Saffron Roc","Rain Warden","Kiln Regent","Frost Vizier","Briar Matron"]
const COATS=["783948","225552","653344","395486","394331"]
const TRIM=["ffc553","6de0bc","ff772e","b6f3ff","e3a649"]
const MOVES=["Dive","Slam","Burst","Frost","Rush"]
var queued=false
var chain_time=0.
var parry_time=0.
var spark_time=0.
func sigil_summary():
	var labels=[]
	for i in SIGILS.size():
		if g.state.sigils.has(i): labels.append(SIGILS[i])
	return " · ".join(labels) if labels else "None yet"

func is_boss(k):
	return k!=Vector2i.ZERO and not l.is_post(k) and (k==Vector2i(0,-1) or posmod(k.x+3*k.y,4)==0)

func halo(color):
	var ring=MeshInstance3D.new()
	ring.mesh=TorusMesh.new()
	ring.mesh.inner_radius=.945
	ring.mesh.outer_radius=1.
	ring.mesh.rings=32
	ring.mesh.ring_segments=6
	ring.mesh.material=StandardMaterial3D.new()
	ring.mesh.material.shading_mode=0
	ring.mesh.material.albedo_color=Color(color)
	ring.cast_shadow=0
	ring.visible=false
	add_child(ring)
	return ring

func spawn(k,home,boss):
	if enemies.has(k) or g.state.defeated.has(k): return
	var a=Node3D.new()
	add_child(a)
	var rank=mini(16,int(home.length()/245))
	var kind=l.sector(k)
	var palette=COATS[kind]
	var trim=TRIM[kind]
	a.scale=Vector3.ONE*(1.54 if boss else .94)
	var shell=g.shape(a,Vector3.UP*1.15,Vector3(1.25,1.31,.91),palette)
	g.shape(a,Vector3(0,1.43,-.31),Vector3(.87,.69,.54),trim)
	g.shape(a,Vector3(0,1.42,-.574),Vector3(.56,.14,.086),"292433")
	g.shape(a,Vector3(0,1.42,-.619),Vector3(.11,.11,.07),"ff6715")
	var limbs=[]
	for j in [-1,1]:
		var limb=Node3D.new()
		a.add_child(limb)
		limb.position=Vector3(j*.45,1.21,0)
		limbs.append(limb)
		match kind:
			0:
				for n in 5:
					var plume=g.shape(limb,Vector3(j*(.56-n*.066),.36-.196*n,.14*n),Vector3(.27,1.63-.14*n,.32),[trim,"df6230",palette][n%3])
					plume.rotation.z=j*(-.83-.22*n)
				if j==1: g.shape(a,Vector3(0,1.25,-.72),Vector3(.3,.47,.34),"eb9133","cone").rotation.x=-1.97
			1:
				g.shape(a,Vector3(j*.36,1.71,-.24),Vector3.ONE*.41,"e6dc7e")
				g.shape(a,Vector3(j*.36,1.71,-.398),Vector3.ONE*.17,"28394a")
				g.shape(limb,Vector3(j*.32,-.34,-.22),Vector3(.68,1.12,.75),palette).rotation.z=j*.52
				g.shape(limb,Vector3(j*.5,-.79,-.41),Vector3(.71,.48,.71),trim)
				g.shape(a,Vector3(j*.26,.21,0),Vector3(.53,.4,.79),trim)
			2:
				g.shape(a,Vector3(j*.55,1.75,0),Vector3(.35,1.31,.35),trim,"cone").rotation.z=-.51*j
				for n in 4:
					g.shape(limb,Vector3(j*(.14+.061*n),.13-.23*n,-.14),Vector3(.61,.44,.63),trim if n%2 else palette)
				g.shape(a,Vector3(j*.29,.28,0),Vector3(.36,.56,.56),"483147")
			3:
				for n in 3:
					g.shape(limb,Vector3(j*(.39+.28*n),.16+.27*n,.22*n),Vector3(.33,.84,.47),trim if n%2==0 else "70b9d6","peak").rotation.z=-j*.55
				g.shape(a,Vector3(.22*j,.45,0),Vector3(.38,.93,.44),trim,"cone").rotation.x=PI
			4:
				g.shape(a,Vector3(j*.34,1.86,.01),Vector3(.34,.67,.42),palette,"cone").rotation.z=-.36*j
				g.shape(limb,Vector3(j*.13,-.62,-.25),Vector3(.34,1.07,.4),palette)
				g.shape(limb,Vector3(j*.13,-1,-.38),Vector3(.4,.32,.62),trim)
				g.shape(a,Vector3(j*.33,.43,.66),Vector3(.43,.87,.52),palette)
				g.shape(a,Vector3(j*.21,1.08,-.54),Vector3(.51,.37,.6),"edcda1")
	if kind==4:
		g.shape(a,Vector3(0,.95,.59),Vector3(.92,.9,1.48),palette)
		g.shape(a,Vector3(0,1.38,1.36),Vector3(.48,1.44,.44),trim).rotation.x=.53
		g.shape(a,Vector3(0,1.2,-.86),Vector3(.28,.19,.22),"292433")
	if boss:
		g.shape(a,Vector3(0,1.36,.52),Vector3(1.65,1.65,.41),palette)
		for j in 9:
			var t=j*TAU/9.
			g.shape(a,Vector3(cos(t),1.36+sin(t),.52),Vector3(.24,.56,.24),trim,"peak").rotation.z=t-PI*.5
	var hp=(175 if boss else 58)+rank*(19 if boss else 10)
	var title=LORDS[kind] if boss else KINDS[kind]
	enemies[k]={"actor":a,"p":home,"home":home,"hp":g.state.wounds.get(k,hp),"max":hp,"shell":shell,
		"ring":halo("ff552b"),"timer":halo("ffeaa5"),"boss":boss,"title":title,"rank":rank,
		"cool":.62,"hit":0.,"alert":false,"intent":"","kind":kind,"limbs":limbs,"count":0,
		"stun":0.,"phase":0.,"duration":0.,"radius":0.,"mark":home}
	a.position=l.point(home)

func ready_to_fight():
	return not (g.seating.active or g.skills.mounted or g.wet or g.indoors or g.aboard or g.climbing or g.edit)

func attack():
	var cost=7 if g.state.sigils.has(0) else 9
	if g.state.energy<cost or not ready_to_fight(): return
	if windup>0 or dodge>.12:
		if windup<.24 and dodge<.29: queued=true
		return
	queued=false
	combo=(combo+1)%3 if chain_time>0 else 1
	chain_time=.96
	windup=.44
	g.sounds.cue("swing")
	g.state.energy-=cost
	struck=false
	arc.rotation.z=-.25 if combo==1 else .33

func evade():
	var cost=12 if g.state.sigils.has(3) else 15
	if dodge>0 or g.state.energy<cost or not ready_to_fight(): return
	dodge=.52
	windup=0.
	queued=false
	g.state.energy-=cost

func flash(at):
	g.sounds.cue("hit")
	spark_time=.21
	for s in sparks:
		s.position=at
		s.visible=true

func reward(k,e):
	g.state.defeated[k]=true
	g.state.wounds.erase(k)
	g.state.ore+=4 if e.boss else 1
	g.state.coin+=12 if e.boss else 4
	if e.kind==1: g.state.food+=2
	if e.kind==4: g.state.wood+=3
	g.advance(32 if e.boss else 12)
	var msg=e.title+"  ·  "+("4 copper, 12 crowns" if e.boss else "1 copper, 4 crowns")
	if e.kind==1: msg+=", 2 loaves"
	if e.kind==4: msg+=", 3 timber"
	if e.boss and not g.state.sigils.has(e.kind):
		g.state.sigils[e.kind]=true
		glyphs[e.kind].show()
		msg=e.title+"  ·  "+SIGILS[e.kind]+" sigil equipped  /  "+BOONS[e.kind]
	if g.state.sigils.has(1): g.state.hp=minf(g.max_hp(),g.state.hp+14)
	g.note(msg)
	g.save_game()

func clear_hit(at):
	var foot=l.point(at)
	return absf(foot.y-g.hero.position.y)<2.56 and l.line_clear(foot+Vector3.UP*1.12,g.hero.position+Vector3.UP*1.12)

func pursue(e,goal,travel):
	var step=e.p.move_toward(goal,travel)
	var next=g.who(l.slide_solids(l.point(e.p),l.point(step),false))
	if l.height(next.x,next.y)>.1: e.p=next

func animate_enemy(e,dt,here):
	e.ring.hide()
	e.timer.hide()
	var distance=here.distance_to(e.p)
	var leap=0.
	var kind=e.kind
	if g.aboard or g.wet or distance>19 or here.distance_to(e.home)>24:
		e.alert=false
		e.intent=""
		e.phase=0.
	if not e.alert:
		e.p=e.p.move_toward(e.home,dt*2.)
		e.cool=.48
		e.stun=0.
	elif e.stun>0:
		e.stun=maxf(0,e.stun-dt)
		e.intent="Stunned" if e.stun>0 else ""
	elif e.phase>0:
		e.phase=maxf(0,e.phase-dt)
		var t=1.-e.phase/e.duration
		e.ring.show()
		e.timer.show()
		e.ring.position=l.point(e.mark)+Vector3.UP*.17
		e.ring.scale=Vector3.ONE*e.radius
		e.timer.position=e.ring.position+Vector3.UP*.04
		e.timer.scale=Vector3.ONE*maxf(.04,e.radius*t)
		if e.intent in ["Dive","Rush"]:
			if t>.52: pursue(e,e.mark,minf(dt*30.,maxf(0.,e.p.distance_to(e.mark)-1.35)))
			if e.intent=="Dive": leap=1.7*sin(PI*t)
		if e.phase<=0:
			if e.mark.distance_to(here)<e.radius and dodge<=.12 and clear_hit(e.p):
				if guard and parry_time>0:
					e.stun=1.5
					flash(g.hero.position+Vector3.UP*1.3)
					g.state.energy=minf(100.,g.state.energy+15.)
					g.notify_user("Parried  ·  Free opening")
				elif guard: g.state.energy=maxf(0.,g.state.energy-(10. if g.state.sigils.has(4) else 19.))
				else:
					g.state.hp-=maxf(4,(25 if e.boss else 13)+e.rank*2-g.state.mail*3)
					hurt=.42
			e.cool=.64 if e.boss else 1.25
			e.intent=""
	else:
		var move=(kind+2)%5 if e.boss and e.count%2 else kind
		var reach=[7.,2.2,3.,9.,6.][move]
		e.cool=maxf(0.,e.cool-dt)
		if distance>reach or not clear_hit(e.p):
			pursue(e,here,dt*[3.6,2.45,2.25,2.8,4.32][kind])
		elif e.cool<=0:
			e.duration=[.95,.71,1.05,1.2,.78][move]
			e.radius=[2.34,2.88,4.25,3.21,2.06][move]
			e.mark=e.p if move in [1,2] else here
			e.phase=e.duration
			e.intent=MOVES[move]
			e.count+=1
	var a=e.actor
	var toward=here-e.p
	var bob=sin(g.clock*3)
	a.position=l.point(e.p)+Vector3.UP*(leap+(.44+.21*bob if kind in [0,3] else .08+.055*bob))
	if toward.length_squared()>.01: a.rotation.y=atan2(-toward.x,-toward.y)
	a.rotation.x=.36 if e.hit>0 or e.stun>0 else (-.32 if e.ring.visible else .0)
	for i in 2:
		var arm=e.limbs[i]
		arm.rotation.z=(1 if i else -1)*(.48*sin(g.clock*8) if kind==0 else .08*bob)
		arm.rotation.x=lerpf(arm.rotation.x,1.5 if e.ring.visible else (.35*sin(g.clock*9+i*PI) if e.alert else 0.),dt*11.)
	e.shell.material_override.set_shader_parameter("dye",Color("ffd486" if e.hit>0 else COATS[kind]))

func tick(dt):
	visible=not g.indoors
	var ready=ready_to_fight()
	if not ready:
		windup=0.
		queued=false
		if dodge>.12:
			g.body.rotation.x=0.
			g.body.position=Vector3.ZERO
		dodge=0.
	if not visible:
		if g.wildlife: g.wildlife.tick(dt)
		guard=false
		blade.hide()
		arc.hide()
		enemy={}
		return
	var here=g.who(g.hero.position)
	var cell=l.grid(here)
	if here.distance_to(l.ruins)<85: spawn(Vector2i.ZERO,l.ruins+Vector2(-4,3),false)
	if cell!=Vector2i.ZERO and not l.is_post(cell):
		spawn(cell,Vector2(cell)*l.TILE+Vector2(0,9),is_boss(cell))
	var best=22.
	enemy={}
	var rolling=dodge>.12
	dodge=maxf(0,dodge-dt)
	hurt=maxf(0,hurt-dt)
	chain_time=maxf(0,chain_time-dt)
	windup=maxf(0,windup-dt)
	if queued and windup<=0 and dodge<=.12:
		queued=false
		attack()
	var blocking=ready and (g.right_guard or g.key(KEY_Q)) and g.state.energy>4 and dodge<=.12 and windup<=0
	parry_time=.21 if blocking and not guard else maxf(0.,parry_time-dt)
	guard=blocking
	if g.wildlife: g.wildlife.tick(dt)
	if windup>.09 and windup<.36 and not struck:
		var nearest=3.65
		var choice=null
		for group in [g.wildlife,g.villages]:
			if not group: continue
			var d=group.nearest_distance()
			if d<nearest:
				nearest=d
				choice=group
		if choice:
			for e in enemies.values():
				if e.hp>0 and e.p.distance_to(here)<nearest and clear_hit(e.p):
					choice=null
					break
			if choice: struck=choice.strike()
	for key in enemies.keys():
		var e=enemies[key]
		if e.home.distance_to(here)>94 or e.hp<=0:
			e.actor.queue_free()
			e.ring.queue_free()
			e.timer.queue_free()
			enemies.erase(key)
			continue
		var distance=e.p.distance_to(here)
		if distance<best:
			best=distance
			enemy=e
		if distance<11 and key!=Vector2i.ZERO: e.alert=true
		e.hit=maxf(0,e.hit-dt)
		if windup>.09 and windup<.36 and not struck and distance<3.65 and clear_hit(e.p):
			e.alert=true
			e.hit=.18
			var finisher=(15 if g.state.sigils.has(2) else 6) if combo==0 else 0
			e.hp=maxi(0,e.hp-15-g.strike_bonus()-g.state.power*7-(5 if g.state.style==0 else 0)-g.state.rank*2-finisher)
			struck=true
			flash(e.actor.position+Vector3.UP*1.1)
			if e.hp<=0:
				reward(key,e)
				enemy={}
				continue
			g.state.wounds[key]=e.hp
		animate_enemy(e,dt,here)
	if spark_time>0:
		spark_time-=dt
		for j in sparks.size():
			sparks[j].position+=Vector3(cos(j*2.4),sin(j*2.4),.42)*dt*6
			sparks[j].rotation.y=j*2.4
			if spark_time<=0: sparks[j].hide()
	arc.visible=windup>.07 and windup<.39
	blade.visible=ready and (windup>0 or guard or best<10)
	if windup>0 or guard:
		if enemy and best<5:
			var d=here-enemy.p
			g.body.rotation.y=atan2(d.x,d.y)
		g.arms[1].rotation.x=1.6 if guard else .38
		g.arms[1].rotation.y=0. if guard else (windup-.21)*7*(1 if combo==1 else -1)
	else: g.arms[1].rotation.y=0.
	if dodge>.12:
		var progress=1.-(dodge-.12)/.4
		g.body.rotation.x=-progress*TAU
		g.body.rotation.z=0.
		g.body.position.y=.88*(1.-cos(progress*TAU))
		g.body.position.z=.88*sin(progress*TAU)
		for leg in g.feet: leg.rotation.x=1.25
		for arm in g.arms: arm.rotation.x=1.45
	elif rolling:
		g.body.rotation.x=0.
		g.body.position=Vector3.ZERO
	if g.state.hp<=0:
		g.state.hp=g.max_hp()
		g.handle(KEY_R)
		g.note("Back at the ridge. Your gear is safe.")
		g.save_game()
