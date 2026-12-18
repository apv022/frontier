extends RefCounted
const TITLES=["Runner’s boots","Reed fins","Copper pick","Cloud sail","Forester’s hooks"]
const SOURCE=["Saffron Downs","Blueglass Fen","Cinder Orchard","Cloudstep","Pine March"]
const EFFECT=["Faster steps and higher jumps","Swim faster at any depth","One extra ore per vein","Glide farther with the same lift","Climb faster and collect extra timber"]
const WOOD=[2,3,2,5,2]
const ORE=[2,1,4,2,3]
var g
var areas=[]
func draw_book(h):
	var x=(h.size.x-684)*.5
	var y=(h.size.y-642)*.5
	h.panel(x,y,684,642)
	h.line("Field recipes",x+32,y+53,29,h.GOLD)
	h.line("%d timber    /    %d copper"%[g.state.wood,g.state.ore],x+420,y+50,16)
	h.line("Survey a region’s central landmark to learn its design.",x+32,y+91,17,h.DIM)
	areas.clear()
	for i in 5:
		var top=y+114+i*81
		var rect=Rect2(x+29,top,626,72)
		areas.append(rect)
		var known=g.state.patterns.has(i)
		var done=g.state.gear.has(i)
		h.box(rect.position.x,top,626,72,Color("34565a" if rect.has_point(h.get_local_mouse_position()) else "233e44"))
		h.line(str(i+1),x+48,top+43,19,h.GOLD)
		h.line(TITLES[i],x+83,top+29,19)
		h.line(EFFECT[i] if known else "Discover "+SOURCE[i],x+83,top+54,15,h.DIM)
		h.line("Equipped" if done else ("%d wood  /  %d ore"%[WOOD[i],ORE[i]] if known else "Uncharted"),x+482,top+43,16,h.GOLD)
	h.line(g.message if g.until>g.clock else "Crafted gear is equipped permanently.",x+32,y+553,16)
	h.button("K    Workshop",x+32,y+578,189,KEY_K)
	h.button("Esc    Close",x+458,y+578,192,KEY_ESCAPE)
func click(pt):
	for i in areas.size():
		if areas[i].has_point(pt):
			make(i)
			return
	g.hud.clicked(pt)
func make(i):
	if g.state.gear.has(i): g.notify_user("Already equipped.")
	elif not g.state.patterns.has(i): g.notify_user("Survey a landmark in "+SOURCE[i]+".")
	elif g.state.wood<WOOD[i] or g.state.ore<ORE[i]: g.notify_user("Gather more timber or copper.")
	else:
		g.state.wood-=WOOD[i]
		g.state.ore-=ORE[i]
		g.state.gear[i]=true
		g.advance(14)
		g.note(TITLES[i]+" equipped.")
		g.save_game()
