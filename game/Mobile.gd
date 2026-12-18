extends Node
# All rectangles and touch positions are in canvas units. Every finger owns
# its gesture until release, so a swipe across Strike never attacks.
var g
var h
var zones=[]
var fingers={}
var axis=Vector2.ZERO
var stick=Vector2.ZERO
var stick_id=-1
var camera_id=-1
var displayed=""
var page=0
var saved=""
const PAD=106.
const EDGE=32.
func init(game):
	g=game
	h=g.hud
	g.get_window().focus_exited.connect(clear)
	g.get_window().size_changed.connect(clear)
func clear():
	fingers.clear()
	axis=Vector2.ZERO
	stick_id=-1
	camera_id=-1
func value(k):
	if g.screen!="play": return 0.
	match k:
		KEY_W: return maxf(0.,-axis.y)
		KEY_S: return maxf(0.,axis.y)
		KEY_A: return maxf(0.,-axis.x)
		KEY_D: return maxf(0.,axis.x)
		KEY_SHIFT: return float(axis.length()>.91)
		KEY_SPACE,KEY_Q: return float(fingers.values().has(k))
	return 0.
func suspend():
	clear()
	if g.screen=="seed" or g.loading: return
	var ok=g.save_game()
	if g.screen=="play": pause_menu()
	saved="Saved locally" if ok else "Unable to save"
func pause_menu():
	clear()
	g.free_cursor()
	g.screen="pause"
	page=0
	saved=""
	h.queue_redraw()
func back():
	if g.screen=="play" and not g.edit: pause_menu()
	elif g.screen=="pause" and page: page=0
	elif g.screen=="pause": g.screen="play"
	elif g.screen=="console": g.console.close()
	elif g.screen=="seed": g.get_tree().quit()
	else: g.handle(KEY_ESCAPE)
	clear()
	h.queue_redraw()
func update_axis(p):
	axis=((p-stick)/PAD).limit_length(1.)
	if axis.length()<.13: axis=Vector2.ZERO
	elif g.seating.active: g.seating.stand()
func press(key):
	if g.screen=="console":
		var e=InputEventKey.new()
		e.pressed=true
		if key is String: e.unicode=key.unicode_at(0)
		else: e.keycode=key
		g.console.feed(e)
		return
	match key:
		"menu": pause_menu()
		"resume": g.screen="play"
		"actions": page=1
		"main": page=0
		"minus": g.zoom=minf(11.,g.zoom+1.)
		"plus": g.zoom=maxf(3.,g.zoom-1.)
		"save":
			saved="Saved locally" if g.save_game() else "Unable to save"
		"mute","quality":
			g.screen="play"
			g.handle(KEY_F7 if key=="mute" else KEY_F8)
			g.screen="pause"
			saved=g.message
		_:
			if g.screen=="pause":
				g.screen="play"
				if key in [KEY_P,KEY_ALT,KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_R]:
					g.edit=""
					g.preview.hide()
			g.handle(key)
	h.queue_redraw()
func map_tap(p):
	var m=InputEventMouseButton.new()
	m.button_index=MOUSE_BUTTON_LEFT
	m.pressed=true
	m.position=p
	if not h.atlas_input(m): h.clicked(p)
func feed(e):
	if e is InputEventMouse: return true
	if e is InputEventKey:
		if e.pressed and e.keycode in [KEY_ESCAPE,KEY_BACK]:
			back()
			return true
		if g.screen=="pause": return true
		return false
	if not (e is InputEventScreenTouch or e is InputEventScreenDrag): return false
	var id=e.index
	var p=e.position
	if e is InputEventScreenDrag:
		if not fingers.has(id): return true
		var action=fingers[id]
		if action is Dictionary and g.screen=="map":
			if not action.drag and action.start.distance_to(p)>9.: action.drag=true
			if action.drag:
				h.center-=(p-action.last)/maxf(h.chart_scale,.0001)
				action.last=p
				h.queue_redraw()
		if g.screen!="play": return true
		if id==stick_id: update_axis(p)
		elif id==camera_id:
			g.yaw-=e.relative.x*.004
			g.pitch=clampf(g.pitch+e.relative.y*.0037,-.18,1.22)
		return true
	if not e.pressed or e.canceled:
		var old=fingers.get(id)
		fingers.erase(id)
		if id==stick_id:
			stick_id=-1
			axis=Vector2.ZERO
		if id==camera_id: camera_id=-1
		if not e.canceled and old is Dictionary and g.screen=="map" and not old.drag:
			map_tap(p)
		return true
	if displayed!=g.screen: return true
	for item in zones:
		if not item[0].has_point(p): continue
		fingers[id]=item[1]
		press(item[1])
		if g.screen!=displayed: clear()
		return true
	if g.screen=="play":
		if p.x<minf(h.size.x*.4,355.) and p.y>h.size.y*.48 and stick_id==-1:
			stick_id=id
			if p.distance_to(stick)>PAD*1.32:
				stick=Vector2(clampf(p.x,PAD+12,minf(315.,h.size.x*.5-189.)),clampf(p.y,PAD+16,h.size.y-PAD-16))
			fingers[id]="move"
			update_axis(p)
		elif camera_id==-1:
			camera_id=id
			fingers[id]="look"
	elif g.screen=="map":
		if h.chart.has_point(p): fingers[id]={"start":p,"last":p,"drag":false}
		else: map_tap(p)
	elif g.screen=="recipes": g.recipes.click(p)
	else: h.clicked(p)
	if g.screen!=displayed: clear()
	return true

