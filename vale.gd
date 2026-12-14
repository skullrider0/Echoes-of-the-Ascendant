extends Node3D
const U=Vector3.UP
var hero
var cam=Camera3D.new()
var hand
var yaw=0.
var pitch=-0.23
var fp=false
var folk=[]
var mobs=[]
var rocks=[]
var walls=[]
var t=0.
var hp=100.
var cd=0.
var dash=0.
var burst=0.
var dodge=Vector3.ZERO
var data={"ore":0,"cores":0,"quest":0,"party":false,"won":false,"kills":0}
var hud
var logbox
var hint
var lines=[]
var target
var paused=false
var savepath="user://vale1.json"

func group(p,v):
	var n=Node3D.new()
	p.add_child(n)
	n.position=v
	return n

func part(p,pos,size,color,type=0):
	var n=MeshInstance3D.new()
	var m
	if type==0:
		m=BoxMesh.new()
	elif type==1:
		m=SphereMesh.new()
		m.radial_segments=12
		m.rings=6
	else:
		m=CylinderMesh.new()
		m.radial_segments=8
		m.top_radius=0.01 if type==2 else 0.37
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(color)
	mat.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
	mat.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
	m.material=mat
	n.mesh=m
	p.add_child(n)
	n.position=pos
	n.scale=size*Vector3(1,0.5,1) if type else size
	return n

func tag(p,s,h):
	var l=Label3D.new()
	p.add_child(l)
	l.position.y=h
	l.text=s
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size=36
	l.pixel_size=0.006
	l.visibility_range_end=23
	return l

func blade(p,pos):
	var b=group(p,pos)
	part(b,U*0.54,Vector3(.11,1.08,.055),"aaffff")
	part(b,U*1.15,Vector3(.12,.2,.06),"ffffff",2)
	part(b,Vector3.ZERO,Vector3(.41,.075,.09),"ffd065")
	return b

func actor(pos,hair,coat):
	var a=group(self,pos)
	var ink="262344"
	part(a,U*.96,Vector3(.58,.74,.41),coat,3)
	part(a,U*.82,Vector3(.58,.085,.43),ink,3)
	part(a,U*1.32,Vector3(.53,.15,.44),"ffb447",1)
	part(a,U*1.63,Vector3(.62,.62,.58),"ffdcc3",1)
	part(a,Vector3(0,1.77,.075),Vector3(.72,.61,.67),hair,1)
	for i in range(-2,3):
		var bang=part(a,Vector3(i*.126,1.88,-.215+abs(i)*.03),Vector3(.21,.36+abs(i)*.065,.19),hair,2)
		bang.rotation.z=PI+.32
	for s in [-1,1]:
		part(a,Vector3(.125*s,1.61,-.258),Vector3(.085,.146,.043),ink,1)
		part(a,Vector3(.125*s,1.59,-.279),Vector3(.063,.077,.018),"267994",1)
		part(a,Vector3(.125*s,1.64,-.28),Vector3.ONE*.032,"ffffff",1)
		part(a,Vector3(.29*s,1.53,0),Vector3(.115,.55,.23),hair,1)
		part(a,Vector3(.31*s,1.04,0),Vector3(.17,.53,.21),coat,3)
		var leg=group(a,Vector3(.14*s,.68,0))
		leg.name="foot"+str(s)
		part(leg,-U*.31,Vector3(.19,.64,.22),ink,3)
		part(leg,Vector3(0,-.57,-.04),Vector3(.21,.19,.32),"613947")
	part(a,Vector3(0,1,.235),Vector3(.48,.64,.07),coat).rotation.x=-.22
	var b=blade(a,Vector3(.34,.84,-.16))
	b.name="magic"
	b.rotation.x=-1.95
	return a

func panel(x,y,w,h,color):
	var box=ColorRect.new()
	add_child(box)
	box.position=Vector2(x,y)
	box.size=Vector2(w,h)
	box.color=Color("101829da")
	var l=Label.new()
	box.add_child(l)
	l.position=Vector2(14,9)
	l.size=Vector2(w-28,h-18)
	l.add_theme_color_override("font_color",Color(color))
	return l

