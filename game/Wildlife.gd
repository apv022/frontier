extends Node3D
const Models=preload("res://FaunaModels.gd")
const Fur=preload("res://fauna.gdshader")
# Indexed in Basin.sector order. Stag and doe meshes represent one species.
const PREY=[
	["Hare","Field mouse","Roe deer","Quail","Pronghorn"],
	["Marsh rabbit","Muskrat","Teal","Frog","Grass carp"],
	["Jerboa","Rock hyrax","Sand grouse","Desert tortoise"],
	["Pika","Marmot","Mountain goat","Chamois"],
	["Moose","Red squirrel","Snowshoe hare","Grouse"]]
const PREDATORS=[
	["Gray wolf","Red fox","Kestrel","Badger","Grassland lion"],
	["Marsh harrier","Water snake","Otter","Alligator","Giant heron"],
	["Giant scorpion","Horned viper","Caracal","Monitor lizard"],
	["Snow leopard","Golden eagle","Mountain wolf","Giant centipede"],
	["Lynx","Brown bear","Great gray owl","Wolverine"]]
const WOLVES=["Gray wolf","Mountain wolf"]
const HUNTERS=["Grassland lion","Badger","Alligator","Giant scorpion","Horned viper","Caracal","Monitor lizard","Snow leopard","Giant centipede","Lynx","Brown bear","Wolverine","Giant heron","Water snake"]
const RAPTORS=["Kestrel","Marsh harrier","Golden eagle","Great gray owl"]
const FLIERS=["Quail","Teal","Sand grouse","Grouse","Giant heron"]
const SWIMMERS=["Teal","Frog","Muskrat","Otter","Alligator","Water snake"]
const HOPPERS=["Frog","Marsh rabbit","Hare","Snowshoe hare","Jerboa"]
const NOCTURNAL=["Gray wolf","Mountain wolf","Field mouse","Hare","Red fox","Badger","Marsh rabbit","Muskrat","Frog","Jerboa","Giant scorpion","Horned viper","Caracal","Snow leopard","Giant centipede","Lynx","Great gray owl","Snowshoe hare"]
const SMALL=["Hare","Field mouse","Quail","Marsh rabbit","Muskrat","Teal","Frog","Grass carp","Jerboa","Rock hyrax","Sand grouse","Pika","Marmot","Red squirrel","Snowshoe hare","Grouse"]
const ARMORED=["Desert tortoise","Alligator","Giant scorpion","Monitor lizard","Brown bear","Moose"]
const FAST=["Pronghorn","Chamois","Mountain goat","Roe deer","Grassland lion","Caracal","Snow leopard","Lynx"]
const SLOW=["Desert tortoise","Giant scorpion","Horned viper","Giant centipede","Water snake","Frog"]
var models=Models.new()
var g
var l
var groups={}
var plans={}
var scan=0.
var elapsed=0.
var current_day=0
var message=""
var origin=Vector2i(-9999,-9999)
var seeded=RandomNumberGenerator.new()
var danger=INF
var here=Vector2.ZERO
var night=false
var rain=false
var storm=false
var observed=""
var observe_time=0.
var closest=INF

func init(game):
	g=game
	l=g.land
	if not g.state.has("fauna"): g.state.fauna={}
	if not g.state.has("sightings"): g.state.sightings={}
	current_day=int(g.state.time/24.)
	seeded.seed=l.map_seed+2218

func actor(kind,scale_factor):
	var model=models.model(kind)
	var a=MeshInstance3D.new()
	a.mesh=model[0]
	a.material_override=ShaderMaterial.new()
	a.material_override.shader=Fur
	a.material_override.set_shader_parameter("pivot",model[1])
	a.scale=Vector3.ONE*scale_factor
	a.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a.extra_cull_margin=.6
	a.visibility_range_end=101.
	add_child(a)
	return a

func land_ok(p):
	if l.point(p).y<.39: return false
	if maxf(absf(p.x),absf(p.y))<52:
		for house in l.doors:
			if p.distance_squared_to(house)<23: return false
		if p.distance_squared_to(l.tower)<23: return false
	return true

