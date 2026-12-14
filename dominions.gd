extends RefCounted

const U=Vector3.UP
const GATE=Vector3(-95,0,-162)
const NEED=8
const ROOMS=["Bat Gallery","Crimson Chapel","Throne of Dusk"]
const STONE="393549"
const TRIM="957e87"
const WINE="881b40"
var g
var king
var seal
var delay=4.
var castle=false
var rooms=[]
var court=[]
var original=[]
var warning
var entrance

func build(world):
	g=world
	var p=g.mine.PLAIN
	var a=g.group(g,p)
	king={"a":a,"home":p,"boss":false,"king":true,"hp":420,"max":420,"cool":1.,"resp":0.,"marked":false,"label":g.tag(a,"",1.6)}
	g.attach_beast(king,0,false)
	g.mobs.append(king)
	var crown=g.group(a,U*1.02)
	g.part(crown,Vector3.ZERO,Vector3(.61,.13,.61),"f6bb45",3)
	for i in 6:
		var v=Vector3.FORWARD.rotated(U,i*TAU/6)*.244
		g.part(crown,v+U*.115,Vector3(.15,.26,.15),"ffdc70",2)
		g.part(crown,v+U*.24,Vector3.ONE*.068,"ff456a",1)
	a.visible=g.data.dew_marks>=NEED
	a.scale=Vector3.ONE*2.15
	seal=g.choir.hoop(g,3.9,"ff735d")
	seal.hide()
	for i in 18:
		var v=Vector3.FORWARD.rotated(U,i*TAU/18)*13
		var cluster=g.group(g,p+v)
		for j in 3:
			var stem=Vector3(j*.37,0,0)
			g.part(cluster,stem+U*.29,Vector3(.14,.58,.14),"d3ebd4",3)
			g.part(cluster,stem+U*.58,Vector3(.68,.32,.68),"51ded6",1)
	build_castle()

func credit(m):
	if m.has("king"):
		g.data.dew_marks=0
		g.data.dew_wins+=1
		g.data.gold+=35
		g.data.crests+=1
		seal.hide()
		g.say("Dew Regent defeated   •   +35 gold   +1 crest")
	elif m.has("meadow") and g.data.dew_marks<NEED:
		g.data.dew_marks+=1
		if g.data.dew_marks==NEED:
			king.hp=king.max
			king.a.position=king.home
			king.a.show()
			king.marked=false
			king.cool=1.
			delay=3.
			g.ring(king.home,6,"7effef")
			g.say("Glasswind   /   The Dew Regent has risen!")

func field_tick(dt):
	if not king.a.visible or g.hero.position.distance_to(king.home)>17:
		seal.hide()
		delay=3.
		return
	delay-=dt
	if delay<=1.15 and not seal.visible:
		seal.position=g.hero.position+U*.08
		seal.show()
		g.tone(180)
	if delay<=0:
		delay=3.2 if king.hp<210 else 4.7
		seal.hide()
		g.ring(seal.position,3.9,"53ffde")
		if g.hero.position.distance_to(seal.position)<3.9: g.hurt(22)

func tower(parent,x,z,h):
	var t=g.group(parent,Vector3(x,0,z))
	g.part(t,U*h*.5,Vector3(6,h,6),STONE,3)
	for y in [1,h*.57,h]:
		g.part(t,U*y,Vector3(6.4,.45,6.4),TRIM,3)
	g.part(t,U*(h+4),Vector3(7,8,7),"42234e",2)
	g.part(t,U*(h+8),Vector3(.28,2,.28),"ffc073")
	for side in [-1,1]:
		g.part(t,Vector3(side*.82,h*.76,2.43),Vector3(.46,2,.35),"ff5372")

