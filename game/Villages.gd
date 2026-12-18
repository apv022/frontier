extends Node3D
# A district is identified by its world tile, not by its (reusable) town name.
# Keep saved events separate from temporary streamed actors and their routes.
const VALLEY=Vector2i.ZERO
const NOWHERE=Vector2i(999999,999999)
const ROLES=["Boatwright","Captain","Cook","Dyer","Surveyor"]
const TRADES=["Miller","Fisher","Orchard hand","Weaver","Woodworker"]
const DYES=["df9629","228f91","df542b","6b83ca","599858"]
const NAMES=["Remi","Nell","Fen","Syra","Bato","Edda","Cal","Lina","Bram","Isla","Pax","Eno","Tal","Ada","Rei","Jara","Yun","Pim","Zia","Ren"]
const WHITE=Color("fff3cd")
const ALERT=Color("ff9961")
const AQUA=Color("83f5d8")
var g
var l
var key=NOWHERE
var people=[]
var pool=[]
var neighbors=[]
var history={}
var origin=Vector2.ZERO
var active=false
var last_news=0.
var petition=NOWHERE
var caption=""
var speech_due=0.
var speaker=-1
var say=""
var speech_end=0.
var near_id=-1
var near_distance=INF
var guards_swinging=false

func init(game):
	seating=game.get("seating")
	g=game
	l=g.land
	if not g.state.has("districts"): g.state.districts={}
	history=g.state.districts
	# A few additional actors are shared between distant loaded districts.
	# The old person factory assigns the practice blade to the last guard.
	var original=g.blade
	for slot in 4:
		var actor=g.person([1,4,0,3][slot])
		actor.hide()
		var title=actor.get_child(-1)
		var prop=Node3D.new()
		actor.add_child(prop)
		match slot:
			0:
				g.shape(actor,Vector3(0,1.85,0),Vector3(.78,.18,.78),"2b4865","cyl")
				g.shape(actor,Vector3(0,1.99,.01),Vector3(.15,.29,.45),"e45320")
				g.shape(actor,Vector3(-.48,1.,-.24),Vector3(.58,.75,.14),"24476c")
				g.shape(actor,Vector3(-.48,1.,-.314),Vector3(.17,.45,.055),"ffbd51","box").rotation.z=.48
				var sword=g.blade
				sword.reparent(prop)
				prop.position=Vector3(.42,1.25,-.03)
				sword.position=Vector3(0,-.13,-.56)
				sword.rotation=Vector3(1.2,0,0)
			1:
				prop.position=Vector3(.42,1.18,-.19)
				g.shape(prop,Vector3(0,0,-.38),Vector3(.078,.078,.79),"73492e","box")
				g.shape(prop,Vector3(0,0,-.73),Vector3(.22,.39,.17),"636074","box")
				g.shape(actor,Vector3(0,1,-.285),Vector3(.52,.59,.11),"bd6638","box")
			2:
				prop.position=Vector3(0,1.,-.55)
				g.shape(prop,Vector3.ZERO,Vector3(.81,.38,.55),"d89443","box")
				g.shape(prop,Vector3(0,.08,0),Vector3(.85,.08,.59),"703f2c","box")
				for j in 6:
					g.shape(prop,Vector3(.248*(j%3-1),.21,-.12+.24*floorf(j/3.)),Vector3(.25,.3,.25),"f25522" if j%2 else "ffc64c")
			3:
				g.shape(actor,Vector3(0,1.89,0),Vector3(1.13,.35,1.13),"eec273","cone")
				g.shape(actor,Vector3(0,1.32,0),Vector3(.7,.18,.59),"f6b693")
				prop.position=Vector3(.41,.77,-.21)
				g.shape(prop,Vector3.ZERO,Vector3(.41,.42,.42),"46aca4","cyl")
				g.shape(prop,Vector3(0,.12,0),Vector3(.45,.063,.45),"ffe3a7","cyl")
		actor.move_child(title,-1)
		for part in actor.find_children("*","GeometryInstance3D",true,false):
			part.visibility_range_end=38
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pool.append([actor,prop])
	for j in 4:
		var walker=g.person([3,0,2,4][j])
		walker.hide()
		neighbors.append(walker)
	g.blade=original