func site(batch,k,index,delta,species,count,role):
	var center=l.post_center(k)
	var point=center+delta
	var id=Vector3i(k.x,k.y,index)
	var aquatic=species=="Grass carp"
	for i in 23:
		if (l.point(point).y<-.85 if aquatic else land_ok(point)):
			batch[id]=[point,species,count,role]
			return
		var radius=(1.+i*.018) if aquatic else maxf(.54,1.-i*.028)
		point=center+delta.rotated((i+1)*.63)*radius

func role_for(species):
	if species in WOLVES: return "pack"
	if species in HUNTERS: return "brute"
	return "hunter"

func tile_plan(k,batch,only=""):
	if k==Vector2i.ZERO:
		site(batch,k,0,Vector2(1.65,21.),"Roe deer",3,"herd")
		site(batch,k,1,Vector2(-8,17),"Hare",3,"herd")
		site(batch,k,2,Vector2(13,-14),"Quail",3,"herd")
		site(batch,k,3,Vector2(-14,20),"Red fox",1,"hunter")
		site(batch,k,4,Vector2(-9,l.river(-9)),"Grass carp",4,"herd")
		site(batch,k,5,Vector2(3,-25),"Kestrel",2,"hunter")
		return
	var region=l.sector(k)
	var v=absi(hash(Vector3i(k.x,k.y,l.map_seed+88)))
	var theta=v%12*PI/6.
	var n=PREY[region].size()
	var prey=PREY[region][(v>>6)%n]
	var second=PREY[region][((v>>6)+1+((v>>12)%(n-1)))%n]
	var predator=PREDATORS[region][(v>>14)%n]
	var pack=k==Vector2i(0,-1) or k==Vector2i(-1,-1)
	if pack and predator in WOLVES: predator=PREDATORS[region][1]
	if not only or only==prey:
		site(batch,k,0,Vector2(28,0).rotated(theta),prey,2 if prey=="Moose" else 3,"herd")
	if not only or only==second:
		site(batch,k,1,Vector2(-35,0).rotated(theta),second,2 if second not in SMALL else 4,"herd")
	if (not l.is_post(k) or predator in RAPTORS) and (not only or only==predator):
		var role=role_for(predator)
		var offset=Vector2(34,14).rotated(theta)
		if pack: offset=Vector2(24,-17)
		site(batch,k,2,offset,predator,3 if role=="pack" else 1,role)
	if pack and (not only or only=="Gray wolf"):
		site(batch,k,3,Vector2(-20,0) if k.x==0 else Vector2(0,-31).rotated(theta),"Gray wolf",3,"pack")

func find_species(species:String):
	var input=species.strip_edges().to_lower()
	var match_name=""
	for names in PREY+PREDATORS:
		for candidate in names:
			if input==candidate.to_lower(): match_name=candidate
	if not match_name: return {}
	species=match_name
	# Expand around the player, quitting as soon as later rings cannot win.
	var q=g.who(g.outside if g.indoors else g.hero.position)
	var k=l.grid(q)
	var best=INF
	var result={}
	for radius in range(31):
		if maxf(0.,radius-.5)*110.-66.>best: break
		for x in range(-radius,radius+1):
			for z in range(-radius,radius+1):
				if maxi(absi(x),absi(z))!=radius: continue
				var batch={}
				tile_plan(k+Vector2i(x,z),batch,species)
				for id in batch:
					var h=batch[id]
					if h[1]!=species: continue
					var available=false
					for slot in h[2]:
						if g.state.fauna.get(str(id)+"."+str(slot),-1)!=int(g.state.time/24.):
							available=true
							break
					if not available: continue
					var d=q.distance_to(h[0])
					if d<best:
						best=d
						result={"q":h[0],"title":species,"id":id}
	return result

func refresh(k):
	origin=k
	plans.clear()
	for x in range(-1,2):
		for z in range(-1,2): tile_plan(k+Vector2i(x,z),plans)

