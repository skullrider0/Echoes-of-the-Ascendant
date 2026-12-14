extends "res://icons.gd"

var g
var pack=false
var edit_slot=0
var guide=-1
var toast=0.
var actions=[]
var focus=""
const LESSONS=[
	["Welcome to Bellflower","Move with WASD. Hold Shift to sprint. Move the mouse to turn.","V switches camera. Esc opens the menu. F1 replays this guide.","Walk up the road toward Mira, the red-haired smith. Press E to talk."],
	["The missing bell","Mine two blue seams inside Copperlight Mine. Hunt slimes north of the village.","I assigns your sword. Chain three clicks, roll with Space, and use Q to pulse. H heals.","Bring two cores and two sky ores to Mira to unlock Bellsmith."],
	["Your first expedition","Tab opens the map. Look east for Copperlight Mine and west for Fernwood.","Enter with E. Assign a pick with I and strike blue or amber stone three times.","R exits the mine. Coal and salt also come from mine walls."],
	["A place in the guild","Enter the blue diamond hall beside the village road with E.","Walk to the clerk and press E. Select a quest. Return to any branch for payment.","K shows your rank. T opens skills. Befriend companions with F."]]

func tutorial():
	guide=0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func guide_key(k):
	if k in [KEY_ENTER,KEY_RIGHT,KEY_SPACE]: guide+=1
	if k==KEY_LEFT: guide=maxi(0,guide-1)
	if guide>=LESSONS.size() or k==KEY_ESCAPE:
		guide=-1
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func screen():
	if guide>=0: return "guide"
	if g.mirror.opened(): return "mirror"
	if g.talents.visible: return "skills"
	if g.card.opened(): return "guild"
	if g.trades.opened(): return "trades"
	if g.estates.opened(): return "property"
	if g.towns.opened(): return "broker"
	if g.atlas.visible: return "map"
	if g.journal.get_parent().visible: return "roster" if g.roster else "journal"
	if pack: return "pack"
	if g.paused: return "pause"
	return ""

func _process(dt):
	if not g: return
	var current=screen()
	g.radar.visible=current=="" and not g.mine.inside and g.branch.id<0 and not g.cabin.inside()
	if current=="": toast=maxf(0,toast-dt)
	queue_redraw()