func build_castle():
	var start=g.mine.PLAIN+Vector3.FORWARD*13
	var end=GATE+Vector3.BACK*6
	var path=g.part(g,start.lerp(end,.5)+U*.032,Vector3(2.8,.025,start.distance_to(end)),"96827b")
	path.look_at(end+U*.032)
	for i in 10:
		var post=g.group(g,start.lerp(end,i/10.)+path.basis.x*1.9*(1 if i%2 else -1))
		g.part(post,U*1.1,Vector3(.19,2.2,.19),STONE)
		g.part(post,U*2.2,Vector3(.58,.58,.58),"ff4466",1)
		g.part(post,U*2.63,Vector3(.83,.39,.83),STONE,2)
		if i==0: g.tag(post,"Castle Vesper   /   Follow the lanterns",3.1)
	var fort=g.group(g,GATE)
	entrance={"a":fort,"title":"Enter Castle Vesper   /   Vampire dungeon"}
	g.tag(fort,"Castle Vesper",5.7)
	for s in [-1,1]:
		tower(fort,8*s,-3,13)
		tower(fort,4*s,-12,21)
		g.part(fort,Vector3(4*s,4,-3),Vector3(5,8,4),STONE)
		g.part(fort,Vector3(1.92*s,2.6,-.85),Vector3(.6,5.2,.6),TRIM)
		g.part(fort,Vector3(1.05*s,5.6,-.85),Vector3(2.6,.52,.54),TRIM).rotation.z=-s*.62
	g.part(fort,Vector3(0,4,-3),Vector3(4,8,3),STONE)
	g.part(fort,Vector3(0,2.45,-1.4),Vector3(3.4,4.9,.27),WINE)
	g.part(fort,Vector3(0,.035,3),Vector3(3,.05,9),WINE)
	for r in 3:
		var hall=g.group(g,g.choir.CENTER)
		rooms.append(hall)
		hall.hide()
		var tint=["6985ff","ff385a","be66ff"][r]
		g.part(hall,-U*.2,Vector3(34,.4,34),STONE)
		g.part(hall,U*11,Vector3(34,.4,34),"231d35")
		g.part(hall,U*.024,Vector3(5,.04,32),WINE)
		for s in [-1,1]:
			g.part(hall,Vector3(s*2.4,.05,0),Vector3(.12,.02,32),"ffc373")
		for i in 4:
			var wall=g.group(hall,Vector3.ZERO)
			wall.rotation.y=i*PI/2
			g.part(wall,Vector3(0,5,-16),Vector3(33,11,1),"292639")
			for j in [-10,-5,0,5,10]:
				g.part(wall,Vector3(j,5,-15.4),Vector3(2.5,6,.3),tint)
				g.part(wall,Vector3(j,5,-15.16),Vector3(.2,6,.2),STONE)
				g.part(wall,Vector3(j,6,-15.16),Vector3(2.6,.2,.2),STONE)
				g.part(wall,Vector3(j+2.5,5,-14.9),Vector3(1.3,11,1.3),TRIM,3)
				if r==0: g.part(wall,Vector3(j,1,-14.6),Vector3(2,2,.8),"443149")
				if r==1: g.part(wall,Vector3(j,1,-14.5),Vector3(.7,2,.7),"ffc168",2)
			var l=OmniLight3D.new()
			wall.add_child(l)
			l.position=Vector3(0,5,-9)
			l.light_color=Color(tint)
			l.light_energy=4
			l.omni_range=20
	var throne=rooms[2]
	g.part(throne,Vector3(0,3,-14),Vector3(4,6,.8),WINE)
	g.part(throne,Vector3(0,.6,-13),Vector3(4,1.2,2),TRIM)
	for i in 7: g.part(throne,Vector3(i*.6-1.8,6,-14),Vector3(.56,4-abs(i-3)*.7,.6),"dfb76b",2)
	warning=g.choir.hoop(throne,4.5,"ff254c")
	warning.hide()
	for i in 6:
		var a=g.group(g,Vector3.ZERO)
		var m={"a":a,"boss":false,"court":true,"count":i==5,"marked":false,"label":g.tag(a,"",3)}
		g.attach_beast(m,2 if i<2 else 3,i==5)
		a.hide()
		court.append(m)

func enter():
	var c=g.choir
	if c.wave: return
	castle=true
	original=c.foes
	c.foes=court
	c.wave=1
	spawn()

func spawn():
	var c=g.choir
	c.warp(c.CENTER+Vector3.BACK*10)
	c.gap=0.
	c.countdown=3.
	warning.hide()
	for i in 3: rooms[i].visible=i==c.wave-1
	for i in court.size():
		var m=court[i]
		m.a.visible=i in [[0,1,2],[2,3,4],[5]][c.wave-1]
		m.a.position=c.CENTER+Vector3(0 if i==5 else (i%3-1)*5,0,-5)
		m.max=720 if m.count else (80 if i<2 else 135)
		m.hp=m.max
		m.marked=false
		m.cool=.95
		m.a.scale=Vector3.ONE*(1.43 if m.count else 1.)
		m.rig.wound=0.
		m.rig.swing=0.
	g.say("Castle Vesper   /   "+ROOMS[c.wave-1])

func leave():
	var c=g.choir
	for hall in rooms: hall.hide()
	for m in court: m.a.hide()
	warning.hide()
	c.foes=original
	c.wave=0
	c.gap=0.
	castle=false
	c.warp(GATE+Vector3.BACK*4)

func tick(dt):
	var c=g.choir
	if c.gap>0:
		c.gap-=dt
		if c.gap<=0:
			c.wave+=1
			spawn()
		return
	var alive=0
	for m in court:
		if not m.a.visible: continue
		alive+=1
		var v=g.hero.position-m.a.position
		var reach=3.1 if m.count else 2.1
		var moving=v.length()>reach*.68 and m.cool>.5
		m.a.rotation.y=atan2(-v.x,-v.z)
		m.rig.pose(dt,moving,m.cool)
		m.label.text=("Count Vesper" if m.count else m.rig.SPECIES[m.rig.kind])+"   %d / %d"%[m.hp,m.max]
		m.label.modulate=Color("ff5577") if m.cool<=.5 else Color.WHITE
		if moving: m.a.position=m.a.position.move_toward(g.hero.position,dt*(4.3 if m.rig.kind==2 else 3.1))
		if v.length()<reach or m.cool<=.5: m.cool-=dt
		if m.cool<=0:
			m.rig.swing=.32
			m.cool=1.55
			g.ring(m.a.position,reach,"ff577a")
			if v.length()<reach:
				var before=g.hp
				g.hurt(21 if m.count else 11)
				if not castle: return
				if g.hp<before and m.rig.kind==3: m.hp=mini(m.max,m.hp+(16 if m.count else 4))
	if not alive:
		if c.wave<3:
			c.gap=1.5
			g.hp=minf(100,g.hp+22)
			g.say(ROOMS[c.wave-1]+" secured   •   Recovering health")
		else:
			g.data.vesper_wins+=1
			g.data.gold+=75
			g.data.crests+=1
			leave()
			g.say("Castle liberated   •   +75 gold   +1 crest")
			g.save()
		return
	if c.wave!=3: return
	c.countdown-=dt
	if c.countdown<1.4 and not warning.visible:
		warning.global_position=g.hero.position+U*.09
		warning.show()
		g.tone(205)
	if c.countdown<=0:
		warning.hide()
		c.countdown=2.6 if court[5].hp<360 else 4.2
		g.ring(warning.global_position,4.5,"ff2856")
		if warning.global_position.distance_to(g.hero.position)<4.5: g.hurt(32)
