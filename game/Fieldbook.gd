extends Control
var game
var region=0
var font=ThemeDB.fallback_font
const PAPER=Color("fff4d7")
const GOLD=Color("ffd185")
const INK=Color("102c32f7")
const DIM=Color("b4d3c9")
const EDGE=Color("dbbd7b99")
const SUB=Color("204448")
const GLASS=Color("102d32e6")
var buttons=[]
var styles={}
func box(x,y,w,h,fill,edge=Color.TRANSPARENT,radius=12):
	if w<=0 or h<=0: return
	var key=[fill,edge,radius]
	if not styles.has(key):
		var sb=StyleBoxFlat.new()
		sb.bg_color=fill
		sb.set_corner_radius_all(radius)
		if edge.a>0:
			sb.set_border_width_all(1)
			sb.border_color=edge
		if fill==INK or fill==GLASS:
			sb.shadow_color=Color("0d222755")
			sb.shadow_size=5
			sb.shadow_offset=Vector2(0,3)
		styles[key]=sb
	draw_style_box(styles[key],Rect2(roundf(x),roundf(y),roundf(w),roundf(h)))
func panel(x,y,w,h):
	box(x,y,w,h,INK,EDGE,16)
	box(x+6,y+6,w-12,h-12,Color.TRANSPARENT,Color("e8cfa32a"),11)
func icon(kind,p,col=PAPER,sz=1.):
	draw_set_transform(p,0,Vector2.ONE*sz)
	match kind:
		"heart":
			for i in [-1,1]: draw_circle(Vector2(i*4,-3),5,col,true,-1,true)
			glyph([-8,0,8,0,0,9],col)
		"bolt": glyph([1,-10,-8,2,-1,2,-3,10,8,-3,1,-3,5,-10],col)
		"sun":
			draw_circle(Vector2.ZERO,5,col,true,-1,true)
			for i in 8:
				var d=Vector2.RIGHT.rotated(i*PI/4.)
				draw_line(d*7,d*10,col,1.7,true)
		"moon":
			draw_circle(Vector2.ZERO,9,col,true,-1,true)
			draw_circle(Vector2(4,-3),8,INK,true,-1,true)
		"compass":
			draw_arc(Vector2.ZERO,9,0,TAU,32,col,1.5,true)
			glyph([6,-6,2,2,-6,6,-2,-2],col)
			draw_circle(Vector2.ZERO,1.4,INK)
		"pack":
			box(-8,-6,16,15,Color.TRANSPARENT,col,4)
			box(-4,-9,8,4,Color.TRANSPARENT,col,2)
			box(-6,2,12,5,col,Color.TRANSPARENT,2)
			draw_line(Vector2(-5,-2),Vector2(5,-2),col,1.5)
		"book":
			for i in [-1,1]:
				glyph([i,-6,9*i,-8,9*i,6,i,8],col)
				for j in [-3,0,3]: draw_line(Vector2(3*i,j),Vector2(7*i,j-1),SUB,1,true)
		"star": glyph([0,-11,3,-3,10,0,3,3,0,11,-3,3,-10,0,-3,-3],col)
		"blade":
			glyph([-6,2,5,-9,10,-10,9,-5,-2,6],col)
			draw_line(Vector2(-9,9),Vector2.ZERO,col,3,true)
			draw_line(Vector2(-9,0),Vector2(0,9),GOLD,2,true)
		"coin":
			draw_circle(Vector2.ZERO,9,col,true,-1,true)
			draw_arc(Vector2.ZERO,6,0,TAU,30,Color("ad6229"),1,true)
			glyph([0,-4,3,0,0,4,-3,0],Color("ad6229"))
		"bread":
			draw_set_transform(p,-.55,Vector2.ONE*sz)
			box(-11,-6,22,12,col,Color.TRANSPARENT,6)
			for i in [-5,0,5]: draw_line(Vector2(i,-6),Vector2(i+2,0),Color("b76336"),1.5,true)
		"timber":
			draw_set_transform(p,-.55,Vector2.ONE*sz)
			for j in [-4,4]:
				box(-10,j-3,20,7,col,Color.TRANSPARENT,3)
				draw_circle(Vector2(7,j+.5),3,PAPER,true,-1,true)
				draw_circle(Vector2(7,j+.5),1,col)
		"copper":
			glyph([-10,3,-5,-8,4,-9,10,1,5,8,-4,9],col)
			glyph([-10,3,-5,-8,4,-9,1,0],PAPER)
			glyph([1,0,10,1,5,8],Color("bd613f"))
	draw_set_transform(Vector2.ZERO)
func glyph(coords,col):
	var points=PackedVector2Array()
	for i in range(0,coords.size(),2): points.append(Vector2(coords[i],coords[i+1]))
	draw_colored_polygon(points,col)
