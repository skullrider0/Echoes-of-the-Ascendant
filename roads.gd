extends RefCounted

const HOME=Vector3(2,0,18)
const PRICE=20
const RANGE=3.2
var g
var posts=[]
var centers=[]
var radii=[]
var raid=-1
var remaining=0.
var links=[]
var zone=-1
var message=""

func build(world):
	g=world
	centers=[Vector3(0,0,6)]
	radii=[29.]
	post(HOME,-1)
	for i in 4:
		var p=g.estates.POS[i]
		centers.append(p)
		radii.append(32.)
		post(p+Vector3(-3,0,6),8+i)
	for site in g.frontier.shrines:
		centers.append(site.a.global_position)
		radii.append(26.)
	links=posts+g.frontier.shrines

func post(p,id):
	var a=g.group(g,p)
	g.part(a,Vector3.UP*.18,Vector3(1.7,.36,1.7),"3a4a60",3)
	g.part(a,Vector3.UP*.4,Vector3(1.18,.18,1.18),"deb469",3)
	for s in [-1,1]:
		var gem=g.part(a,Vector3.UP*(1.44+s*.39),Vector3(.76,.78,.76),"73eadb",2)
		gem.mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		if s<0: gem.rotation.z=PI
	g.tag(a,"Waystone",2.64)
	posts.append({"a":a,"id":id,"title":"Waystone   /   Travel"})

func nearest():
	for site in links:
		if site.a.global_position.distance_squared_to(g.hero.position)<=RANGE*RANGE: return site.id
	return -2

func area(p):
	var dist=p.length_squared()
	if dist<1300.: return 0 if centers[0].distance_squared_to(p)<841. else -1
	var start=1 if dist<60000. else 5
	if start==1 and dist<26000.: return -1
	if start==5 and dist<160000.: return -1
	for i in range(start,5 if start==1 else 13):
		if centers[i].distance_squared_to(p)<radii[i]*radii[i]: return i
	return -1

func safe(p):
	var i=area(p)
	return i>=0 and raid!=i

# The world event controller can open exactly one settlement to an invasion.
# Ordinary play never starts an invasion on a timer.
func start_invasion(i,seconds):
	if i<0 or i>=centers.size() or seconds<=0 or raid>=0: return false
	raid=i
	remaining=seconds
	for j in 4:
		var home=centers[i]+Vector3((j-1.5)*3.,0,-radii[i]-3.)
		var a=g.group(g,home)
		var m={"a":a,"home":home,"boss":false,"hp":82,"max":82,"cool":1.,"resp":0.,"label":g.tag(a,"",2.5),"marked":false,"invasion":true}
		g.attach_beast(m,[0,2,3,1][j],false)
		g.mobs.append(m)
	g.say("Invasion   /   Settlement defenses breached!")
	return true

func end_invasion():
	for m in g.mobs.duplicate():
		if not m.has("invasion"): continue
		for f in g.folk:
			if f.pending==m: f.pending=null
		g.mobs.erase(m)
		m.a.hide()
		m.a.queue_free()
	raid=-1
	remaining=0.
	g.say("Invasion ended. Settlement protection restored.")

func tick(dt):
	if raid>=0:
		remaining-=dt
		if remaining<=0: end_invasion()
	zone=area(g.hero.position)
	var site=nearest()
	if site>=8:
		var bit=1<<(site-8)
		if not (g.data.town_links&bit):
			g.data.town_links|=bit
			g.say("Waystone linked   /   "+g.towns.NAMES[site-8])
			g.save()

func known(i):
	if i==-1: return true
	if i<0 or i>11: return false
	if i<8: return (g.data.visited&(1<<i))!=0
	var lot=i-8
	return ((g.data.markets|g.data.town_links)&(1<<lot))!=0 or g.estates.val(lot,"owned") or g.estates.val(lot,"hall")

func travel(i):
	message=""
	if g.mine.inside or g.branch.id>=0 or g.cabin.inside() or g.choir.wave:
		message="Step outside before traveling."
	elif not known(i): message="Discover this waystone on foot first."
	else:
		var origin=nearest()
		var portable=origin==-2 or not known(origin)
		if origin==i: message="Already at this stone."
		elif portable and not g.data.teleport_stones:
			message="Stand by a linked waystone or buy a teleport stone at Guild Services."
		else:
			var dest=HOME
			if i>=8: dest=posts[i-7].a.position
			elif i>=0: dest=g.frontier.location(i)
			if portable: g.data.teleport_stones-=1
			g.choir.warp(dest+Vector3.BACK*1.6)
			g.frontier.tick(0.)
			g.tone(660)
			g.save()
			g.say("Teleport stone consumed" if portable else "Waystone travel")
			return true
	return false

func buy():
	if not g.card.at_counter(): return "Visit a public guild registrar to purchase."
	if g.data.gold<PRICE: return "You need %dg."%PRICE
	g.data.gold-=PRICE
	g.data.teleport_stones+=1
	g.save()
	return "Teleport stone purchased. In pack   ×%d"%g.data.teleport_stones