func _ready():
	if "--test" in OS.get_cmdline_user_args(): savepath="user://test.json"
	elif FileAccess.file_exists(savepath):
		data.merge(JSON.parse_string(FileAccess.get_file_as_string(savepath)),true)
	seed(42)
	add_child(cam)
	var env=Environment.new()
	cam.environment=env
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	env.sky.sky_material=ProceduralSkyMaterial.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ffeaff")
	env.ambient_light_energy=.55
	env.fog_enabled=true
	env.fog_density=.009
	var sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-52,-37,0)
	sun.shadow_enabled=true
	part(self,-U*.16,Vector3(160,.32,160),"78ba73")
	part(self,U*.006,Vector3(4,.015,58),"e7c891")
	for i in 45:
		var v=Vector3(sin(i*2.4),0,cos(i*2.4))
		part(self,v*57,Vector3(24,randf_range(16,55),25),"7696ba",2)
		var tree=group(self,v*randf_range(30,39))
		part(tree,U*2,Vector3(.65,4,.65),"674053",3)
		for j in 4:
			part(tree,Vector3(randf_range(-1.6,1.6),4+j*.48,randf_range(-1.,1.)),Vector3(5,3,5),["ffa9c9","ffcddd","359580","57ac79"][i%4],1)
	for i in 430:
		var x=randf_range(-28,28)
		if abs(x)>2.3:
			part(self,Vector3(x,.12,randf_range(-28,28)),Vector3(.17,.26,.17),["fff3b4","feaedb","ffffff"][i%3],2)
	for s in [-1,1]:
		for z in [3,13,23]:
			var h=group(self,Vector3(s*10,0,z))
			walls.append(h)
			h.rotation.y=-s*PI/2
			part(h,U*2,Vector3(6,4,5),"ffe4b4")
			part(h,U*5,Vector3(10,3.6,9),["394775","a04654"][int(s>0)],2).mesh.radial_segments=4
			h.get_child(1).rotation.y=PI/4
			part(h,Vector3(0,1.2,2.55),Vector3(1.3,2.4,.2),"633945")
			for k in [-1,1]:
				part(h,Vector3(2*k,2,2.55),Vector3(1,1.3,.15),"ffac4d")
				part(h,Vector3(2.85*k,2,2.54),Vector3(.26,4,.24),"663f44")
		part(self,Vector3(s*3,3,-23),Vector3(.7,6,.7),"ad384b")
	part(self,Vector3(0,6,-23),Vector3(9,.51,1),"302749")
	part(self,Vector3(0,5,-23),Vector3(8,.28,.45),"d04843")
	hero=actor(Vector3(0,0,17),"e6e7ff","3054a7")
	hand=blade(cam,Vector3(.37,-.36,-.68))
	for row in [["Mira • Smith",-2,14,"b84245"],["Kite",2,11,"26776c"],["Jun • Herbalist",4,19,"8553ac"],["Pip_07",-4,8,"d95f45"]]:
		var a=actor(Vector3(row[1],0,row[2]),row[3],row[3])
		a.rotation.y=PI
		folk.append({"a":a,"title":row[0],"label":tag(a,row[0],2.36),"cool":0.,"xp":0,"home":a.position,"back":false})
	for v in [Vector3(-4,0,8),Vector3(4,0,4),Vector3(-5,0,-4),Vector3(5,0,-9)]:
		var r=group(self,v)
		for j in 3:
			part(r,Vector3(j*.35,.48,0),Vector3(.65,1.5,.66),"55ecff",2).rotation.z=(1-j)*.4
		tag(r,"Sky ore",1.55)
		rocks.append({"a":r,"cool":0.,"title":"Mine sky ore"})
	for i in 7:
		var boss=i==6
		var p=Vector3(0,0,-25) if boss else Vector3(4*(1 if i%2 else -1),0,-3-6*floor(i/2.))
		var m=group(self,p)
		part(m,U*.52,Vector3(1.36,1.1,1.3),"943bad" if boss else "22bbba",1)
		for k in [-1,1]:
			part(m,Vector3(k*.23,.59,-.58),Vector3(.125,.21,.09),"251e41",1)
			part(m,Vector3(k*.29,1,0),Vector3(.26,.55,.26),"ffca52",2)
		var life=330 if boss else 55
		mobs.append({"a":m,"home":p,"boss":boss,"hp":life,"max":life,"cool":1.,"resp":0.,"label":tag(m,"",1.55),"marked":false})
	hud=panel(22,20,485,96,"fff1c2")
	logbox=panel(22,565,730,132,"bdfaff")
	hint=panel(778,565,480,132,"fff2d1")
	panel(637,357,6,6,"ffffff").get_parent().color=Color.WHITE
	say("Welcome to Bellflower Vale   /   Offline shard 01")
	say("Mira   “Hear that? Even the bell has gone quiet.”")
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func say(s):
	lines.append(s)
	if lines.size()>5: lines.pop_front()
	logbox.text="\n".join(lines)