func spawn(id,plan):
	var anchor=plan[0]
	var pack=plan[3]=="pack"
	var kind=plan[1]
	var group={"home":anchor,"members":[],"role":plan[3],"state":"roam","target":anchor,"wait":.5,
		"timer":0.,"alarm":0.,"turn":0,"cool":.45,"provoke":0.,"focus":anchor,"name":kind,"lag":0.,
		"scent":0.,"fed":0.,"victim":null,"fish":kind=="Grass carp","swim":kind in SWIMMERS,"raptor":kind in RAPTORS,
		"flying":kind in FLIERS,"nocturnal":kind in NOCTURNAL,"speed":1.23 if kind in FAST else (.55 if kind in SLOW else 1.)}
	for i in plan[2]:
		var slot=str(id)+"."+str(i)
		if g.state.fauna.get(slot,-1)==current_day: continue
		var species=("Stag" if i==0 else "Doe") if kind=="Roe deer" else kind
		var p=anchor+Vector2((i-1)*1.72,1.33*(i%2)) if plan[2]>1 else anchor
		if group.fish:
			if l.point(p).y>-.61: p=anchor
		elif not land_ok(p): p=anchor
		var a=actor(species,1. if i==0 else .87+.04*i)
		a.position=l.point(p)
		var ground=a.position.y
		if group.fish: a.position.y=-.41
		if group.raptor: a.position.y=maxf(ground,0.)+7.5
		a.rotation.y=seeded.randf_range(-PI,PI)
		if i>0: a.material_override.set_shader_parameter("tint",Color("e8ccb0" if i==1 else "cddff4"))
		var hp=43 if pack else (59 if plan[3]=="brute" else 17)
		if kind in ARMORED: hp+=25
		var m={"p":p,"a":a,"kind":kind,"slot":slot,"hp":hp,"phase":i*1.8,"dir":Vector2.UP.rotated(-a.rotation.y),
			"stride":0.,"nod":0.,"hurt":0.,"stun":0.,"attack":0.,"mark":p,"rethink":0.,"slope":0.,"bank":0.,
			"offset":Vector2((i-1)*2.3,1.6*(i%2)),"y":ground,"avoid":0.,"lift":7.5 if group.raptor else 0.,"pivot":models.model(species)[1].x}
		group.members.append(m)
	groups[id]=group

func update_groups():
	var k=l.grid(here)
	if k!=origin: refresh(k)
	var day=int(g.state.time/24.)
	if day!=current_day:
		g.state.fauna.clear()
		current_day=day
		for id in groups.keys():
			if not groups[id].members: groups.erase(id)
	for id in groups.keys():
		var h=groups[id]
		if h.home.distance_to(here)>96:
			for m in h.members: m.a.queue_free()
			h.members.clear()
			groups.erase(id)
	for id in plans:
		if groups.has(id) or plans[id][0].distance_to(here)>77: continue
		spawn(id,plans[id])

func nearest():
	if not visible: return []
	var range_to=3.5
	var result=[]
	var q=g.who(g.hero.position)
	for h in groups.values():
		for m in h.members:
			var d=m.p.distance_to(q)
			if d<range_to and absf(m.a.position.y-g.hero.position.y)<2.2 and g.battle.clear_hit(m.p):
				range_to=d
				result=[h,m,d]
	return result

func nearest_distance():
	var pick=nearest()
	return pick[2] if pick else INF

func strike():
	var pick=nearest()
	if not pick: return false
	var h=pick[0]
	var m=pick[1]
	var delta=g.who(g.hero.position)-m.p
	g.body.rotation.y=atan2(delta.x,delta.y)
	g.battle.flash(m.a.position+Vector3.UP*minf(m.pivot,.9))
	m.hp-=15+g.state.power*7+g.state.rank*2+g.strike_bonus()+(5 if g.state.style==0 else 0)+(6 if g.battle.combo==0 else 0)
	m.hurt=.22
	m.attack=0.
	m.stun=.41
	h.provoke=9.
	h.victim=null
	h.state="pursue" if h.role in ["pack","brute"] else "flee"
	h.timer=3.
	h.focus=g.who(g.hero.position)
	if m.hp<=0:
		m.a.queue_free()
		h.members.erase(m)
		g.state.fauna[m.slot]=current_day
		g.state.food+=1
		g.advance(7 if h.role in ["pack","brute"] else 2)
		g.notify_user(h.name+"  ·  1 provision")
		g.save_game()
	else: g.notify_user(h.name+"  ·  %d HP"%m.hp)
	return true

