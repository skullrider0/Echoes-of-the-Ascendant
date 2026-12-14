extends RefCounted

const NAMES=["Frostwatch","Sunspire Quarry","Amber Bazaar","Reedwater","Firefly Grove","Windmill Downs","Ashen Keep","Starfall Ruins"]
const DIR=["N","NE","E","SE","S","SW","W","NW"]
const COLORS=["d8efff","ffad54","fabd80","64d5db","85e797","daba62","f07565","c4a4ff"]
const GROUND=["b3cfdc","d2a06c","daa078","629b9e","44855f","c5b662","805c64","726895"]
const BEAST=["Ice wisp","Shardling","Sand imp","Marsh eye","Glowcap","Briar","Cinder","Echo"]
const U=Vector3.UP
const NORTH=Vector3.FORWARD
var g
var shrines=[]
var rotors=[]
var region=-1


static func location(i):
	return Vector3.FORWARD.rotated(Vector3.UP,-PI*i/4.)*76.

func add(p,v,size,c,k=0):
	return g.part(p,v,size,c,k)

func build(world):
	g=world
	var rng=RandomNumberGenerator.new()
	rng.seed=637
	for i in 8:
		var pos=location(i)
		var site=g.group(g,pos)
		site.rotation.y=-PI*i/4.
		var road=add(g,pos*.5+U*(.012+i*.001),Vector3(3,.012,76),"c9b58c")
		road.rotation.y=site.rotation.y
		var turf=add(site,U*.007,Vector3(50,.036,50),GROUND[i],3)
		turf.mesh.top_radius=.5
		turf.mesh.radial_segments=32
		var shrine=g.group(site,Vector3.ZERO)
		add(shrine,U*.17,Vector3(2.5,.31,2.5),"454260",3)
		var gem=add(shrine,U*1.47,Vector3(.64,1.3,.64),COLORS[i],2)
		gem.mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		add(shrine,U*.93,Vector3(.63,.7,.63),COLORS[i],2).rotation.z=PI
		g.tag(shrine,NAMES[i],2.65)
		shrines.append({"a":shrine,"title":NAMES[i]+"  /  Attune","id":i})
		for j in 22:
			var a=j*TAU/22.
			var v=Vector3(sin(a),0,cos(a))
			if abs(v.x)<.21 or abs(v.z)<.14: continue
			var offset=v*rng.randf_range(17.,23.)
			if preload("res://estates.gd").reserved(site.to_global(offset)): continue
			var tree=g.group(site,offset)
			var h=rng.randf_range(3.,8.)
			if i in [0,4,5]:
				add(tree,U*1.9,Vector3(.51,3.8,.51),"584048",3)
				for k in 2:
					add(tree,U*(h*.54+k*1.85),Vector3(4.2-k,h*.73,4.2-k),COLORS[i] if k else "337665",2 if i==0 else 1)
			else:
				add(tree,U*h*.5,Vector3(3.8,h,3.8),GROUND[i],2).rotation.z=rng.randf_range(-.32,.32)
		for s in [-1,1]:
			var vein=g.group(g,pos+Vector3(6*s,0,3))
			for j in 3:
				add(vein,Vector3(j*.32,.72,0),Vector3(.56,1.64,.56),"5ceaff",2).rotation.z=(j-1)*.35
			g.tag(vein,"Sky ore",1.86)
			g.rocks.append({"a":vein,"cool":0.,"title":"Mine sky ore"})
			var enemy=g.mobs[0].duplicate()
			var m=g.group(g,pos+Vector3(s*10,0,-7))
			add(m,U*.79,Vector3(1.48,1.53,1.48),COLORS[i],1)
			add(m,Vector3(0,.84,-.69),Vector3(.55,.51,.23),"261933",1)
			add(m,Vector3(0,.86,-.79),Vector3(.19,.24,.075),"ffe8a5",1)
			for k in [-1,1]:
				add(m,Vector3(k*.75,1.21,0),Vector3(.52,1.25,.45),GROUND[i],2).rotation.z=-k*.82
			enemy.merge({"a":m,"home":m.position,"label":g.tag(m,"",2.2),"hp":85+i*7,"max":85+i*7,"region":i},true)
			g.mobs.append(enemy)
		landmark(site,i)
		for j in 8:
			var v=pos.rotated(U,PI/8.)*rng.randf_range(.51,1.23)+Vector3(rng.randf_range(-9,9),0,rng.randf_range(-9,9))
			if preload("res://estates.gd").reserved(v): continue
			add(g,v+U*1.6,Vector3(.44,3.2,.44),"64494e",3)
			add(g,v+U*4,Vector3(4.7,5,4.7),COLORS[i],1)
		# Destination sign visible on the approach.
		var sign=g.group(g,pos*.41+Vector3.RIGHT.rotated(U,site.rotation.y)*2.65)
		add(sign,U*1.23,Vector3(.15,2.46,.15),"49333d")
		g.tag(sign,DIR[i]+"   "+NAMES[i],2.83)
	for i in 8:
		var a=location(i)
		var b=location((i+1)%8)
		var path=add(g,(a+b)*.5+U*.013,Vector3(2.3,.012,a.distance_to(b)),"d1b990")
		path.look_at(b+U*.013)