func width(t,sz):
	return font.get_string_size(str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
func line(t,x,y,sz=17,c=PAPER):
	draw_string(font,Vector2(roundf(x),roundf(y)),str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)
func paragraph(t,x,y,w,sz=18):
	draw_multiline_string(font,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,w,sz,-1,PAPER)
func button(label,x,y,w,k):
	var rect=Rect2(x,y,w,39)
	var hover=not game.mobile and rect.has_point(get_local_mouse_position())
	if game.mobile:
		rect=rect.grow(2.)
		var parts=label.split("   ",false,1)
		if parts.size()==2 and parts[0] in ["Esc","M","I","O","K","F","P","Space","Tab","H"]: label=parts[1].strip_edges()
	box(x,y,w,39,Color("406660") if hover else SUB,GOLD if hover else Color("add8cc39"),8)
	line(label,x+13,y+25,16,GOLD if hover else PAPER)
	buttons.append([rect,k])
func clicked(at):
	for b in buttons:
		if b[0].has_point(at):
			game.handle(b[1])
			return
func _draw():
	if not game: return
	buttons.clear()
	var g=game
	var s=g.state
	var l=g.land
	var w=size.x
	var h=size.y
	var x=(w-670)*.5
	var y=h-294
	var time="Day %d    %02d:%02d"%[int(s.time/24)+1,int(s.time)%24,int(fmod(s.time,1.)*60)]
	if g.mobile:
		g.mobile.start_frame()
		if g.screen=="seed":
			g.mobile.seed()
			return
		if g.screen=="pause":
			g.mobile.menu()
			return
		if g.screen=="console":
			g.mobile.console()
			return
	if g.screen=="console":
		g.console.draw(self)
		return
	if g.screen=="wildlife":
		field_guide()
		return
	if g.screen=="seed":
		panel(x,h-228,670,187)
		icon("compass",Vector2(x+54,h-170),GOLD,2.4)
		line("F R O N T I E R",x+95,h-162,28,PAPER)
		line("World seed",x+400,h-168,16,DIM)
		line(g.seed_text+"▏",x+505,h-165,23,GOLD)
		line("Enter a number or roll a new world. Each seed keeps its own save.",x+36,h-122,16,DIM)
		button("N     Roll a seed",x+36,h-102,209,KEY_N)
		button("Enter     "+("Resume" if FileAccess.file_exists("user://delta_v%d_%d.sav"%[l.VERSION,int(g.seed_text)]) else "Set out"),x+396,h-102,235,KEY_ENTER)
		if g.loading: line("Drawing…",x+264,h-76,15)
		else: button("Q    Quit",x+259,h-102,121,KEY_Q)
		return
	if g.screen in ["trade","scrolls"]:
		g.market_book.draw(self)
		return
	if g.screen=="recipes":
		g.recipes.draw_book(self)
		return
	if g.screen=="inventory":
		panel(x,107,670,615)
		icon("pack",Vector2(x+52,159),GOLD,1.7)
		line("Inventory",x+88,168,30,PAPER)
		line("Rank %d    /    %s    /    %d of %d XP"%[s.rank,["Duelist","Keeper","Scout"][s.style],s.xp,s.rank*20],x+32,213,18,GOLD)
		for i in 4:
			var left=x+32+int(i%2)*311
			var top=239+int(i/2)*91
			box(left,top,292,78,SUB)
			icon(["coin","timber","copper","bread"][i],Vector2(left+34,top+39),[GOLD,Color("d5885f"),Color("efa06c"),Color("f8cd82")][i],1.65)
			line(["Crowns","Timber","Copper ore","Provisions"][i],left+69,top+45,18)
			line(str([s.coin,s.wood,s.ore,s.food][i]),left+217,top+47,22,GOLD)
		line("Health %d / %d     ·     Stamina %d / 100     ·     Field gear %d / 5"%[s.hp,g.max_hp(),s.energy,s.gear.size()],x+33,458,17,DIM)
		icon("blade",Vector2(x+47,496),GOLD)
		line("Travel blade  +%d      ·      Woven armor  +%d      ·      Glider"%[s.power,s.mail],x+72,503,17)
		icon("star",Vector2(x+47,541),GOLD)
		line("Sigils %d / 5      ·      "%s.sigils.size()+g.battle.sigil_summary(),x+72,547,17)
		button("O    Scrolls  ·  %d unread"%s.scrolls.size(),x+33,570,247,KEY_O)
		line(("Linen to "+l.town_name(s.cargo.to)) if s.cargo else "%d designs learned   ·   %d equipped"%[s.learned.size(),s.tools.size()],x+300,595,16,DIM)
		button("K    Craft and customize",x+33,637,293,KEY_K)
		button("F    Eat",x+341,637,140,KEY_F)
		button("I    Close",x+494,637,142,KEY_I)
		return
	if g.screen=="craft":
		panel(x,133,670,558)
		line("Travel pack   /   Workshop",x+29,181,26,GOLD)
		line("%d crowns     %d timber     %d copper     %d loaves"%[s.coin,s.wood,s.ore,s.food],x+30,225,18)
		button("O    Scrolls",x+230,622,133,KEY_O)
		line("Rank %d    ·    %d / %d experience    ·    Blade +%d    ·    Armor +%d"%[s.rank,s.xp,s.rank*20,s.power,s.mail],x+30,272,17,GOLD)
		for i in 3:
			button(["1   Temper blade    /    2 timber, %d copper"%(1+s.power),"2   Reinforce armor    /    1 timber, %d copper"%(2+s.mail),"3   Bake trail bread    /    1 timber for the fire"][i],x+30,310+i*55,610,KEY_1+i)
		button("4    "+["Duelist   /   +5 strike","Keeper   /   +25 HP","Scout   /   faster travel"][s.style],x+30,475,330,KEY_4)
		button("5    Change cape dye",x+375,475,265,KEY_5)
		button("6    Field recipes",x+372,622,269,KEY_6)
		paragraph(g.message if g.clock<g.until else "Gather copper from gold-veined rocks beyond the valley. Better equipment is worn automatically.",x+30,542,610)
		button("Esc    Leave",x+30,622,190,KEY_ESCAPE)
		return
	if g.screen=="help" and g.mobile:
		touch_guide()
		return
	if g.screen=="help":
		panel(x-42,56,754,h-112)
		icon("book",Vector2(x+10,104),GOLD,1.55)
		line("Traveler’s guide",x+42,112,28)
		line("/   Console     P   Wildlife",x+329,109,16,GOLD)
		var rows=[
			["WASD  /  Shift  /  Alt","Move or swim. Shift runs, Alt toggles sneaking."],
			["Space   /   C","Jump and hold to glide. C climbs a tree, Space leaps off."],
			["E   /   1 – 9","Talk, sit, stand, gather or search a cache. Numbers select."],
			["Y   /   Space","Dive or surface. On a boat W/S moves and A/D steers."],
			["V   /   Esc","Visible cursor. Drag with right mouse or turn at edges. Esc exits."],
			["L   /   Arrows","Capture mouse or use keyboard look. Wheel changes distance."],
			["Z   /   Q   /   X","Strike, guard or dodge. Ctrl also dodges."],
			["Mouse in capture","Left strikes, right guards, middle dodges. Use Q to guard in V."],
			["M   /   O   /   J","Atlas, scrolls or crafted lantern. Arrows browse pages."],
			["I   /   K   /   F","Inventory, workshop or eat. Press 6 in workshop for recipes."],
			["4   /   5   in workshop","Change fighting style or cape color."],
			["B   /   [   ]","Browse building plans. E places, Esc cancels."],
			["T   /   P","Rotate or toggle the 4 m building grid."],
			["PgUp   /   PgDn","Raise or lower pieces that support it."],
			["G   /   U","Toggle unlimited building or reclaim the last nearby piece."],
			["R","Return to Claybank Ridge."],
			["F2   /   F5","Choose a seed or save the current world."],
			["F7   /   F8","Mute sound or cycle quality. Current setting   ·   "+["High","Balanced","Performance","Low"][g.profile_id]]]
		for i in rows.size():
			if i in [4,8,11,15]: draw_line(Vector2(x-10,132+i*31),Vector2(x+679,132+i*31),Color("cecfac35"))
			line(rows[i][0],x-9,153+i*31,15,GOLD)
			line(rows[i][1],x+166,153+i*31,15)
		line("1 tame   2 stay / follow   3 ride   4 wave   5 dance   6 release",x-9,h-94,15,DIM)
		button("H    Close",x+514,h-119,158,KEY_H)
		return
	if g.screen=="map":
		draw_atlas(time)
		return
	if g.screen=="talk":
		var row_height=mini(74,int((h-360.)/maxi(1,g.options.size()))) if g.mobile else 45
		y=h-246-g.options.size()*row_height
		panel(x,y,670,h-y-34)
		line(g.heading,x+24,y+39,20,GOLD)
		paragraph(g.words,x+24,y+78,620)
		for i in g.options.size():
			if g.mobile: g.mobile.chip(x+22,y+154+i*row_height,624,row_height-6,g.options[i][1],KEY_1+i)
			else: button(str(i+1)+"     "+g.options[i][1],x+22,y+154+i*45,624,KEY_1+i)
		if g.mobile: g.mobile.chip(x+455,y-83,215,76,"Close",KEY_E)
		else: line("E    Close",x+25,h-55,15,DIM)
		return
	if g.screen=="duel":
		panel(x,h-154,670,119)
		line("Practice bout    /    tap Parry as the marker meets gold" if g.mobile else "Practice bout    /    press Space as the marker meets gold",x+28,h-112,18)
		draw_rect(Rect2(x+35,h-87,600,9),DIM)
		draw_rect(Rect2(x+285,h-87,169,9),GOLD)
		if g.mobile:
			g.mobile.chip(x+348,h-256,305,90,"Parry",KEY_SPACE,"",true)
			g.mobile.chip(x+32,h-256,305,90,"Close",KEY_ESCAPE)
		draw_circle(Vector2(x+35+600*fmod(g.duel_time,2.35)/2.35,h-83),10,PAPER)
		return
	var loc=l.zone(l.grid(player_position())).get_slice("  /",0)
	var daytime=fmod(s.time,24.)
	var clock_text="%02d:%02d"%[int(daytime),int(fmod(daytime,1.)*60)]
	box(20,20,236,92,GLASS,EDGE,16)
	icon("heart",Vector2(44,44),Color("ff856b"),.88)
	icon("bolt",Vector2(44,64),AQUA,.8)
	for i in 2:
		var v=[s.hp/g.max_hp(),s.energy/100.][i]
		var c=[Color("f97b5f"),Color("72dcb5")][i]
		var yy=39+21*i
		var hh=10-i*3
		box(62,yy,174,hh,Color("0a2025"),Color.TRANSPARENT,5)
		box(62,yy,174*clampf(v,0,1),hh,c,Color.TRANSPARENT,5)
		box(65,yy+1,168*clampf(v,0,1),2,Color("ffffff44"),Color.TRANSPARENT,1)
	icon("sun" if daytime>=6 and daytime<19 else "moon",Vector2(44,90),GOLD,.86)
	line(clock_text,62,95,15,GOLD)
	line(loc,119,95,14)
	var sky=s.weather.capitalize() if s.weather!="clear" else ""
	if sky:
		var needed=width(sky,14)+26
		box(20,116,needed,29,GLASS,EDGE,11)
		line(sky,33,136,14,GOLD)
	if g.mobile: g.mobile.play()
	else:
		# Reserve the actual glyph advance, then a full gap before the keycap.
		var names=["Pack","Map","Help"]
		var extent=0.
		for title in names: extent+=ceilf(width(title,14))
		var shelf=32+2*22+3*(20+7+12+20)+extent
		var limit=w*.5-170 if g.battle.enemy else w-300
		var compact=shelf>limit or w<960
		if compact: shelf=32+2*22+3*(20+9+20)
		var u=w-shelf-4
		box(w-shelf-20,20,shelf,48,GLASS,EDGE,14)
		for i in 3:
			icon(["pack","compass","book"][i],Vector2(u+10,44),GOLD,.9)
			u+=20
			if compact: u+=9
			else:
				u+=7
				line(names[i],u,49,14)
				u+=ceilf(width(names[i],14))+12
			keycap(["I","M","H"][i],u+10,44,20)
			u+=42
	if g.looking or g.free_look:
		draw_circle(Vector2(w*.5,h*.5),3.8,INK)
		draw_circle(Vector2(w*.5,h*.5),2.3,PAPER)
		var mode="Drag + edge turn" if g.free_look else "Captured"
		var tag=mode+"    ·    Esc releases"
		var mw=width(tag,14)+28
		box(w-mw-20,75,mw,30,GLASS,Color.TRANSPARENT,10)
		line(tag,w-mw-6,95,14,DIM)
	if g.until>g.clock and g.message:
		var sz=16
		while width(g.message,sz)>w-110 and sz>12: sz-=1
		var ww=minf(w-54,width(g.message,sz)+56)
		var left=(w-ww)*.5
		var toast=162 if g.mobile else (154 if sky else 126)
		box(left,toast,ww,40,GLASS,EDGE,20)
		icon("star",Vector2(left+21,toast+20),GOLD,.68)
		line(g.message,left+39,toast+25,sz)
	if g.battle.hurt>0: draw_rect(Rect2(0,0,w,h),Color(1,.14,.09,g.battle.hurt*.4))
	if g.battle.enemy and not g.indoors:
		var foe=g.battle.enemy
		var start=w*.5-116
		var gap=foe.p-g.who(g.hero.position)
		var yaw=wrapf(atan2(gap.x,-gap.y)+g.yaw,-PI,PI)
		var path="Ahead" if abs(yaw)<.23 else ("Right" if yaw>0 else "Left")
		if abs(yaw)>2.26: path="Behind "+path.to_lower()
		if not l.line_clear(g.cam.global_position,foe.actor.global_position+Vector3.UP): path+="  /  obscured"
		if foe.intent: path+="    ·    "+foe.intent
		box(start-14,20,260,86,GLASS,EDGE,14)
		line(foe.title,start,45,16,GOLD)
		var metres="%d m"%int(ceil(gap.length()))
		line(metres,start+232-width(metres,15),45,15,DIM)
		line(path,start,90,15,CORAL if foe.intent else PAPER)
		var loc3=foe.actor.global_position+Vector3.UP*(3.96 if foe.boss else 2.71)
		if not g.cam.is_position_behind(loc3):
			var pt=g.cam.unproject_position(loc3)
			pt.x=clampf(pt.x,23,w-23)
			pt.y=clampf(pt.y,184,h-111)
			draw_colored_polygon(PackedVector2Array([pt+Vector2(-8,-7),pt+Vector2(8,-7),pt+Vector2(0,5)]),CORAL)
		box(start,56,232,7,Color("0a2025"),Color.TRANSPARENT,4)
		box(start,56,232.*foe.hp/foe.max,7,Color("ed7053"),Color.TRANSPARENT,4)
	draw_heading()
	var alert=g.villages.status()
	if not alert and not g.skills.mounted and g.skills.checkpoint<0: alert=g.wildlife.status()
	if alert and not g.indoors:
		var size_alert=15
		if g.mobile:
			while width(alert,size_alert)>w-584 and size_alert>11: size_alert-=1
		var span=width(alert,size_alert)+44
		var top=h-229 if g.edit and g.mobile else (h-154 if g.edit else h-122)
		box((w-span)*.5,top,span,35,GLASS,EDGE,15)
		line(alert,(w-span)*.5+22,top+23,size_alert,GOLD)
	var hint=""
	var key=""
	if g.edit:
		key="E"
		hint="Place "+g.edit.capitalize()+"    ·    "+("Creative" if s.workshop else "%d / %d timber"%[g.price_of_plan(),s.wood])+"    ·    %.1f m"%g.lift_height+"    ·    "+("Grid" if g.snap_build else "Free")
	elif g.skills.mounted:
		key="3"
		hint="Push the stick to its rim to gallop" if g.mobile else "Dismount   ·   Shift to gallop"
	elif g.sneaking and g.skills.crouch_target():
		key="1"
		hint="Tame companion   ·   2 meals"
	elif g.target:
		key="E"
		hint=g.target[2]
	elif g.wet: hint="Dive below the waves or surface" if g.mobile else "Y   Dive     ·     Space   Surface"
	elif not g.indoors and g.close_tree():
		key="C"
		hint="Climb tree"
	elif not g.mobile and not g.looking and not g.free_look and g.clock<8:
		key="V"
		hint="Drag + edge turn     ·     L   Capture     ·     Arrows   Look"
	if hint:
		if g.mobile: key=""
		var sz=16
		if g.mobile:
			while width(hint,sz)>w-584 and sz>11: sz-=1
		var ww=width(hint,sz)+(74 if key else 44)
		var left=(w-ww)*.5
		var yy=h-176 if g.edit and g.mobile else (h-100 if g.edit else h-76)
		box(left,yy,ww,46,GLASS,EDGE,23)
		if key: keycap(key,left+25,yy+23,24)
		line(hint,left+(49 if key else 22),yy+29,sz)
		if g.edit and not g.mobile:
			var sub="[ ]   Plans     ·     T   Turn     ·     P   Grid     ·     PgUp / PgDn   Height     ·     Esc   Cancel"
			var ww2=width(sub,14)+36
			box((w-ww2)*.5,h-48,ww2,32,GLASS,Color.TRANSPARENT,14)
			line(sub,(w-ww2)*.5+18,h-27,14,DIM)
func keycap(t,x,y,sz=18):
	box(x-sz*.5,y-sz*.5,sz,sz,PAPER,Color.TRANSPARENT,5)
	var fs=roundi(sz*.69)
	line(t,x-width(t,fs)*.5,y+fs*.36,fs,INK)

# North-up atlas. Terrain is sampled only on opening, panning or zooming.
const SPANS=[72.,150.,340.,680.,1360.,2720.]
const TINT=[Color("9b984c"),Color("458c82"),Color("b76e3c"),Color("8297a1"),Color("407252")]
const AQUA=Color("77f8e0")
const CORAL=Color("ff8c6a")
var level=2
var center=Vector2.ZERO
var chart=Rect2()
var chart_scale=1.
var chart_texture
var last_chart=[]
var markers=[]
var actions=[]
var labels=[]
var captions=[]
var page=0
var contacts=false
var gazette=[]
func player_position():
	return game.who(game.outside if game.indoors else game.hero.position)
func center_map():
	center=player_position()
	page=0
	contacts=false
	gazette=[]
	var l=game.land
	var s=game.state
	var nearby=[]
	for k in s.visited:
		if k is Vector2i: nearby.append([l.post_center(k),l.site_name(k)])
	nearby.sort_custom(func(a,b):return a[0].distance_squared_to(center)<b[0].distance_squared_to(center))
	if s.cargo: gazette.append([l.post_center(s.cargo.to),"Cargo · "+l.town_name(s.cargo.to)])
	gazette.append([l.start,"Claybank Ridge"])
	var next=l.closest_post(center)
	if l.is_post(next): gazette.append([l.post_center(next),l.town_name(next)])
	for site in nearby:
		if site not in gazette: gazette.append(site)
func atlas_button(label,x,y,w,action):
	button(label,x,y,w,0)
	actions.append([buttons.pop_back()[0],action])
func set_pin(q,title):
	game.state.pin={"q":q,"title":title}
	game.save_game()
func atlas_input(e):
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP: return atlas_key(KEY_EQUAL)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: return atlas_key(KEY_MINUS)
		if e.button_index==MOUSE_BUTTON_RIGHT: return atlas_key(KEY_DELETE)
		if e.button_index==MOUSE_BUTTON_LEFT:
			for entry in actions:
				if entry[0].has_point(e.position):
					if entry[1] is Array:
						center=entry[1][0]
						set_pin(center,entry[1][1])
					else: atlas_key(entry[1])
					return true
			if chart.has_point(e.position):
				var spot=nearest_marker(e.position)
				if spot: set_pin(spot[1],spot[2])
				else: set_pin(center+(e.position-chart.get_center())/chart_scale,"Trail pin")
				return true
	if e is InputEventKey and e.pressed and not e.echo: return atlas_key(e.keycode)
	return false
func atlas_key(k):
	var step=SPANS[level]*.32
	match k:
		KEY_EQUAL,KEY_PLUS,KEY_KP_ADD: level=maxi(0,level-1)
		KEY_MINUS,KEY_KP_SUBTRACT: level=mini(SPANS.size()-1,level+1)
		KEY_LEFT: center.x-=step
		KEY_RIGHT: center.x+=step
		KEY_UP: center.y-=step
		KEY_DOWN: center.y+=step
		KEY_HOME,KEY_SPACE: center=player_position()
		KEY_TAB: contacts=not contacts
		KEY_DELETE,KEY_BACKSPACE:
			game.state.pin={}
			game.save_game()
		KEY_PAGEUP: page=maxi(0,page-1)
		KEY_PAGEDOWN: page=mini(int(maxi(0,gazette.size()-1)/5),page+1)
		_: return false
	queue_redraw()
	return true
func nearest_marker(p):
	var best=15.
	var picked=[]
	for m in markers:
		var d=p.distance_to(m[0])
		if d<best:
			picked=m
			best=d
	return picked
func map_at(q):
	return chart.get_center()+(q-center)*chart_scale
func chart_land(l):
	var key=[center,level,l.map_seed]
	if key!=last_chart:
		last_chart=key
		var n=180
		var pic=Image.create_empty(n,n,false,Image.FORMAT_RGB8)
		for j in n:
			var previous=0.
			for i in n:
				var q=center+Vector2(i+.5-n*.5,j+.5-n*.5)*SPANS[level]/n
				var k=l.grid(q)
				var h=l.height(q.x,q.y)
				var offset=q-Vector2(k)*l.TILE
				var c=TINT[l.sector(k)] if k!=Vector2i.ZERO else Color("779357")
				if maxf(absf(offset.x),absf(offset.y))>28:
					var sx=signi(int(offset.x))
					var sy=signi(int(offset.y))
					var tx=.5*smoothstep(28,55,absf(offset.x))
					var ty=.5*smoothstep(28,55,absf(offset.y))
					var a=TINT[l.sector(k+Vector2i(sx,0))]
					var b=TINT[l.sector(k+Vector2i(0,sy))]
					var d=TINT[l.sector(k+Vector2i(sx,sy))]
					c=c.lerp(a,tx).lerp(b.lerp(d,tx),ty)
				if h<.26: c=Color("306580").lerp(Color("64aeae"),smoothstep(-5.,.26,h))
				else:
					c=c.lerp(Color("f7e9c8"),smoothstep(15,34,h)*.72)
					c=c.lerp(Color("f3cf8e"),1.-smoothstep(.25,1.3,h))
					if i: c=c.lightened(clampf((h-previous)*.04,-.09,.09))
				pic.set_pixel(i,j,c)
				previous=h
		chart_texture=ImageTexture.create_from_image(pic)
	draw_texture_rect(chart_texture,chart,false)
	for road in l.routes:
		var a=map_at(road[0])
		var b=map_at(road[1])
		if chart.has_point(a) and chart.has_point(b): draw_line(a,b,Color("ffe3a9ce"),clampf(chart_scale*.65,1.,4.),true)
	draw_rect(chart,Color("e2c891"),false,1.)
func marker(q,title,c,r,show_label=false,shape="dot"):
	var p=map_at(q)
	if not chart.grow(-8).has_point(p): return
	markers.append([p,q,title])
	draw_circle(p,r+1.6,INK)
	if shape=="town":
		draw_colored_polygon(PackedVector2Array([p+Vector2(-r,0),p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(r*.74,0),p+Vector2(r*.74,r*.7),p+Vector2(-r*.74,r*.7),p+Vector2(-r*.74,0)]),c)
	elif shape=="boss":
		draw_colored_polygon(PackedVector2Array([p+Vector2(-r,0),p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r)]),c)
	else: draw_circle(p,r,c)
	if show_label: captions.append([p,title,c])