func rival(h,radius):
	var hunter=h.role!="herd"
	var target=null
	for other in groups.values():
		if not other.members or hunter==(other.role!="herd"): continue
		var predator=h if hunter else other
		var prey=other if hunter else h
		if predator.role=="hunter" and prey.name not in SMALL: continue
		if prey.fish and not (predator.swim or predator.name in ["Giant heron","Marsh harrier"]): continue
		if prey.name=="Moose" and predator.name not in ["Gray wolf","Mountain wolf","Brown bear"]: continue
		if predator.state in ["rest","shelter","return","feed"]: continue
		var pos=h.members[0].p
		var dist=pos.distance_to(other.members[0].p)
		if dist<radius:
			radius=dist
			target=other
	return target

func hunt(h):
	var leader=h.members[0]
	if h.state=="hunt":
		if h.victim==null or h.victim.members.is_empty() or h.timer<=0 or h.home.distance_to(leader.p)>23.:
			h.victim=null
			h.state="roam"
			h.wait=0.
			h.scent=3.
			return
		var m=h.victim.members[0]
		h.target=m.p
		var d=leader.p.distance_to(m.p)
		if d<1.45 and absf(leader.a.position.y-m.a.position.y)<1.25:
			m.hp=0
			m.a.queue_free()
			h.victim.members.erase(m)
			g.state.fauna[m.slot]=current_day
			h.victim=null
			h.state="feed"
			h.fed=24.
			h.timer=3.
		return
	if h.scent<=0. and h.fed<=0.:
		h.scent=.55
		var victim=rival(h,(21. if h.nocturnal==night else 15.)*(.78 if rain else 1.))
		if victim!=null:
			h.target=victim.members[0].p
			h.victim=victim
			h.state="hunt"
			h.timer=4.5

