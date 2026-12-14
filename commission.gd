extends RefCounted

# Public membership is independent of private recruitment and estate ownership.
const RANKS=["F","E","D","C","B","A","S"]
const TYPES=["kill","gather","hunt","smith","cook","farming"]
const JOBS=["Defeat monsters","Harvest wild patches or ore","Hunt wild game","Complete smithing recipes","Cook dishes","Harvest planted crops"]
const SKILLS=["Swordcraft","Warding","Prospecting"]
const BASE={"card_version":1,"contracts":0,"assignment":0,"issuer":0,"progress":0,"swordcraft":0,"warding":0,"prospecting":0,"adventurer_name":"Aster"}
var g
var d
var desks=[]
var panel
var branch=-1
var message=""
var dropping=false

static func valid(obj):
	if obj.get("card_version",1)!=1 or obj.get("assignment",0)>6 or obj.get("issuer",0)>=13: return false
	if obj.get("contracts",0)>1000000: return false
	var spent=0
	for name in ["swordcraft","warding","prospecting"]:
		if obj.get(name,0)>5: return false
		spent+=obj.get(name,0)
	return spent<=int(obj.get("contracts",0)/2.)

func level():
	return 1+int(d.contracts/2.)

func rank_name():
	return RANKS[mini(6,int((level()-1)/3.))]

func points():
	return mini(15,level()-1)-d.swordcraft-d.warding-d.prospecting

func goal(id):
	return [3,5,2,2,2,2][id]+int((level()-1)*[.8,1.,.5,.4,.4,.4][id])

func pay(id):
	return 12+level()*4+[4,0,6,6,4,8][id]

func build(world):
	g=world
	d=g.data
	d.merge(BASE)
	panel=g.panel(148,50,984,620,"ffeec7")
	panel.get_parent().color=Color("0c1929fc")
	panel.add_theme_font_size_override("font_size",18)
	panel.get_parent().hide()
	add_desk("Bellflower",Vector3(4.6,0,10),true)
	for i in 4:
		add_desk(g.towns.NAMES[i],g.estates.POS[i]+Vector3(7,0,10.3),true)
	for i in 8:
		add_desk(g.frontier.NAMES[i],g.frontier.location(i)+Vector3(-4,0,-2),false)

func add_desk(place,pos,main):
	var a=g.group(g,pos)
	var id=desks.size()
	desks.append({"a":a,"index":id,"place":place,"title":"Adventurers’ Guild   /   "+place})
	var width=1.68 if main else 1.1
	g.part(a,Vector3.UP*.56,Vector3(width*2,1.1,1.02),"263953")
	g.part(a,Vector3.UP*1.14,Vector3(width*2+.18,.09,1.12),"c99350")
	for s in [-1,1]:
		g.part(a,Vector3(width*s,1.58,-.48),Vector3(.14,3.16,.14),"704039")
		g.part(a,Vector3(width*s,2.14,-.35),Vector3(.32,.68,.28),"ffcf76",3)
		g.part(a,Vector3(.12*s,.67,.535),Vector3(.12,.56,.044),"f8cf75").rotation.z=-s*.51
	g.part(a,Vector3.UP*3,Vector3(width*2+.5,.2,2.28),"1d706c").rotation.x=.13
	g.part(a,Vector3(0,2.95,1.16),Vector3(.58,.58,.08),"ffce71").rotation.z=PI/4
	g.part(a,Vector3(0,2.95,1.22),Vector3(.39,.39,.06),"305675").rotation.z=PI/4
	if main:
		var clerk=preload("res://adventurer.gd").new()
		a.add_child(clerk)
		clerk.position=Vector3(0,0,-.79)
		clerk.rotation.y=PI
		clerk.build(g,["a34739","29324b","e4ae62","e3e5ff","943963"][id],"236878",1)
	else:
		g.part(a,Vector3(0,1.97,-.6),Vector3(1.75,1.67,.15),"643d33")
		for s in [-1,1]:
			g.part(a,Vector3(.37*s,1.96,-.48),Vector3(.58,.85,.06),"ffeba9").rotation.z=s*.14
	g.tag(a,"◆  Adventurers’ Guild" if main else "◆  Guild outpost",3.61).visibility_range_end=30

