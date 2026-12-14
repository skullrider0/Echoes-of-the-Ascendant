extends RefCounted

const MAP=preload("res://frontier.gd")
const SUPPLIES=["iron","coal","wood","herb","berry","wheat","cap","salt"]
const PATCHES=[
	["iron","herb","berry"],["iron","coal","iron"],["wheat","salt","berry"],
	["salt","herb","wood"],["cap","herb","berry"],["wheat","wood","wheat"],
	["coal","iron","wood"],["cap","coal","salt"]]
const GAME=["stag","boar","hare","boar","stag","hare","boar","stag"]
const MEALS=["bread","skewer","soup","stew","pie"]
const LABELS={"cap":"mushroom","ore":"sky ore","cores":"core","pick":"Miner’s pick","sickle":"Gatherer’s sickle","boots":"Trail boots","guard":"Steel lining","prism":"Starsteel charm","bread":"Berry bread","skewer":"Roast skewer","soup":"Forest soup","stew":"Hunter’s stew","pie":"Harvest pie"}
const BENEFITS=["Heal 30 HP","Heal 20 HP   /   +8 damage","Heal 20 HP   /   −4 damage taken","Heal 45 HP   /   +12 damage","Heal 25 HP   /   +1 harvest yield"]
const FORGE=[
	["ingot",{"iron":2,"coal":1},"Refine metal"],
	["coal",{"wood":2},"Charcoal   •   makes 2"],
	["pick",{"ingot":2,"wood":2},"+1 mineral yield"],
	["sickle",{"ingot":1,"wood":2},"+1 plant yield"],
	["boots",{"hide":2,"ingot":1},"+0.7 movement speed"],
	["guard",{"ingot":3,"hide":2},"−3 damage taken"],
	["prism",{"ingot":4,"ore":3,"cores":3},"+7 damage   •   Smith Lv 3"]]
const COOK=[
	["bread",{"wheat":1,"berry":1},BENEFITS[0]],
	["skewer",{"meat":1,"wood":1},BENEFITS[1]],
	["soup",{"cap":1,"herb":1,"salt":1},BENEFITS[2]],
	["stew",{"meat":2,"herb":1,"salt":1},BENEFITS[3]],
	["pie",{"wheat":2,"berry":2,"cap":1},BENEFITS[4]]]
const TOOLS=["pick","sickle","boots","guard","prism"]
var g
var d
var objects=[]
var stations=[]
var animals=[]
var book
var page=0
var note=""
var track=""
var clock=0.
var readout
var meal_cd=0.
var hammer
var marker
var sweet_spot
var stroke=0.

static func defaults(state):
	for key in SUPPLIES+MEALS+TOOLS+["meat","hide","ingot","gather","hunt","smith","cook","buff","remaining","deliveries"]:
		if not state.has(key): state[key]=0
	if not state.has("trade_version"): state.trade_version=1

static func valid(obj):
	if obj.get("trade_version",1)!=1 or obj.get("buff",0)>5 or obj.get("remaining",0)>300: return false
	for k in TOOLS:
		if obj.get(k,0)>1: return false
	return true

func title(key):
	return LABELS.get(key,key.capitalize())

func rank(key):
	return mini(10,1+int(d[key]/4.))

func earn(key):
	g.card.record(key)
	g.talents.fire(key)
	var old=rank(key)
	d[key]+=1
	if rank(key)>old: g.say("Profession   /   %s reached Lv %d"%[key.capitalize(),rank(key)])

func bonus(id):
	return d.buff==id and d.remaining>0

func build(world):
	g=world
	d=g.data
	defaults(d)
	clock=d.remaining
	book=g.panel(155,50,970,620,"f8e8be")
	book.get_parent().color=Color("0b1828fc")
	book.add_theme_font_size_override("font_size",18)
	book.get_parent().hide()
	hammer=ColorRect.new()
	book.get_parent().add_child(hammer)
	hammer.color=Color("633544")
	hammer.position=Vector2(42,538)
	hammer.size=Vector2(880,20)
	sweet_spot=ColorRect.new()
	hammer.add_child(sweet_spot)
	sweet_spot.color=Color("35cead")
	marker=ColorRect.new()
	hammer.add_child(marker)
	marker.size=Vector2(6,28)
	marker.color=Color.WHITE
	hammer.hide()
	readout=g.panel(22,123,485,49,"aff4ce")
	readout.get_parent().hide()
	var art=preload("res://field_art.gd").new()
	art.g=g
	for i in 2:
		var station=art.workshop(Vector3(-4.6 if i==0 else 4.6,0,15.5),i)
		var obj={"a":station,"title":"Smithy" if i==0 else "Camp kitchen","station":i}
		stations.append(obj)
		objects.append(obj)
		g.tag(station,obj.title,2.8)
	for i in 8:
		var origin=MAP.location(i)
		for j in 6:
			var offset=Vector3((j%3-1)*5.5+1,0,7+5*int(j/3.))
			spawn_patch(art,origin+offset,PATCHES[i][j%3])
		for side in [-1,1]:
			spawn_game(art,origin+Vector3(11*side,0,7),GAME[i])
	for row in [[-5,20,"wood"],[5,21,"berry"],[-5,24,"iron"],[5,25,"wheat"],[-5,27,"coal"],[4,29,"herb"]]:
		spawn_patch(art,Vector3(row[0],0,row[1]),row[2])
	spawn_game(art,Vector3(-9,0,30),"hare")
	spawn_game(art,Vector3(9,0,31),"hare")

