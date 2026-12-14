extends RefCounted

const U=Vector3.UP
const OAK="804535"
const BEAM="583244"
const GOLD="ffcb64"
const TILE=["a4374a","275378","267565","73457b"]
var g

func part(p,v,size,c,k=0):
	return g.part(p,v,size,c,k)

func timber(p,v,h):
	part(p,v+U*h*.5,Vector3(.16,h,.16),OAK)

func board(pos,title):
	var p=g.group(g,pos)
	for s in [-1,1]: timber(p,Vector3(.61*s,0,0),1.92)
	part(p,U*1.28,Vector3(1.7,.94,.16),BEAM)
	part(p,U*1.28,Vector3(1.43,.72,.19),"ffe49b")
	part(p,U*1.9,Vector3(2,.15,.57),TILE[1])
	part(p,U*1.28+Vector3.BACK*.11,Vector3(.42,.42,.035),TILE[0]).rotation.z=PI*.25
	g.tag(p,title,2.32)
	return p

func cottage(pos,rank,tile):
	var house=g.group(g,pos)
	var h=3.4+1.25*(rank-1)
	part(house,U*h*.5,Vector3(5.2,h,5.7),"ffda9d")
	for s in [-1,1]:
		for z in [-2.84,2.84]:
			timber(house,Vector3(2.58*s,0,z),h)
		for y in [.25,2.7]:
			part(house,Vector3(0,y,s*2.88),Vector3(5.35,.16,.16),OAK)
		var pane=Vector3(1.59*s,1.72,2.9)
		part(house,pane,Vector3(1.12,1.28,.18),BEAM)
		part(house,pane+Vector3.BACK*.12,Vector3(.91,1.08,.09),GOLD).mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		part(house,pane+Vector3.BACK*.18,Vector3(.064,1.07,.061),BEAM)
		part(house,pane+Vector3.BACK*.18,Vector3(.97,.068,.061),BEAM)
		if rank>=2:
			part(house,Vector3(1.59*s,3.6,2.92),Vector3(1.27,.78,.18),TILE[tile])
			part(house,Vector3(1.59*s,3.6,3.03),Vector3(.95,.58,.04),GOLD)
		if rank==3:
			part(house,Vector3(2.22*s,5.15,0),Vector3(1.45,2.6,5.98),BEAM)
			part(house,Vector3(2.22*s,6.9,0),Vector3(2.56,2.9,8.78),TILE[tile],2).mesh.radial_segments=4
	part(house,Vector3(0,1.18,2.9),Vector3(1.37,2.37,.19),OAK)
	part(house,Vector3(.44,1.12,3.04),Vector3.ONE*.14,GOLD,1)
	var roof=part(house,U*(h+1.15),Vector3(9.6,2.65,10.1),TILE[tile],2)
	roof.mesh.radial_segments=4
	roof.rotation.y=PI*.25
	part(house,Vector3(-1.88,h+1.2,-1.44),Vector3(.7,2.8,.64),"825056")
	return house

func facility(pos,kind):
	var p=g.group(g,pos)
	if kind==3:
		part(p,U*.8,Vector3(2.42,1.6,2.42),"897678",3)
		part(p,U*1.62,Vector3(1.62,.07,1.62),"62cfe4",3)
		for s in [-1,1]: timber(p,Vector3(s*.91,0,0),2.83)
		part(p,U*3.04,Vector3(3.8,1,3.8),TILE[2],2)
		g.tag(p,"Spring well",3.85)
	elif kind==4:
		for s in [-1,1]: timber(p,Vector3(1.48*s,0,0),2.85)
		part(p,U*.6,Vector3(3.1,1.2,1.2),OAK)
		for i in 8:
			var x=(i-3.5)*.42
			part(p,Vector3(x,2.77,0),Vector3(.425,.14,2.64),TILE[0] if i%2 else "fff0c0").rotation.x=.21
			part(p,Vector3(x,1.38,0),Vector3.ONE*.36,[GOLD,"e74862","72ae43"][i%3],1)
		g.tag(p,"Farm shop",3.5)
	elif kind==5:
		for i in 4:
			var z=1.7*i
			for s in [-1,1]:
				timber(p,Vector3(s*3.4,0,z),2.44)
				part(p,Vector3(s*1.7,2.99,z),Vector3(3.69,.13,.15),OAK).rotation.z=-s*.34
				if i<3:
					var pane=part(p,Vector3(s*1.7,2.95,z+.85),Vector3(3.63,.045,1.71),"81d7cd")
					pane.rotation.z=-s*.34
					pane.mesh.material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
					pane.mesh.material.albedo_color=Color("8be7ed44")
	return p

func bed(pos):
	var p=g.group(g,pos)
	part(p,U*.08,Vector3(2.17,.14,1.96),"805237")
	for s in [-1,1]:
		part(p,Vector3(0,.15,s*.96),Vector3(2.25,.23,.1),OAK)
		part(p,Vector3(s*1.08,.15,0),Vector3(.1,.23,1.94),OAK)
	return p

func plants(p,k,phase):
	var c=g.group(p,U*.15)
	for i in 6:
		var base=Vector3((i%3-1)*.56,0,(-.41 if i<3 else .41))
		var h=[.17,.39,.63,.87][phase]
		var stem="8ab04e" if phase<3 else ["dfae44","4f984d","29875a","fff1cf"][k]
		part(c,base+U*h*.5,Vector3(.13 if k==0 else .25,h,.17),stem,3)
		if k!=3:
			for s in [-1,1]:
				part(c,base+Vector3(.083*s,h*.62,0),Vector3(.096,h*.58,.125),stem,1).rotation.z=-s*.61
		if phase>=2:
			var color=["ffda65","fb4776","c89eff","ff8069"][k] if phase==3 else "a5cb66"
			part(c,base+U*h,Vector3(.18,.38,.18) if k==0 else Vector3(.39,.28,.37),color,1)
	return c

func builder(i):
	var a=preload("res://adventurer.gd").new()
	g.add_child(a)
	a.build(g,["ab6434","262338","e1b67e"][i],["56776e","a24d34","514498"][i],1)
	var wrist=a.arms[1][2]
	part(wrist,U*.14,Vector3(.047,.47,.047),OAK,3)
	part(wrist,U*.34,Vector3(.31,.13,.14),"5e6178")
	part(a.head,U*.395,Vector3(.63,.17,.66),GOLD,1)
	part(a.head,U*.454,Vector3(.49,.19,.54),GOLD,1)
	a.hide()
	return a

func scaffold(pos):
	var p=g.group(g,pos)
	for s in [-1,1]:
		timber(p,Vector3(s*1.67,0,0),2.9)
		part(p,U*1.48,Vector3(4.28,.12,.12),OAK).rotation.z=.59*s
	part(p,U*2.78,Vector3(3.66,.14,.72),"cf9751")
	return p
