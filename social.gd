extends RefCounted

const Map=preload("res://frontier.gd")
const NAMES=["Mira","Kite","Jun","Pip_07"]
const SITES=[[1,6],[0,7],[4,3],[2,5]]
const ITEMS=["quartz mould","lost pennant","dew lily","missing invoice"]
const REQUEST=["I need a mould for the village bell.","My patrol lost a pennant in the snow.","Help me find a cure for the marsh fever.","Help me prove I paid the caravan."]
const JOBS=[["Extract quartz","Repair the keep"],["Scout the pass","Hunt a ruin echo"],["Pick glowcaps","Treat the boat crews"],["Stock the market","Escort grain carts"]]
const SKILLS=[["Tempering","Armorsmith"],["Pathfinder","Duelist"],["Botany","Remedies"],["Appraisal","Caravans"]]
const EFFECTS=[["gear discount","damage blocked"],["travel speed","strike damage"],["flask strength","field healing"],["gold per kill","order bonus"]]
var g
var jobs=[]
var support=0.
var feedback=""

static func field(i,key):
	return "npc%d_%s"%[i,key]

static func defaults(d):
	for i in 4:
		for key in ["friend","a","b","stage","route","quests","practice"]:
			var k=field(i,key)
			if not d.has(k): d[k]=0
	d.merge({"active":0,"visited":0,"social_version":1})

static func valid(d):
	for i in 4:
		if d.get(field(i,"friend"),0)>4 or d.get(field(i,"route"),0)>1 or d.get(field(i,"stage"),0)>2: return false
		for key in ["a","b"]:
			if d.get(field(i,key),0)>3: return false
	return d.get("active",0)<=4 and d.get("visited",0)<=255 and d.get("social_version",1)==1

func val(i,key):
	return g.data[field(i,key)]

func put(i,key,value):
	g.data[field(i,key)]=value

func member(i):
	return val(i,"friend")==4

func perk(i,key):
	return val(i,key) if member(i) else 0

func active(i):
	return g.data.active==i+1 and member(i)

func level(i):
	return 1+val(i,"a")+val(i,"b")+int(val(i,"quests")/4.)

func build(world):
	g=world
	defaults(g.data)
	if g.data.active and not member(g.data.active-1): g.data.active=0
	g.data.party=active(1)
	for i in 4:
		var f=g.folk[i]
		f.id=i
		jobs.append({"wait":0.,"pause":(32.-i*4.) if val(i,"stage")==0 else 0.,"meet":false})
		if val(i,"stage")==1: f.a.position=destination(i)
		if active(i): f.a.position=g.hero.position+Vector3.RIGHT*2
		if i in [0,2]: f.a.armed=false

func destination(i):
	return Map.location(SITES[i][val(i,"route")])+Vector3(2,0,1)

func objective(i):
	match val(i,"friend"):
		0: return "Meet in person and press F"
		1: return "Use E at "+Map.NAMES[SITES[i][0]]+" for the "+ITEMS[i]
		2: return "Return with 1 ore and 1 core. Press F"
		3: return "Friend   /   F to invite to your guild"
	return "Guild member   /   "+("Traveling with you" if active(i) else "Available")

func proof(site):
	for i in 4:
		if val(i,"friend")==1 and site==SITES[i][0]:
			put(i,"friend",2)
			g.say("Found "+ITEMS[i]+" for "+NAMES[i]+"! Bring 1 ore and 1 core.")

func talk(i):
	if i==0 and g.data.lantern_choice==1: g.say("Mira   “That first batch kept the mine open. I still use your iron.”")
	if i==2 and g.data.lantern_choice==2: g.say("Jun   “Your shipment saved three miners. I kept a remedy for you.”")
	jobs[i].pause=maxf(jobs[i].pause,8.)
	match val(i,"friend"):
		0:
			put(i,"friend",1)
			g.say(NAMES[i]+"   “"+REQUEST[i]+"”")
			g.say(objective(i))
		1: g.say(objective(i))
		2:
			if g.data.ore<1 or g.data.cores<1:
				g.say(objective(i))
				return
			g.data.ore-=1
			g.data.cores-=1
			put(i,"friend",3)
			g.say(NAMES[i]+"   “I owe you one. I’d be proud to join you.”")
			g.say("Friendship earned   /   Press F again to invite")
		3:
			put(i,"friend",4)
			g.say("[Guild]   "+NAMES[i]+" joined. N opens the roster. G calls a member.")
			g.tone(880)
		4: g.say(NAMES[i]+"   “"+JOBS[i][val(i,"route")]+" is my current contract.”")
	g.save()

func select(i):
	if g.choir.wave or g.hero.position.length()>28:
		feedback="Change companions in Bellflower, inside the town ring."
		return
	if i>=0 and not member(i):
		feedback=NAMES[i]+"   /   "+objective(i)
		return
	if g.data.active:
		var old=g.folk[g.data.active-1]
		old.pending=null
		old.a.position=old.home
		if val(old.id,"stage")==1: put(old.id,"stage",0)
	g.data.active=i+1
	g.data.party=i==1
	if i>=0:
		var f=g.folk[i]
		f.pending=null
		jobs[i].meet=false
		f.a.position=g.hero.position+Vector3.RIGHT*1.6
		feedback=NAMES[i]+" joined your party."
	else: feedback="Traveling alone. Guild members resume their jobs."
	g.say(feedback)
	g.save()