func district_name():
	return "Saltwater Vale" if key==VALLEY else l.town_name(key)
func record():
	return history.get(key,{})
func override_schedule(id):
	if not active or key!=VALLEY: return false
	return people[id].get("rain",false) or record().get("heard",{}).has(id)
func _add(actor,role,p,defend=false,job=-1,prop=null):
	var id=people.size()
	var label=actor.get_child(-1)
	label.position.y=2.51
	label.font_size=39
	label.pixel_size=.0059
	label.visibility_range_end=13
	var known=key==VALLEY and job<0
	var title=g.NAMES[id] if known else NAMES[posmod(hash(Vector3i(key.x,key.y,l.map_seed))+id*7,NAMES.size())]
	actor.visible=true
	var n={"id":id,"actor":actor,"prop":prop,"label":label,"role":role,"title":title,
		"p":p,"home":p,"defend":defend,"job":job,"legacy":known,"walk":0.,
		"state":"","goal":p,"hit":0.,"stun":0.,"cool":1.45,"route":-1,
		"run":false,"alarm":false,"phase":0.,"turn":actor.rotation.y}
	people.append(n)
func _change(k):
	for n in people:
		_vacate(n)
		if not is_instance_valid(n.actor): continue
		n.actor.rotation.x=0.
		n.actor.rotation.z=0.
		n.label.text=n.title
		n.label.modulate=WHITE
		n.label.visible=true
		if n.legacy:
			n.actor.get_child(5).rotation.x=0.
			n.actor.get_child(7).rotation.x=0.
			if n.alarm or n.get("rain",false): g.cast[n.id].schedule=""
		else: n.actor.hide()
	people.clear()
	key=k
	active=k!=NOWHERE
	speaker=-1
	speech_due=g.clock+1.
	near_id=-1
	if not active: return
	origin=l.post_center(key)
	if key==VALLEY:
		for i in 5:
			_add(g.people[i],ROLES[i],g.cast[i].at,i==1)
	else:
		var wagon=l.outposts[k]
		_add(wagon[0],"Outfitter",wagon[4]+Vector2(-.6,2.6))
		_add(wagon[1],"Courier",origin+Vector2(4,2.45))
	var area=0 if key==VALLEY else l.sector(k)
	var roles=["Watch",("Carpenter" if key==VALLEY else TRADES[area]),"Porter","Resident"]
	var starts=[Vector2(3,5),Vector2(-5,1),Vector2(4,-1),Vector2(-4,4)]
	for i in 4:
		var base=origin
		if key==VALLEY:
			base=[l.landing(l.ford,1),l.near_town,l.market,l.near_town][i]
		var pair=pool[i]
		_add(pair[0],roles[i],base+starts[i],i==0,i,pair[1])
		if i==1: pair[0].get_child(2).material_override.set_shader_parameter("dye",Color(DYES[area]))
	if key!=VALLEY:
		var paths=l.outposts[key][3]
		for j in mini(paths.size(),4):
			var start=paths[(j*2)%paths.size()]
			_add(neighbors[j],"Resident",start,false,3)
	last_news=0.

func _sync(here):
	var k=l.grid(here)
	var desired=VALLEY if k==VALLEY else NOWHERE
	for post in l.outposts:
		if post==k: desired=k
		else:
			for i in 2:
				var person=l.outposts[post][i]
				if person.visible: person.hide()
	if desired!=key or (active and not is_instance_valid(people[0].actor)): _change(desired)