func draw_captions():
	for item in captions:
		var p=item[0]
		var title=item[1]
		var c=item[2]
		var text_width=width(title,13)+12
		for dy in [-31.,11.]:
			var rect=Rect2(clampf(p.x-text_width*.5,chart.position.x+2,chart.end.x-text_width-2),p.y+dy,text_width,20)
			if not chart.encloses(rect): continue
			if labels.any(func(other): return rect.intersects(other)): continue
			if markers.any(func(m):return rect.grow(8).has_point(m[0])): continue
			labels.append(rect.grow(2))
			box(rect.position.x,rect.position.y,text_width,20,Color("122537dc"),Color.TRANSPARENT,5)
			line(title,rect.position.x+6,rect.position.y+15,13,c)
			break
func tracking():
	var s=game.state
	if s.get("pin",{}): return s.pin
	if s.cargo: return {"q":game.land.post_center(s.cargo.to),"title":game.land.town_name(s.cargo.to)}
	return {}
func bearing(d):
	return ["N","NE","E","SE","S","SW","W","NW"][posmod(roundi(atan2(d.x,-d.y)*4./PI),8)]
func draw_heading():
	var dest=tracking()
	if not dest or game.indoors: return
	var delta=dest.q-player_position()
	var angle=atan2(delta.x,-delta.y)+game.yaw
	var t=dest.title+"    ·    "+("%d m  %s"%[roundi(delta.length()),bearing(delta)] if delta.length()>4 else "Here")
	var p=Vector2(size.x-50,132) if game.mobile else Vector2(size.x-38,size.y-(137 if game.edit else 116))
	var w=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+54
	box(p.x-w+18,p.y-17,w,34,GLASS,EDGE,15)
	line(t,p.x-w+30,p.y+5,15,GOLD)
	var dir=Vector2.UP.rotated(angle)
	if delta.length()>4: draw_colored_polygon(PackedVector2Array([p+dir*11,p-dir*7+dir.orthogonal()*7,p-dir*3,p-dir*7-dir.orthogonal()*7]),GOLD)
	else: draw_circle(p,6,GOLD)
