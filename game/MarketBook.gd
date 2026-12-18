extends Node
# Title, timber, copper, permanent effect. IDs are stable in saved inventories.
const DESIGNS=[
	["Trail sandals",2,1,"Run using 35% less stamina."],
	["Skiff rudder",3,1,"Increase skiff speed from 9 to 13 m/s."],
	["Orchard press",3,2,"Harvest four meals per garden each day."],
	["Linen harness",4,1,"Slow glider descent by 22%."],
	["Trail lantern",1,2,"Carry a warm light at night. Toggle with J."],
	["Camp kettle",1,1,"Restore 60 health per meal."],
	["Folding saw",2,3,"Spend one less timber on multi-log plans."],
	["Reef weights",1,2,"Dive faster and reach deeper riverbeds."],
	["Forager’s basket",3,1,"Gather a meal with every copper vein."],
	["Silk bindings",2,2,"Regain stamina 50% faster."],
	["Wind spring",2,3,"Launch higher from springs and glider spires."],
	["Scale lining",2,4,"Add 30 to maximum health."]]
const GOODS=["wood","food","ore"]
const UNITS=["timber","loaf","copper"]
var g
var s
var page=0
var feedback=""
var light=OmniLight3D.new()
func init(game):
	g=game
	s=g.state
	for field in ["scrolls","learned","tools","shops","caches"]:
		if not s.has(field): s[field]={}
	g.hero.add_child(light)
	light.position=Vector3(.35,1.31,.18)
	light.light_color=Color("ffc677")
	light.omni_range=7.8
	light.light_energy=2.05
	light.visible=false
func tick():
	var hour=fmod(s.time,24.)
	light.visible=s.tools.has(4) and s.get("lamp",true) and (g.indoors or g.submerged or hour<6.4 or hour>17.7)
func stall():
	var key=g.current_post if g.trade_name else g.speaker
	var day=int(s.time/24.)
	if not s.shops.has(key) or s.shops[key].day!=day:
		var rng=RandomNumberGenerator.new()
		rng.seed=hash([g.land.map_seed,key,day])
		var stock=[]
		var prices=[]
		for i in 3:
			stock.append(rng.randi_range(3,8) if i!=2 else rng.randi_range(1,5))
			prices.append([2,2,4][i]+rng.randi_range(0,2))
		var first=rng.randi_range(0,11)
		s.shops[key]={"day":day,"stock":stock,"price":prices,"plans":[first,(first+5)%12,(first+8)%12]}
	return s.shops[key]
func cost(i,sale=false):
	var price=stall().price[i]
	if sale: return maxi(1,price-2)
	var trusted=s.outpost_trust.get(g.current_post,0)>=2 if g.trade_name else g.cast[g.speaker].trust>=2
	return price+g.trade_fee()-(1 if trusted and price>2 else 0)
func owned(id): return s.scrolls.has(id) or s.learned.has(id)
func scroll_price(id): return 3+DESIGNS[id][2]+g.trade_fee()
func feedback_line(text):
	feedback=text
	g.notify_user(text)
func order(i):
	var store=stall()
	if i>=6:
		var id=store.plans[i-6]
		if owned(id): return feedback_line("You already have this design.")
		var price=scroll_price(id)
		if s.coin<price: return feedback_line("You need %d crowns."%price)
		s.coin-=price
		s.scrolls[id]=true
		page=int(id/4)
		feedback_line("Purchased "+DESIGNS[id][0]+". Open O to read the scroll.")
	else:
		var j=i%3
		var sale=i>=3
		var item=GOODS[j]
		var price=cost(j,sale)
		if sale:
			if s[item]<=0: return feedback_line("None in your pack.")
			s[item]-=1
			s.coin+=price
			store.stock[j]+=1
		else:
			if store.stock[j]<=0: return feedback_line("Sold out. Stock returns tomorrow.")
			if s.coin<price: return feedback_line("You need %d crowns."%price)
			s.coin-=price
			store.stock[j]-=1
			s[item]+=1
		feedback_line(("Sold " if sale else "Bought ")+UNITS[j]+" for %d crowns."%price)
	if not store.has("met"):
		store.met=true
		g.advance(5)
		if g.trade_name: s.outpost_trust[g.current_post]=s.outpost_trust.get(g.current_post,0)+1
		else: g.cast[g.speaker].trust+=1
	g.save_game()
func discover(k):
	if s.caches.has(k): return
	s.caches[k]=true
	var i=absi(hash([k,g.land.map_seed]))%12
	for offset in 12:
		var id=(i+offset)%12
		if owned(id): continue
		s.scrolls[id]=true
		page=int(id/4)
		g.note("Found "+DESIGNS[id][0]+"   ·   O to read the scroll")
		g.save_game()
		return
	s.coin+=2
	g.notify_user("The cache held two extra crowns.")
	g.save_game()