# Jobs use game time, including after a rest or reload. Each stop has enough
# time for a character to arrive and work before moving to the next one.
func _routine(n,hour):
	var phase=int(g.state.time*2.8)
	var cycle=posmod(phase,4)
	var vacant=hour<6 or hour>=21
	var supper=hour>=18 and hour<21
	var p=n.home
	var activity="Resting"
	if key==VALLEY:
		var center=l.near_town if n.job!=2 else l.market
		if n.job==0:
			var bank=l.landing(l.ford,1)
			p=bank+[Vector2(1,1),Vector2(0,3),Vector2(-3,4),Vector2(3,2)][cycle]
			activity="Patrolling"
		elif vacant:
			p=center+Vector2(n.job-2,2.2)
		elif supper:
			p=center+Vector2(n.job-2,1.1)
			activity="Sharing supper"
		else:
			match n.job:
				1:
					p=center+[Vector2(-2,1),Vector2(-1,-2),Vector2(2,-2),Vector2(1,1)][cycle]
					activity="Hammering"
				2:
					p=center+[Vector2(-3,2),Vector2(2,1),Vector2(-2,-2),Vector2(3,2)][cycle]
					activity="Unloading"
				3:
					p=center+[Vector2(1,-1),Vector2(2,2),Vector2(-1,1),Vector2(-2,-1)][cycle]
					activity="Shopping"
	elif n.id>=6:
		var doors=l.outposts[key][3]
		var route=(cycle+n.id)%4
		if vacant or doors.is_empty(): p=n.home
		elif route==0: p=doors[(n.id*2+1)%doors.size()]
		elif route==2: p=n.home
		else: p=origin+Vector2((n.id-7)*1.7,3.5+n.id%2)
		if not vacant: activity="Visiting" if route%2==0 else "Shopping"
	elif n.defend:
		p=origin+[Vector2(-4,5),Vector2(-3,0),Vector2(4,1),Vector2(3,8)][cycle]
		activity="Patrolling"
	elif vacant:
		p=origin+Vector2(-6 if n.id%2 else 6,1.5+.93*n.id)
	elif supper:
		p=origin+Vector2(sin(n.id*1.1)*2,3.3+cos(n.id*1.1)*2)
		activity="Sharing supper"
	else:
		match n.id:
			0:
				p=l.outposts[key][4]+Vector2(0,4)+[Vector2(-.6,-1.35),Vector2(.85,-1.35),Vector2(1.55,-1.3),Vector2(-.3,-1.5)][cycle]
				activity="Bartering"
			1:
				p=origin+[Vector2(-.55,.35),Vector2(-6,1),Vector2(0,9),Vector2(5,2)][cycle]
				activity="Delivering"
			3:
				p=origin+[Vector2(-5,1),Vector2(-3,3),Vector2(-5,6),Vector2(-2,-1)][cycle]
				activity=["Grinding grain","Mending nets","Pressing fruit","Spinning wool","Cutting timber"][l.sector(key)]
			4:
				p=origin+[Vector2(6,1),Vector2(1,.25),Vector2(2,5),Vector2(5,1)][cycle]
				activity="Unloading"
			5:
				p=origin+[Vector2(-3,6),Vector2(3,4),Vector2(1.5,.3),Vector2(-4,.4)][cycle]
				activity="Shopping"
	n.state=activity
	n.goal=p
	n.route=phase

func _speak(n,text):
	speaker=n.id
	say=text
	speech_end=g.clock+2.45
	speech_due=g.clock+6.5
func _social():
	if g.clock<speech_due: return
	var best=INF
	var pair=[]
	for n in people:
		if n.alarm or n.state=="Resting": continue
		for m in people:
			if n.id>=m.id or m.alarm or m.state=="Resting": continue
			var d=n.p.distance_to(m.p)
			if d<3.4 and d<best and _can_see(n.p,m.p):
				best=d
				pair=[n,m]
	if pair:
		var a=pair[0]
		var b=pair[1]
		if g.clock>speech_end+4 and a.id==speaker:
			_speak(b,"I’ll take it from here.")
		elif a.defend or b.defend: _speak(a,"All clear on the road?")
		elif a.job==1 or b.job==1: _speak(a,"Need another hand?")
		elif a.state=="Sharing supper": _speak(a,"Pass the bread, please.")
		elif b.role=="Courier": _speak(b,"A letter for you!")
		elif b.role=="Porter": _speak(b,"Where shall I put this?")
		else: _speak(a,"Fresh bread today!")
		a.phase=1.55
		b.phase=1.55
		a.turn=atan2(a.p.x-b.p.x,a.p.y-b.p.y)
		b.turn=a.turn+PI
	else:
		speech_due=g.clock+1.2