func draw_atlas(time):
	var g=game
	var l=g.land
	var s=g.state
	var player=player_position()
	var side=minf(size.y-236.,size.x-344.)
	var x=(size.x-side-288.)*.5
	var y=(size.y-side-180.)*.5
	panel(x-20,y-10,side+328,side+198)
	line("Frontier   /   "+str(l.map_seed),x,y+34,22,GOLD)
	line(l.zone(l.grid(center)),x+259,y+33,16)
	line(time,x+side+127,y+33,15,DIM)
	chart=Rect2(x,y+58,side,side)
	chart_scale=side/SPANS[level]
	actions.clear()
	markers.clear()
	labels.clear()
	captions.clear()
	labels.append(Rect2(map_at(player)-Vector2.ONE*14,Vector2.ONE*28))
	labels.append(Rect2(x+5,y+63,35,40))
	labels.append(Rect2(x+5,chart.end.y-46,120,42))
	chart_land(l)
	var origin=l.grid(center)
	var reach=ceili(SPANS[level]*.5/l.TILE)+1
	for i in range(-reach,reach+1):
		for j in range(-reach,reach+1):
			var k=origin+Vector2i(i,j)
			if k==Vector2i.ZERO: continue
			var known=s.visited.has(k)
			var town=l.is_post(k)
			var boss=g.battle.is_boss(k) and not s.defeated.has(k)
			if level>=4 and not (known or town or boss): continue
			var title=l.site_name(k) if known or town else ("Warden" if boss else "Uncharted site")
			var color=CORAL if boss else (GOLD if town else (AQUA if known else PAPER))
			marker(l.post_center(k),title,color,7 if town or boss else (5 if known else 3),(known or town or boss) and level<=3,"town" if town else ("boss" if boss else "dot"))
			if known:
				var p=map_at(l.post_center(k))
				if chart.grow(-10).has_point(p): draw_arc(p,9,0,TAU,24,AQUA,1.7,true)
	if level<=1:
		for spot in [[l.near_town,"Claybank"],[l.market,"Salt Quay"],[l.ruins,"Rain court"],[l.tower,"Wind engine"],[l.landing(l.bridge,0),"Lift"],[l.landing(l.ford,0),"Plank road"]]:
			marker(spot[0],spot[1],GOLD,5,true)
		for n in g.cast: marker(n.at,g.NAMES[n.id],Color("efb6f1"),3,level==0)
	else: marker(l.near_town,"Claybank",GOLD,7,true,"town")
	if level==2: marker(l.tower,"Windmill",GOLD,4,true)
	if level<=2 and not g.aboard: marker(s.boat,"Skiff",AQUA,4,level<2)
	for b in s.builds: marker(b.q,b.kind.capitalize(),Color("ffffff"),4)
	if s.cargo: marker(l.post_center(s.cargo.to),"Linen delivery",GOLD,7,true)
	var p=map_at(player)
	if chart.grow(-12).has_point(p):
		draw_circle(p,11,INK)
		var dir=Vector2.UP.rotated(-g.yaw)
		draw_colored_polygon(PackedVector2Array([p+dir*10,p-dir*7+dir.orthogonal()*7,p-dir*4,p-dir*7-dir.orthogonal()*7]),AQUA)
	var dest=tracking()
	if dest:
		var target=map_at(dest.q)
		if chart.grow(-13).has_point(target):
			draw_arc(target,12,0,TAU,36,INK,5,true)
			draw_arc(target,12,0,TAU,36,GOLD,3,true)
			if chart.has_point(p): draw_dashed_line(p,target,GOLD,1.5,6.)
	draw_captions()
	box(x+8,y+66,29,34,INK,EDGE,7)
	line("N",x+16,y+89,16)
	var t=chart.end.y
	var unit=[10,25,50,100,200,400][level]
	box(x+8,t-44,unit*chart_scale+16,36,INK,EDGE,7)
	line(str(unit)+" m",x+16,t-23,13)
	draw_line(Vector2(x+16,t-16),Vector2(x+16+unit*chart_scale,t-16),PAPER,2)
	var right=chart.end.x+24
	var hover=nearest_marker(get_local_mouse_position())
	if contacts:
		line("Valley contacts",right,y+79,19,GOLD)
		for n in g.cast:
			var at=y+119+59*n.id
			line(g.NAMES[n.id]+"    ·    "+("friend" if n.trust>=2 else ("known" if n.met else "stranger")),right,at,16)
			line(n.schedule,right,at+21,14,DIM)
		paragraph("  •  ".join(s.notes.slice(0,2)).left(132),right,y+423,257,14)
	else:
		line("Destinations",right,y+78,19,GOLD)
		line("%d surveyed"%s.visited.size(),right+150,y+77,14,DIM)
		for i in 5:
			var idx=page*5+i
			if idx>=gazette.size(): break
			var spot=gazette[idx]
			var name=spot[1]
			while width(name,16)>174: name=name.left(-1)
			atlas_button(name+("…" if name!=spot[1] else ""),right,y+94+i*46,262,spot)
			var d=spot[0].distance_to(player)
			line(("%d m"%roundi(d)) if d<1000 else ("%.1f km"%(d*.001)),right+202,y+119+i*46,13,DIM)
		if gazette.size()>5:
			atlas_button("‹",right,y+324,47,KEY_PAGEUP)
			line("%d / %d"%[page+1,ceili(gazette.size()/5.)],right+72,y+349,15)
			atlas_button("›",right+155,y+324,47,KEY_PAGEDOWN)
		line("Village",right,y+397,15,GOLD)
		line("Boss",right+84,y+397,15,CORAL)
		line("Surveyed",right+154,y+397,15,AQUA)
		line("Tap to track. Drag to pan." if g.mobile else "Hover to identify, click to track.",right,y+428,15,DIM)
		if hover: line(hover[2],right,y+456,17)
		elif chart.has_point(get_local_mouse_position()):
			var q=center+(get_local_mouse_position()-chart.get_center())/chart_scale
			line(l.zone(l.grid(q)),right,y+456,15)
		if dest:
			var delta=dest.q-player
			line(dest.title.left(27),right,t-41,17,GOLD)
			line("%d m    %s"%[roundi(delta.length()),bearing(delta)],right,t-15,15)
		else: line("No active pin",right,t-15,15,DIM)
	atlas_button("−",x,t+16,46,KEY_MINUS)
	atlas_button("+",x+53,t+16,46,KEY_EQUAL)
	atlas_button("Space   Center",x+106,t+16,154,KEY_SPACE)
	atlas_button("Clear pin",x+267,t+16,112,KEY_DELETE)
	atlas_button("Tab   "+("Places" if contacts else "Contacts"),x+386,t+16,156,KEY_TAB)
	button("M   Close",right+133,t+16,129,KEY_M)
	line("Drag the map    ·    Tap to pin    ·    + and − zoom" if g.mobile else "Wheel   Zoom     ·     Arrows   Pan     ·     Right click   Clear pin",x,t+94,15,DIM)
	line("You    E %d    N %d"%[player.x,-player.y],right,t+94,15,AQUA)