func save():
	var f=FileAccess.open(savepath,FileAccess.WRITE)
	f.store_string(JSON.stringify(data))

func interact():
	if target==null: return
	if target in rocks:
		target.cool=24.
		target.a.hide()
		data.ore+=1
		say("Gathering   +1 sky ore")
	elif target==folk[0]:
		if data.quest==0:
			data.quest=1
			say("Mira   “The Crown stole our bell’s voice. Bring two sky ores”")
			say("“and two mote cores. I’ll teach you to forge a sound.”")
		elif data.quest==1 and data.ore>=2 and data.cores>=2:
			data.quest=2
			data.ore-=2
			data.cores-=2
			say("Mira   “You heard the pitch before I did. Take my seal.”")
			say("Hidden class   Bellsmith   •   Damage up   •   Q resonates")
		elif data.won: say("Mira   “Every hour, I hear your work across the valley.”")
		elif data.quest==2: say("Mira   “Follow the road through the red gate, Bellsmith.”")
		else: say("Mira   “Blue crystals by the road. Motes in the meadow.”")
	elif target==folk[2]:
		hp=100
		say("Jun   “Drink up. Next time, dodge when they turn red.”   + Full HP")
	else:
		data.party=not data.party if target==folk[1] else data.party
		if target==folk[1]:
			say("Kite   “I’ll cover you. We split the credit.”" if data.party else "Kite   “Catch you at the gate.”")
		else: say("Pip_07   “%d kills today. Are you keeping score too?”"%target.xp)
	save()

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE:
			paused=not paused
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
		if paused: return
		if e.keycode==KEY_V: fp=not fp
		if e.keycode==KEY_E: interact()
		if e.keycode==KEY_SPACE and dash<=0:
			dash=1.1
			dodge=direction()
			if dodge==Vector3.ZERO: dodge=-hero.basis.z
		if e.keycode==KEY_Q and burst<=0:
			burst=4.
			strike(true)
	if paused: return
	if e is InputEventMouseMotion:
		yaw-=e.relative.x*.003
		pitch=clamp(pitch-e.relative.y*.003,-1.15,.65)
	if e is InputEventMouseButton and e.pressed and e.button_index==1 and cd<=0: strike(false)

func direction():
	return Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized().rotated(U,yaw)

func ring(pos,r,c):
	var a=MeshInstance3D.new()
	add_child(a)
	a.mesh=TorusMesh.new()
	a.mesh.inner_radius=.46
	a.mesh.outer_radius=.5
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(c)
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	a.mesh.material=mat
	a.position=pos+U*.24
	var tw=create_tween()
	tw.tween_property(a,"scale",Vector3.ONE*r*2,.25)
	tw.tween_callback(a.queue_free)

