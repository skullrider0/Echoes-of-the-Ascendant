extends RefCounted

const NAMES=["Sunstead","Briarwick","Highglass","Tidecross"]
const TYPES=["Market town","Orchard town","Citadel city","Canal city"]
const HOMES=["Terra-cotta villa","Timber lodge","Froststone manor","Lagoon house"]
const HALLS=["Sun court","Oak longhouse","Crystal keep","Tide pagoda"]
const PAINT=["e8a56a","b48757","8c9dbc","e7e1c4"]
const ROOF=["b84c35","296650","534a88","167f91"]
const TRIM=["ffcf64","abef87","abedff","ff9570"]
const LOOT=["cores","sigils","shards","crests"]
const ITEMS=["Monster core","Wild sigil","Choir shard","Boss crest"]
const RATES=[[8,6,10,24],[4,14,9,26],[5,8,19,30],[6,10,14,48]]
const REWARDS=["wheat","wood","ore","salt"]
const U=Vector3.UP
const OFFSET=Vector3(0,0,-13)
const STALL=Vector3(11,0,4)
var g
var menu
var current=0
var counters=[]
var halls=[null,null,null,null]
var message=""
var sale=-1
var amount=1
var council=-1
var chamber
var attendance={}
var vaults=[]
var badge
var benches=[]
var local=-1

static func defaults(d):
	d.merge({"district_version":1,"sigils":0,"shards":0,"crests":0,"markets":0})

func members():
	var total=0
	for i in 4:
		if g.social.member(i): total+=1
	return total

func style(node,i,hall=false):
	var base=4. if hall else 2.7
	var trim=TRIM[i]
	for s in [-1,1]:
		var x=s*2.43
		match i:
			0:
				for j in 4:
					g.part(node,Vector3(s*(.36+.67*j),base,3.19),Vector3(.675,.12,1.15),trim if j%2 else ROOF[i]).rotation.x=.22
				g.part(node,Vector3(x,base+.8,2.95),Vector3(.35,1.75,.41),"f9bf75",3)
			1:
				g.part(node,Vector3(s*1.48,base-.9,2.99),Vector3(.14,2.67,.13),"4e3034").rotation.z=-s*.63
				g.part(node,Vector3(x,base+.17,3),Vector3(.66,.87,.48),"68a650",1)
				g.part(node,Vector3(x,base-.42,3),Vector3(.4,.66,.39),"96c555",1)
			2:
				g.part(node,Vector3(x,base*.55,2.81),Vector3(.69,base*1.1,.69),"677898",3)
				g.part(node,Vector3(x,base*1.1+.87,2.81),Vector3(.76,1.86,.76),trim,2)
			3:
				g.part(node,Vector3(x*.84,base-.4,3.3),Vector3(.45,.71,.45),trim,3)
				g.part(node,Vector3(0,base,3.05*s),Vector3(6.4,.18,1.12),ROOF[i]).rotation.x=.17*s
	if hall:
		for s in [-1,1]:
			g.part(node,Vector3(s*1.56,3.05,3.05),Vector3(.64,1.67,.09),ROOF[i])
			g.part(node,Vector3(s*1.56,3.2,3.12),Vector3(.34,.34,.08),trim).rotation.z=.785

func structure(pos,i,height,is_hall=false):
	var p=g.group(g,pos)
	g.part(p,U*height*.5,Vector3(5.15,height,5.7),PAINT[i])
	g.part(p,Vector3(0,1.25,2.89),Vector3(1.57,2.5,.15),"432c39")
	for s in [-1,1]:
		for j in int(height/2.5):
			g.part(p,Vector3(1.64*s,1.54+j*2.5,2.89),Vector3(.73,1,.13),TRIM[i])
			g.part(p,Vector3(2.6*s,1.54+j*2.5,0),Vector3(.13,.97,.9),TRIM[i])
		g.part(p,Vector3(0,height-.16,s*2.88),Vector3(5.49,.28,.17),"4b3343")
	var roof=g.part(p,U*(height+1.22),Vector3(9.41,2.57,9.92),ROOF[i],2)
	roof.mesh.radial_segments=4
	roof.rotation.y=PI/4
	if i==2 or is_hall:
		for s in [-1,1]:
			g.part(p,Vector3(s*2.16,height+.46,0),Vector3(1.1,2.14,1.15),PAINT[i],3)
			g.part(p,Vector3(s*2.16,height+2.,0),Vector3(1.58,1.79,1.58),TRIM[i],2)
	if i==3:
		g.part(p,U*(height+2.65),Vector3(5.82,1.54,5.82),ROOF[i],2).mesh.radial_segments=4
	style(p,i,is_hall)
	g.walls.append(p)
	return p