func decide(h,dt):
	var pack=h.role=="pack"
	var hostile=pack or h.role=="brute"
	var leader=h.members[0]
	var nearest_member=leader
	var d=INF
	for m in h.members:
		var dist=here.distance_to(m.p)
		if dist<d:
			d=dist
			nearest_member=m
	var can_see=not (g.wet or g.aboard or g.climbing) and absf(nearest_member.a.position.y-g.hero.position.y)<4.5
	if d<19 and can_see:
		can_see=l.line_clear(nearest_member.a.position+Vector3.UP*.9,g.hero.position+Vector3.UP*1.1)
	h.wait-=dt
	h.timer-=dt
	h.scent-=dt
	h.fed-=dt
	h.provoke=maxf(0.,h.provoke-dt)
	h.cool=maxf(0.,h.cool-dt)
	if hostile:
		var aware=(15. if pack else 10.)*(.68 if storm else (.86 if rain else 1.))
		if g.get("sneaking"): aware*=.55
		if h.state=="rest": aware*=.62
		if h.state=="pursue":
			if can_see and d<(25. if h.provoke>0 else 21.): h.timer=3.5
			if here.distance_to(h.home)>37. or d>26. or h.timer<=0. or g.aboard or g.wet:
				h.state="return"
				h.timer=4.
				h.provoke=0.
				h.alarm=0.
				for m in h.members: m.attack=0.
		elif h.state=="return" and h.timer>0: pass
		elif d<aware and can_see and here.distance_to(h.home)<33.:
			h.state="watch"
			h.victim=null
			var wary=1. if d<6. else (.47 if d<10. or g.motion.length()>6 else -.18)
			h.alarm=clampf(h.alarm+dt*wary,0.,1.)
			if h.alarm>=1. or d<3.3:
				h.state="pursue"
				h.timer=3.5
				h.cool=.5
		else:
			h.alarm=maxf(0.,h.alarm-dt)
			if h.state in ["watch","return"]: h.state="roam"
		if h.state in ["watch","pursue","return"]:
			if d<danger and (d<16. or h.state=="pursue"):
				danger=d
				var label="Watching  ·  Keep distance" if h.alarm<.4 else "Warning  ·  Back away"
				if h.state=="return": label="Breaking off"
				if h.state=="pursue":
					label="Flanking" if pack and h.members.size()>1 else "Pursuing"
					for m in h.members:
						if m.attack>0: label="Lunge  ·  Guard or roll"
				message=(h.name+" pack" if pack else h.name)+"  ·  "+label
			return
	else:
		var notice=10. if g.motion.length()>5 else 6.
		if g.get("sneaking"): notice*=.43
		if rain: notice*=.72
		if d<notice and (can_see or (h.fish and g.wet)):
			h.state="flee"
			h.timer=2.6
			h.focus=here
			h.victim=null
		if h.state=="flee" and h.timer>0: return
		if h.state=="flee": h.wait=0.
	if h.role=="herd" and h.scent<=0.:
		h.scent=.24
		var threat=rival(h,10.)
		if threat!=null:
			h.state="flee"
			h.focus=threat.members[0].p
			h.timer=2.
			return
	# Fish school below the surface. Marsh animals stay active in rain.
	var refuge=(storm or (rain and (h.raptor or h.flying))) and not h.fish and not h.swim
	if refuge:
		h.victim=null
		h.state="shelter"
		h.target=h.home
		return
	if h.state=="shelter": h.wait=0.
	if h.state=="feed" and h.timer>0: return
	if h.state=="feed": h.wait=0.
	if h.state=="rest" and h.nocturnal==night: h.wait=0.
	if h.wait<=0. and h.state!="hunt":
		h.wait=seeded.randf_range(2.,4.4)
		if h.nocturnal!=night and seeded.randf()<.62:
			h.state="rest"
			h.wait+=4.
			h.target=h.home
		else:
			h.state="graze" if h.state=="roam" and h.role=="herd" and not h.fish else "roam"
			var radius=seeded.randf_range(4.,10.)*(.68 if rain and not h.swim else 1.)
			h.target=h.home+Vector2.from_angle(seeded.randf()*TAU)*radius
	if h.role!="herd" and h.state!="rest": hunt(h)