func _point(p):
	return Vector3(p.x,g.ground(p.x,p.y) if key==VALLEY else l.height(p.x,p.y),p.y)
func _can_see(a,b):
	return l.line_clear(_point(a)+Vector3.UP*1.32,_point(b)+Vector3.UP*1.32)

# Witnesses can shout directly, then neighbours pass the warning along.
# A lone victim who survived can report later, including after an unload.
func _news(r):
	if not r or g.clock<last_news: return
	last_news=g.clock+.72
	if r.heard.size()==people.size(): return
	var who=[]
	var old=r.heard.keys()
	for m in people:
		if r.heard.has(m.id): continue
		for i in old:
			var n=people[i]
			if r.down.get(i,0.)>g.state.time: continue
			if n.p.distance_to(m.p)<13 or g.state.time-r.first>.36:
				who.append(m.id)
				break
	for id in who: r.heard[id]=true
	if who and old.size()<people.size():
		_speak(people[who[0]],"Alert the watch!")
		if r.heard.size()==people.size(): g.note(district_name()+"   ·   Word has spread. Trade suspended.")
func _alarm_move(n,here,dt):
	n.phase=0.
	var d=n.p.distance_to(here)
	if n.defend and d<26 and not g.aboard and not g.wet and absf(g.hero.position.y-_point(n.p).y)<4:
		n.state="Pursuing"
		n.turn=atan2(n.p.x-here.x,n.p.y-here.y)
		n.goal=here if d>1.63 else n.p
		if d>2.42:
			n.cool=maxf(.78,n.cool-dt)
			return
		if n.stun>0: return
		n.cool-=dt
		if n.cool<.75:
			guards_swinging=true
			n.state="Strike!"
		if n.cool<=0:
			n.cool=1.92
			if g.battle.dodge>.12 or not g.battle.clear_hit(n.p): return
			if g.battle.guard and g.battle.parry_time>0:
				n.stun=1.3
				g.battle.flash(n.actor.position+Vector3.UP)
			elif g.battle.guard: g.state.energy=maxf(0,g.state.energy-13.)
			else:
				g.state.hp=maxf(0.,g.state.hp-maxf(4.,15-g.state.mail*1.8))
				g.battle.hurt=.38
				g.sounds.cue("hit")
	else:
		var safe=n.home
		if key!=VALLEY:
			safe=origin+Vector2((-1 if n.id%2 else 1)*(5+n.id*.5),1.5+n.id*.7)
		elif n.legacy:
			safe=l.market if g.side(n.p)<0 else l.near_town
		n.goal=safe
		if d<6 and not n.defend:
			var away=(n.p-here).normalized()
			n.goal=n.p+away*6
			var center=origin
			if key==VALLEY: center=safe
			n.goal=center+(n.goal-center).limit_length(26 if key==VALLEY else 12)
		n.state="Guarding" if n.defend else ("Fleeing" if d<6 else "Sheltering")

func _walk(n,dt):
	var delta=n.goal-n.p
	var d=delta.length()
	var v=0.
	if d>.15 and n.stun<=0 and n.phase<=0:
		var pace=3.42 if n.get("rain",false) else 1.28+n.id*.11
		if n.alarm: pace=5.3 if n.defend else 3.96
		var wish=n.p.move_toward(n.goal,dt*pace)
		var next=_point(wish)
		var prev=_point(n.p)
		if next.y>.05 and absf(next.y-prev.y)<.92:
			# Single waist-height probe. Stop at house walls and player buildings.
			var dir=(next-prev).normalized()
			var to=next+Vector3.UP*.83+dir*.28
			if l.line_clear(prev+Vector3.UP*.83,to):
				n.p=wish
				v=pace
			else:
				var around=delta.normalized().orthogonal()*(1 if n.id%2 else -1)
				var side=_point(n.p+around*pace*dt)
				if side.y>.05 and l.line_clear(prev+Vector3.UP*.83,side+Vector3.UP*.83+Vector3(around.x,0,around.y)*.28):
					n.p=g.who(side)
					v=pace
		n.turn=atan2(-delta.x,-delta.y)
	elif not n.alarm and n.phase<=0:
		n.turn=PI if n.id==0 else sin(n.id*8.1)+.4
	n.run=v>.1
	n.walk+=dt*v*4
	n.actor.rotation.y=lerp_angle(n.actor.rotation.y,n.turn,minf(1.,dt*9))
	n.actor.position=_point(n.p)
	if n.legacy:
		g.cast[n.id].at=n.p
		g.cast[n.id].schedule=n.state
		g.cast[n.id].way=[]

