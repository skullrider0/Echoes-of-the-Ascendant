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

const Rig=preload("res://adventurer.gd")
const ROLL=.52
var combo=-1
var duration=.46
var buffered=false
var impact=false
var special=false
var trail=[]
var ribbon=MeshInstance3D.new()
var roll_yaw=0.

func actor(pos,hair,coat):
	var a=Rig.new()
	add_child(a)
	a.position=pos
	a.build(self,hair,coat,0 if hero==null else folk.size()+1)
	return a

func setup_effects():
	hand=hero.equip(cam)
	part(hand,Vector3.ZERO,Vector3(.122,.16,.14),"222039",1)
	part(hand,Vector3(0,-.12,.115),Vector3(.135,.37,.142),"3054a7",3).rotation.x=-.78
	add_child(ribbon)
	ribbon.mesh=ImmediateMesh.new()
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	ribbon.material_override=mat

func slash_trail(dt,u):
	for point in trail: point.age+=dt
	while trail.size()>0 and trail[0].age>.115: trail.pop_front()
	if u>.23 and u<.71:
		var b=hero.sword if hero.visible else hand
		trail.append({"base":b.global_position+b.global_basis.y*.31,"tip":b.global_position+b.global_basis.y*1.4,"age":0.})
	var mesh=ribbon.mesh
	mesh.clear_surfaces()
	if trail.size()<2: return
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for point in trail:
		var c=Color("ffe387" if special else "75ffff")
		c.a=.87*(1.-point.age/.115)
		mesh.surface_set_color(c)
		mesh.surface_add_vertex(point.tip)
		c.a=.025
		mesh.surface_set_color(c)
		mesh.surface_add_vertex(point.base)
	mesh.surface_end()

func begin_cut(power):
	special=power
	combo=2 if power else ((combo+1)%3 if cd>-.56 else 0)
	duration=[.44,.44,.59][combo]
	cd=duration
	impact=false
	buffered=false
	trail.clear()
	if power: burst=4.

func animate_player(dt,dir,roll):
	var u=1.-cd/duration if cd>0 else -1.
	hero.pose(dt,dir.length()>.1 and roll==0.,roll,combo,u)
	var swing=Rig.swing(u)
	var x=swing.x*(-1 if combo==1 else 1)
	var dip=sin(PI*roll)
	hand.position=Vector3(.32+.31*x-.23*swing.y,-.29+.16*x+.08*swing.y-.55*dip,-.57-.16*swing.y)
	hand.rotation=Vector3(-.99+(.52*x if combo==2 else .13*x),-.86*x,.09-.46*x)
	slash_trail(dt,u)
	if u>=.46 and not impact:
		impact=true
		strike(special)
	if cd<=0 and buffered: begin_cut(false)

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
	preload("res://scenery.gd").dress(self,env,sun)
	hero=actor(Vector3(0,0,17),"e6e7ff","3054a7")
	setup_effects()
	for row in [["Mira • Smith",-2,14,"b84245"],["Kite",2,11,"26776c"],["Jun • Herbalist",4,19,"8553ac"],["Pip_07",-4,8,"d95f45"]]:
		var a=actor(Vector3(row[1],0,row[2]),row[3],row[3])
		a.rotation.y=PI
		folk.append({"a":a,"title":row[0],"label":tag(a,row[0],2.36),"cool":0.,"xp":0,"home":a.position,"back":false,"pending":null})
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
		if e.keycode==KEY_V:
			fp=not fp
			trail.clear()
		if e.keycode==KEY_E: interact()
		if e.keycode==KEY_SPACE and dash<=0 and cd<=.12:
			cd=0.
			buffered=false
			dash=1.1
			dodge=direction()
			if dodge==Vector3.ZERO: dodge=-hero.basis.z
			roll_yaw=atan2(-dodge.x,-dodge.z)
		if e.keycode==KEY_Q and burst<=0 and cd<=0 and dash<=1.1-ROLL:
			begin_cut(true)
	if paused: return
	if e is InputEventMouseMotion:
		yaw-=e.relative.x*.003
		pitch=clamp(pitch-e.relative.y*.003,-1.15,.65)
	if e is InputEventMouseButton and e.pressed and e.button_index==1 and dash<=1.1-ROLL:
		if cd<=0: begin_cut(false)
		elif cd<.24: buffered=true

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
	var radius=5 if skill else 3
	if skill: ring(hero.position,radius,"ffe883")
	for m in mobs:
		var v=m.a.position-hero.position
		if m.a.visible and v.length()<radius and (skill or v.normalized().dot(-hero.basis.z)>.12):
			m.marked=true
			hit(m,(33 if data.quest==2 else 19)*(2 if skill else 1),null)