func strike(skill):
	cd=.4
	var radius=5 if skill else 3
	ring(hero.position,radius,"ffe883" if skill else "afffff")
	for m in mobs:
		var v=m.a.position-hero.position
		if m.a.visible and v.length()<radius and (skill or v.normalized().dot(-hero.basis.z)>.12):
			m.marked=true
			hit(m,(33 if data.quest==2 else 19)*(2 if skill else 1),null)

func hit(m,dmg,who):
	m.hp-=dmg
	if m.hp>0: return
	m.a.hide()
	m.resp=14.
	if who!=null:
		who.xp+=1
		if who.xp%3==0: say("[World]   %s reached level %d!"%[who.title,1+int(who.xp/3.)])
	if m.marked or (who==folk[1] and data.party) or hero.position.distance_to(m.a.position)<5:
		data.kills+=1
		data.cores+=1
		say("Party   +1 mote core")
		if m.boss:
			data.won=true
			say("[World]   The Crown fell! Bellflower rings again.")
		save()

func walk(a,dir,speed,dt):
	if dir.length()>.1:
		a.position+=dir.normalized()*dt*speed
		a.rotation.y=atan2(-dir.x,-dir.z)
	for s in [-1,1]:
		a.get_node("foot"+str(s)).rotation.x=s*sin(t*12)*.48 if dir.length()>.1 else 0.

func tick_folk(f,dt):
	var a=f.a
	f.cool-=dt
	var dest=f.home
	var prey=null
	var joined=f==folk[1] and data.party
	if f==folk[2]: dest=Vector3(4,0,15+5*cos(t*.15))
	if f==folk[1] or f==folk[3]:
		if joined: dest=hero.position+hero.basis.x*1.6
		elif not f.back: dest=Vector3(f.home.x,0,-16)
		if dest.distance_to(a.position)<.4 and not joined: f.back=not f.back
		var best=8.
		for m in mobs:
			var d=m.a.position.distance_to(a.position)
			if m.a.visible and d<best and (not m.boss or joined) and (not joined or m.a.position.distance_to(hero.position)<7):
				best=d
				prey=m
		if prey!=null:
			dest=prey.a.position
			if best<2:
				if f.cool<=0:
					f.cool=1.
					hit(prey,12+min(8,int(f.xp/3.)),f)
					ring(a.position,1.5,"fcc6ff")
				dest=a.position
		f.label.text="%s   Lv %d   %s"%[f.title,1+int(f.xp/3.),"◆" if joined else ""]
		a.get_node("magic").rotation.x=-1.95+max(0.,f.cool-.72)*5
	if a.position.distance_to(hero.position)<2.2 and prey==null:
		var v=hero.position-a.position
		a.rotation.y=atan2(-v.x,-v.z)
		if not joined: dest=a.position
	walk(a,dest-a.position,5.7 if joined else 1.65,dt)

func tick_enemy(m,dt):
	var a=m.a
	if m.boss and (data.quest<2 or data.won):
		a.hide()
		return
	if not a.visible:
		m.resp-=dt
		if m.resp>0: return
		a.show()
		a.position=m.home
		m.hp=m.max
		m.marked=false
		m.cool=1.
	var v=hero.position-a.position
	var reach=3.6 if m.boss else 2.
	var alert=v.length()<10 and hero.position.z<2
	var wind=alert and m.cool<.52
	var dest=hero.position if alert else m.home
	if not wind and (not alert or v.length()>reach*.7):
		a.position=a.position.move_toward(dest,dt*(3.5 if m.boss else 2.4))
	a.rotation.y=atan2(-v.x,-v.z)
	a.scale=Vector3.ONE*(2.2 if m.boss else 1.)*Vector3(1,1+.09*sin(t*6),1)
	m.label.text=("Hollow Crown" if m.boss else "Mote")+"   "+str(m.hp)
	m.label.modulate=Color.RED if wind else Color.WHITE
	if v.length()<reach or m.cool<.52:
		m.cool-=dt
		if m.cool<=0:
			ring(a.position,reach,"ff525c")
			m.cool=1.55
			if v.length()<reach and dash<.81:
				hp-=26 if m.boss else 11
				if hp<=0:
					hero.position=Vector3(0,0,17)
					hp=100
					say("Jun   “You’re back. I saved your pack.”")