func spawn_patch(art,v,key):
	var a=art.patch(v,key)
	var obj={"a":a,"key":key,"title":"Harvest "+title(key),"cool":0.}
	g.tag(a,title(key),1.65).visibility_range_end=11
	objects.append(obj)

func spawn_game(art,v,key):
	var animal=art.animal(v,key)
	var life={"hare":18,"stag":48,"boar":72}[key]
	animal.merge({"key":key,"home":v,"hp":life,"life":life,"cool":0.,"fear":0.,"phase":float(animals.size()),"label":g.tag(animal.a,title(key),1.95)})
	animal.label.visibility_range_end=16
	animals.append(animal)

func mineral(key):
	return key in ["iron","coal","salt","ore"]

func amount(key):
	return 1+((d.pick+d.prospecting) if mineral(key) else d.sickle)+int(bonus(5))+int(rank("gather")>=4)

func harvest(key):
	var n=amount(key)
	d[key]+=n
	earn("gather")
	g.talents.fire(key)
	g.talents.fire("mine" if mineral(key) else "plant")
	g.say("Gathering   +%d %s   /   %d held"%[n,title(key),d[key]])
	g.tone(740)
	g.save()

func use(obj):
	if obj.has("station"):
		open(obj.station+1)
		return
	if obj.cool>0 or not obj.a.visible: return
	obj.cool=35.
	obj.a.hide()
	harvest(obj.key)

func near_station(i):
	return not g.choir.wave and g.hero.position.distance_to(stations[i].a.position)<3.2

func ingredients(cost):
	var words=[]
	for k in cost: words.append("%d %s"%[cost[k],title(k)])
	return " + ".join(words)

func craft(kind,i):
	var rows=FORGE if kind==1 else COOK
	if i<0 or i>=rows.size(): return
	if not near_station(kind-1):
		note="Visit the "+stations[kind-1].title+" beside the village entrance."
		return
	var item=rows[i][0]
	var cost=rows[i][1]
	if item in TOOLS and d[item]:
		note="Already equipped."
		return
	if item=="prism" and rank("smith")<3:
		note="Requires Smith Lv 3. Smelt ingots and charcoal to practice."
		return
	var missing={}
	for k in cost:
		if d[k]<cost[k]: missing[k]=cost[k]-d[k]
	if not missing.is_empty():
		note="Missing   /   "+ingredients(missing)
		return
	for k in cost: d[k]-=cost[k]
	var output=2 if item=="coal" or (kind==2 and rank("cook")>=4) else 1
	d[item]+=output
	earn("smith" if kind==1 else "cook")
	if kind==2: g.talents.fire(item)
	elif item=="ingot": g.talents.fire("smelt")
	elif item=="coal": g.talents.fire("charcoal")
	note="Made %d × %s   /   %d held"%[output,title(item),d[item]]
	if item in TOOLS: note+="   •   Equipped"
	g.tone(580 if kind==1 else 790)
	g.save()

func eat(i):
	if i<0 or i>=MEALS.size(): return
	var k=MEALS[i]
	if not d[k]:
		note="No "+title(k)+" in the pack."
		return
	if meal_cd>0:
		note="Wait %d more seconds before eating."%ceili(meal_cd)
		return
	if i==0 and g.hp>=100:
		note="Already at full health."
		return
	d[k]-=1
	g.talents.fire("meal")
	meal_cd=5.
	g.hp=minf(100,g.hp+[30,20,20,45,25][i])
	if i>0:
		d.buff=i+1
		d.remaining=90+10*(rank("cook")-1)
		clock=d.remaining
	note=title(k)+"   /   "+BENEFITS[i]
	g.tone(520)
	g.save()