func build(world):
	g=world
	defaults(g.data)
	menu=g.panel(151,60,978,600,"f9eac5")
	menu.get_parent().color=Color("0b1828fc")
	menu.add_theme_font_size_override("font_size",18)
	menu.get_parent().hide()
	for i in 4:
		var pos=g.estates.POS[i]
		landmark(i,pos)
		g.part(g,pos+Vector3(0,.01,-2),Vector3(30,.02,31),["d4b18b","93ae74","a5aac0","8ebcb5"][i])
		for side in [-1,1]:
			for n in (3 if i>=2 else 2):
				var v=pos+Vector3(11*side,0,-4-n*7.2)
				var p=structure(v,i,3.6+n*1.28+i*.5)
				p.rotation.y=-side*PI*.5
			var gate=g.group(g,pos+Vector3(3*side,0,11))
			g.part(gate,U*2.42,Vector3(.66,4.84,.66),PAINT[i],3)
			g.part(gate,U*5.08,Vector3(1.43,1.24,1.43),ROOF[i],2)
			g.part(gate,U*3.72,Vector3(.91,.24,.91),TRIM[i])
		g.part(g,pos+Vector3(0,4.32,11),Vector3(6.6,.44,.67),ROOF[i])
		var sign=g.group(g,pos+Vector3(0,0,11))
		g.tag(sign,NAMES[i]+"   /   "+TYPES[i],5.43)
		var booth=g.estates.art.facility(pos+STALL,4)
		booth.get_child(2).mesh.material.albedo_color=ROOF[i]
		counters.append({"a":booth,"title":NAMES[i]+" exchange","index":i})
		var broker=preload("res://adventurer.gd").new()
		booth.add_child(broker)
		broker.position=Vector3(0,0,-.93)
		broker.rotation.y=PI
		broker.build(g,PAINT[i],ROOF[i],1)
		for child in booth.get_children():
			if child is Label3D: child.text="Monster exchange"
		rebuild(i)
	build_room()

func rebuild(i):
	var rank=g.estates.val(i,"hall")
	if rank==0: return
	if halls[i]!=null:
		g.walls.erase(halls[i])
		halls[i].queue_free()
	var pos=g.estates.POS[i]+OFFSET
	halls[i]=structure(pos,i,4.6+1.7*(rank-1),true)
	g.tag(halls[i],HALLS[i]+"   /   Guild "+str(rank),4.77)
	var v=g.hero.position-pos
	if abs(v.x)<3 and abs(v.z)<3.5: g.hero.position=pos+Vector3.BACK*4.5

func tick():
	local=-1
	if g.cabin.inside() or g.choir.wave: return
	for i in 4:
		if counters[i].a.position.distance_to(g.hero.position)<3.2:
			local=i
			if tracking==i: tracking=-1
			if not (g.data.markets & (1<<i)):
				g.data.markets|=1<<i
				g.say(NAMES[i]+" exchange discovered. L opens prices and travel.")
				g.save()
			return

func loot(m):
	var k="sigils" if m.has("region") else ("shards" if m.has("elite") else "")
	if k!="": g.data[k]+=1
	if m.boss or m.get("elite",false):
		g.data.crests+=1
		g.say("Exchange trophy   /   Boss crest")
	elif k!="": g.say("Exchange loot   /   +1 "+("wild sigil" if k=="sigils" else "Choir shard"))