func landmark(p,i):
	for s in [-1,1]:
		var base=g.group(p,Vector3(8*s,0,-11))
		match i:
			0,6:
				add(base,U*5,Vector3(5,10,5),"506080" if i==0 else "483140",3)
				add(base,U*12,Vector3(6,5,6),COLORS[i],2)
				for k in 4:
					add(base,Vector3(0,2+k*2,2.18),Vector3(.63,1.3,.36),"ffd688")
			1:
				for k in 6:
					add(base,Vector3(k-3,4,k%2*2),Vector3(2,6+k,2),COLORS[i] if k%2 else "e27547",2).rotation.z=(k-2)*.2
			2:
				for k in 3:
					var stall=g.group(base,Vector3(s*3,0,k*7))
					for d in [-1,1]: add(stall,Vector3(2*d,1.5,0),Vector3(.15,3,.15),"613b33")
					add(stall,U*3,Vector3(5,1.6,5),"ec5643" if k%2 else "229789",2)
					add(stall,U*.63,Vector3(4,1.25,1.3),"835133")
					for j in 6: add(stall,Vector3(j*.55-1.4,1.43,0),Vector3.ONE*.49,COLORS[j],1)
			3:
				add(base,U*.051,Vector3(13,.036,16),"48bdcc",3)
				add(base,U*2.4,Vector3(5,.33,6),"783f37")
				for x in [-2,2]:
					for z in [-2,2]: add(base,Vector3(x,2.9,z),Vector3(.26,5.8,.26),"603339")
				add(base,U*6,Vector3(8,2,8),"2d526f",2)
			4:
				for k in 8:
					var v=Vector3(sin(k)*4,0,cos(k)*4)
					add(base,v+U*2,Vector3(.82,4,.82),"ffe7bd",3)
					add(base,v+U*4,Vector3(3.3,2,3.3),"6cebb4" if k%2 else "ff99bd",1)
			5:
				add(base,U*4,Vector3(5,8,5),"ffdaa5",3)
				add(base,U*9,Vector3(6,3,6),"943947",2)
				var blades=g.group(base,Vector3(0,6,2.7))
				rotors.append(blades)
				for j in 4:
					var arm=g.group(blades,Vector3.ZERO)
					arm.rotation.z=j*PI/2
					add(arm,U*2,Vector3(.68,4,.14),"fff2c4")
			7:
				for k in 5:
					add(base,Vector3(s*3,3.4,k*5),Vector3(1.4,6.8,1.4),"504c75",3)
					add(base,Vector3(s*3,7,k*5),Vector3(2,.5,2),COLORS[i])
	if i in [0,6,7]: add(p,Vector3(0,7,-11),Vector3(18,1.32,2.5),COLORS[i])

func tick(dt):
	for mill in rotors: mill.rotation.z+=dt*.64
	var next=-1
	for site in shrines:
		site.a.rotation.y+=dt
		if site.a.global_position.distance_to(g.hero.position)<24: next=site.id
	if next!=region:
		region=next
		if region>=0: g.say("Entering   /   "+NAMES[region])

func attune(site):
	var bit=1<<site.id
	if not (g.data.visited & bit):
		g.data.visited|=bit
		g.data.gold+=10
		g.say(NAMES[site.id]+"   /   Travel unlocked   +10 gold")
		g.tone(880)
	else: g.say("Waystone linked. Press Tab to travel.")
	g.social.proof(site.id)
	g.save()