func _pose(n,down):
	var a=n.actor
	if down:
		a.rotation.x=-1.25
		a.position.y+=.12
		return
	var wave=sin(n.walk) if n.run else 0.
	var busy=n.phase>0 or (speaker==n.id and g.clock<speech_end)
	var raise_arm=1.3+.32*sin(g.clock*10) if busy else 0.
	if n.state=="Strike!": raise_arm=1.8*n.cool
	if n.alarm and not n.defend: raise_arm=1.22
	if n.job==1 and not n.run and not n.alarm and n.state not in ["Resting","Under cover"]: raise_arm=.6+.58*sin(g.clock*5)
	if n.job==2: raise_arm=.82
	a.rotation.x=-.34 if n.hit>0 else (.22 if n.stun>0 else (.10 if n.run and n.alarm else 0.))
	if n.state=="Resting": a.rotation.x=.45
	a.rotation.z=.025*wave
	if not n.legacy or n.alarm or n.get("rain",false):
		a.position.y+=.069*absf(wave)+.018*sin(g.clock*2+n.id)
	for j in 2:
		var leg=a.get_child(j)
		var arm=a.get_child(5+j*2)
		var phase=wave*(1 if j else -1)
		leg.rotation.x=.61*phase
		leg.position.z=-.13*phase
		arm.rotation.x=-phase*.42+(raise_arm if j==1 or n.job==2 else 0.)
		arm.position.z=-.24*sin(arm.rotation.x)
	if n.prop:
		if n.job==2:
			n.prop.position.y=1.03+.08*cos(g.clock*3)+.15*n.phase
			n.prop.position.z=-.55-.14*n.phase
		else: n.prop.rotation.x=raise_arm*.72
func _labels():
	var shown=near_id
	if speaker>=0 and g.clock<speech_end and people[speaker].p.distance_to(g.who(g.hero.position))<12.: shown=speaker
	if guards_swinging:
		for n in people:
			if n.state=="Strike!":
				shown=n.id
				break
	for n in people:
		var label=n.label
		var shouting=n.id==speaker and g.clock<speech_end
		var display=n.id==shown
		label.visible=display
		if not display: continue
		label.position.y=3.04 if shouting else 2.46
		label.pixel_size=clampf(g.cam.position.distance_to(n.actor.position)*.00052,.00155,.0059)
		label.modulate=ALERT if n.alarm else (AQUA if shouting else WHITE)
		label.text=say if shouting else (n.title+" · "+n.role if not n.alarm else n.state+"  "+str(record().hp.get(n.id,85 if n.defend else 50)))
func _vacate(n):
	if n.get("seat",{}):
		seating.vacate(n.actor)
		n.seat={}
var seating
func _rest(n,hour):
	if not seating or n.job!=3: return
	var pause=(hour>=12 and hour<13) or (hour>=18 and hour<21) or (hour>=8.2 and hour<8.7)
	if n.alarm or n.get("rain",false) or not pause:
		_vacate(n)
		return
	if not n.get("seat",{}):
		var seat=seating.free_seat(key)
		if not seat: return
		n.goal=seat.q
		if n.p.distance_to(seat.q)<.65:
			if not seating.occupy(seat,n.actor): return
			n.seat=seat
			n.p=seat.q
	if n.get("seat",{}):
		n.goal=n.p
		n.state="Taking a break"