func opened():
	return menu.get_parent().visible

func open(i):
	tick()
	current=i
	sale=-1
	message=""
	menu.get_parent().show()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	refresh()

func close():
	menu.get_parent().hide()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func handle(k):
	if sale>=0:
		tick()
		if k in [KEY_ENTER,KEY_KP_ENTER] and local==current and g.data[LOOT[sale]]>=amount:
			var pay=amount*RATES[current][sale]
			g.data[LOOT[sale]]-=amount
			g.data.gold+=pay
			g.talents.fire(["core_sale","sigil_sale","shard_sale","crest_sale"][sale],amount)
			message="Sold %d × %s for %dg."%[amount,ITEMS[sale],pay]
			g.tone(700)
			g.save()
		else: message="Sale canceled."
		sale=-1
	elif k in [KEY_ESCAPE,KEY_L,KEY_E]: close()
	elif k in [KEY_LEFT,KEY_RIGHT]:
		current=posmod(current+(1 if k==KEY_RIGHT else -1),4)
		message=""
	elif k==KEY_0:
		if g.cabin.inside() or g.choir.wave: message="Step outside before traveling."
		elif g.data.markets & (1<<current):
			close()
			g.choir.warp(counters[current].a.position+Vector3.BACK*2)
			tick()
		else: message="Discover the counter first. T tracks it on the minimap."
	elif k==KEY_T:
		tracking=current
		close()
		g.say("Following the orange ring to "+NAMES[current]+".")
	elif k>=KEY_1 and k<=KEY_4:
		var idx=k-KEY_1
		if current!=local: message="Stand at the selected exchange to sell."
		elif g.data[LOOT[idx]]==0: message="No "+ITEMS[idx]+" in your pack."
		else:
			sale=idx
			amount=1
	elif k>=KEY_5 and k<=KEY_8:
		var idx=k-KEY_5
		if current==local and g.data[LOOT[idx]]>0:
			sale=idx
			amount=g.data[LOOT[idx]]
		else: message="Bring this loot to the selected exchange."
	refresh()

var tracking=-1

func refresh():
	var rows=["MONSTER EXCHANGES      /      ←  →   Settlement     T   Track     0   Travel     L   Close","",
		"%s   •   %s    /    %dg    /    %s"%[NAMES[current],TYPES[current],g.data.gold,"At counter" if local==current else "Price preview"],
		HOMES[current]+"   /   "+HALLS[current]+"   •   "+g.estates.LOTS[current],"",
		"Gold per item                              Core             Sigil             Shard             Crest"]
	for i in 4:
		rows.append(("%s   %-18s          %2d                %2d                 %2d                 %2d")%[">" if i==current else " ",NAMES[i],RATES[i][0],RATES[i][1],RATES[i][2],RATES[i][3]])
	rows.append("")
	for i in 4: rows.append("%d   Sell one      %d   Sell stack      /      %s ×%d    •    %dg each"%[i+1,i+5,ITEMS[i],g.data[LOOT[i]],RATES[current][i]])
	rows.append("Cores also fund quests and crafting. Regional foes drop sigils. The Choir drops shards.")
	rows.append("Bosses drop crests. Prices stay fixed. Discover counters on foot to unlock travel.")
	rows.append("")
	rows.append("Enter   Sell %d × %s for %dg    /    Other key cancels"%[amount,ITEMS[sale],amount*RATES[current][sale]] if sale>=0 else message)
	menu.text="\n".join(rows)

