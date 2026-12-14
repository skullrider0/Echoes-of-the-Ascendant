extends RefCounted

const U=Vector3.UP
const WOOD="754335"
var g

func make(p,v,s,c,k=0):
	return g.part(p,v,s,c,k)

func workshop(pos,id):
	var p=g.group(g,pos)
	make(p,U*.07,Vector3(3.6,.12,3.6),"796865",3)
	for side in [-1,1]:
		make(p,Vector3(side*.81,.52,-.55),Vector3(.19,1.04,.19),WOOD,3)
		make(p,Vector3(side*.81,1.18,-.55),Vector3(.27,.34,.27),"ffc46d",3)
	make(p,U*.24,Vector3(1.19,.38,1.19),"463744",3)
	for j in 6:
		var a=j*TAU/6
		var coal=make(p,Vector3(.31*cos(a),.51,.31*sin(a)),Vector3(.31,.56,.31),"ff863e" if j%2 else "ffcf55",2)
		coal.mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var light=OmniLight3D.new()
	p.add_child(light)
	light.position=U*1.44
	light.light_color=Color("ff8e39")
	light.light_energy=2.
	light.omni_range=4.5
	if id==0:
		make(p,Vector3(0,1.05,-.89),Vector3(1.38,2.1,.5),"813e33")
		make(p,Vector3(0,2.22,-.89),Vector3(.84,.44,.49),"4b3540")
		make(p,U*.86,Vector3(.81,.29,.71),"5e5261")
		make(p,U*1.13,Vector3(1.42,.28,.88),"302940")
		make(p,U*1.29,Vector3(1.47,.07,.91),"8793ad")
		make(p,Vector3(.16,1.39,.04),Vector3(.56,.13,.23),"ffa238")
	else:
		make(p,U*.91,Vector3(1.16,.83,1.16),"27283b",1)
		make(p,U*1.12,Vector3(1.24,.14,1.24),"505364",3)
		make(p,U*1.21,Vector3(.89,.04,.89),"ed7b3c",3)
		make(p,Vector3(.27,1.47,0),Vector3(.068,.81,.068),WOOD,3).rotation.z=-.5
		for j in 4: make(p,Vector3(sin(j)*.27,1.24,cos(j)*.27),Vector3(.115,.073,.122),"91d56f",1)
	return p

func patch(v,key):
	var p=g.group(g,v)
	match key:
		"wood":
			for i in 3:
				make(p,Vector3(0,.24+i*.21,0),Vector3(.39,1.45,.39),WOOD,3).rotation.z=PI*.5+i*.15
				make(p,Vector3(.68,.24+i*.14,0),Vector3(.34,.1,.34),"db9767",3).rotation.z=PI*.5
		"iron","coal","salt":
			var ore={"iron":"e79669","coal":"26213a","salt":"e0faff"}[key]
			preload("res://geology.gd").deposit(p,ore)
		"cap":
			for i in 3:
				var base=Vector3(sin(i*2.1)*.35,.21+i*.06,cos(i*2.1)*.35)
				make(p,base,Vector3(.18,base.y*2,.18),"ffdcb5",3)
				make(p,base+U*base.y,Vector3(.54,.4,.54),"df5262",1)
				make(p,base+U*(base.y+.19),Vector3(.15,.057,.15),"fff7ce",1)
		_:
			for i in 7:
				var a=i*.91
				var grain=key=="wheat"
				var sprig=Vector3(.36*cos(a),.38+.09*sin(a*4),.36*sin(a))
				make(p,sprig,Vector3(.065 if grain else .29,sprig.y*2,.11),"deb142" if grain else "278e52",1).rotation.z=.36*cos(a)
				var color={"wheat":"ffce59","berry":"fa4472","herb":"d7a4ff"}[key]
				make(p,sprig+U*sprig.y,Vector3(.17,.42 if grain else .17,.17),color,1)
	return p

func animal(v,key):
	var p=g.group(g,v)
	var legs=[]
	var stag=key=="stag"
	var hare=key=="hare"
	var fur={"stag":"be7943","hare":"edd2be","boar":"674353"}[key]
	var height=1. if stag else .63
	var neck=height+(.53 if stag else .2)
	make(p,U*height,Vector3(.72,.78,1.31),fur,1)
	var head=g.group(p,Vector3.ZERO)
	make(head,Vector3(0,(height+neck)*.5,-.51),Vector3(.41,.79,.47),fur,1)
	make(head,Vector3(0,neck,-.74),Vector3(.61,.57,.67),fur,1)
	make(head,Vector3(0,neck-.09,-1.03),Vector3(.39,.28,.29),"f5c597" if stag else "9f7274",1)
	make(p,Vector3(0,height,.64),Vector3.ONE*.26,"fff1de",1)
	for s in [-1,1]:
		make(head,Vector3(.224*s,neck+.035,-.962),Vector3.ONE*.087,"19172d",1)
		make(head,Vector3(.193*s,neck+.26,-.68),Vector3(.162,.84 if hare else .32,.19),fur,1).rotation.z=-.41*s
		if stag:
			for j in 2: make(head,Vector3(.21*s,neck+.45,-.71+j*.13),Vector3(.068,.71,.068),"ffdf99",3).rotation.z=s*(.35-j*.87)
		for end in [-1,1]:
			var joint=g.group(p,Vector3(.225*s,height-.13,.4*end))
			legs.append(joint)
			make(joint,-U*(height-.13)*.5,Vector3(.157,height-.13,.165),fur,3)
			make(joint,-U*(height-.2),Vector3(.17,.15,.23),"463446",1)
	var pivot=Vector3(0,height,-.4)
	for n in head.get_children(): n.position-=pivot
	head.position=pivot
	if hare: p.scale=Vector3.ONE*.59
	return {"a":p,"legs":legs,"head":head}