func hunt(radius,skill,damage):
	for animal in animals:
		var v=animal.a.position-g.hero.position
		if not animal.a.visible or v.length()>=radius or (not skill and v.normalized().dot(-g.hero.basis.z)<=.12): continue
		animal.hp-=damage+2*(rank("hunt")-1)
		animal.fear=3.4
		if animal.hp>0:
			animal.label.text="%s   %d HP"%[title(animal.key),animal.hp]
			continue
		animal.a.hide()
		animal.cool=48.
		var n=(1 if animal.key=="hare" else 2)+int(rank("hunt")>=4)
		d.meat+=n
		d.hide+=1
		earn("hunt")
		g.talents.fire(animal.key)
		if d.hour<6 or d.hour>=18: g.talents.fire("night_hunt")
		g.say("Hunt   /   %s   +%d meat   +1 hide"%[title(animal.key),n])
		g.tone(415)
		g.save()

func tick(dt):
	meal_cd=maxf(0.,meal_cd-dt)
	if clock>0:
		clock=maxf(0.,clock-dt)
		d.remaining=ceili(clock)
		if clock<=0: d.buff=0
	for p in objects:
		if p.has("cool") and p.cool>0:
			p.cool-=dt
			if p.cool<=0: p.a.show()
	for f in animals:
		var a=f.a
		if not a.visible:
			f.cool-=dt
			if f.cool<=0:
				f.hp=f.life
				a.position=f.home
				f.fear=0.
				f.label.text=title(f.key)
				a.show()
			continue
		if g.hero.position.distance_squared_to(f.home)>1600: continue
		var away=a.position-g.hero.position
		f.fear=maxf(0.,f.fear-dt)
		var fleeing=f.fear>0 or (f.key!="boar" and away.length()<3.7)
		var speed=3.65 if fleeing else .86
		f.phase+=dt*speed
		var dest=f.home+Vector3(sin(f.phase*.47)*3,0,cos(f.phase*.33)*2)
		if fleeing: dest=a.position+away.normalized()*4
		dest=f.home+(dest-f.home).limit_length(6.)
		var delta=dest-a.position
		if delta.length()>.04:
			a.rotation.y=atan2(-delta.x,-delta.z)
			a.position=a.position.move_toward(dest,speed*dt)
		for j in 4: f.legs[j].rotation.x=sin(f.phase*4)*(.53 if fleeing else .22)*(1 if j in [0,3] else -1)
	var msg=""
	if d.buff>0: msg="%s   %ds"%[title(MEALS[d.buff-1]),d.remaining]
	if track!="" and not g.choir.wave:
		var target=nearest()
		if target:
			var offset=target.position-g.hero.position
			var dir=posmod(roundi(atan2(offset.x,-offset.z)*4/PI),8)
			msg+="   •   %s   %s   %dm"%[title(track),MAP.DIR[dir],roundi(offset.length())]
		else: msg+="   •   "+title(track)+" returning soon"
	readout.get_parent().visible=msg!=""
	readout.text=msg

func nearest():
	var best=INF
	var found=null
	for node in animals if track in GAME else objects:
		if node.get("key","")!=track or not node.a.visible: continue
		var dist=node.a.position.distance_squared_to(g.hero.position)
		if dist<best:
			best=dist
			found=node.a
	return found

func opened():
	return book.get_parent().visible

func smith_trial():
	if not near_station(0):
		note="Visit the village smithy first."
		return
	if d.iron<2 or d.coal<1:
		note="Smelting needs 2 iron and 1 coal."
		return
	stroke=0.
	var width=105+rank("smith")*9
	sweet_spot.size=Vector2(width,20)
	sweet_spot.position=Vector2(440-width*.5,0)
	hammer.show()
	animate_meter(0.)
	note="Space   /   Hit the green zone for a bonus ingot. Esc cancels without cost."

func animate_meter(dt):
	if not hammer.visible: return
	stroke+=dt
	marker.position=Vector2(880*pingpong(stroke*1.14,1.)-3,-4)

func open(index):
	hammer.hide()
	page=index
	note=""
	book.get_parent().show()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	refresh()

func close():
	hammer.hide()
	book.get_parent().hide()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func handle(key):
	if hammer.visible:
		if key==KEY_SPACE:
			var perfect=absf(marker.position.x+3-440)<=sweet_spot.size.x*.5
			var before=d.ingot
			craft(1,0)
			if perfect and d.ingot>before:
				g.talents.fire("perfect")
				d.ingot+=1
				note="Perfect strike   /   Two ingots forged."
				g.tone(880)
				g.save()
		elif key in [KEY_ESCAPE,KEY_B,KEY_E]:
			note="Strike canceled. No materials used."
		else: return
		hammer.hide()
		refresh()
		return
	if key in [KEY_ESCAPE,KEY_B,KEY_E]:
		close()
		return
	if key in [KEY_LEFT,KEY_RIGHT,KEY_TAB]:
		open(posmod(page+(-1 if key==KEY_LEFT else 1),5))
		return
	var i=key-KEY_1
	if i<0 or i>=9: return
	match page:
		0:
			if i<8: set_track(SUPPLIES[i])
			else: set_track("")
		1,2:
			if page==1 and i==7: smith_trial()
			else: craft(page,i)
		3: eat(i)
		4:
			if i<3: set_track(["hare","stag","boar"][i])
			elif i==3: set_track("")
			elif i==4: order()
	refresh()