func open():
	for i in 12:
		if s.scrolls.has(i):
			page=int(i/4)
			break
	g.screen="scrolls"
	g.free_cursor()
	feedback="Read a scroll, then select it again to craft its design."
func use(id):
	var d=DESIGNS[id]
	if s.tools.has(id): return feedback_line("Already equipped.")
	if s.scrolls.has(id):
		s.scrolls.erase(id)
		s.learned[id]=true
		feedback_line("Learned "+d[0]+". Select again to craft.")
	elif not s.learned.has(id): return feedback_line("Visit merchants or inspect survey stones outside towns.")
	elif s.wood<d[1] or s.ore<d[2]: return feedback_line("You need %d timber and %d copper."%[d[1],d[2]])
	else:
		s.wood-=d[1]
		s.ore-=d[2]
		s.tools[id]=true
		if id==11: s.hp=minf(g.max_hp(),s.hp+30)
		s.crafted+=1
		g.advance(10)
		feedback_line("Equipped "+d[0]+". "+d[3])
	g.save_game()
func handle(k):
	if k==KEY_O: g.screen="play"
	elif k in [KEY_LEFT,KEY_RIGHT]:
		page=posmod(page+(1 if k==KEY_RIGHT else -1),3)
		feedback="Visit outfitters or inspect survey stones to collect scrolls."
	elif k>=KEY_1 and k<=KEY_4: use(page*4+k-KEY_1)
	elif k==KEY_I: g.screen="inventory"
	elif k==KEY_K: g.screen="craft"
func draw(h):
	var x=roundf((h.size.x-736)*.5)
	var y=roundf((h.size.y-670)*.5)
	h.panel(x,y,736,670)
	var shop=g.screen=="trade"
	var title=(g.trade_name if g.trade_name else g.NAMES[g.speaker])+"   /   Merchant" if shop else "Scroll collection"
	h.icon("coin" if shop else "book",Vector2(x+48,y+47),h.GOLD,1.45)
	h.line(title,x+81,y+57,26,h.PAPER)
	if not shop: h.line("%d of 12 learned"%s.learned.size(),x+533,y+55,17,h.GOLD)
	for i in 4:
		var xx=x+45+i*170
		h.icon(["coin","timber","copper","bread"][i],Vector2(xx,y+101),h.GOLD)
		h.line(str(s[["coin","wood","ore","food"][i]])+" "+["crowns","timber","copper","meals"][i],xx+21,y+107,16)
	h.draw_line(Vector2(x+30,y+128),Vector2(x+706,y+128),h.EDGE)
	if shop:
		var shopdata=stall()
		h.line("BUY   /   Today's stock",x+36,y+164,15,h.GOLD)
		h.line("SELL   /   From your pack",x+383,y+164,15,h.GOLD)
		for i in 3:
			var top=y+178+i*49
			var buy="%d   %s    ·    %d cr    (%d left)"%[i+1,UNITS[i].capitalize(),cost(i),shopdata.stock[i]]
			h.button(buy,x+32,top,322,KEY_1+i)
			h.button("%d   %s    ·    %d cr"%[4+i,UNITS[i].capitalize(),cost(i,true)],x+382,top,322,KEY_4+i)
		h.line("RECIPE SCROLLS",x+36,y+353,15,h.GOLD)
		for i in 3:
			var id=shopdata.plans[i]
			var d=DESIGNS[id]
			var top=y+368+i*57
			h.button("%d   "%(i+7)+d[0],x+32,top,239,KEY_7+i)
			h.line("Owned" if owned(id) else "%d cr"%scroll_price(id),x+285,top+24,15,h.GOLD)
			h.paragraph(d[3],x+362,top+14,336,14)
		h.button("O    Read scrolls",x+32,y+592,224,KEY_O)
	else:
		for i in 4:
			var id=page*4+i
			var d=DESIGNS[id]
			var top=y+150+i*97
			h.box(x+31,top,674,87,h.SUB)
			h.line(d[0],x+50,top+30,18,h.GOLD)
			h.line("%d timber  ·  %d copper"%[d[1],d[2]],x+286,top+30,15,h.DIM)
			h.line(d[3],x+50,top+63,15)
			var verb="Equipped" if s.tools.has(id) else ("Craft" if s.learned.has(id) else ("Read" if s.scrolls.has(id) else "Locked"))
			h.button("%d   "%(i+1)+verb,x+529,top+24,156,KEY_1+i)
		h.button("‹   Previous",x+33,y+592,143,KEY_LEFT)
		h.line("%d / 3"%(page+1),x+194,y+618,16,h.GOLD)
		h.button("Next   ›",x+250,y+592,128,KEY_RIGHT)
	h.line(feedback.left(78),x+36,y+566,15,h.DIM)
	h.button("Esc    Leave",x+539,y+592,164,KEY_ESCAPE)