func _shelter(n):
	if n.legacy:
		# Head for a nearby porch on the same river bank.
		var best=INF
		for q in l.doors:
			var porch=q+Vector2((n.id%3-1)*.87,3.82)
			if g.side(porch)!=g.side(n.p): continue
			var dist=n.p.distance_squared_to(porch)
			if dist<best:
				n.goal=porch
				best=dist
	elif key==VALLEY:
		var q=l.market if n.job==2 else l.near_town
		n.goal=q+Vector2(n.job-2,1.)
	elif n.id==0:
		n.goal=l.outposts[key][4]+Vector2(0.,2.55)
	else:
		var porches=l.outposts[key][3]
		n.goal=porches[n.id%porches.size()] if porches else origin
	n.state="Under cover"
	n.phase=0.

func tick(dt):
	var here=g.who(g.outside if g.indoors else g.hero.position)
	_sync(here)
	caption=""
	if not active or g.indoors: return
	dt=minf(dt,.09)
	var hour=fposmod(g.state.time,24)
	var r=record()
	var rain=g.state.get("weather","clear") in ["rain","storm"]
	_news(r)
	near_id=-1
	near_distance=INF
	guards_swinging=false
	for n in people:
		n.hit=maxf(0.,n.hit-dt)
		n.stun=maxf(0.,n.stun-dt)
		n.phase=maxf(0.,n.phase-dt)
		n.alarm=r and r.heard.has(n.id)
		var down=false
		var flee_rain=rain and not n.defend and not n.alarm
		if flee_rain!=n.get("rain",false):
			n.rain=flee_rain
			n.route=-1
			if flee_rain:
				_shelter(n)
				if n.job==2 and not r: _speak(n,"Keep the supplies dry!")
			elif n.legacy: g.cast[n.id].schedule=""
		if n.alarm:
			if r.down.has(n.id):
				if g.state.time<r.down[n.id]:
					down=true
					n.state="Recovering"
					n.goal=n.p
				else:
					r.down.erase(n.id)
					r.hp.erase(n.id)
			if not down: _alarm_move(n,here,dt)
		elif flee_rain: n.state="Under cover"
		elif n.legacy:
			n.p=g.cast[n.id].at
			n.run=not g.cast[n.id].way.is_empty()
			n.walk+=dt*9.
			n.state=g.cast[n.id].schedule
		elif n.route!=int(g.state.time*2.8):
			_routine(n,hour)
		_rest(n,hour)
		if n.alarm or flee_rain or not n.legacy: _walk(n,dt)
		var dist=n.p.distance_to(here)
		if dist<near_distance and dist<12 and absf(n.actor.position.y-g.hero.position.y)<3.4:
			near_id=n.id
			near_distance=dist
		if dist<38: _pose(n,down)
	if not r and not rain: _social()
	_labels()
	if r:
		if guards_swinging: caption="Watch strike  ·  dodge or guard"
		elif r.heard.size()>1: caption="Local alarm  ·  E nearby to make amends"
		else: caption="Assault  ·  E by the injured to settle"
func status():
	return caption

func _target():
	if not active or g.indoors or g.wet or g.aboard: return {}
	var here=g.who(g.hero.position)
	var front=Vector2(-sin(g.yaw),-cos(g.yaw))
	var best=3.16
	var pick={}
	for n in people:
		var delta=n.p-here
		if delta.length()>=best or n.state=="Recovering": continue
		if not n.alarm and delta.length()>.45 and front.dot(delta.normalized())<.57: continue
		if absf(n.actor.position.y-g.hero.position.y)>2.4: continue
		if not l.line_clear(g.hero.position+Vector3.UP*1.1,n.actor.position+Vector3.UP*1.1): continue
		best=delta.length()
		pick=n
	return pick
func nearest_distance():
	var n=_target()
	return n.p.distance_to(g.who(g.hero.position)) if n else INF