func chip(x,y,w,height,title,k,symbol="",accent=false):
	var area=Rect2(x,y,w,height)
	zones.append([area,k])
	var held=fingers.values().has(k)
	var bg=Color("356f68f2") if held else (Color("215355ed") if accent else h.GLASS)
	h.box(x,y,w,height,bg,h.GOLD if accent or held else h.EDGE,mini(24,int(height*.31)))
	var font_size=20 if symbol or height>62 else 18
	while font_size>13 and h.width(title,font_size)>w-15: font_size-=1
	if symbol: h.icon(symbol,Vector2(x+w*.5,y+height*.32),h.GOLD,1.34)
	h.line(title,x+(w-h.width(title,font_size))*.5,y+height*(.75 if symbol else .5)+font_size*.34,font_size,h.GOLD if accent else h.PAPER)
func start_frame():
	if displayed!=g.screen: clear()
	displayed=g.screen
	zones.clear()
func play():
	var w=h.size.x
	var y=h.size.y
	var bw=108. if w>=1100 else 88.
	var right=w-EDGE
	var p=right-3*bw-16
	chip(p,24,bw,76,"Pack",KEY_I,"pack")
	chip(p+bw+8,24,bw,76,"Map",KEY_M,"compass")
	chip(p+bw*2+16,24,bw,76,"Menu","menu","book")
	if stick_id==-1: stick=Vector2(EDGE+PAD+20,y-PAD-60)
	h.draw_circle(stick,PAD,Color("0a22286e"),true,-1,true)
	h.draw_arc(stick,PAD,0,TAU,64,h.EDGE,2.,true)
	h.draw_arc(stick,PAD-7,-1.97,-1.17,24,h.GOLD if axis.length()>.91 else h.DIM,5.,true)
	h.draw_circle(stick+axis*PAD*.75,43.,Color("1d4449d0"),true,-1,true)
	h.draw_arc(stick+axis*PAD*.75,43.,0,TAU,40,h.PAPER,2.,true)
	var bx=right-228
	var by=y-132
	if g.edit:
		chip(bx,by,108,92,"Turn",KEY_T)
		chip(bx+119,by,109,92,"Place",KEY_E,"timber",true)
		chip(bx,by-103,108,92,"Grid",KEY_P)
		chip(bx+119,by-103,109,92,"Done",KEY_ESCAPE)
		var width=minf(w-548,678.)
		var x=(w-width)*.5
		var step=width/4.
		for j in 4:
			chip(x+j*step+3,y-113,step-6,76,["‹ Plan","Plan ›","Lower","Raise"][j],[KEY_BRACKETLEFT,KEY_BRACKETRIGHT,KEY_PAGEDOWN,KEY_PAGEUP][j])
		return
	var use=KEY_E
	var label="Use"
	if g.skills.mounted:
		use=KEY_3
		label="Get off"
	elif g.seating.active: label="Stand"
	elif g.sneaking and g.skills.crouch_target():
		use=KEY_1
		label="Tame"
	elif not g.target and not g.climbing and not g.indoors and g.close_tree():
		use=KEY_C
		label="Climb"
	chip(bx,by,108,92,"Surface" if g.wet else ("Glide" if not g.grounded else "Jump"),KEY_SPACE)
	chip(bx+119,by,109,92,"Strike",KEY_Z,"blade")
	chip(bx,by-103,108,92,label,use,"",true)
	chip(bx+119,by-103,109,92,"Roll",KEY_X)
	chip(bx+119,by-206,109,92,"Guard",KEY_Q)
	if g.wet: chip(bx,by-206,108,92,"Dive",KEY_Y)