func move_member(h,m,i,dt):
	var a=m.a
	var d=here.distance_to(m.p)
	var speed=1.38
	var look=Vector2.ZERO
	var goal=h.target+m.offset
	m.hurt=maxf(0.,m.hurt-dt)
	m.stun=maxf(0.,m.stun-dt)
	m.rethink-=dt
	m.avoid-=dt
	var pack=h.role=="pack"
	match h.state:
		"watch":
			look=here-m.p
			speed=0.
		"pursue":
			speed=6.25 if pack else 4.2
			var active=h.turn%h.members.size()
			if m.attack>0:
				look=m.mark-m.p
				m.attack=maxf(0.,m.attack-dt)
				goal=m.mark
				speed=12. if m.attack<.23 else 0.
				if m.attack<=0.:
					if d<2.65 and m.mark.distance_to(here)<2.2 and g.battle.dodge<=.12 and g.battle.clear_hit(m.p):
						if g.battle.guard:
							if g.battle.parry_time>0:
								m.stun=1.6
								g.battle.flash(a.position+Vector3.UP)
							else: g.state.energy=maxf(0.,g.state.energy-13.)
						else:
							g.state.hp-=maxf(3.,(11 if pack else 16)-2*g.state.mail)
							g.battle.hurt=.37
					h.turn+=1
					h.cool=.71 if pack else 1.25
			elif i==active:
				goal=here
				if d<3.8 and h.cool<=0. and m.stun<=0. and g.battle.clear_hit(m.p):
					m.attack=.69
					m.mark=here
				if d<1.4: speed=0.
				# If the current lead is blocked, let a closer flanker commit.
				if pack and d>5. and h.cool<=0.:
					for j in h.members.size():
						if h.members[j].p.distance_to(here)<3.6 and h.members[j].attack<=0.:
							h.turn=j
							break
			else:
				var angle=(h.members[active].p-here).angle()+TAU*posmod(i-active,h.members.size())/h.members.size()
				goal=here+Vector2.from_angle(angle)*3.5
				if m.p.distance_to(goal)<.65: look=here-m.p
		"return":
			goal=h.home+m.offset
			speed=4.
		"hunt":
			goal=h.target+m.offset*.23
			speed=7.2 if pack else (9. if h.raptor else 5.7)
		"flee":
			speed=6.4
			goal=m.p+(m.p-h.focus).normalized()*6.+m.offset
			if m.p.distance_to(h.home)>19.: goal=h.home+m.offset
		"graze","feed":
			speed=0.
		"rest","shelter":
			goal=h.home+m.offset*.66
			speed=2.5 if h.state=="shelter" else 1.12
	if m.stun>0: speed=0.
	var flying=h.raptor or (h.flying and h.state in ["flee","hunt","pursue"])
	if h.raptor and h.state not in ["hunt","feed","flee"]:
		var turn=.36*elapsed+float(i)
		var arc=3.8 if h.state=="rest" else 12.
		goal=h.home+Vector2.from_angle(turn)*arc
		speed=5.7
	if h.state not in ["pursue","return"]: speed*=h.speed
	if rain and h.swim: speed*=1.25
	if speed>0 and goal.distance_squared_to(m.p)>.15:
		if m.avoid<=0.:
			var want=(goal-m.p).normalized()
			for n in h.members:
				var away=m.p-n.p
				if away.length_squared()<1.7: want+=away.normalized()*(1.4-away.length())*1.9
			m.dir=want.normalized()
		var next=m.p+m.dir*minf(speed*dt,m.p.distance_to(goal))
		var y=l.height(next.x,next.y)
		var blocked=false
		if h.fish: blocked=y>-.58
		elif not flying:
			blocked=(y<.2 and not h.swim) or absf(y-m.y)>maxf(.51,speed*dt*1.9)
			if not blocked and d<38 and y>.1:
				blocked=not l.line_clear(a.position+Vector3.UP*.63,Vector3(next.x,y+.63,next.y)+Vector3(m.dir.x,0,m.dir.y)*.35)
		if blocked:
			m.dir=m.dir.rotated(1.6 if i%2 else -1.6)
			m.avoid=.6
			speed=0.
		else:
			m.p=next
			m.y=y
			a.position=Vector3(next.x,y,next.y)
	else: speed=0.
	if look.length_squared()<.01: look=m.dir
	a.rotation.y=lerp_angle(a.rotation.y,atan2(-look.x,-look.y),minf(1.,dt*10))
	var swimming=h.swim and m.y<-.12
	if flying or swimming or h.fish:
		m.slope=0.
		m.bank=0.
	elif m.rethink<=0 and d<36:
		var forward=Vector2.UP.rotated(-a.rotation.y)
		var crossway=forward.orthogonal()
		var nose=m.p+forward*.55
		var tail=m.p-forward*.55
		m.slope=clampf(atan2(l.height(nose.x,nose.y)-l.height(tail.x,tail.y),1.1),-.55,.55)
		var left=m.p+crossway*.33
		var right=m.p-crossway*.33
		m.bank=clampf(atan2(l.height(right.x,right.y)-l.height(left.x,left.y),.66),-.45,.45)
		m.rethink=.12
	var moving=clampf(speed*.26,0.,1.)
	m.stride=lerpf(m.stride,moving,minf(1.,dt*13))
	m.phase+=dt*(3.4+speed*1.72)
	var dip=0.
	if h.state in ["graze","feed"]: dip=smoothstep(-.64,.28,sin(elapsed*1.45+i))
	if h.state in ["rest","shelter"]: dip=.44
	m.nod=lerpf(m.nod,dip,minf(1.,dt*4.))
	a.rotation.x=lerpf(a.rotation.x,m.slope+(.21 if m.hurt>0 else (-.16 if m.attack>.23 else 0.)),minf(1.,dt*12))
	a.rotation.z=lerpf(a.rotation.z,m.bank,minf(1.,dt*10))
	var foot=m.y-(1.-cos(a.rotation.x)*cos(a.rotation.z))*m.pivot
	if swimming: foot=-.23+.035*sin(m.phase)
	if h.fish: foot=clampf(-1.06+.77*sin(elapsed*1.34+i),m.y+.22,-.2)
	if h.raptor:
		var altitude=8.+1.7*sin(elapsed*.76+i)
		if h.state in ["rest","shelter"]: altitude=2.
		if h.state=="hunt": altitude=clampf(m.p.distance_to(h.target)*.54,.57,8.)
		if h.state=="feed": altitude=.66
		m.lift=move_toward(m.lift,altitude,dt*6.7)
		foot=maxf(0.,m.y)
	elif h.flying:
		var altitude=0.
		if h.state=="flee": altitude=2.8
		elif h.state in ["hunt","pursue"]: altitude=.69
		m.lift=move_toward(m.lift,altitude,dt*3.6)
		if m.lift>.08: foot=maxf(0.,m.y)
	a.position.y=foot+m.lift
	if m.kind in HOPPERS and not swimming: a.position.y+=maxf(sin(m.phase),0.)*.24*m.stride
	var stride=maxf(.3,m.stride) if flying or h.fish else m.stride
	var head=-2. if h.flying and m.lift>.08 else m.nod
	a.material_override.set_shader_parameter("pose",Vector4(m.phase,stride,head,elapsed*2.+i*3))
	a.material_override.set_shader_parameter("glow",1. if m.hurt>0 else (.66 if m.attack>0 else 0.))

