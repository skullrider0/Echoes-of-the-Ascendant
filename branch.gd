extends RefCounted
const HALL=Vector3(1350,0,0)
var g
var id=-1
var sign
var clerk

func build(world):
	g=world
	var room=g.group(g,HALL)
	g.part(room,Vector3.DOWN*.2,Vector3(15,.4,16),"916345")
	g.part(room,Vector3.UP*.018,Vector3(3,.03,13),"983545")
	for s in [-1,1]:
		g.part(room,Vector3(0,3.5,s*8),Vector3(15,7,.4),"d8bb86")
		g.part(room,Vector3(7*s,3.5,0),Vector3(.4,7,16),"c2a77d")
		g.part(room,Vector3(1.41*s,.05,0),Vector3(.05,.03,13),"ffcd77")
		for j in 4:
			var z=-6+j*4
			g.part(room,Vector3(6*s,3.4,z),Vector3(.58,6.8,.58),"503337")
			g.part(room,Vector3(6.73*s,3,z+1.5),Vector3(.22,3,1.8),"8bd6dc")
			g.part(room,Vector3(5.5*s,2,z),Vector3(.37,.81,.37),"ffd381",3)
			if s==1: g.part(room,Vector3(0,6.4,z),Vector3(14,.6,.6),"6b493c")
		for j in 2:
			g.part(room,Vector3(4.8*s,.53,j*4),Vector3(1.7,1.06,2.6),"694138")
			g.part(room,Vector3(4.8*s,1.11,j*4),Vector3(1.85,.13,2.7),"bf8c56")
		g.part(room,Vector3(3.45*s,3.66,-7.7),Vector3(1.64,5.5,.11),"246967")
		g.part(room,Vector3(3.45*s,3.66,-7.5),Vector3(.94,.94,.12),"ffce7e").rotation.z=.785
	g.part(room,Vector3(0,7,0),Vector3(15,.26,16),"523a38")
	g.part(room,Vector3(0,.58,-3),Vector3(7,1.16,1.3),"674033")
	g.part(room,Vector3(0,1.18,-3),Vector3(7.18,.14,1.43),"dda25e")
	g.part(room,Vector3(0,1.28,-2.8),Vector3(1.06,.06,.6),"ffe0ad")
	clerk=preload("res://adventurer.gd").new()
	room.add_child(clerk)
	clerk.position=Vector3.FORWARD*4.1
	clerk.build(g,"942f44","236878",1)
	clerk.rotation.y=PI
	sign=g.tag(room,"",3.55)
	sign.position.z=-4.
	var lamp=OmniLight3D.new()
	room.add_child(lamp)
	lamp.position=Vector3(0,4,-1)
	lamp.light_color=Color("ffe3aa")
	lamp.omni_range=14.
	lamp.light_energy=2.

func facade(a):
	var h=g.group(g,a.position+Vector3.FORWARD*3.25)
	g.walls.append(h)
	g.part(h,Vector3.UP*2.13,Vector3(5.6,4.26,6.3),"e1c69a")
	g.part(h,Vector3.UP*5,Vector3(9.6,3.1,10.3),"20515d",2).mesh.radial_segments=4
	h.get_child(1).rotation.y=PI/4
	g.part(h,Vector3(0,1.5,3.2),Vector3(2.14,3,.14),"482e32")
	for s in [-1,1]:
		g.part(h,Vector3(2.34*s,2.11,3.22),Vector3(.25,4.22,.19),"533536")
		g.part(h,Vector3(1.67*s,2.25,3.26),Vector3(.68,2.96,.11),"1b686e")
		g.part(h,Vector3(1.67*s,2.34,3.34),Vector3(.46,.46,.09),"ffd783").rotation.z=.785
		g.part(h,Vector3(.14*s,1.3,3.32),Vector3(.13,.5,.18),"edb655")
	g.tag(a,"◆  Adventurers’ Guild",3.71).visibility_range_end=18

func enter(index):
	id=index
	sign.text=g.card.desks[id].place+"   /   Registrar"
	g.choir.warp(HALL+Vector3.BACK*4.9)

func leave():
	g.choir.warp(g.card.desks[id].a.position+Vector3.BACK*1.8)
	id=-1

func clamp_p(p):
	var v=p-HALL
	return HALL+Vector3(clampf(v.x,-3.36,3.36),v.y,clampf(v.z,-1.89,6.8))
