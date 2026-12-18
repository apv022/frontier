extends Node
var g
var s
var l
var entry="/"
var history=[]
var index=0
var reply=""
var example=["/time day   /time night   /time 18:30   /day 3","/weather clear | rain | storm | auto","/tp ridge | mill | market | village | pin | Flint Cross","/tp 110 -220   (east, south in metres)","/build on | off    /save","/track roe deer    /where    /help    /close"]
func init(game):
	g=game
	l=g.land
	s=g.state
func open():
	entry="/"
	index=history.size()
	reply=""
	g.free_cursor()
	g.screen="console"
func close():
	g.screen="play"
	entry="/"
func feed(e):
	if not e is InputEventKey or not e.pressed: return
	match e.keycode:
		KEY_ESCAPE: close()
		KEY_BACKSPACE: entry=entry.left(maxi(1,entry.length()-1))
		KEY_UP,KEY_DOWN:
			index=clampi(index+(-1 if e.keycode==KEY_UP else 1),0,history.size())
			entry=history[index] if index<history.size() else "/"
		KEY_ENTER,KEY_KP_ENTER:
			if e.echo: return
			if entry!="/":
				history.append(entry)
				if history.size()>32: history.pop_front()
			index=history.size()
			reply=run(entry)
			entry="/"
		_:
			if e.unicode>=32 and e.unicode<127 and entry.length()<55: entry+=String.chr(e.unicode)
	g.hud.queue_redraw()
func spot(name):
	var named={"ridge":l.start,"claybank":l.near_town,"mill":l.tower+Vector2(0,5),"windmill":l.tower+Vector2(0,5),"market":l.market,"salt quay":l.market,"ruins":l.ruins,"rain court":l.ruins,"home":l.start}
	if named.has(name): return named[name]
	if name=="pin": return s.pin.get("q",null)
	var p=g.who(g.outside if g.indoors else g.hero.position)
	if name=="village": return l.post_center(l.closest_post(p))+Vector2(0,8)
	var best=INF
	var out=null
	var keys=s.visited.keys()
	for center in [Vector2i.ZERO,l.grid(p)]:
		for i in range(-8,9):
			for j in range(-8,9): keys.append(center+Vector2i(i,j))
	for k in keys:
		if k==Vector2i.ZERO or l.site_name(k).to_lower()!=name: continue
		var q=l.post_center(k)+Vector2(0,6)
		if q.distance_to(p)<best:
			best=q.distance_to(p)
			out=q
	return out
func teleport(q):
	g.seating.stand()
	g.skills.dismount()
	g.climbing=[]
	g.aboard=false
	g.indoors=false
	g.edit=""
	g.preview.hide()
	g.diving=false
	g.wet=false
	g.motion=Vector3.ZERO
	g.vy=0.
	g.yaw=0.
	g.pitch=.24
	l.stream_land(q,true)
	g.hero.position=l.point(q)
	g.hero.position.y=maxf(.15,g.hero.position.y+.45)
	g.grounded=false
	g.update_world()
func run(text):
	if text.length()>56 or not text.begins_with("/"): return "Use /help for commands."
	var terms=text.substr(1).strip_edges().to_lower().split(" ",false)
	if not terms: return "Enter a command."
	var cmd=terms[0]
	var args=terms.slice(1)
	var arg=" ".join(args)
	var msg=""
	match cmd:
		"help": return "Enter runs a command. Use ↑ and ↓ for history."
		"close": close(); return ""
		"where":
			var q=g.who(g.outside if g.indoors else g.hero.position)
			return "Seed %d    East %.1f    South %.1f    %s"%[l.map_seed,q.x,q.y,l.zone(l.grid(q))]
		"tp","teleport":
			var q
			if args.size()==2 and args[0].is_valid_float() and args[1].is_valid_float():
				q=Vector2(float(args[0]),float(args[1]))
			else: q=spot(arg)
			if q==null: return "Name not found nearby or in the atlas. Try /tp village."
			if not q.is_finite() or maxf(absf(q.x),absf(q.y))>50000: return "Use coordinates within ±50,000 metres."
			teleport(q)
			msg="Arrived at %.1f, %.1f"%[q.x,q.y]
		"day":
			if arg=="": s.time=floor(s.time/24.)*24.+9.
			elif arg.is_valid_int() and int(arg)>0 and int(arg)<=9999: s.time=(int(arg)-1)*24.+fmod(s.time,24.)
			else: return "Use /day 1 through /day 9999."
		"night": s.time=floor(s.time/24.)*24.+22.
		"time":
			var hour={"dawn":6,"day":9,"noon":12,"dusk":18,"night":22,"midnight":0}.get(arg,-1)
			var parts=arg.split(":")
			if hour<0:
				if parts.size()>2 or not parts[0].is_valid_int(): return "Use /time day, night or HH:MM."
				hour=int(parts[0])
				if hour<0 or hour>23: return "Hours range from 0 to 23."
				if parts.size()==2:
					if not parts[1].is_valid_int() or int(parts[1])<0 or int(parts[1])>59: return "Minutes range from 0 to 59."
					hour+=int(parts[1])/60.
			s.time=floor(s.time/24.)*24.+hour
		"weather":
			if arg not in ["auto","clear","rain","storm","thunderstorm"]: return "Choose auto, clear, rain or storm."
			g.calendar.set_weather("storm" if arg=="thunderstorm" else arg)
			msg="Weather  ·  "+s.weather_mode
		"build","creative":
			if arg not in ["on","off"]: return "Use /build on or /build off."
			s.workshop=arg=="on"
			msg="Free building "+arg
		"track":
			if arg=="" or not g.wildlife.has_method("find_species"): return "Enter a species listed in the field guide."
			var found=g.wildlife.find_species(arg)
			if not found: return "No match here. Try another region or time of day."
			s.pin={"q":found.q,"title":found.title}
			msg="Atlas pin   ·   "+found.title
		"save": msg="Journey saved locally."
		_: return "Unknown command. Try /help."
	g.calendar.update()
	g.last_hour=-1
	if not msg: msg="Day %d    %02d:%02d"%[int(s.time/24)+1,int(s.time)%24,roundi(fmod(s.time,1.)*60)]
	close()
	g.notify_user(msg)
	g.save_game()
	return ""
func draw(h):
	var y=h.size.y-370
	h.panel(20,y,640,348)
	h.line("Trail console",43,y+41,21,h.GOLD)
	h.line("Enter   Run      Esc   Close",411,y+40,15,h.DIM)
	for i in example.size(): h.line(example[i],44,y+78+i*27,16)
	h.line(reply.left(66),44,y+254,15,h.GOLD)
	h.box(39,y+272,602,52,h.SUB)
	h.line(entry+"▏",51,y+306,17)