const CENTER=Vector3(-850,0,0)
func build_room():
	chamber=g.group(g,CENTER)
	g.part(chamber,-U*.1,Vector3(12,.2,11),"8d6249")
	g.part(chamber,U*5.12,Vector3(12,.22,11),"463749")
	for s in [-1,1]:
		g.part(chamber,Vector3(6*s,2.5,0),Vector3(.25,5,11),"bd915f")
		g.part(chamber,Vector3(0,2.5,s*5.5),Vector3(12,5,.23),"bd915f")
		for z in [-4,0,4]:
			g.part(chamber,Vector3(s*5.66,2.5,z),Vector3(.33,5,.4),"543847")
			g.part(chamber,Vector3(s*4.46,1.1,z),Vector3(.88,2.2,1.78),"53374a")
			g.part(chamber,Vector3(s*4.46,2.48,z),Vector3(.76,.83,.76),"ffc967",2)
		var light=OmniLight3D.new()
		chamber.add_child(light)
		light.position=Vector3(s*2.5,3.6,0)
		light.omni_range=10
		light.light_energy=1.3
		light.light_color=Color("ffe6c0")
		g.part(chamber,light.position,Vector3(.47,.72,.47),"ffb347",3)
		var pennant=g.part(chamber,Vector3(s*2.83,3.15,-5.29),Vector3(1.43,3.19,.14),"632842")
		benches.append(pennant)
		var chest=g.group(chamber,Vector3(s*3.23,0,-3.87))
		g.part(chest,U*.61,Vector3(1.64,1.22,1.34),"8f5039")
		g.part(chest,U*1.24,Vector3(1.74,.16,1.42),"ffbc51")
		g.part(chest,Vector3(0,.97,.696),Vector3(.34,.36,.11),"ffbc51")
		vaults.append(chest)
	badge=g.part(chamber,U*.023,Vector3(5.65,.04,8.8),"703533")
	g.part(chamber,Vector3(0,1.5,5.23),Vector3(2,3,.19),"37293f")
	g.part(chamber,Vector3(0,.68,-3.72),Vector3(4,1.36,1.42),"543242")
	g.part(chamber,Vector3(0,1.43,-3.72),Vector3(4.22,.18,1.66),"cf9349")
	g.part(chamber,Vector3(0,1.55,-3.72),Vector3(1.57,.04,.97),"ffedbb")
	g.tag(chamber,"Guild stores",2.1).position.z=-3.72
	chamber.hide()

func at_door():
	if g.cabin.inside() or g.choir.wave: return -1
	for i in 4:
		if halls[i]!=null and (halls[i].position+Vector3.BACK*4).distance_to(g.hero.position)<2.: return i
	return -1

func enter(i):
	if g.cabin.inside() or g.choir.wave or not members() or halls[i]==null: return
	council=i
	g.estates.current=i
	tracking=-1
	chamber.show()
	for chest in vaults: chest.visible=g.estates.val(i,"hall")==2
	badge.mesh.material.albedo_color=Color(ROOF[i])
	for banner in benches: banner.mesh.material.albedo_color=Color(TRIM[i])
	# Use existing NPCs, preserving their assignments and field positions.
	for f in g.folk:
		if g.social.member(f.id): attendance[f.id]=f.a.position
	g.choir.warp(CENTER+Vector3.BACK*2.6)
	for f in g.folk:
		if not attendance.has(f.id): continue
		f.pending=null
		f.a.position=CENTER+Vector3(-2.3 if f.id%2==0 else 2.3,0,-1.75+3.3*int(f.id/2.))
		f.label.text=f.title+"   /   Guild"
	g.radar.hide()
	g.say(HALLS[i]+"   /   Approach members or the supply counter.")

func leave():
	var pos=halls[council].position+Vector3.BACK*5.2
	for id in attendance: g.folk[id].a.position=attendance[id]
	attendance.clear()
	council=-1
	chamber.hide()
	g.choir.warp(pos)
	g.radar.show()

func animate(f,dt):
	var v=g.hero.position-f.a.position
	f.a.rotation.y=atan2(-v.x,-v.z)
	f.a.pose(dt,false,0.,0,-1.)

func limit_move():
	var v=g.hero.position-CENTER
	g.hero.position=CENTER+Vector3(clampf(v.x,-3.65,3.65),0,clampf(v.z,-2.8,4.55))

func nearest():
	for id in attendance:
		if g.folk[id].a.position.distance_to(g.hero.position)<1.85: return id
	return -1