func key(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	g._input(e)

func pointer(e):
	if not e is InputEventMouseButton: return false
	if screen()=="":
		if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
			g.belt.cycle(1)
			return true
		return false
	if not e.pressed: return true
	if e.button_index in [MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE]:
		key(KEY_ESCAPE)
		return true
	if e.button_index!=MOUSE_BUTTON_LEFT or focus!=screen(): return true
	for i in range(actions.size()-1,-1,-1):
		var a=actions[i]
		if a[0].has_point(e.position):
			if a[1] is Callable: a[1].call()
			else: key(a[1])
			actions.clear()
			queue_redraw()
			return true
	return true

func button(x,y,w,h,title,action,selected=false):
	var box=Rect2(x,y,w,h)
	actions.append([box,action])
	var hover=box.has_point(get_viewport().get_mouse_position())
	if title!="":
		plate(x,y,w,h,"37616a" if hover else ("695232" if selected else "20344a"),5)
		text_at(x+4,y+h*.5+5,title,16,GOLD if selected else WHITE,w-8,true)
	if hover: draw_rect(box,Color(GOLD),false,1.5)

func strip(names,keys,y=678):
	var w=1210./names.size()
	for i in names.size(): button(35+i*w,y,w-6,35,names[i],keys[i])

func nums(names,offset=1):
	var keys=[]
	for i in names.size(): keys.append(KEY_0+i+offset)
	strip(names,keys)

func menu_link(k):
	key(KEY_ESCAPE)
	key(k)

func _draw():
	if not g: return
	actions.clear()
	focus=screen()
	match focus:
		"": hud()
		"guide":
			plate(0,0,1280,720,"091424aa")
			plate(189,157,902,395,"122238fc",18)
			text_at(232,213,"B E L L F L O W E R    /    %02d   of   04"%(guide+1),17,SEA)
			text_at(232,273,LESSONS[guide][0],32,GOLD)
			for i in 3: text_at(232,326+i*36,LESSONS[guide][i+1],19,WHITE,819)
			button(232,467,135,46,"Skip",KEY_ESCAPE)
			if guide: button(690,467,145,46,"Previous",KEY_LEFT)
			button(848,467,196,46,"Begin" if guide==3 else "Continue",KEY_ENTER,true)
		"pack": pack_panel()
		"pause":
			plate(0,0,1280,720,"050f1abc")
			plate(358,68,564,580,"102237fa")
			text_at(389,120,"BELLFLOWER   /   PAUSED",25,GOLD)
			var list=["Character","Guild card","Skills","Field book","Journal","Party","World map","Properties","Exchange","Tutorial","Toggle sound","Resume"]
			var keys=[KEY_C,KEY_K,KEY_T,KEY_B,KEY_J,KEY_N,KEY_TAB,KEY_P,KEY_L,KEY_F1,KEY_M,KEY_ESCAPE]
			for i in list.size():
				button(389+i%2*256,157+int(i/2.)*75,243,59,list[i],menu_link.bind(keys[i]) if i!=11 else KEY_ESCAPE,i==11)
			button(389,607,500,34,"Inventory   /   Edit hotbar     I",KEY_I)
			hotbar(true)
		"mirror": atelier()
		"guild": guild()
		"skills": skills()
		"trades": field_book()
		"property":
			land_office()
			var land=g.estates
			if land.pending>=0: strip(["Confirm purchase","Cancel"],[KEY_ENTER,KEY_ESCAPE])
			else:
				strip(["Previous plot","Next plot","Buildings / farm","Visit","Away time","Guild hall","Close"],[KEY_LEFT,KEY_RIGHT,KEY_TAB,KEY_0,KEY_O,KEY_G,KEY_ESCAPE],5)
				nums(["Wheat","Berry","Herb","Mushroom","Buy seeds","Sell crop"] if land.farm else ["Deed","Worker","Cottage","Beds","Well","Shop","Glasshouse","Roof","Rent"])
		"broker":
			broker()
			if g.towns.sale>=0: strip(["Confirm sale","Cancel"],[KEY_ENTER,KEY_ESCAPE])
			else:
				strip(["Previous","Next","Track","Travel","Close"],[KEY_LEFT,KEY_RIGHT,KEY_T,KEY_0,KEY_ESCAPE],9)
				nums(["Core ×1","Sigil ×1","Shard ×1","Crest ×1","All cores","All sigils","All shards","All crests"])
		"map":
			button(1140,35,93,40,"Close",KEY_ESCAPE)
			button(678,73,256,35,"",KEY_0)
			button(302,331,55,46,"",KEY_0)
			for i in 4:
				var pt=g.atlas.project(g.estates.POS[i])
				button(pt.x-29,pt.y-12,68,38,"",g.atlas.travel.bind(i+8))
			for i in 8:
				var p=g.atlas.project(g.frontier.location(i))
				button(p.x-62,p.y-36,145,51,"",KEY_1+i)
				button(670,119+i*29,571,28,"",KEY_1+i)
		"journal":
			journal_page()
			strip(["Improve blade","Improve coat","Buy flask","Lantern order","Close"],[KEY_1,KEY_2,KEY_3,KEY_4,KEY_ESCAPE])
		"roster":
			journal_page()
			button(1100,40,123,39,"Close",KEY_ESCAPE)
			nums(["Solo","Mira","Kite","Jun","Pip","Call Mira","Call Kite","Call Jun","Call Pip"],0)

func adjust(i,dir):
	g.mirror.choice=i
	key(dir)

func atelier():
	var m=g.mirror
	text_at(91,79,"Create your character" if m.intro else "Character atelier",25,GOLD)
	text_at(91,118,m.draft.adventurer_name+("▏" if m.typing else ""),22,WHITE,277)
	button(430,91,168,34,"Finish typing" if m.typing else "Rename",KEY_ENTER if m.typing else KEY_N)
	for i in m.Design.FIELDS.size():
		var y=138+i*26
		text_at(91,y+18,m.Design.FIELDS[i],16,SEA if m.choice==i else WHITE)
		text_at(330,y+18,m.Design.OPTIONS[i][m.draft["look"+str(i)]],16,GOLD,209,true)
		if not m.typing:
			button(292,y,37,24,"‹",adjust.bind(i,KEY_LEFT))
			button(549,y,37,24,"›",adjust.bind(i,KEY_RIGHT))
	if not m.typing:
		button(430,48,168,34,"Raven preset",m.raven)
		button(91,625,143,40,"Keep existing" if m.intro else "Cancel",KEY_ESCAPE)
		button(243,625,93,40,"Turn left",KEY_Q)
		button(343,625,93,40,"Turn right",KEY_E)
		button(443,625,80,40,"Zoom",KEY_TAB)
		button(530,625,106,40,"Save",KEY_ENTER,true)

func guild_tab(i):
	g.card.message=""
	g.card.book.page=i
	g.card.refresh()

func show_roster():
	g.card.close()
	key(KEY_N)

func guild():
	var c=g.card
	button(1181,35,60,48,"×",KEY_ESCAPE)
	if c.dropping:
		button(895,601,153,46,"Return quest",KEY_ENTER)
		button(1057,601,152,46,"Keep",KEY_X)
		return
	for i in 6: button(34+i*202,115,202,55,"",guild_tab.bind(i))
	button(42,591,231,49,"Lantern Road",guild_tab.bind(6),c.book.page==6)
	if c.book.page==6:
		if g.data.lantern_step==2:
			button(351,535,403,49,"Mira   •   Forge tools first",g.story.submit.bind(1))
			button(771,535,420,49,"Jun   •   Supply the clinic first",g.story.submit.bind(2))
		else:
			button(351,535,840,49,"Begin story" if not g.data.lantern_step else "Report to the registrar",g.story.submit,g.story.ready())
		return
	match c.book.page:
		0:
			button(339,487,870,46,"",guild_tab.bind(3))
			button(339,540,870,46,"",guild_tab.bind(5))
		1:
			for i in 6: button(339,275+i*53,870,46,"",KEY_1+i)
		3:
			for i in 3: button(339,275+i*53,870,46,"",KEY_7+i)
			button(339,434,870,46,"",KEY_0)
		4: button(339,540,870,46,"",show_roster)
	if g.data.assignment:
		button(906,602,150,45,"Claim",KEY_ENTER,true)
		button(1064,602,144,45,"Abandon",KEY_X)

func skill_select(i):
	g.talents.cursor=i
	g.talents.queue_redraw()

func skills():
	var tree=g.talents
	button(697,20,137,45,"Previous",KEY_Q)
	button(835,20,132,45,"Next tree",KEY_E)
	button(968,20,137,45,"Close",KEY_ESCAPE)
	plate(1105,20,146,45,"091522")
	for i in 25: button(50+i%5*240,120+int(i/5.)*72,220,60,"",skill_select.bind(i))
	button(898,620,162,55,"Equip / remove" if tree.page>=13 else "Learn",KEY_ENTER,true)
	if tree.page<13: button(1067,620,156,55,"Refund",KEY_X)

func trade_page(i):
	g.trades.open(i)

func field_book():
	var t=g.trades
	if t.busy>0: button(942,623,144,37,"Cancel",KEY_ESCAPE)
	elif t.hammer.visible: strip(["Strike","Cancel"],[KEY_SPACE,KEY_ESCAPE])
	else:
		for i in 5: button(155+164*i,9,159,38,["Gather","Smithy","Kitchen","Meals","Hunting"][i],trade_page.bind(i),t.page==i)
		button(976,9,148,38,"Close",KEY_ESCAPE)
		match t.page:
			0:
				for i in 8: button(185+i%2*462,230+int(i/2.)*90,447,80,"",KEY_1+i)
				button(886,595,208,31,"Clear tracking",KEY_9)
			1,2:
				for i in (7 if t.page==1 else 5): button(184+i%2*462,148+int(i/2.)*105,447,95,"",KEY_1+i)
				if t.page==1: button(661,467,380,61,"",KEY_8)
			3:
				for i in 5: button(185,224+i*74,910,67,"",KEY_1+i)
			4:
				for i in 3: button(185,230+i*80,910,70,"",KEY_1+i)
				button(185,495,910,87,"",KEY_5)
				button(886,595,208,31,"Clear tracking",KEY_4)

func hud():
	var d=g.data
	plate(24,22,302,76)
	text_at(42,49,d.adventurer_name,18,WHITE,175)
	text_at(235,49,"Lv "+str(g.card.level()),16,GOLD)
	plate(42,62,263,14,"3c3441")
	plate(42,62,263*g.hp/100.,14,"65caa6")
	text_at(42,92,"%d / 100 HP"%g.hp,12)
	text_at(217,92,"%d g"%d.gold,12,GOLD)
	var task=g.hud.text.split("\n")
	var current=task[1] if task.size()>1 else ""
	for place in [[g.mine.MEADOW,"Hartfield"],[g.mine.PLAIN,"Glasswind Plains"],[g.mine.GROVE,"Fernwood"],[g.mine.GATE,"Copperlight foothills"]]:
		if g.hero.position.distance_to(place[0])<19:
			text_at(420,48,place[1],22,WHITE,440,true)
	if d.quest==1: current="Copperlight   •   Sky ore %d/2   Cores %d/2"%[d.ore,d.cores]
	if g.choir.wave or g.cabin.inside(): current="   ·   ".join(task.slice(1))
	if g.mine.inside: current="Copperlight Mine    /    R   Exit"
	if g.branch.id>=0: current=g.card.desks[g.branch.id].place+"   /   Adventurers’ Guild    •    R   Exit"
	var zone=g.domains
	var chief=null
	if g.hero.position.distance_to(g.mine.PLAIN)<19:
		current="Slime field   •   %d / %d to summon the Regent"%[d.dew_marks,zone.NEED]
		if zone.king.a.visible:
			chief=zone.king
			current="Glasswind   •   Defeat the Dew Regent"
	if zone.castle:
		current=zone.ROOMS[g.choir.wave-1]+"   /   R   Retreat"
		if zone.court[5].a.visible: chief=zone.court[5]
	if chief!=null:
		var danger=zone.warning.visible if zone.castle else zone.seal.visible
		var boss_name="Count Vesper" if zone.castle else "Dew Regent"
		plate(429,60,422,47)
		text_at(435,82,"MOVE   •   Leave the red circle" if danger else "%s    %d / %d"%[boss_name,chief.hp,chief.max],17,GOLD,410,true)
		plate(442,90,396,8,"46213c")
		plate(442,90,maxf(1,396.*chief.hp/chief.max),8,"ec4968" if zone.castle else SEA)
	if g.ledger.blocked: current=g.ledger.message
	plate(24,107,370,37)
	text_at(38,131,current,15,GOLD,341)
	var sub=""
	if d.assignment: sub=g.card.summary()
	if g.towns.tracking>=0 and task.size()>2: sub=task[2]
	if g.trades.track and not g.mine.inside: sub=g.trades.readout.text
	if g.data.lantern_step and not sub and not g.choir.wave: sub=g.story.objective()
	if sub:
		plate(24,149,370,33)
		text_at(38,172,sub,14,SEA,341)
	var prompt=g.hint.text.get_slice("\n",0)
	if not prompt.begins_with("E ") and not g.cabin.inside(): prompt=""
	if g.mine.inside:
		var vein=g.mine.nearest()
		prompt="Click   •   %s seam   %d / 3"%[g.trades.title(vein.key),vein.hp] if vein else ("E    Leave mine" if g.hero.position.z>14 else "Face a mineral seam")
	elif g.hero.position.distance_to(g.mine.GATE)<4: prompt="E    Enter Copperlight Mine"
	if g.branch.id>=0: prompt="E    Speak to registrar" if g.hero.position.distance_to(g.branch.HALL+Vector3.FORWARD*3)<3.11 else "Walk toward the registrar"
	if prompt:
		plate(435,535,410,40)
		text_at(443,561,prompt,17,WHITE,394,true)
	if toast>0 and g.lines:
		plate(24,519,393,59)
		for i in mini(2,g.lines.size()): text_at(38,564-i*23,g.lines[-1-i],15,SEA if i==0 else WHITE,365)
	if g.branch.id<0 and not g.cabin.inside():
		hotbar(false)
		if not g.mine.inside:
			dial("pulse",67,644,g.burst,4.,"Q")
			dial("roll",139,644,g.dash,1.1,"Space")
			if d.buff: dial(g.trades.MEALS[d.buff-1],211,644,d.remaining,90+10*(g.trades.rank("cook")-1),"Meal")
	if g.roads.zone>=0:
		var danger=g.roads.zone==g.roads.raid
		plate(907,24,189,33)
		text_at(916,46,"Under attack" if danger else "Safe area",16,"ff987f" if danger else SEA,170,true)
	plate(1104,655,150,39)
	text_at(1113,680,"Esc   Menu   ·   F1   Help",13,WHITE,132,true)

func page_frame(title,subtitle):
	plate(66,48,1148,616,"0c1829ff",15)
	text_at(102,101,title,29,GOLD)
	text_at(102,136,subtitle,18,SEA,1078)
	line([102,155],[1178,155],"485562",1)

func broker():
	var market=g.towns
	var i=market.current
	page_frame("Monster exchange    /    "+market.NAMES[i],market.TYPES[i]+"     ·     %dg     ·     "%g.data.gold+("At the counter" if market.local==i else "Preview   /   Visit this town to sell"))
	for j in 4:
		var x=100+273*j
		plate(x,178,258,275,"192d45")
		icon(["pulse","guard","prism","ingot"][j],x+129,238,75)
		text_at(x,309,market.ITEMS[j],21,WHITE,258,true)
		text_at(x,345,"%d held    ·    %dg each"%[g.data[market.LOOT[j]],market.RATES[i][j]],17,GOLD,258,true)
		if market.sale<0:
			button(x+14,380,110,48,"Sell one",KEY_1+j)
			button(x+132,380,110,48,"Sell stack",KEY_5+j)
	for j in 4:
		var x=100+j*273
		if market.sale<0: button(x,482,258,46,market.NAMES[j],market_select.bind(j),i==j)
		text_at(x,558,"   /   ".join(market.RATES[j].map(func(n): return str(n)+"g")),16,SEA,258,true)
	var note=market.message if market.message else "Compare prices from left to right in the same order as the items above."
	if market.sale>=0: note="Sell %d × %s for %dg?"%[market.amount,market.ITEMS[market.sale],market.amount*market.RATES[i][market.sale]]
	text_at(102,624,note,20,GOLD,1071)

func market_select(i):
	g.towns.current=i
	g.towns.message=""
	g.towns.refresh()

func choose_crew(i):
	g.estates.selected=i
	g.estates.refresh()

func land_office():
	var land=g.estates
	var i=land.current
	var job=land.val(i,"job")
	var owned=land.val(i,"owned")
	page_frame(land.LOTS[i]+"    /    "+("Farm" if land.farm else "Land office"),"%s     ·     %dg     ·     %d timber     ·     %d ingots     ·     Away time %s"%["Owned" if owned else "For sale",g.data.gold,g.data.wood,g.data.ingot,"on" if g.data.away_enabled else "off"])
	if job:
		var remaining=land.val(i,"seconds")
		var total=maxi(1,land.val(i,"duration"))
		plate(730,89,440,7,"344963")
		plate(730,89,maxf(1.,440.*(1.-float(remaining)/total)),7,SEA)
		text_at(730,79,"%s    ·    %s    ·    %ds left    ·    %dg paid"%[land.PROJECT[job],land.CREWS[land.val(i,"worker")-1],remaining,land.val(i,"labor")],15,GOLD,438)
	if land.pending>=0:
		var pending=land.pending
		text_at(103,239,"Confirm "+("deed" if pending==0 else land.PROJECT[pending]),29,GOLD)
		text_at(103,306,land.quote(i,pending,land.selected),22,WHITE,1076)
		if pending:
			text_at(103,362,"Prepay %s    ·    %dg/hour    ·    %ds construction"%[land.CREWS[land.selected],land.RATES[land.selected],land.invoice(i,pending,land.selected).duration],21,SEA)
		return
	if land.farm:
		for j in 4:
			var x=100+j*273
			var crop=land.CROPS[j]
			button(x,180,256,48,land.TITLES[j],KEY_1+j,j==land.chosen)
			text_at(x+6,265,"%d seeds     ·     %d harvested"%[g.data["seed_"+crop],g.data[crop]],16)
			text_at(x+6,296,"%ds to grow    ·    %dg sale"%[land.TIME[j],land.PAY[j]],16,SEA)
		text_at(104,363,"4 gold buys four seeds. Use E at a bed to plant, water and harvest.",18,GOLD)
		if owned:
			for n in land.count(i):
				var bed=land.plots[i].beds[n]
				var x=105+(n%2)*540
				var y=392+int(n/2.)*54
				plate(x,y,522,46,"192e45")
				text_at(x+15,y+29,bed.label.text,17,WHITE,490)
	else:
		for w in 3:
			button(102+w*361,173,350,46,"%s   ·   %dg/h   ·   %.1f×   ·   %s"%[land.CREWS[w],land.RATES[w],land.SPEED[w],"Ready" if land.busy(w)<0 else "Busy"],choose_crew.bind(w),w==land.selected)
		for j in 7:
			var y=232+j*49
			var built=owned if j==0 else land.val(i,land.KEYS[j])>=land.FIELDS[land.KEYS[j]]
			plate(102,y,1074,44,"192d45" if j%2==0 else "15273b")
			var title="Deed" if j==0 else land.PROJECT[j]
			if j in [1,6]: title+="  "+str(land.val(i,land.KEYS[j]))+"/"+str(land.FIELDS[land.KEYS[j]])
			text_at(120,y+28,title,17,GOLD)
			text_at(327,y+28,"Completed" if built else land.quote(i,j,land.selected),16,WHITE,800)
			button(102,y,1074,44,"",KEY_1 if not j else (KEY_G if j==6 else KEY_2+j))
		text_at(104,592,"%s   ·   %d stores   ·   %dg rent due   ·   One work hour takes 20 seconds"%[g.towns.HALLS[i],land.val(i,"stores"),land.val(i,"rent")],16,SEA)
	text_at(104,632,land.message,17,GOLD,1060)

func journal_page():
	var roster=g.roster
	var lines=g.journal.text.split("\n")
	if roster:
		page_frame("Companions","Choose a guild member to accompany you or call a friend back to Bellflower.")
		for i in 4:
			var y=170+i*100
			plate(101,y,1077,92,"193149" if g.social.active(i) else "16283c")
			for j in 3: text_at(118,y+25+26*j,lines[2+4*i+j].strip_edges(),16,GOLD if not j else WHITE,843)
			button(993,y+7,164,36,"Travel together",KEY_1+i)
			button(993,y+49,164,36,"Call home",KEY_5+i)
		text_at(102,620,g.social.feedback if g.social.feedback else "F starts a favor. Open the map to locate friends.",18,SEA,1060)
	else:
		page_frame("Field journal",lines[2])
		for i in 4:
			var y=176+i*59
			plate(101,y,1076,53,"172f44")
			icon(["ingot","guard","flask","pulse"][i],137,y+26,39)
			text_at(186,y+33,lines[i+5],17,WHITE,926)
			button(101,y,1076,53,"",KEY_1+i)
		for j in 6: text_at(104,449+j*30,lines[[10,11,12,14,15,16][j]],17,GOLD if j in [0,3] else WHITE,1064)
		text_at(104,641,lines[-1],16,SEA,1060)

func equip_slot(i):
	if pack:
		edit_slot=i
		return
	key(KEY_ESCAPE)
	g.belt.select(i)

func hotbar(clickable):
	var belt=g.belt
	var y=651 if clickable else 627
	plate(304,y-6,672,71,"0b1629f0")
	for i in 10:
		var x=313+i*66
		var on=(edit_slot if pack else belt.slot)==i
		var item=belt.item(i)
		var count=belt.count(item)

		plate(x,y,60,59,"306065" if on else "1d3146",6)
		if item: pack_icon(item,x+30,y+31)
		else: text_at(x,y+38,"+",22,SEA,60,true)
		if item and not count: plate(x,y,60,59,"081329ad",6)
		var cd=g.heal_cd if item=="flasks" else (g.trades.meal_cd if item in g.trades.MEALS else 0.)
		if cd>0:
			plate(x,y,60,59,"091626aa",6)
			text_at(x,y+36,str(ceili(cd)),19,GOLD,60,true)
		if on: draw_rect(Rect2(x,y,60,59),Color(GOLD),false,2.)
		text_at(x+5,y+15,str((i+1)%10),13,GOLD)
		if belt.portable(item): text_at(x+2,y+55,str(count),12,WHITE,56,true)

		if clickable: button(x,y,60,59,"",equip_slot.bind(i))
	if clickable: return
	var name_text=belt.title(belt.active())
	if belt.timer>0: name_text="Drawing   ·   %.1fs"%belt.timer
	plate(490,y-43,300,34)
	text_at(494,y-20,name_text,16,GOLD,292,true)
	if belt.timer>0: plate(490,y-11,maxf(1,300*(1.-belt.timer/belt.duration)),3,SEA)

func pack_icon(k,x,y):
	if k=="gold":
		draw_circle(Vector2(x,y),12,Color(GOLD))
		draw_circle(Vector2(x,y),8,Color("b77930"))
	elif k.begins_with("seed_"):
		icon(k.trim_prefix("seed_"),x,y,25)
		text_at(x-17,y+19,"Seed",11,GOLD,34,true)
	else: icon({"flasks":"flask","teleport_stones":"prism"}.get(k,k),x,y,36)

func pack_panel():
	var b=g.belt
	plate(0,0,1280,720,"050f1ac9")
	plate(93,32,1094,603,"102237fc")
	text_at(122,80,"INVENTORY    /    Slot %d     •     %s"%[(edit_slot+1)%10,b.title(b.item(edit_slot))],23,GOLD)
	button(861,50,144,43,"Clear slot",b.assign.bind(edit_slot,""))
	button(1017,50,142,43,"Done",KEY_ESCAPE,true)
	text_at(122,118,"Choose a slot below, then click an item. The same stack can appear in multiple slots.",17,SEA)
	var j=0
	for k in b.ITEMS:
		if b.count(k)<=0: continue
		var x=120+j%4*262
		var y=140+int(j/4.)*49
		plate(x,y,253,47,"365a60" if b.item(edit_slot)==k else "20344a")
		pack_icon(k,x+24,y+23)
		text_at(x+49,y+29,b.title(k),15,WHITE,148)
		if b.portable(k): text_at(x+188,y+29,str(b.count(k)),14,GOLD,63,true)
		button(x,y,253,47,"",b.assign.bind(edit_slot,k))
		j+=1
	text_at(122,606,"X   Toss one       Shift + X   Toss stack       E   Pick up       Tools and permanent gear stay with you.",16,SEA)
	hotbar(true)
