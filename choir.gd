extends RefCounted

const CENTER=Vector3(180,0,0)
const U=Vector3.UP
var g
var wave=0
var stage
var foes=[]
var gate
var pulse
var warning
var countdown=0.
var intensity=0
var gap=0.

func build(world):
	g=world
	stage=g.group(g,CENTER)
	g.part(stage,-U*.25,Vector3(44,.5,44),"343358",3).mesh.radial_segments=64
	for i in 16:
		var offset=Vector3(sin(i*PI/8),0,cos(i*PI/8))*16
		var pillar=g.group(stage,offset)
		var h=5.+(i%3)*2
		g.part(pillar,U*h*.5,Vector3(1.45,h,1.45),"50496e",3)
		g.part(pillar,U*h,Vector3(1.8,.42,1.8),"e5b465",3)
		g.part(pillar,U*(h+1),Vector3(.95,2,.95),"d396ff",2)
		for j in 4:
			g.part(stage,offset*(.23+.19*j)+U*.028,Vector3(.32,.04,.32),"dfbe77",3)
	for radius in [4.,9.,13.7]:
		hoop(stage,radius,"b4a2ec")
	gradient_lights()
	warning=hoop(stage,4.5,"ff3888")
	pulse=g.part(stage,Vector3.ZERO,Vector3(9,.022,9),"933778",3)
	pulse.mesh.radial_segments=64
	pulse.mesh.top_radius=.5
	for i in 5:
		var b=g.group(stage,Vector3.ZERO)
		var chief=i==4
		g.part(b,U*1.04,Vector3(1.35,1.83,1.35),"4e357a" if chief else "356492",3)
		g.part(b,U*1.85,Vector3(1.19,1.29,1.15),"201935",1)
		for s in [-1,1]:
			g.part(b,Vector3(s*.223,1.88,-.534),Vector3(.29,.089,.08),"ffb768",1).rotation.z=.31*s
			g.part(b,Vector3(s*.63,1.46,0),Vector3(.39,1.02,.44),"d9a45a",3).rotation.z=s*.27
			g.part(b,Vector3(s*.34,2.48,0),Vector3(.28,.83,.32),"ffdb78",2).rotation.z=-s*.32
		if chief:
			hoop(b,1.16,"ffe480").position.y=2.67
			g.part(b,U*2.91,Vector3(.38,.86,.38),"ff569b",2)
		b.hide()
		foes.append({"a":b,"boss":false,"elite":chief,"hp":0,"max":0,"home":CENTER,"cool":1.,"marked":false,"label":g.tag(b,"",3.42)})
	stage.hide()
	var arch=g.group(g,Vector3(0,0,-23))
	g.tag(arch,"E   /   Sunken Choir",3.45)
	gate={"a":arch,"title":"Enter Sunken Choir"}
	arch.visible=g.data.won

func gradient_lights():
	for side in [-1,1]:
		var l=OmniLight3D.new()
		stage.add_child(l)
		l.position=Vector3(7*side,5,0)
		l.omni_range=21
		l.light_energy=3.
		l.light_color=Color("af72ff" if side==1 else "6bcfff")

func hoop(parent,r,c):
	var n=MeshInstance3D.new()
	parent.add_child(n)
	n.mesh=TorusMesh.new()
	n.mesh.inner_radius=r-.074
	n.mesh.outer_radius=r+.074
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color(c)
	n.mesh.material=mat
	n.position.y=.08
	return n

func warp(pos):
	g.hero.position=pos
	g.target=null
	g.trail.clear()
	g.buffered=false
	g.cd=0.
	g.dash=0.
	g.yaw=0.
	g.pitch=-.22
	if not g.data.active: return
	var kite=g.folk[g.data.active-1]
	kite.pending=null
	kite.a.position=pos+Vector3.RIGHT*2

func enter():
	if not g.data.won or wave: return
	stage.show()
	warp(CENTER+Vector3.BACK*10)
	wave=1
	spawn()

func spawn():
	gap=0.
	countdown=3.
	intensity=mini(g.data.clears,5)
	warning.hide()
	pulse.hide()
	for i in 5:
		var f=foes[i]
		f.a.visible=(i==4 if wave==3 else i<wave+1)
		f.a.position=CENTER+Vector3((i-(wave*.5))*4 if i<4 else 0.,0,-4)
		f.max=(520 if f.elite else 95)+intensity*(65 if f.elite else 12)
		f.hp=f.max
		f.marked=false
		f.cool=.83
		f.a.scale=Vector3.ONE*(1.42 if f.elite else .78)
	g.say("Choir   /   "+["","I    The outer watch","II    Broken harmony","III    The Glass Cantor"][wave])

func leave():
	wave=0
	for f in foes: f.a.hide()
	stage.hide()
	warp(Vector3(0,0,17))
	g.say("Jun   “I left a light in the window for you.”")

func tick(dt):
	if gap>0:
		gap-=dt
		if gap<=0:
			wave+=1
			spawn()
		return
	var alive=0
	for f in foes:
		if not f.a.visible: continue
		alive+=1
		var a=f.a
		var v=g.hero.position-a.position
		var reach=3.2 if f.elite else 2.2
		a.rotation.y=atan2(-v.x,-v.z)
		a.rotation.x=-.23*smoothstep(.0,.48,.48-f.cool)+.27*smoothstep(1.16,1.4,f.cool)
		f.label.text=("Glass Cantor" if f.elite else "Choir guard")+"   %d / %d"%[f.hp,f.max]
		f.label.modulate=Color("ff5577") if f.cool<.48 else Color.WHITE
		if v.length()>reach*.67 and f.cool>.48:
			a.position=a.position.move_toward(g.hero.position,dt*(2.8 if f.elite else 3.25))
		if v.length()<reach or f.cool<=.48:
			f.cool-=dt
			if f.cool<=0:
				f.cool=1.4
				g.ring(a.position,reach,"ff577a")
				if v.length()<reach: g.hurt((23 if f.elite else 13)+intensity)
				if not wave: return
	if alive==0:
		if wave<3:
			gap=1.6
			g.hp=minf(100,g.hp+18)
			g.say("Room secured   /   Recovering breath")
		else:
			g.data.clears+=1
			g.talents.fire("clear")
			g.data.gold+=45
			g.data.ore+=4
			g.data.flasks+=1
			g.save()
			leave()
			g.say("[World]   Choir silenced!   +45 gold   +4 ore   +1 flask")
			g.tone(880)
		return
	if wave!=3: return
	var previous=countdown
	countdown-=dt
	if previous>1.35 and countdown<=1.35:
		warning.global_position=g.hero.position+U*.09
		warning.show()
		pulse.show()
		g.tone(240)
	if countdown<=1.35:
		pulse.global_position=warning.global_position-U*.048
		pulse.scale.x=9*clampf(1.-countdown/1.35,.01,1.)
		pulse.scale.z=pulse.scale.x
	if countdown<=0:
		countdown=3.8 if foes[4].hp>foes[4].max*.5 else 2.55
		pulse.hide()
		warning.hide()
		g.ring(warning.global_position,4.5,"ff87e1")
		if warning.global_position.distance_to(g.hero.position)<4.5: g.hurt(36)