func set_track(key):
	track=key
	note="Tracking cleared." if key=="" else "Tracking "+title(key)+"   /   Close with B and follow the pink marker."

func order():
	var needs=[{"ingot":2},{"bread":2},{"hide":2,"meat":2},{"soup":1,"skewer":1}][d.deliveries%4]
	if g.choir.wave or g.hero.position.length()>28:
		note="Deliver orders inside Bellflower."
		return
	for k in needs:
		if d[k]<needs[k]:
			note="This order needs "+ingredients(needs)
			return
	for k in needs: d[k]-=needs[k]
	d.deliveries+=1
	g.talents.fire("order")
	d.gold+=25
	note="Order delivered   /   +25 gold"
	g.tone(880)
	g.save()

func inventory(keys):
	var words=[]
	for k in keys: words.append("%s %d"%[title(k),d[k]])
	return "    ".join(words)

func refresh():
	var rows=["FIELD BOOK     /     "+["GATHERING","BLACKSMITHING","COOKING","MEAL PACK","HUNTING & ORDERS"][page]+"     •     %d / 5       ←  →   Change page       B   Close"%(page+1),
		"Gather Lv %d     /     Hunt Lv %d     /     Smith Lv %d     /     Cook Lv %d     •     %dg"%[rank("gather"),rank("hunt"),rank("smith"),rank("cook"),d.gold],
		"",inventory(SUPPLIES.slice(0,5)),inventory(["wheat","cap","salt","meat","hide","ingot","ore","cores"])," "]
	match page:
		0:
			rows.append("Choose a number to track the nearest supply. 9 clears tracking. E harvests.")
			for i in 8:
				var places=[]
				for j in 8:
					if SUPPLIES[i] in PATCHES[j]: places.append(MAP.NAMES[j])
				rows.append("%d    %-17s  %s"%[i+1,title(SUPPLIES[i]),", ".join(places)])
			rows.append("Bellflower starter trail   /   Walk south past the smithy for wood, iron, coal and crops.")
		1,2:
			var recipes=FORGE if page==1 else COOK
			rows.append("Choose a number to craft." if near_station(page-1) else "Preview only   /   Stand beside the "+stations[page-1].title+" to craft.")
			for i in recipes.size():
				var r=recipes[i]
				var suffix="Equipped" if r[0] in TOOLS and d[r[0]] else r[2]
				rows.append("%d    %s     /     %s     •     %s"%[i+1,title(r[0]),ingredients(r[1]),suffix])
			rows.append("8    Precision smelt    /    Time your strike to double the ingot yield." if page==1 else "Cook Lv 4 doubles portions. Next page to eat.")
		3:
			rows.append("Choose a meal to eat anywhere. Timed effects replace each other. Bread only heals.")
			for i in MEALS.size():
				rows.append("%d    %s ×%d     /     %s"%[i+1,title(MEALS[i]),d[MEALS[i]],BENEFITS[i]])
			rows.append("Meal duration   %ds     /     Eating cooldown   %ds"%[90+10*(rank("cook")-1),ceili(meal_cd)])
			if d.buff: rows.append("Active   /   "+title(MEALS[d.buff-1])+"   %ds"%d.remaining)
		4:
			rows.append("Track game   /   1  Hare      2  Stag      3  Boar      4  Clear")
			rows.append("Hare     •   South of Bellflower, Amber Bazaar, Windmill Downs")
			rows.append("Stag     •   Frostwatch, Firefly Grove, Starfall Ruins")
			rows.append("Boar     •   Sunspire Quarry, Reedwater, Ashen Keep")
			rows.append("Use your normal attacks. Meat and hides go straight to the pack.")
			rows.append("")
			rows.append("Village order %d   /   5   Deliver for 25 gold"%(d.deliveries+1))
			rows.append(["Mira   •   2 ingots","Jun   •   2 berry breads","Pip   •   2 hides and 2 meat","Kite   •   1 forest soup and 1 roast skewer"][d.deliveries%4])
	rows.append("")
	rows.append(note if note!="" else "Town   /   Smithy west of spawn     •     Kitchen east of spawn     •     Tab opens the map outside this book.")
	book.text="\n".join(rows)
