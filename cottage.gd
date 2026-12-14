extends RefCounted

const CENTER=Vector3(-650,0,0)
const U=Vector3.UP
const NAMES=["Nell","Bram","Sora","Tavi"]
const TITLES=["Baker","Carpenter","Herbalist","Innkeeper"]
const NEEDS=[["bread","berry","pie"],["wood","ingot","hide"],["herb","cap","soup"],["salt","wheat","stew"]]
const WALL="f2cf9b"
const WOOD="673b34"
var g
var room
var tenant
var lot=-1
var offered=false
var tier=0
var extra=[]
var rug

func inside():
	return lot>=0 or g.towns.council>=0

func block(v,s,c,k=0):
	return g.part(room,v,s,c,k)

func setup(world):
	g=world
	room=g.group(g,CENTER)
	block(-U*.12,Vector3(12,.24,11),"b7784e")
	block(U*5.1,Vector3(12,.25,11),WOOD)
	for i in 13:
		block(Vector3(i*.89-5.34,.006,0),Vector3(.022,.012,11),"8a5336")
	for s in [-1,1]:
		block(Vector3(6*s,2.5,0),Vector3(.28,5,11),WALL)
		block(Vector3(0,2.5,5.5*s),Vector3(12,5,.28),WALL)
		for x in [-5.75,-2.4,2.4,5.75]:
			block(Vector3(x,2.5,5.29*s),Vector3(.23,5,.23),WOOD)
		for z in [-5.19,5.19]:
			block(Vector3(0,4.43,z),Vector3(12,.23,.23),WOOD)
		block(Vector3(3.85*s,2.55,-5.28),Vector3(2.05,2.16,.2),WOOD)
		block(Vector3(3.85*s,2.55,-5.13),Vector3(1.78,1.91,.13),"ffdf96").mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		block(Vector3(3.85*s,2.55,-5.03),Vector3(.09,2,.11),WOOD)
		block(Vector3(3.85*s,2.55,-5.03),Vector3(1.85,.09,.11),WOOD)
		var light=OmniLight3D.new()
		room.add_child(light)
		light.position=Vector3(2.8*s,3.37,0)
		light.omni_range=9.
		light.light_energy=1.08
		light.light_color=Color("ffdda9")
		block(light.position,Vector3(.41,.53,.41),"ffd576",3).mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		block(light.position+U*.94,Vector3(.05,1.51,.05),WOOD)
	block(U*.025,Vector3(5.9,.036,6),"dcac58")
	rug=block(U*.05,Vector3(5.65,.034,5.77),"9c3e4c")
	block(Vector3(0,1.54,5.22),Vector3(2,3.08,.23),WOOD)
	block(Vector3(.68,1.31,5.06),Vector3.ONE*.18,"ffd467",1)
	block(Vector3(-4.48,.4,-2.55),Vector3(2.2,.79,3.86),WOOD)
	block(Vector3(-4.48,.89,-2.55),Vector3(2.14,.26,3.74),"336a84")
	block(Vector3(-4.48,1.09,-3.88),Vector3(1.52,.21,.66),"fff3cd",1)
	block(Vector3(4.6,.55,-2),Vector3(1.7,1.1,3.44),WOOD)
	for j in 4:
		block(Vector3(4.4,1.23,-3+j*.68),Vector3(.63,.29,.6),["ffa838","ce4254","6b7937","ddac48"][j],1)
	for i in 2:
		var prop=g.group(room,Vector3(5-10*i,0,3.35))
		extra.append(prop)
		g.part(prop,U*.8,Vector3(1.52,1.6,2.18),WOOD)
		for j in 6:
			g.part(prop,Vector3(0,1.93,(j-2.5)*.28),Vector3(.82,.66,.24),["a44941","c6a247","31695c"][j%3])
	g.tag(room,"Exit",3.45).position.z=4.9
	room.hide()

func door(i):
	return g.estates.POS[i]+Vector3(-4,0,.86)

func nearby():
	for i in 4:
		if g.estates.val(i,"house") and g.hero.position.distance_to(door(i))<1.93: return i
	return -1

func enter(i):
	if inside() or g.choir.wave or not g.estates.val(i,"house"): return
	lot=i
	g.estates.current=i
	room.show()
	rug.mesh.material.albedo_color=Color(g.towns.ROOF[i])
	offered=false
	var a=preload("res://adventurer.gd").new()
	room.add_child(a)
	a.build(g,["a55836","4f3c32","7169a1","353358"][i],["368971","a64e32","724783","368fa4"][i],1)
	tenant=a
	a.position=Vector3(0,0,-2.)
	g.tag(a,NAMES[i]+"   /   "+TITLES[i],2.46)
	g.choir.warp(CENTER+Vector3.BACK*2.31)
	g.radar.hide()
	tick(0.)
	g.say(NAMES[i]+"    “Make yourself at home.”   /   R to leave")

func leave():
	if g.towns.council>=0: return g.towns.leave()
	if not inside(): return
	var outside=door(lot)+Vector3.BACK*1.3
	tenant.queue_free()
	tenant=null
	room.hide()
	lot=-1
	g.choir.warp(outside)
	g.radar.show()

func limit_move():
	if g.towns.council>=0: return g.towns.limit_move()
	var p=g.hero.position-CENTER
	p.x=clampf(p.x,-3.02,3.32)
	p.z=clampf(p.z,-4.65,4.58)
	g.hero.position=CENTER+p

func blocked(pos):
	if g.towns.council>=0: return abs(pos.x-g.towns.CENTER.x)>5.5 or abs(pos.z)>5.03 or pos.y>4.7
	var p=pos-CENTER
	return abs(p.x)>5.52 or abs(p.z)>5.03 or p.y>4.7

func tick(dt):
	if g.towns.council>=0: return
	tier=g.estates.val(lot,"house")
	for i in 2: extra[i].visible=tier>=i+2
	var v=g.hero.position-tenant.global_position
	tenant.rotation.y=atan2(-v.x,-v.z)
	tenant.pose(dt,false,0.,0.,0.)
	if v.length()>2.5: offered=false

func prompt():
	if g.towns.council>=0: return g.towns.prompt()
	if tenant.global_position.distance_to(g.hero.position)<2.5:
		var favor=g.estates.val(lot,"favor")
		if favor>=3: return "E   Talk to "+NAMES[lot]
		var item=g.trades.title(NEEDS[lot][favor])
		return "E   Give 1 "+item+"   /   +1g rent per minute" if offered else "E   Ask "+NAMES[lot]+" about work"
	return "E   Leave cottage" if g.hero.position.z>3. else "Approach your tenant   /   R   Leave"

func interact():
	if g.towns.council>=0: return g.towns.interact()
	if g.hero.position.z>3.:
		leave()
		return
	if tenant.global_position.distance_to(g.hero.position)>=2.5: return
	var n=g.estates.val(lot,"favor")
	if n==3:
		g.say(NAMES[lot]+"   “Business is thriving. Thank you for all your help.”")
		return
	var item=NEEDS[lot][n]
	if not offered:
		g.say(NAMES[lot]+"   “Could you spare one "+g.trades.title(item)+"? I can pay higher rent.”")
		offered=true
	elif g.data[item]<1:
		g.say("Bring one "+g.trades.title(item)+" from your pack.")
	else:
		g.data[item]-=1
		g.estates.put(lot,"favor",n+1)
		offered=false
		g.say(NAMES[lot]+"   /   New rent %dg per minute"%g.estates.rent_rate(lot))
		g.save()