func menu():
	var x=(h.size.x-826)*.5
	var y=(h.size.y-665)*.5
	h.panel(x,y,826,665)
	h.line("On the trail" if page else "Journey paused",x+35,y+58,30,h.GOLD)
	h.line(saved,x+359,y+55,18,h.DIM)
	var rows=[
		["Continue","resume"],["Save","save"],["Actions ›","actions"],["Guide",KEY_H],
		["Build",KEY_B],["Free build  "+("on" if g.state.workshop else "off"),KEY_G],["Undo build",KEY_U],["Workshop",KEY_K],
		["Scrolls",KEY_O],["Wildlife",KEY_P],["Console",KEY_SLASH],["World seed",KEY_F2],
		["Sound","mute"],["Quality","quality"],["Zoom +","plus"],["Zoom −","minus"]
	]
	if page:
		rows=[
			["Continue","resume"],["‹ Menu","main"],["Sneak",KEY_ALT],["Eat",KEY_F],
			["Tame",KEY_1],["Follow / stay",KEY_2],["Ride / get off",KEY_3],["Release pet",KEY_6],
			["Wave",KEY_4],["Dance",KEY_5],["Climb",KEY_C],["Back to ridge",KEY_R]
		]
		if g.state.tools.has(4): rows.append(["Lantern",KEY_J])
	for j in rows.size():
		chip(x+33+(j%4)*192,y+93+floori(j/4.)*114,182,101,rows[j][0],rows[j][1],"",j==0)
	h.line("Drag to look. Push the stick to its rim to run. Hold Jump to glide.",x+36,y+606,19,h.DIM)
	h.line("Quality   "+["High","Balanced","Performance","Low"][g.profile_id]+"      ·      Sound   "+("off" if g.state.get("muted",false) else "on"),x+36,y+636,17,h.GOLD)
func seed():
	var x=(h.size.x-708)*.5
	var y=(h.size.y-478)*.5
	h.panel(x,y,708,478)
	h.icon("compass",Vector2(x+65,y+63),h.GOLD,2.3)
	h.line("F R O N T I E R",x+122,y+74,32)
	h.line("World seed",x+416,y+70,18,h.DIM)
	h.line(g.seed_text+"▏",x+538,y+73,26,h.GOLD)
	h.line("Choose a number or roll a seed. Every world saves separately.",x+39,y+133,19,h.DIM)
	for i in 10:
		var n=(i+1)%10
		chip(x+37+(i%5)*128,y+164+floori(i/5.)*95,120,85,str(n),KEY_0+n)
	chip(x+37,y+367,170,78,"Roll seed",KEY_N)
	chip(x+220,y+367,154,78,"Delete",KEY_BACKSPACE)
	var stored=FileAccess.file_exists("user://delta_v%d_%d.sav"%[g.land.VERSION,int(g.seed_text)])
	chip(x+387,y+367,282,78,"Loading…" if g.loading else ("Resume" if stored else "Set out"),KEY_ENTER,"",true)
func console():
	var c=g.console
	var w=minf(h.size.x-44.,1120.)
	var x=(h.size.x-w)*.5
	var y=(h.size.y-790)*.5
	h.panel(x,y,w,790)
	h.line("Trail console",x+30,y+47,25,h.GOLD)
	for i in c.example.size(): h.line(c.example[i],x+31,y+89+i*25,17,h.DIM)
	h.line(c.reply.left(67),x+32,y+238,17,h.GOLD)
	h.box(x+29,y+259,w-58,61,h.SUB)
	h.line(c.entry+"▏",x+43,y+298,21)
	var step=(w-50)/10.
	var rows=["1234567890","qwertyuiop","asdfghjkl-","zxcvbnm.:"]
	for i in rows.size():
		var start=x+(w-rows[i].length()*step)*.5
		for j in rows[i].length(): chip(start+j*step+4,y+338+i*86,step-8,78,rows[i][j],rows[i][j])
	var items=[["Close",KEY_ESCAPE],["History",KEY_UP],["Space"," "],["Delete",KEY_BACKSPACE],["Run",KEY_ENTER]]
	for j in items.size(): chip(x+29+j*step*2,y+688,step*2-8,75,items[j][0],items[j][1],"",j==4)