func strike():
	var n=_target()
	if not n: return false
	if not history.has(key):
		history[key]={"first":g.state.time,"heard":{},"hp":{},"down":{},"count":0}
	var r=record()
	r.count+=1
	r.heard[n.id]=true
	n.alarm=true
	n.hit=.29
	n.stun=.24
	_vacate(n)
	var toward=g.who(g.hero.position)-n.p
	g.body.rotation.y=atan2(toward.x,toward.y)
	g.battle.flash(n.actor.position+Vector3.UP)
	r.hp[n.id]=maxi(0,r.hp.get(n.id,85 if n.defend else 50)-18-g.state.power*6-g.state.rank*2-g.strike_bonus())
	var witness=-1
	for other in people:
		if n.id==other.id or r.down.get(other.id,0.)>g.state.time: continue
		if n.p.distance_to(other.p)<14 and _can_see(n.p,other.p):
			r.heard[other.id]=true
			other.alarm=true
			witness=other.id
	if r.hp[n.id]==0:
		r.down[n.id]=g.state.time+1.
		n.state="Recovering"
	if witness>=0:
		_speak(people[witness],"Guards! Over here!")
		g.note(people[witness].title+" raised the alarm in "+district_name()+".")
	else:
		_speak(n,"Stay back!")
		g.note(n.title+" was struck. No other witnesses.")
	last_news=g.clock+.8
	g.save_game()
	return true

func nearest():
	if not active or g.indoors or near_id<0 or near_distance>=3.1: return []
	if not is_instance_valid(people[near_id].actor): return []
	var n=people[near_id]
	if record().get("heard",{}).has(n.id): return ["village",n.id,"Make amends with "+district_name()]
	if n.job<0: return []
	# When the porter meets the cart, keep the outfitter and courier accessible.
	if key!=VALLEY:
		var here=g.who(g.hero.position)
		for i in 2:
			if people[i].p.distance_to(here)<1.25: return []
	return ["village",n.id,"Speak with "+n.title+"  ·  "+n.role]
func interact(target):
	var n=people[target[1]]
	petition=key
	if record().get("heard",{}).has(n.id):
		var amount=_fee()
		g.ask(district_name()+"   /   Local alarm","No trade until you make things right. Cover the injuries, bring timber for repairs or help rebuild for four hours.",[
			["v_fine","Pay "+str(amount)+" crowns   /   carrying "+str(g.state.coin)],
			["v_material","Give 3 timber   /   carrying "+str(g.state.wood)],
			["v_service","Work a four-hour shift   /   no charge"]])
		return
	var lines=["I patrol the road. We defend our own here. If anyone gets hurt, speak to a local to settle the debt.",
		"Our work changes with the land. I keep the tools sharp and the stock moving. You can buy supplies at the market.",
		"Before noon I haul provisions. In the evening we sit together and share the meal.",
		"After market I like to sit out and watch the road. The benches are open to everyone."]
	if key==VALLEY: lines[1]="I repair hulls and doors. Mira supplies timber, and merchants buy ore you bring back from the hills."
	g.ask(n.title+"   /   "+n.role+"   ·   "+n.state,lines[n.job],[])
func _fee():
	return mini(24,4+2*record().count)
func choose(action):
	if action not in ["v_fine","v_material","v_service"]: return false
	if petition!=key or not record(): return true
	if action=="v_fine":
		if g.state.coin<_fee():
			g.notify_user("Short on crowns. A work shift costs nothing.")
			return true
		g.state.coin-=_fee()
	elif action=="v_material":
		if g.state.wood<3:
			g.notify_user("Short on timber. A work shift costs nothing.")
			return true
		g.state.wood-=3
	else:
		g.state.time+=4.
	history.erase(key)
	for n in people:
		n.alarm=false
		n.route=-1
		n.cool=1.45
		n.hit=0.
		n.stun=0.
		if n.legacy:
			g.cast[n.id].schedule=""
			g.cast[n.id].way=[]
	speaker=-1
	caption=""
	g.note(district_name()+"   ·   Peace restored. Trade is open.")
	g.save_game()
	return true