func observe(h):
	for m in h.members:
		var d=here.distance_to(m.p)
		if d>16. or absf(g.hero.position.y-m.a.position.y)>13.: continue
		if h.fish and not g.wet and d>4.: continue
		if d>closest and g.state.sightings.has(h.name): continue
		if not l.line_clear(g.hero.position+Vector3.UP*1.45,m.a.position+Vector3.UP*minf(.8,m.pivot)): continue
		g.state.sightings[h.name]=true
		if d<closest:
			closest=d
			var action={"roam":"Roaming","graze":"Grazing","shelter":"Seeking cover","hunt":"Hunting","rest":"Resting","feed":"Feeding","flee":"Fleeing"}.get(h.state,"")
			if h.raptor and h.state=="roam": action="Circling"
			if h.fish and h.state=="roam": action="Schooling"
			observed=h.name+"  ·  "+action if action else ""

func tick(dt):
	visible=not g.indoors
	if not visible:
		message=""
		observed=""
		return
	elapsed+=dt
	if here.distance_to(g.who(g.hero.position))>7.: observe_time=0.
	here=g.who(g.hero.position)
	var hour=fposmod(g.state.time,24.)
	night=hour<6 or hour>=19
	storm=g.state.get("weather","clear")=="storm"
	rain=storm or g.state.get("weather","clear")=="rain"
	scan-=dt
	if scan<=0 or origin!=l.grid(here):
		update_groups()
		scan=.8
	danger=INF
	message=""
	observe_time-=dt
	if observe_time<=0:
		closest=9.
		observed=""
	for h in groups.values():
		if h.members.is_empty(): continue
		h.lag+=dt
		if h.home.distance_to(here)>43 and h.lag<.16 and h.state not in ["pursue","watch","return"]: continue
		decide(h,h.lag)
		for i in h.members.size(): move_member(h,h.members[i],i,h.lag)
		h.lag=0.
		if observe_time<=0: observe(h)
	if observe_time<=0: observe_time=.33

func status():
	return message if message else observed
