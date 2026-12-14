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
var book=preload("res://guild_book.gd").new()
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
	panel=g.panel(0,0,1280,720,"ffeec7")
	panel.get_parent().color=Color("0c1929fc")
	panel.add_theme_font_size_override("font_size",18)
	panel.get_parent().hide()
	panel.get_parent().add_child(book)
	book.card=self
	add_desk("Bellflower",Vector3(4.6,0,10),true)
	for i in 4:
		add_desk(g.towns.NAMES[i],g.estates.POS[i]+Vector3(9,0,23),true)
	for i in 8:
		add_desk(g.frontier.NAMES[i],g.frontier.location(i)+Vector3(-16,0,8),false)

func add_desk(place,pos,_main):
	var a=g.group(g,pos)
	var id=desks.size()
	desks.append({"a":a,"index":id,"place":place,"title":"Adventurers’ Guild   /   "+place})
	g.branch.facade(a)

func opened():
	return panel.get_parent().visible

func open(index=-1):
	branch=index
	book.page=1 if index>=0 else 0
	message=""
	dropping=false
	panel.get_parent().show()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	refresh()

func close():
	panel.get_parent().hide()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func at_counter():
	return branch>=0 and g.branch.id==branch and g.hero.position.distance_to(g.branch.HALL+Vector3.FORWARD*3)<3.11

func record(kind):
	if not d.assignment: return
	var id=d.assignment-1
	if kind!=TYPES[id] or d.progress>=goal(id): return
	d.progress+=1
	if d.progress==goal(id):
		g.say("Contract complete   /   Present your card at any public guild desk.")

func handle(k):
	if k in [KEY_LEFT,KEY_RIGHT] and not dropping:
		book.page=posmod(book.page+(1 if k==KEY_RIGHT else -1),6)
		refresh()
		return
	if k in [KEY_ESCAPE,KEY_K,KEY_E]:
		close()
		return
	if book.page==6: return
	message=""
	if dropping:
		if k in [KEY_ENTER,KEY_KP_ENTER]:
			d.assignment=0
			d.progress=0
			message="Contract returned without reward."
			g.save()
		dropping=false
	elif k==KEY_0 and book.page==3: message=g.roads.buy()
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
	book.queue_redraw()