func field_guide():
	var x=(size.x-720)*.5
	var y=(size.y-617)*.5
	panel(x,y,720,617)
	var names=game.recipes.SOURCE
	var seen=game.state.get("sightings",{})
	line(names[region],x+35,y+62,27,GOLD)
	line("%d / 44 species seen"%seen.size(),x+480,y+60,17)
	line("Watch from a distance. Approach slowly to record a sighting.",x+35,y+109,17,DIM)
	var data={"PREY":game.wildlife.PREY,"PREDATORS":game.wildlife.PREDATORS}
	if not data.has("PREDATORS"): return
	for c in 2:
		var left=x+33+c*338
		line("PREDATORS" if c else "PREY",left,y+160,16,GOLD)
		var group=data["PREDATORS" if c else "PREY"][region]
		for i in group.size():
			var top=y+177+i*58
			var observed=seen.has(group[i])
			box(left,top,318,49,SUB)
			icon("star",Vector2(left+24,top+24),GOLD if observed else Color("66878b"),.83)
			line(group[i].capitalize(),left+47,top+31,17,PAPER if observed else DIM)
	line("Use /track and a species name to pin a nearby habitat.",x+34,y+498,16,DIM)
	button("‹   Previous",x+34,y+539,156,KEY_LEFT)
	line("%d / 5"%(region+1),x+209,y+565,16,GOLD)
	button("Next   ›",x+280,y+539,144,KEY_RIGHT)
	button("P    Close",x+540,y+539,147,KEY_P)

