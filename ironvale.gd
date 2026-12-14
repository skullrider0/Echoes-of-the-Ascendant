extends RefCounted

const CENTER=Vector3(1050,0,0)
const GATE=Vector3(62,0,24)
const GROVE=Vector3(-58,0,26)
const MEADOW=Vector3(25,0,65)
const PLAIN=Vector3(-26,0,-60)
var g
var inside=false
var entrance
var veins=[]
var hand_pick


func build(world):
	g=world
	entrance=g.group(g,GATE)
	for side in [-1,1]:
		for j in 7:
			var h=10.-j*.95
			g.part(entrance,Vector3(side*(5+j*1.62),h*.36,-4-j%2),Vector3(8,h*1.7,10),"586177" if j%2 else "6a7787",2)
		g.part(entrance,Vector3(side*1.9,1.9,0),Vector3(.41,3.8,.51),"764734")
	g.part(entrance,Vector3(0,5.4,-4),Vector3(14,5,11),"54586b",1)
	g.part(entrance,Vector3(0,2,-.5),Vector3(4,4,.4),"151525")
	g.part(entrance,Vector3(0,3.9,0),Vector3(5,.48,.65),"986340")
	g.tag(entrance,"Copperlight Mine",4.7)
	var tunnel=g.group(g,CENTER)
	g.part(tunnel,Vector3(0,-.25,0),Vector3(12,.5,40),"494358")
	g.part(tunnel,Vector3(0,6,0),Vector3(12,1,40),"29263a")
	for side in [-1,1]:
		g.part(tunnel,Vector3(0,2.7,side*19),Vector3(12,6,1),"3a3547")
		g.part(tunnel,Vector3(side*5.7,2.7,0),Vector3(1,6,40),"373649")
		g.part(tunnel,Vector3(side*.74,.05,0),Vector3(.12,.12,36),"777789")
		for j in 6:
			var z=15-j*6
			g.part(tunnel,Vector3(side*4.35,2.6,z),Vector3(.4,5.2,.4),"795442")
			if side==1:
				g.part(tunnel,Vector3(0,5,z),Vector3(9.6,.44,.4),"795442")
				var lamp=OmniLight3D.new()
				tunnel.add_child(lamp)
				lamp.position=Vector3(0,3.9,z)
				lamp.light_color=Color("ffd198")
				lamp.omni_range=9
				lamp.light_energy=2.
				g.part(tunnel,lamp.position,Vector3(.37,.67,.37),"ffbd5c",3).mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			var wall=g.group(tunnel,Vector3(side*4.85,0,z-3))
			for k in 5:
				var piece=g.part(wall,Vector3(0,.59+k*.93,0),Vector3(2.85,2.35,6.5),"55556a" if k%2 else "62627a",3)
				piece.material_override=preload("res://geology.gd").material("69574e")
				piece.rotation.x=.1*(k%3-1)
			var mineral=(["iron","coal","iron","salt","coal","iron"] if side<0 else ["ore","ore","salt","iron","ore","coal"])[j]
			var tone={"iron":"ffaa49","salt":"faf4eb","coal":"191825","ore":"53e2ff"}[mineral]
			for k in 9:
				var loc=Vector3(-side*1.18,.67+k%3*.55,(int(k/3.)-1)*.82)
				preload("res://geology.gd").stone(wall,loc,Vector3(.94,.98,1.14),tone,k+j*9)
			veins.append({"a":wall,"key":mineral,"hp":3,"cool":0.})
	for i in 30: g.part(tunnel,Vector3(0,.024,i*1.2-17),Vector3(2.1,.07,.26),"725344")
	hand_pick=tool(g.hand)

func tool(parent):
	var p=g.group(parent,Vector3.ZERO)
	g.part(p,Vector3.UP*.32,Vector3(.068,1.13,.068),"946244",3)
	g.part(p,Vector3.UP*.85,Vector3(.23,.21,.19),"657581")
	for side in [-1,1]:
		g.part(p,Vector3(.23*side,.8,0),Vector3(.16,.49,.15),"b1c6d5",2).rotation.z=-side*1.94
	p.hide()
	return p

func visit(enter):
	if enter: g.belt.saved=g.belt.slot
	inside=enter
	g.choir.warp(CENTER+Vector3.BACK*16 if enter else GATE+Vector3.BACK*3)
	var pick_slot=g.belt.find_slot("pick")
	if enter and pick_slot<0:
		g.say("Press I to assign your pickaxe to any slot.")
		return
	g.belt.select(pick_slot if enter else g.belt.saved,true)
	g.say("Blue  Sky ore    •    Amber  Iron    •    Dark  Coal    •    White  Salt" if enter and not g.data.pick else ("Miner’s pick equipped" if enter else "Copperlight foothills"))

func clamp_p(p):
	var v=p-CENTER
	return CENTER+Vector3(clampf(v.x,-2.72,2.72),v.y,clampf(v.z,-17.3,17.4))

func nearest():
	var result=null
	var distance=3.35
	for vein in veins:
		if vein.cool>0: continue
		var v=vein.a.global_position-g.hero.position
		v.x-=sign(v.x)*1.2
		if v.length()<distance and v.normalized().dot(-g.hero.basis.z)>.42:
			distance=v.length()
			result=vein
	return result

func mine():
	var seam=nearest()
	if not seam: return
	seam.hp-=2 if g.data.pick else 1
	g.tone(190)
	for k in 3:
		var bit=seam.a.get_child(5+(2-maxi(0,seam.hp))*3+k)
		bit.hide()
		var chip=g.part(g,bit.global_position,Vector3.ONE*.19,"ffad64",2)
		var fall=g.create_tween()
		fall.tween_property(chip,"position",Vector3(chip.position.x-sign(chip.position.x-CENTER.x),.05,chip.position.z),.36)
		fall.tween_callback(chip.queue_free)
	if seam.hp<=0:
		seam.a.hide()
		seam.cool=75.
		g.trades.harvest(seam.key)
	else: g.say("%s seam   •   %d / 3"%[g.trades.title(seam.key),seam.hp])

func tick(dt):
	for v in veins:
		if v.cool<=0: continue
		v.cool-=dt
		if v.cool<=0:
			v.hp=3
			v.a.show()
			for part in v.a.get_children(): part.show()