func _process(dt):
	if paused:
		hint.text="Paused   /   Esc to resume"
		return
	dt=min(dt,.05)
	t+=dt
	cd-=dt
	burst-=dt
	dash-=dt
	var dir=dodge if dash>.87 else direction()
	walk(hero,dir,16 if dash>.87 else 5.2,dt)
	hero.rotation.y=yaw
	hero.position=hero.position.limit_length(29)
	for h in walls:
		var v=hero.position-h.position
		if abs(v.x)<3 and abs(v.z)<3.5:
			if 3-abs(v.x)<3.5-abs(v.z): hero.position.x=h.position.x+sign(v.x)*3
			else: hero.position.z=h.position.z+sign(v.z)*3.5
	cam.rotation=Vector3(pitch,yaw,0)
	cam.position=hero.position+U*1.63
	if not fp:
		for i in 22:
			var next=cam.position+cam.basis.z*.21
			var blocked=next.y<.28
			for h in walls:
				if abs(next.x-h.position.x)<3.1 and abs(next.z-h.position.z)<3.6: blocked=true
			if blocked: break
			cam.position=next
	hero.visible=cam.position.distance_to(hero.position+U*1.63)>.7
	hand.visible=not hero.visible
	var swing=sin(max(0.,cd)*PI/.4)
	hero.get_node("magic").rotation.x=-1.95+swing*1.65
	hand.rotation=Vector3(-.9,0,.25+swing*1.1)
	for m in mobs: tick_enemy(m,dt)
	for f in folk: tick_folk(f,dt)
	for r in rocks:
		r.cool-=dt
		r.a.visible=r.cool<=0
	target=null
	var dist=3.1
	for f in folk+rocks:
		var d=f.a.position.distance_to(hero.position)
		if f.a.visible and d<dist:
			dist=d
			target=f
	var task=["Find Mira by the road","Bring Mira 2 ore and 2 cores","Defeat the Crown beyond the red gate"][int(data.quest)]
	if data.won: task="Bell restored   •   Return to Mira"
	hud.text="BELLFLOWER     /     %s     •     HP %d\n%s\nSky ore   %d     /     Cores   %d     /     Kills   %d"%["Bellsmith" if data.quest==2 else "Wanderer",hp,task,data.ore,data.cores,data.kills]
	hint.text="%s\nWASD   Move      V   Camera      Esc   Pause\nClick   Slash      Q   Pulse %.1f      Space   Dodge"%["E    "+target.title if target!=null else "Follow the road between the houses",max(0.,burst)]
	if "--test" in OS.get_cmdline_user_args() and not has_meta("tested"):
		set_meta("tested",true)
		check_game()

func check_game():
	var e=InputEventKey.new()
	e.keycode=KEY_V
	e.pressed=true
	_input(e)
	assert(fp)
	target=folk[0]
	interact()
	for i in 2:
		target=rocks[i]
		interact()
		hero.position=mobs[i].a.position+Vector3.BACK
		for j in 3:
			cd=0.
			strike(false)
	assert(data.cores==2)
	target=folk[0]
	interact()
	assert(data.quest==2)
	target=folk[1]
	interact()
	assert(data.party)
	var boss=mobs.back()
	hero.position=boss.home+Vector3.BACK
	tick_enemy(boss,.016)
	for j in 5: strike(true)
	assert(data.won)
	assert(JSON.parse_string(FileAccess.get_file_as_string(savepath)).won)
	for i in 1200:
		for f in folk: tick_folk(f,.03)
		for m in mobs: tick_enemy(m,.03)
	print("PASS quest, party, camera, combat, save, simulation")
	get_tree().quit()