func touch_guide():
	var x=(size.x-796)*.5
	var y=(size.y-734)*.5
	panel(x,y,796,734)
	icon("book",Vector2(x+55,y+56),GOLD,1.65)
	line("Touch guide",x+98,y+66,29)
	var rows=[
		["Move", "Drag the left stick. Push to its rim to run or gallop."],
		["Look","Swipe open space. Use Menu to change camera distance."],
		["Jump","Hold to glide while falling. Tap again to leap off a tree."],
		["Use","Talk, gather, sit, enter a house or board a skiff."],
		["Swim","Dive and Surface appear in water. Steer by dragging the stick."],
		["Fight","Tap Strike or Roll. Hold Guard just before a hit to parry."],
		["Companions","Sneak within three metres. Tame with two meals."],
		["Actions","Open Menu to sneak, ride, climb, eat or return to the ridge."],
		["Build","Choose a plan, turn it, change height and tap Place."],
		["Map","Drag to pan, use + and − to zoom. Tap a destination to pin."],
		["Town life","Shop for scrolls, read them in your pack and craft upgrades."],
		["Console","Use Menu to enter commands. The slash is already there."]]
	for i in rows.size():
		line(rows[i][0],x+37,y+126+i*43,18,GOLD)
		line(rows[i][1],x+194,y+126+i*43,17)
	game.mobile.chip(x+481,y+636,278,72,"Close",KEY_H)