func call_next():
	for j in range(g.data.active,4):
		if member(j):
			select(j)
			return
	if g.data.active: select(-1)
	else: g.say("No guild members. Use F near someone to offer help.")

func finish(i):
	g.towns.credit(i)
	if member(i): g.talents.fire("member_job")
	var branch=val(i,"route")
	var key="a" if branch==0 else "b"
	var count=val(i,"quests")+1
	var before=level(i)
	put(i,"quests",count)
	# First, third and sixth contracts in each branch unlock its three nodes.
	var done=int((count+1)/2.)
	var rank=int(done>=1)+int(done>=3)+int(done>=6)
	put(i,key,rank)
	put(i,"stage",0)
	put(i,"route",1-branch)
	put(i,"practice",0)
	jobs[i].pause=16.
	if level(i)>before:
		g.say("[World]  %s Lv %d   •   %s complete"%[NAMES[i],level(i),JOBS[i][branch]])
	g.save()

func request_meeting(i):
	if active(i):
		feedback=NAMES[i]+" is already with you."
		return
	jobs[i].meet=true
	jobs[i].pause=0.
	g.folk[i].pending=null
	feedback=NAMES[i]+" will walk home and wait 60 seconds. Tab shows live positions."

func route(pos,dest,returning):
	# Cross the house rows along clear lanes on either side of the village.
	var field=pos if returning else dest
	var lane=29. if field.z>26 else -2.
	if abs(field.x)>5:
		if returning:
			if abs(pos.z-lane)>.54: return Vector3(pos.x,0,lane)
			return Vector3(4*sign(pos.x),0,lane)
		if abs(pos.z-lane)>.54 and abs(pos.x)<5.5:
			return Vector3(pos.x,0,lane)
		if abs(pos.x)<15: return Vector3(16*sign(dest.x),0,lane)
	return dest

# A completed patrol clears a caravan route. Trade and crafting supply each other.
func assistance(i):
	var partner=[3,2,0,1][i]
	return NAMES[partner] if val(partner,"quests")>val(i,"quests") else ""

func work_time(i):
	var tools=.65 if i==0 and g.data.lantern_choice==1 else 0.
	var help=.45 if assistance(i)!="" else 0.
	return maxf(.8,2.4-.35*val(i,"a")-tools-help)

func resting(i):
	var hour=g.data.hour
	return val(i,"stage")==0 and g.folk[i].a.position.distance_to(g.folk[i].home)<1. and (hour<[6,5,7,8][i] or hour>=[20,23,21,22][i])

func target(i,dt):
	var f=g.folk[i]
	var j=jobs[i]
	var pos=f.a.position
	if j.meet:
		if pos.distance_to(f.home)<.55:
			j.meet=false
			j.pause=60.
			if val(i,"stage")==1: put(i,"stage",0)
			elif val(i,"stage")==2:
				finish(i)
				j.pause=60.
			g.say(NAMES[i]+" is waiting in Bellflower for one minute.")
			return pos
		return route(pos,f.home,true)
	if j.pause>0:
		j.pause-=dt
		return pos
	if resting(i): return f.home
	var stage=val(i,"stage")
	var dest=destination(i) if stage!=2 else f.home
	if stage==1:
		j.wait+=dt
		if i==1 and val(i,"route")==1 and val(i,"practice")==0:
			# Patrol between two sentries until Kite defeats a local creature.
			return Map.location(7)+Vector3(16 if int(j.wait/12.)%2==0 else -16,0,-31).rotated(Vector3.UP,-7*PI/4.)
		# Visit three work points before returning with the contract.
		var step=val(i,"practice")
		var waypoint=destination(i)+[Vector3(4,0,2),Vector3(-7,0,2),Vector3.ZERO][mini(step,2)]
		if pos.distance_to(waypoint)>.55: return waypoint
		if j.wait>work_time(i):
			j.wait=0.
			put(i,"practice",step+1)
		if val(i,"practice")>=3:
			put(i,"stage",2)
			j.wait=0.
		return pos
	if pos.distance_to(dest)<.55:
		if stage==2: finish(i)
		else:
			put(i,"stage",1)
			j.wait=0.
		return pos
	return route(pos,dest,stage==2)

func activity(i):
	if active(i): return "In party"
	if jobs[i].meet: return "Meeting"
	if resting(i): return "Off duty"
	if jobs[i].pause>0: return "On break"
	var status=["Outbound","Working","Returning"][val(i,"stage")]
	return status+" + "+assistance(i) if assistance(i) else status

func summary():
	var rows=["GUILD & FRIENDSHIPS     /     N close     •     1–4 choose companion     •     0 solo",""]
	for i in 4:
		var r=val(i,"route")
		rows.append("%d   %s   Lv %d    /    %d jobs    •    %s    %s"%[i+1,NAMES[i],level(i),val(i,"quests"),activity(i),JOBS[i][r]])
		rows.append("     %s %d/3  (%s)    •    %s %d/3  (%s)"%[SKILLS[i][0],val(i,"a"),EFFECTS[i][0],SKILLS[i][1],val(i,"b"),EFFECTS[i][1]])
		rows.append("     "+objective(i))
		rows.append("")
	rows.append(feedback if feedback!="" else "5–8 request a town meeting in list order. F starts a favor. Tab tracks people.")
	rows.append("Each branch gains ranks after 1, 3 and 6 jobs. Companions pause their own contracts.")
	return "\n".join(rows)