func prompt():
	var id=nearest()
	if id>=0: return "E   Speak with "+g.social.NAMES[id]
	if g.hero.position.z>3: return "E   Leave guild hall"
	if g.hero.position.z< -1.75: return "E   Collect guild supplies"
	return "Approach the counter or a member"

func interact():
	var id=nearest()
	if id>=0:
		g.say("%s   /   Lv %d   •   %s   •   %d jobs done"%[g.social.NAMES[id],g.social.level(id),g.social.JOBS[id][g.social.val(id,"route")],g.social.val(id,"quests")])
	elif g.hero.position.z>3: leave()
	elif g.hero.position.z< -1.75:
		var n=g.estates.val(council,"stores")
		if n==0:
			g.say("Members stock this hall by finishing independent contracts.")
			return
		var item=REWARDS[council]
		g.data[item]+=n
		g.estates.put(council,"stores",0)
		g.say("Guild stores   /   +%d %s"%[n,g.trades.title(item)])
		g.save()

func credit(id):
	if not g.social.member(id): return
	for i in 4:
		var rank=g.estates.val(i,"hall")
		if rank:
			g.estates.put(i,"stores",mini(20*rank,g.estates.val(i,"stores")+rank))

func landmark(i,pos):
	var p=g.group(g,pos+Vector3(-11,0,5))
	match i:
		0:
			# Open spice arcade with saffron awnings.
			for j in 3:
				var stall=g.group(p,Vector3(0,0,j*2.75))
				g.part(stall,U*.55,Vector3(2.54,1.1,2.22),"884333")
				for side in [-1,1]:
					g.part(stall,Vector3(side*1.22,1.48,0),Vector3(.15,3,.15),"643846")
				g.part(stall,U*3.08,Vector3(3.42,.2,2.74),[TRIM[i],ROOF[i],"fff2c4"][j]).rotation.z=-.18
				for n in 4:
					g.part(stall,Vector3(n*.51-.78,1.28,0),Vector3(.48,.66,.83),[TRIM[i],ROOF[i],"76ad67"][j],2)
		1:
			# Apple press and espalier.
			g.part(p,U*.75,Vector3(2.4,1.5,2.4),"894933",3)
			g.part(p,U*1.6,Vector3(2.4,.18,2.4),"fcbd5e",3)
			for j in 3:
				var tree=g.group(p,Vector3(1.7*(j%2),0,2.8+j*2.3))
				g.part(tree,U*1.44,Vector3(.47,2.9,.47),"60313c",3)
				g.part(tree,U*3.1,Vector3(3.8,3.1,3.8),"53934b",1)
				for n in 8:
					g.part(tree,Vector3(1.55*sin(n*.8),2.53,1.55*cos(n*.8)),Vector3.ONE*.48,"d53847",1)
		2:
			# Twin spires and suspended prism above the city gate.
			for s in [-1,1]:
				var tower=g.group(g,pos+Vector3(s*6.5,0,11))
				g.part(tower,U*4,Vector3(3.4,8,3.4),PAINT[i],3)
				g.part(tower,U*10.5,Vector3(3.8,5,3.8),ROOF[i],2)
				for y in [2,5,7]:
					g.part(tower,U*y,Vector3(3.86,.23,3.86),TRIM[i],3)
			g.part(g,pos+Vector3(0,8.2,11),Vector3(2.1,2.65,2.1),TRIM[i],2)
			g.part(g,pos+Vector3(0,5.93,11),Vector3(2.1,2.,2.1),TRIM[i],2).rotation.z=PI
		3:
			# Canal and wooden footbridge.
			g.part(g,pos+Vector3(0,.057,13),Vector3(29,.055,3.5),"39adca")
			for j in 10:
				g.part(g,pos+Vector3(0,.103,11+j*.44),Vector3(4.63,.13,.411),"98553d")
			for s in [-1,1]:
				for j in 5:
					g.part(g,pos+Vector3(s*2.32,.58,11+j),Vector3(.15,1.16,.15),ROOF[i])
				g.part(g,pos+Vector3(s*2.32,1.16,13),Vector3(.23,.16,4.4),TRIM[i])