func hit(m,dmg,who):
	m.hp-=dmg
	var spark=group(self,m.a.position+U*(1.3 if m.boss else .67))
	var tween=create_tween().set_parallel()
	for i in 8:
		var d=Vector3(cos(i*2.4),sin(i*2.4),.42)
		var ray=part(spark,d*.21,Vector3(.048,.26,.048),"fff1a2")
		ray.rotation.z=i*2.4-PI/2
		tween.tween_property(ray,"position",d*1.13,.18)
		tween.tween_property(ray,"scale",Vector3.ONE*.001,.18)
	tween.chain().tween_callback(spark.queue_free)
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

func tick_folk(f,dt):
	var a=f.a
	f.cool-=dt
	if f.pending!=null and f.cool<=.79:
		var victim=f.pending
		f.pending=null
		if victim.a.visible and victim.a.position.distance_to(a.position)<2.5:
			hit(victim,12+min(8,int(f.xp/3.)),f)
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
					f.pending=prey
					a.rotation.y=atan2(a.position.x-prey.a.position.x,a.position.z-prey.a.position.z)
				dest=a.position
		f.label.text="%s   Lv %d   %s"%[f.title,1+int(f.xp/3.),"◆" if joined else ""]
	if a.position.distance_to(hero.position)<2.2 and prey==null:
		var v=hero.position-a.position
		a.rotation.y=atan2(-v.x,-v.z)
		if not joined: dest=a.position
	walk(a,dest-a.position,5.7 if joined else 1.65,dt)

	a.pose(dt,dest.distance_to(a.position)>.1,0.,0,(1.-f.cool)/.46 if f.cool>.54 else -1.)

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
			if v.length()<reach and (dash<.69 or dash>1.04):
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
	var roll=clamp((1.1-dash)/ROLL,0.,1.) if dash>1.1-ROLL else 0.
	var dir=dodge if roll>0 else direction()
	walk(hero,dir,3.6+5.6*sin(PI*roll) if roll>0 else (2.7 if cd>0 else 5.2),dt)
	hero.rotation.y=lerp_angle(yaw,roll_yaw,smoothstep(0.,.15,roll)*(1.-smoothstep(.83,1.,roll)))
	hero.position=hero.position.limit_length(29)
	for h in walls:
		var v=hero.position-h.position
		if abs(v.x)<3 and abs(v.z)<3.5:
			if 3-abs(v.x)<3.5-abs(v.z): hero.position.x=h.position.x+sign(v.x)*3
			else: hero.position.z=h.position.z+sign(v.z)*3.5
	cam.rotation=Vector3(pitch,yaw,0)
	cam.position=hero.position+U*(1.63-(.41 if fp else .12)*sin(PI*roll))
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
	animate_player(dt,dir,roll)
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
	hint.text="%s\nWASD   Move      V   Camera      Esc   Pause\nClick   Combo      Q   Pulse %.1f      Space   Dodge"%["E    "+target.title if target!=null else "Follow the road between the houses",max(0.,burst)]
	if "--test" in OS.get_cmdline_user_args() and not has_meta("tested"):
		set_meta("tested",true)
		check_game()

func check_game():
	var e=InputEventKey.new()
	e.keycode=KEY_V
	e.pressed=true
	_input(e)
	assert(fp)
	e.keycode=KEY_SPACE
	_input(e)
	assert(dash>1.)
	hero.pose(.01,false,.5,0,-1.)
	assert(hero.root.basis.y.y<-.99 and not hero.sword.visible)
	assert(hero.head.global_position.y>.47)
	hero.pose(.01,false,0.,0,-1.)
	assert(hero.sword.visible)
	dash=0.
	hero.visible=true
	target=folk[0]
	interact()
	for i in 2:
		target=rocks[i]
		interact()
		hero.position=mobs[i].a.position+Vector3.BACK
		for j in 3:
			begin_cut(false)
			assert(combo==j)
			var before=mobs[i].hp
			for frame in 20:
				cd=duration*(1.-frame/20.)
				animate_player(.022,Vector3.ZERO,0.)
				if frame==7: assert(mobs[i].hp==before)
				if frame==10: assert(mobs[i].hp==before-19)
			assert(mobs[i].hp==before-19)
			cd=0.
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
	print("PASS roll, combo timing, quest, party, camera, combat, save, simulation")
	get_tree().quit()