func opened():
	return panel.get_parent().visible

func open(index=-1):
	branch=index
	message=""
	dropping=false
	panel.get_parent().show()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	refresh()

func close():
	panel.get_parent().hide()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func at_counter():
	return branch>=0 and g.hero.position.distance_to(desks[branch].a.position)<3.11

func record(kind):
	if not d.assignment: return
	var id=d.assignment-1
	if kind!=TYPES[id] or d.progress>=goal(id): return
	d.progress+=1
	if d.progress==goal(id):
		g.say("Contract complete   /   Present your card at any public guild desk.")

func handle(k):
	if k in [KEY_ESCAPE,KEY_K,KEY_E]:
		close()
		return
	message=""
	if dropping:
		if k in [KEY_ENTER,KEY_KP_ENTER]:
			d.assignment=0
			d.progress=0
			message="Contract returned without reward."
			g.save()
		dropping=false
	elif k==KEY_X and d.assignment: dropping=true
	elif k>=KEY_7 and k<=KEY_9:
		var skill=SKILLS[k-KEY_7].to_lower()
		if points()>0 and d[skill]<5:
			d[skill]+=1
			g.save()
			message="Learned "+skill.capitalize()+" "+str(d[skill])
		else: message="No unspent points or skill already mastered."
	elif not at_counter(): message="Visit a blue diamond on the minimap and press E at the counter."
	elif d.assignment:
		var id=d.assignment-1
		if k in [KEY_ENTER,KEY_KP_ENTER] and d.progress>=goal(id):
			var reward=pay(id)
			d.gold+=reward
			d.contracts+=1
			g.talents.fire("contract")
			if branch!=d.issuer: g.talents.fire("journey")
			d.assignment=0
			d.progress=0
			message="Paid %dg.  "%reward+("Level up! Spend a skill point with 7–9." if d.contracts%2==0 and level()<=16 else "Choose another contract.")
			g.tone(830)
			g.save()
		else: message="Finish your current contract first."
	elif k>=KEY_1 and k<=KEY_6:
		d.assignment=k-KEY_1+1
		d.issuer=branch
		d.progress=0
		g.save()
		message="Accepted at "+desks[branch].place+". Only new actions count."
	refresh()

func summary():
	if not d.assignment: return "No active contract"
	var id=d.assignment-1
	return "%s   %d / %d   •   %dg   •   %s"%[JOBS[id],d.progress,goal(id),pay(id),desks[d.issuer].place]

func refresh():
	var rows=["ADVENTURERS’ GUILD      /      "+(desks[branch].place if branch>=0 else "Personal card")+"       K   Close    /    T   Skills in field","",
		"%s     •     Rank %s     /     Lv %d     /     %s     /     %dg"%[d.adventurer_name,rank_name(),level(),"Bellsmith" if d.quest==2 else "Wanderer",d.gold],
		"%d completed contracts    •    %d / 2 toward next level    •    %d unspent points"%[d.contracts,d.contracts%2,points()],
		"7    Swordcraft %d/5 (+2 attack)     8    Warding %d/5 (−1 damage)     9    Prospecting %d/5 (+1 ore)"%[d.swordcraft,d.warding,d.prospecting],
		"Gather %d    /    Hunt %d    /    Smith %d    /    Cook %d    /    Farm %d"%[g.trades.rank("gather"),g.trades.rank("hunt"),g.trades.rank("smith"),g.trades.rank("cook"),g.estates.level()],
		"Starweave +%d    •    Dawn edge +%d    •    %s    •    %s"%[d.coat,d.blade,"Steel lining" if d.guard else "No lining","Trail boots" if d.boots else "Basic boots"],
		"","ACTIVE    /    "+summary(),"","LEVEL %d    /    "%level()+("Choose one contract" if branch>=0 else "Preview only. Press E at a public desk to accept or turn in.")]
	for i in TYPES.size():
		rows.append("%d    %s × %d      /      %d gold"%[i+1,JOBS[i],goal(i),pay(i)])
	rows.append("")
	rows.append("Enter   Confirm abandonment     /     Other key cancels" if dropping else "Enter   Claim completed job at any desk     •     X   Abandon     •     C outside menu   Appearance")
	rows.append(message)
	panel.text="\n".join(rows)
