extends Node3D
const U=Vector3.UP
var hero
var cam=Camera3D.new()
var hand
var yaw=0.
var pitch=-0.23
var fp=false
var branch=preload("res://branch.gd").new()
var menu_ui=preload("res://interface.gd").new()
var mine=preload("res://ironvale.gd").new()
var folk=[]
var story=preload("res://lanterns.gd").new()
var mobs=[]
var domains=preload("res://dominions.gd").new()
var roads=preload("res://roads.gd").new()
var belt=preload("res://belt.gd").new()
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
	l.visibility_range_end=9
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
	a.build(self,hair,coat,0 if hero==null else folk.size()+1,data if hero==null else null)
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
	if belt.active()=="sword" and belt.timer<=0: slash_trail(dt,u)
	else: ribbon.mesh.clear_surfaces()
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

var radar=preload("res://radar.gd").new()
var card=preload("res://commission.gd").new()
var talents=preload("res://talents.gd").new()
var mirror=preload("res://mirror.gd").new()
var towns=preload("res://settlements.gd").new()
var cabin=preload("res://cottage.gd").new()
var estates=preload("res://estates.gd").new()
var trades=preload("res://trades.gd").new()
var frontier=preload("res://frontier.gd").new()
var social=preload("res://social.gd").new()
var atlas=preload("res://atlas.gd").new()
var roster=false
var lanterns=0
var ledger=preload("res://ledger.gd").new()
var choir=preload("res://choir.gd").new()
var journal
var status
var daylight
var sky_env
var autosave=0.
var audio={}
var heal_cd=0.
var notice=""

func tone(hz):
	if data.muted or "--test" in OS.get_cmdline_user_args(): return
	if not audio.has(hz):
		var sound=AudioStreamWAV.new()
		sound.format=AudioStreamWAV.FORMAT_16_BITS
		sound.mix_rate=22050
		var samples=PackedByteArray()
		samples.resize(12000)
		for i in 6000:
			var x=i/22050.
			var y=TAU*x*hz
			samples.encode_s16(i*2,int(4400*(sin(y)+.32*sin(2.01*y))*exp(-15*x)*minf(1.,i/60.)))
		sound.data=samples
		audio[hz]=sound
	var voice=AudioStreamPlayer.new()
	add_child(voice)
	voice.stream=audio[hz]
	voice.finished.connect(voice.queue_free)
	voice.play()

func _ready():
	if "--test" in OS.get_cmdline_user_args():
		savepath="user://test.json"
		data.merge(ledger.EXTRA)
		for i in 10: data["quick_%d"%i]=0
	else: ledger.load_into(savepath,data)
	data.merge(card.BASE)
	trades.defaults(data)
	preload("res://appearance.gd").defaults(data)
	seed(42)
	add_child(cam)
	var env=Environment.new()
	cam.environment=env
	env.background_mode=Environment.BG_SKY
	sky_env=env
	env.sky=Sky.new()
	env.sky.sky_material=ProceduralSkyMaterial.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ffeaff")
	env.ambient_light_energy=.55
	env.fog_enabled=true
	env.fog_density=.009
	var sun=DirectionalLight3D.new()
	add_child(sun)
	daylight=sun
	sun.rotation_degrees=Vector3(-52,-37,0)
	sun.shadow_enabled=true
	var field=part(self,-U*.16,Vector3(1040,.32,1040),"78ba73")
	part(self,U*.006,Vector3(4,.015,58),"e7c891")
	for i in 45:
		var v=Vector3(sin(i*2.4),0,cos(i*2.4))
		part(self,v*502,Vector3(24,randf_range(16,55),25),"7696ba",2)
		if abs(sin(i*2.4*4))<.36: continue
		var origin=v*randf_range(30,39)
		if estates.reserved(origin): continue
		var tree=group(self,origin)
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
	for i in 7:
		var boss=i==6
		var p=Vector3(0,0,-64) if boss else Vector3((10+6*floor(i/2.))*(1 if i%2 else -1),0,-31-7*floor(i/2.))
		var m=group(self,p)
		var life=330 if boss else 55
		mobs.append({"a":m,"home":p,"boss":boss,"hp":life,"max":life,"cool":1.,"resp":0.,"label":tag(m,"",1.55),"marked":false})
	frontier.build(self)
	social.build(self)
	choir.build(self)
	preload("res://wilds.gd").build(self,field)
	for idx in mobs.size():
		var m=mobs[idx]
		var species=[0,0,2,2,1,3,3][idx] if idx<7 else m.get("species",(m.region+idx%2)%4)
		attach_beast(m,species,m.boss)
	for f in choir.foes: attach_beast(f,3 if f.elite else 1,f.elite)
	light_road()
	folk[1].xp=data.kite
	folk[3].xp=data.pip
	status=panel(876,20,382,96,"9fffea")
	hud=panel(22,20,485,96,"fff1c2")
	logbox=panel(22,565,730,132,"bdfaff")
	hint=panel(778,565,480,132,"fff2d1")
	panel(637,357,6,6,"ffffff").get_parent().color=Color.WHITE
	say("Welcome to Bellflower Vale   /   Offline shard 01")
	radar.g=self
	radar.position=Vector2(1058,122)
	add_child(radar)
	atlas.g=self
	add_child(atlas)
	atlas.hide()
	trades.build(self)
	mine.build(self)
	belt.build(self)
	roads.build(self)
	domains.build(self)
	towns.g=self
	estates.build(self)
	towns.build(self)
	cabin.setup(self)
	estates.resume_away(int(Time.get_unix_time_from_system()))
	journal=panel(200,62,880,596,"fff1cc")
	journal.get_parent().color=Color("0b1325fc")
	journal.get_parent().hide()
	journal.add_theme_font_size_override("font_size",18)
	branch.build(self)
	card.build(self)
	story.build(self)
	mirror.build(self)
	add_child(talents)
	talents.build(self)
	menu_ui.g=self
	add_child(menu_ui)
	menu_ui.z_index=800
	for box in [status,hud,hint,logbox,trades.readout]: box.get_parent().hide()
	radar.scale=Vector2.ONE*.74
	radar.position=Vector2(1110,13)
	say("T   Skills    /    K   Adventurer card    /    C   Customize    /    Blue diamonds   Guild desks")
	if ledger.blocked: say(ledger.message)
	elif data.clears: say("Mira   “The Choir left its echo in every lantern.”")
	elif data.won: say("Mira   “Something stirred beyond the red gate. Take Kite.”")
	else: say("Mira   “Hear that? Even the bell has gone quiet.”")
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if not data.get("introduced",false) and not ledger.blocked and not "--test" in OS.get_cmdline_user_args():
		mirror.intro=true
		mirror.open()

func say(s):
	lines.append(s)
	menu_ui.toast=4.
	if lines.size()>5: lines.pop_front()
	logbox.text="\n".join(lines)

func save():
	data.kite=folk[1].xp
	data.pip=folk[3].xp
	if not ledger.blocked and not ledger.write(savepath,belt.snapshot()): say(ledger.message)
	autosave=0.

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and folk.size()==4:
		if data.away_enabled: data.away_since=int(Time.get_unix_time_from_system())
		save()

func interact():
	if belt.pickup(): return
	if branch.id>=0:
		if hero.position.z>4: branch.leave()
		elif hero.position.distance_to(branch.HALL+Vector3.FORWARD*3)<3.11: card.open(branch.id)
		return
	if mine.inside:
		if hero.position.z>14: mine.visit(false)
		return
	if hero.position.distance_to(mine.GATE)<4:
		mine.visit(true)
		return
	if cabin.inside():
		cabin.interact()
		return
	var hall=towns.at_door()
	if hall>=0:
		towns.enter(hall)
		return
	var index=cabin.nearby()
	if index>=0:
		cabin.enter(index)
		return
	if target==null or choir.wave: return
	if target in card.desks:
		branch.enter(target.index)
		return
	if target in towns.counters:
		towns.open(target.index)
		return
	if target in estates.objects:
		estates.use(target)
		return
	if target in trades.objects:
		trades.use(target)
		return
	if target in folk: social.jobs[target.id].pause=maxf(6.,social.jobs[target.id].pause)
	if target in roads.posts:
		roads.tick(0.)
		menu_ui.key(KEY_TAB)
		return
	if target in frontier.shrines:
		frontier.attune(target)
		return
	if target==domains.entrance:
		domains.enter()
		return
	if target==choir.gate:
		choir.enter()
		return
	if target==folk[0]:
		if data.quest==0:
			data.quest=1
			say("Mira   “The Crown stole our bell’s voice. Bring two sky ores”")
			say("“and two monster cores. I’ll teach you to forge a sound.”")
		elif data.quest==1 and data.ore>=2 and data.cores>=2:
			data.quest=2
			data.ore-=2
			data.cores-=2
			say("Mira   “You heard the pitch before I did. Take my seal.”")
			say("Hidden class   Bellsmith   •   Damage up   •   Q resonates")
		elif data.clears: say("Mira   “Your %d Choir victories have become a tavern song.”"%data.clears)
		elif data.won: say("Mira   “Press E beneath the red gate. Follow the bells.”")
		elif data.quest==2: say("Mira   “Follow the road through the red gate, Bellsmith.”")
		else: say("Mira   “Blue seams at Copperlight. Slimes north of town.”")
	elif target==folk[2]:
		hp=100
		say("Jun   “Drink up. Next time, dodge when they turn red.”   + Full HP")
	else:
		say(target.title+"   /   "+social.objective(target.id))
		if target==folk[1] and data.shared: say("Kite   “Remember when we toppled the Crown?”")
	save()

func _input(e):
	if menu_ui.g and menu_ui.pointer(e): return
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_MIDDLE:
		menu_ui.key(KEY_ESCAPE)
		return
	if menu_ui.guide>=0:
		if e is InputEventKey and e.pressed: menu_ui.guide_key(e.keycode)
		return
	if talents.visible:
		if e is InputEventKey and e.pressed and not e.echo: talents.handle(e.keycode)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if mirror.opened():
			mirror.handle(e)
			return
		if card.opened():
			card.handle(e.keycode)
			return
		if towns.opened():
			towns.handle(e.keycode)
			return
		if estates.opened():
			estates.handle(e.keycode)
			return
		if trades.opened():
			trades.handle(e.keycode)
			return
		if atlas.visible:
			if e.keycode in [KEY_ESCAPE,KEY_TAB]:
				atlas.hide()
				Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
			elif KEY_0<=e.keycode and e.keycode<=KEY_8:
				atlas.travel(e.keycode-KEY_1)
			return
		if e.keycode==KEY_M:
			data.muted=not data.muted
			say("Sound off" if data.muted else "Sound on")
			save()
		if journal.get_parent().visible:
			if e.keycode in [KEY_ESCAPE,KEY_J,KEY_N]:
				roster=false
				journal.get_parent().hide()
				Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
			elif roster:
				if KEY_5<=e.keycode and e.keycode<=KEY_8:
					social.request_meeting(e.keycode-KEY_5)
					journal.text=social.summary()
				if KEY_0<=e.keycode and e.keycode<=KEY_4:
					social.select(e.keycode-KEY_1)
					journal.text=social.summary()
			elif e.keycode in [KEY_1,KEY_2,KEY_3,KEY_4]:
				var prior=data.orders
				notice=ledger.craft(data,e.keycode)
				if data.orders>prior: talents.fire("lantern")
				light_road()
				journal.text=ledger.journal(data,notice)
				tone(660)
				save()
			return
		if e.keycode==KEY_I:
			menu_ui.pack=not menu_ui.pack
			menu_ui.edit_slot=belt.slot
			paused=menu_ui.pack
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
			return
		if e.keycode==KEY_ESCAPE:
			menu_ui.pack=false
			paused=not paused
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
		if paused: return
		if KEY_0<=e.keycode and e.keycode<=KEY_9:
			belt.select(posmod(e.keycode-KEY_1,10))
			return
		if e.keycode==KEY_X:
			belt.toss(e.shift_pressed)
			return
		if e.keycode==KEY_T:
			talents.show()
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
			talents.queue_redraw()
			return
		if e.keycode==KEY_F1:
			menu_ui.tutorial()
			return
		if branch.id>=0 and e.keycode==KEY_R:
			branch.leave()
			return
		if branch.id>=0 and e.keycode in [KEY_L,KEY_P,KEY_TAB,KEY_SPACE,KEY_Q]: return
		if mine.inside and e.keycode==KEY_R:
			mine.visit(false)
			return
		if mine.inside and e.keycode in [KEY_TAB,KEY_P,KEY_L,KEY_Q]: return
		if e.keycode==KEY_K:
			card.open()
			return
		if e.keycode==KEY_C:
			mirror.open()
			return
		if e.keycode==KEY_L:
			towns.open(towns.local if towns.local>=0 else towns.current)
			return
		if e.keycode==KEY_P:
			estates.open()
			return
		if e.keycode==KEY_B:
			trades.open(0)
			return
		if cabin.inside() and e.keycode==KEY_R:
			cabin.leave()
			return
		if e.keycode==KEY_TAB and not choir.wave and not cabin.inside():
			atlas.note=""
			atlas.show()
			atlas.queue_redraw()
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
			return
		if e.keycode==KEY_F and not choir.wave:
			var nearest=3.4
			var id=-1
			for person in folk:
				var dist=person.a.position.distance_to(hero.position)
				if dist<nearest and not social.active(person.id):
					nearest=dist
					id=person.id
			if id>=0: social.talk(id)
			else: say("Stand near a person. Tab shows their position.")
		if e.keycode==KEY_N:
			roster=true
			social.feedback=""
			journal.text=social.summary()
			journal.get_parent().show()
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
			return
		if e.keycode==KEY_J:
			data.kite=folk[1].xp
			data.pip=folk[3].xp
			journal.text=ledger.journal(data,"")
			journal.get_parent().show()
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
			return
		if e.keycode==KEY_G and not choir.wave:
			social.call_next()
			if hero.position.length()>28: say("Change companions back in Bellflower.")
		if e.keycode==KEY_R and choir.wave:
			choir.leave()
			return
		if e.keycode==KEY_H and data.flasks>0 and hp<100 and heal_cd<=0:
			hp=minf(hp+45+5*social.perk(2,"a"),100)
			data.flasks-=1
			talents.fire("flask")
			heal_cd=6.
			tone(550)
			save()
		if e.keycode==KEY_V:
			fp=not fp
			trail.clear()
		if e.keycode==KEY_E: interact()
		if cabin.inside(): return
		if e.keycode==KEY_SPACE and dash<=0 and cd<=.12:
			cd=0.
			buffered=false
			dash=1.1
			dodge=direction()
			if dodge==Vector3.ZERO: dodge=-hero.basis.z
			roll_yaw=atan2(-dodge.x,-dodge.z)
		if e.keycode==KEY_Q and belt.active()=="sword" and belt.timer<=0 and burst<=0 and cd<=0 and dash<=1.1-ROLL:
			begin_cut(true)
	if paused or journal.get_parent().visible or atlas.visible or trades.opened() or estates.opened() or towns.opened() or card.opened() or mirror.opened(): return
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		belt.cycle(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
		return
	if e is InputEventMouseMotion:
		yaw-=e.relative.x*.003
		pitch=clamp(pitch-e.relative.y*.003,-1.15,.65)
	if branch.id<0 and not cabin.inside() and e is InputEventMouseButton and e.pressed and e.button_index==1 and dash<=1.1-ROLL:
		if cd<=0: belt.use()
		elif cd<.24 and belt.active() in ["pick","sword"]: buffered=true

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
	if belt.timer>0: return
	if mine.inside and belt.active()=="pick":
		mine.mine()
		return
	if belt.active()!="sword" or mine.inside or roads.safe(hero.position): return
	var radius=5 if skill else 3
	if skill: ring(hero.position,radius,"ffe883")
	tone(330 if skill else 155)
	var damage=2*data.swordcraft+(33 if data.quest==2 else 19)+5*data.blade+7*data.prism
	damage+=8*int(trades.bonus(2))+12*int(trades.bonus(4))
	damage+=5*int(talents.up("power"))
	var targets=0
	if skill: damage*=2
	if not choir.wave: trades.hunt(radius,skill,damage)
	for m in (choir.foes if choir.wave else mobs):
		var v=m.a.position-hero.position
		if m.a.visible and v.length()<radius and (skill or v.normalized().dot(-hero.basis.z)>.12):
			m.marked=true
			targets+=1
			var extra=talents.fire("pulse" if skill else ["first","second","third"][maxi(0,combo)])
			if m.boss or m.get("elite",false) or m.has("king") or m.get("count",false): extra+=talents.fire("boss_hit")
			hit(m,damage+extra,null)
	if targets>=2: talents.fire("multi")

func hit(m,dmg,who):
	m.hp-=dmg
	m.rig.wound=.29
	if hero.position.distance_to(m.a.position)<12:
		var label=tag(self,str(dmg),0)
		label.global_position=m.a.position+U*(2.8 if m.boss or m.get("elite",false) else 1.28)
		label.modulate=Color("ffda66" if who==null else "affff2")
		var float_up=create_tween()
		float_up.tween_property(label,"position",label.position+U*1.2+Vector3.RIGHT*.38,.52)
		float_up.tween_callback(label.queue_free)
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
		if who.id==1 and not social.active(1) and m.get("region",-1)==7 and social.val(1,"stage")==1:
			social.put(1,"practice",1)
	if m.has("king") or m.marked or (who!=null and social.active(who.id)) or hero.position.distance_to(m.a.position)<5:
		data.kills+=1
		talents.fire("kill")
		if m.has("region"): talents.fire("region")
		if m.has("elite"): talents.fire("choir")
		if data.hour<6 or data.hour>=18: talents.fire("night")
		if not data.active: talents.fire("solo")
		elif folk[data.active-1].a.position.distance_to(m.a.position)<9: talents.fire("party")
		card.record("kill")
		towns.loot(m)
		data.cores+=1
		data.gold+=5+social.perk(3,"a")
		if data.party and folk[1].a.position.distance_to(m.a.position)<9:
			data.bond+=1
			if data.bond==5: say("Kite   “We fight as one now.”   +5 companion damage")
		say("Party   +1 core   +%d gold"%(5+social.perk(3,"a")))
		tone(494)
		domains.credit(m)
		if m.boss:
			data.won=true
			data.shared=data.party and folk[1].a.position.distance_to(m.a.position)<9
			choir.gate.a.show()
			say("[World]   The Crown fell! Bellflower rings again.")
		save()

func walk(a,dir,speed,dt):
	if dir.length()>.1:
		a.position+=dir.normalized()*dt*speed
		a.rotation.y=atan2(-dir.x,-dir.z)

func tick_folk(f,dt):
	if towns.attendance.has(f.id):
		towns.animate(f,dt)
		return
	var a=f.a
	f.cool-=dt
	if f.pending!=null and f.cool<=.79:
		var victim=f.pending
		f.pending=null
		if victim.a.visible and victim.a.position.distance_to(a.position)<2.5:
			hit(victim,12+(5 if f==folk[1] and data.bond>=5 else 0)+social.val(f.id,"b")*4+mini(8,social.level(f.id)),f)
	var joined=social.active(f.id)
	var dest=hero.position+hero.basis.x*1.6 if joined else social.target(f.id,dt)
	var prey=null
	if joined and f.id==2:
		social.support-=dt
		if social.support<=0 and hp<=75 and a.position.distance_to(hero.position)<7:
			hp=minf(100,hp+12+social.perk(2,"b")*5+6*int(data.lantern_choice==2))
			social.support=14.
			ring(a.position,2.,"80ffaf")
			say("Jun   /   Field medicine")
	if f.id in [1,3] and (joined or (social.val(f.id,"stage")==1 and not social.jobs[f.id].meet and social.jobs[f.id].pause<=0)):
		var best=8.
		for m in (choir.foes if choir.wave and joined else mobs):
			var d=m.a.position.distance_to(a.position)
			if m.a.visible and d<best and (joined or m.get("region",-1)==social.SITES[f.id][social.val(f.id,"route")]) and (not m.boss or joined) and (not joined or m.a.position.distance_to(hero.position)<7):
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
	if joined:
		var hazard=domains.warning if domains.castle else (choir.warning if choir.wave else domains.seal)
		if hazard.is_visible_in_tree() and a.position.distance_to(hazard.global_position)<5.:
			var away=a.position-hazard.global_position
			away.y=0
			if away.length()<.1: away=Vector3.RIGHT
			dest=hazard.global_position+away.normalized()*5.6
			dest.y=0
			f.pending=null
		elif hp<25 and f.id in [1,3] and prey!=null and a.position.distance_to(hero.position)>3:
			dest=hero.position+hero.basis.x
			f.pending=null
		if choir.wave: dest=choir.CENTER+(dest-choir.CENTER).limit_length(13.7)
	f.label.text=f.title+("   ◆" if joined else "")
	if a.position.distance_to(hero.position)<2.2 and prey==null:
		var v=hero.position-a.position
		a.rotation.y=atan2(-v.x,-v.z)
		if not joined and social.jobs[f.id].pause>0: dest=a.position
	walk(a,dest-a.position,6.2 if joined else 4.4+.34*social.val(f.id,"a"),dt)

	a.pose(dt,dest.distance_to(a.position)>.1,0.,0,(1.-f.cool)/.46 if f.cool>.54 else -1.)

func attach_beast(m,kind,boss):
	var rig=preload("res://bestiary.gd").new()
	m.a.add_child(rig)
	rig.build(self,kind,frontier.COLORS[m.region] if m.has("region") else "37c8bb",boss)
	m.rig=rig
	m.label.position.y=[1.6,2.8,2.55,2.58][kind]

func tick_enemy(m,dt):
	var a=m.a
	if m.boss and (data.quest<2 or data.won):
		a.hide()
		return
	if not a.visible:
		if m.has("invasion") or m.has("king"): return
		m.resp-=dt
		if m.resp>0: return
		a.show()
		a.position=m.home
		m.hp=m.max
		m.marked=false
		m.cool=1.
	var v=hero.position-a.position
	var reach=3.6 if m.boss or m.has("king") else [1.85,2.45,2.15,2.1][m.rig.kind]
	if roads.safe(a.position):
		a.position=m.home
		m.cool=1.
		return
	var alert=v.length()<9 and not roads.safe(hero.position) and hero.position.distance_to(m.home)<17
	var goal=m.home
	if m.has("invasion") and roads.raid>=0:
		goal=roads.centers[roads.raid]+Vector3(m.home.x-roads.centers[roads.raid].x,0,-2)
		alert=roads.area(hero.position)==roads.raid and v.length()<23
	var wind=alert and m.cool<.52
	var dest=hero.position if alert else goal
	if not wind and (not alert or v.length()>reach*.7):
		if a.position!=dest:
			var next=a.position.move_toward(dest,dt*(3.5 if m.boss else [2.4,1.95,4.25,3.3][m.rig.kind]))
			a.position=m.home if roads.safe(next) else next
	var facing=v if alert else dest-a.position
	if facing.length_squared()>.0001: a.rotation.y=atan2(-facing.x,-facing.z)
	a.scale=Vector3.ONE*(2.15 if m.has("king") else (1.62 if m.boss else 1.))
	if v.length()<36: m.rig.pose(dt,not wind and a.position.distance_to(dest)>.1 and (not alert or v.length()>reach*.7),m.cool)
	m.label.visible=v.length()<10
	m.label.text=("Dew Regent" if m.has("king") else ("Hollow Crown" if m.boss else m.rig.SPECIES[m.rig.kind]))+"   "+str(m.hp)
	m.label.modulate=Color.RED if wind else Color.WHITE
	if alert and (v.length()<reach or m.cool<.52):
		m.cool-=dt
		if m.cool<=0:
			ring(a.position,reach,"ff525c")
			m.rig.swing=.32
			m.cool=1.55
			if alert and v.length()<reach:
				var before=hp
				hurt(26 if m.boss else [10,18,12,15][m.rig.kind])
				if m.rig.kind==3 and hp<before: m.hp=mini(m.max,m.hp+4)

func hurt(amount):
	if .69<=dash and dash<=1.04:
		talents.fire("dodge")
		return
	hp-=maxi(1,amount-talents.reduce()-data.warding-2*data.coat-3*data.guard-4*int(trades.bonus(3))-social.perk(0,"b"))
	if hp>0:
		talents.fire("hurt")
		if hp<=25: talents.fire("low")
	tone(97)
	if hp<=0:
		if choir.wave: choir.leave()
		hero.position=Vector3(0,0,17)
		hp=100
		say("Jun   “You’re back. I saved your pack.”")

func time_of_day(dt):
	var old_hour=int(data.hour)
	data.hour=fmod(data.hour+dt/estates.HOUR,24.)
	if old_hour!=int(data.hour):
		if int(data.hour)==18: say("[Vale]   Lantern hour. Check the roster for returning adventurers.")
		if int(data.hour)==6: say("[Vale]   Dawn broke. Mira’s shift begins.")
	var light=clampf(.5+.88*cos((data.hour-12)*PI/12.),0.,1.)
	if choir.wave: light=.07
	daylight.light_energy=.22+.85*light
	sky_env.ambient_light_energy=.37+.18*light
	sky_env.ambient_light_color=Color("b6bdf5").lerp(Color("ffeaff"),light)
	sky_env.sky.sky_material.sky_top_color=Color("151537").lerp(Color("4385d9"),light)
	sky_env.sky.sky_material.sky_horizon_color=Color("4c4274").lerp(Color("ffeacc"),light)
	sky_env.fog_light_color=Color("534678").lerp(Color("ffebdc"),light)
	autosave+=dt
	if autosave>=30: save()

func _process(dt):
	if menu_ui.guide>=0: return
	if talents.visible: return
	if mirror.opened():
		mirror.animate(dt)
		return
	mirror.sync()
	if trades.opened():
		trades.animate_meter(dt)
		return
	if journal.get_parent().visible or atlas.visible or estates.opened() or towns.opened() or card.opened() or mirror.opened(): return
	if paused:
		hint.text="Paused   /   Esc to resume"
		return
	dt=min(dt,.05)
	t+=dt
	talents.tick(dt)
	mine.tick(dt)
	roads.tick(dt)
	time_of_day(dt)
	frontier.tick(dt)
	trades.tick(dt)
	estates.tick(dt)
	radar.queue_redraw()
	heal_cd-=dt
	cd-=dt
	burst-=dt
	dash-=dt
	var roll=clamp((1.1-dash)/ROLL,0.,1.) if dash>1.1-ROLL else 0.
	var dir=dodge if roll>0 else direction()
	walk(hero,dir,3.6+5.6*sin(PI*roll) if roll>0 else (2.7 if cd>0 else (9.4 if Input.is_key_pressed(KEY_SHIFT) else 5.2)+int(talents.up("haste"))+.7*data.boots+.28*social.perk(1,"a")),dt)
	hero.rotation.y=lerp_angle(yaw,roll_yaw,smoothstep(0.,.15,roll)*(1.-smoothstep(.83,1.,roll)))
	if cabin.inside():
		cabin.limit_move()
		cabin.tick(dt)
	elif branch.id>=0: hero.position=branch.clamp_p(hero.position)
	elif mine.inside: hero.position=mine.clamp_p(hero.position)
	elif choir.wave: hero.position=choir.CENTER+(hero.position-choir.CENTER).limit_length(13.7)
	else:
		hero.position=hero.position.limit_length(474)
		var local=hero.position-domains.GATE
		if absf(local.x)<11 and local.z<0 and local.z>-15:
			var edge=minf(11-absf(local.x),minf(-local.z,local.z+15))
			if edge==11-absf(local.x): local.x=signf(local.x)*11
			else: local.z=0 if local.z>-7.5 else -15
			hero.position=domains.GATE+local
	for h in walls:
		var v=hero.position-h.position
		if abs(v.x)<3 and abs(v.z)<3.5:
			if 3-abs(v.x)<3.5-abs(v.z): hero.position.x=h.position.x+sign(v.x)*3
			else: hero.position.z=h.position.z+sign(v.z)*3.5
	cam.rotation=Vector3(pitch,yaw,0)
	cam.position=hero.position+U*(1.63*hero.scale.y-(.41 if fp else .12)*sin(PI*roll))
	if not fp:
		for i in 22:
			var next=cam.position+cam.basis.z*.21
			var blocked=(domains.castle and (abs(next.x-choir.CENTER.x)>14.6 or abs(next.z)>14.6)) or (branch.id>=0 and (absf(next.x-branch.HALL.x)>6.35 or absf(next.z)>7.4)) or (mine.inside and (mine.clamp_p(next)!=next or next.y>4.5)) or next.y<.28 or (cabin.inside() and cabin.blocked(next))
			for h in walls:
				if abs(next.x-h.position.x)<3.1 and abs(next.z-h.position.z)<3.6: blocked=true
			if blocked: break
			cam.position=next
	hero.visible=cam.position.distance_to(hero.position+U*1.63)>.7
	hand.visible=not hero.visible
	animate_player(dt,dir,roll)
	belt.animate(dt)
	story.tick(dt)
	domains.field_tick(dt)
	if choir.wave: choir.tick(dt)
	else:
		for m in mobs: tick_enemy(m,dt)
	for f in folk: tick_folk(f,dt)
	target=null
	var dist=3.1
	towns.tick()
	for f in card.desks+towns.counters+estates.objects+frontier.shrines+roads.posts+trades.objects+folk:
		var d=f.a.global_position.distance_to(hero.position)
		if f.a.visible and d<dist and (not f in folk or target==null or (target in folk and not social.active(f.id))):
			dist=d
			target=f
	if data.won and not choir.wave and hero.position.distance_to(choir.gate.a.position)<3.3: target=choir.gate
	if hero.position.distance_to(domains.GATE)<3.5: target=domains.entrance
	if choir.wave: target=null
	var task=["Find Mira by the road","Copperlight ore and slime cores","Defeat the Crown beyond the red gate"][int(data.quest)]
	if data.won: task="E at the red gate   •   Choir clears  %d"%data.clears
	if choir.wave: task="Sunken Choir   •   Wave %d / 3    R   Retreat"%choir.wave
	if domains.castle: task=domains.ROOMS[choir.wave-1]+"   •   R   Retreat"
	elif choir.wave and choir.warning.visible: task="MOVE   /   Leave the violet circle!"
	status.text="%02d:%02d    •    B  Trades    •    %dg   /   H  Flask ×%d\nTab  Map    •    N  Roster    •    F  Befriend\n%s    /    %s"%[int(data.hour),int(data.hour*60)%60,data.gold,data.flasks,("Choir" if choir.wave else (frontier.NAMES[frontier.region] if frontier.region>=0 else "Bellflower Vale")),social.NAMES[data.active-1] if data.active else "Solo"]
	if ledger.blocked: status.text="SAVING DISABLED\n"+ledger.message+"\nCheck vale1.json before playing."
	hud.text="BELLFLOWER     /     %s     •     HP %d\n%s\nSky ore   %d     /     Cores   %d     /     Kills   %d"%["Bellsmith" if data.quest==2 else "Wanderer",hp,task,data.ore,data.cores,data.kills]
	hint.text="%s\nWASD   Move      V   Camera      Esc   Pause\nClick   Combo      Q   Pulse %.1f      Space   Dodge"%["E    "+target.title if target!=null else "K   Card    •    C   Looks    •    L   Trade    •    P   Land",max(0.,burst)]
	if data.assignment and not choir.wave:
		hud.text=hud.text.get_slice("\n",0)+"\n"+task+"\nK   "+card.summary().get_slice("   •   ",0)
	if towns.tracking>=0 and not cabin.inside() and not choir.wave:
		var v=towns.counters[towns.tracking].a.position-hero.position
		var compass=frontier.DIR[posmod(roundi(atan2(v.x,-v.z)*4/PI),8)]
		hud.text=hud.text.get_slice("\n",0)+"\n"+task+"\n"+towns.NAMES[towns.tracking]+" exchange   /   "+compass+" %dm"%roundi(v.length())
	if towns.council>=0:
		var hall=towns.council
		hint.text=towns.prompt()+"\nR   Exit    /    N   Guild roster"
		hud.text="%s   /   Tier %d\n%d members present\nGuild stores    %d %s"%[towns.HALLS[hall],estates.val(hall,"hall"),towns.attendance.size(),estates.val(hall,"stores"),towns.REWARDS[hall]]
	elif towns.at_door()>=0:
		hint.text="E   Enter guild hall"
	elif cabin.inside():
		hint.text=cabin.prompt()+"\nR   Exit     /     P   Land office     /     V   Camera"
		hud.text=estates.LOTS[cabin.lot]+"   /   Tier %d cottage\nTenant   %s      •      Rent %dg per minute\nRequests completed    %d / 3"%[cabin.tier,cabin.NAMES[cabin.lot],estates.rent_rate(cabin.lot),estates.val(cabin.lot,"favor")]
	elif cabin.nearby()>=0:
		hint.text="E   Enter cottage     /     Visit your tenant"
	if "--test" in OS.get_cmdline_user_args() and not has_meta("tested"):
		set_meta("tested",true)
		check_game()

func check_game():
	belt.assign(0,"sword")
	belt.assign(6,"pick")
	belt.timer=0.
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
	mine.visit(true)
	belt.timer=0.
	for i in 2:
		hero.position=mine.CENTER+Vector3(2,0,12-i*6)
		hero.rotation.y=-PI/2
		for j in 3: strike(false)
	assert(data.ore==2)
	mine.visit(false)
	belt.timer=0.
	hero.rotation.y=0
	for i in 2:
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
	assert(data.active==0)
	social.select(1)
	assert(not data.party)
	social.talk(1)
	social.talk(1)
	assert(not social.member(1))
	frontier.attune(frontier.shrines[0])
	data.ore+=1
	data.cores+=1
	social.talk(1)
	assert(not social.member(1))
	social.talk(1)
	assert(social.member(1) and not data.party)
	hero.position=Vector3(0,0,17)
	social.select(1)
	assert(data.party)
	var boss=mobs[6]
	hero.position=boss.home+Vector3.BACK
	tick_enemy(boss,.016)
	for j in 5: strike(true)
	assert(data.won)
	assert(JSON.parse_string(FileAccess.get_file_as_string(savepath)).won)
	for i in 1200:
		for f in folk: tick_folk(f,.03)
		for m in mobs: tick_enemy(m,.03)
	test_expansion()
	test_world()
	test_trades()
	test_estates()
	test_contracts()
	test_settlements()
	test_card()
	test_talents()
	print("PASS roll, combo timing, quest, party, camera, combat, save, simulation")
	get_tree().quit()

func light_road():
	while lanterns<mini(12,data.orders):
		var s=1 if lanterns%2 else -1
		var post=group(self,Vector3(2.72*s,0,22-7*int(lanterns/2.)))
		part(post,U*1.35,Vector3(.106,2.7,.106),"472a42",3)
		part(post,U*2.65,Vector3(.75,.09,.11),"472a42")
		var lamp=part(post,Vector3(-.28*s,2.25,0),Vector3(.38,.56,.38),"ffbd61",3)
		lamp.mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		var glow=OmniLight3D.new()
		post.add_child(glow)
		glow.position=lamp.position
		glow.light_color=Color("ff9b43")
		glow.omni_range=4.6
		glow.light_energy=1.55
		lanterns+=1

func test_expansion():
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=KEY_J
	_input(e)
	assert(journal.get_parent().visible)
	data.ore=4
	data.cores=4
	data.gold=24
	e.keycode=KEY_4
	_input(e)
	assert(lanterns==1 and data.gold==37 and data.ore==2)
	e.keycode=KEY_1
	_input(e)
	assert(data.blade==1 and data.gold==33 and data.ore==1)
	_input(e)
	assert(data.blade==1 and data.gold==33)
	e.keycode=KEY_2
	_input(e)
	assert(data.coat==1 and data.gold==29)
	e.keycode=KEY_J
	_input(e)
	dash=0.
	hp=100
	hurt(13)
	assert(hp==89)
	e.keycode=KEY_H
	_input(e)
	assert(hp==100 and data.flasks==1)
	target=choir.gate
	interact()
	assert(choir.wave==1 and hero.position.distance_to(choir.CENTER)<12)
	var opponent=choir.foes[0]
	hero.position=opponent.a.position+Vector3.BACK
	strike(false)
	assert(opponent.hp==57)
	for room in [1,2,3]:
		assert(choir.wave==room)
		if room==3:
			choir.countdown=1.36
			choir.tick(.03)
			assert(choir.warning.visible)
			hero.position=choir.CENTER+Vector3.BACK*10
			choir.countdown=.01
			choir.tick(.03)
			assert(hp==100)
		for foe in choir.foes:
			if foe.a.visible:
				hero.position=foe.a.position+Vector3.BACK
				folk[1].a.position=hero.position
				for j in 12:
					if foe.a.visible: strike(true)
		choir.tick(.03)
		if room<3: choir.tick(1.7)
	assert(data.clears==1 and choir.wave==0 and data.bond>=5)
	choir.enter()
	hurt(999)
	assert(hp==100 and not choir.wave and data.clears==1)
	save()
	var restored=data.duplicate()
	restored.bond=0
	restored.clears=0
	assert(ledger.load_into(savepath,restored))
	assert(restored.bond==data.bond and restored.clears==1 and restored.pip==folk[3].xp)
	var path="user://migration-test.json"
	var old={"quest":1,"party":false,"won":false,"kills":2,"ore":1,"cores":2}
	for victory in [false,true]:
		old.won=victory
		old.quest=2 if victory else 1
		var writer=FileAccess.open(path,FileAccess.WRITE)
		writer.store_string(JSON.stringify(old))
		writer.close()
		var check=preload("res://ledger.gd").new()
		var copy={}
		assert(check.load_into(path,copy))
		assert(copy.won==victory and copy.ore==1 and copy.flasks==2)
		assert(FileAccess.file_exists(path+".v02.bak"))
		assert(check.write(path,copy))
		for i in 2: assert(check.load_into(path,copy))
	var bad=FileAccess.open(path,FileAccess.WRITE)
	bad.store_string("{")
	bad.close()
	var broken=preload("res://ledger.gd").new()
	assert(not broken.load_into(path,{}))
	assert(not broken.write(path,data) and FileAccess.get_file_as_string(path)=="{")
	print("PASS guild, orders, upgrades, healing, dungeon, NPC progress, migration and save protection")

func test_world():
	hero.position=Vector3(0,0,17)
	social.select(-1)
	assert(not data.party and data.active==0)
	for i in 8:
		var site=frontier.shrines[i]
		var before=data.gold
		frontier.attune(site)
		var once=data.gold
		frontier.attune(site)
		assert(once==data.gold and once>=before)
		atlas.travel(i)
		assert(hero.position.distance_to(frontier.location(i))<3)
	atlas.travel(-1)
	assert(data.visited==255)
	for i in [0,2,3]:
		social.select(i)
		assert(data.active==0)
		social.talk(i)
		frontier.attune(frontier.shrines[social.SITES[i][0]])
		data.ore+=1
		data.cores+=1
		social.talk(i)
		assert(not social.member(i))
		social.talk(i)
		social.select(i)
		assert(social.active(i))
		social.select(-1)
	for f in folk:
		f.a.position=f.home
		social.jobs[f.id].pause=0.
	for step in 7200:
		data.hour=fmod(data.hour+.1/estates.HOUR,24.)
		for f in folk: tick_folk(f,.1)
		for enemy in mobs: tick_enemy(enemy,.1)
	for i in 4:
		if social.val(i,"quests")<2: print("Unfinished job ",i," ",social.activity(i)," ",folk[i].a.position," ",data.hour)
		assert(social.val(i,"quests")>=2 and social.level(i)>=3)
		assert(social.val(i,"a")>=1 and social.val(i,"b")>=1)
	social.request_meeting(2)
	for step in 1600:
		tick_folk(folk[2],.1)
		if not social.jobs[2].meet: break
	assert(folk[2].a.position.distance_to(folk[2].home)<1.)
	save()
	var reloaded={}
	assert(ledger.load_into(savepath,reloaded))
	assert(reloaded.visited==255 and reloaded.npc2_friend==4 and reloaded.npc2_b>0)
	var path="user://v03-migration-test.json"
	var old={"schema":1,"party":true,"bond":9,"quest":2,"won":true,"ore":4,"cores":2,"kills":9}
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	var migrated={}
	assert(ledger.load_into(path,migrated))
	assert(not migrated.party and migrated.active==0 and migrated.npc1_friend==0 and migrated.bond==9)
	assert(FileAccess.file_exists(path+".v03.bak"))
	print("PASS world travel, friendship gates, independent contracts, both branches, meetings, legacy party migration")

func test_trades():
	assert(trades.objects.all(func(obj): return obj.get("key","")!="iron"))
	data.iron=0
	hero.position=mine.GATE+Vector3.BACK*2
	interact()
	assert(mine.inside and mine.hand_pick.visible)
	belt.animate(.5)
	hero.position=mine.CENTER+Vector3(-2,0,12)
	hero.rotation.y=PI/2
	for j in 3: strike(false)
	assert(data.iron==1 and not mine.veins[0].a.visible)
	strike(false)
	assert(data.iron==1)
	mine.tick(76.)
	assert(mine.veins[0].a.visible)
	for j in 3: strike(false)
	mine.visit(false)
	belt.animate(1.)
	data.coal=1
	data.ingot=0
	hero.position=Vector3.ZERO
	trades.craft(1,0)
	assert(data.iron==2 and data.ingot==0)
	for i in 5:
		trades.open(i)
		assert(trades.book.get_combined_minimum_size().x<=trades.book.size.x)
		assert(trades.book.get_combined_minimum_size().y<=trades.book.size.y)
	trades.close()
	hero.position=trades.stations[0].a.position
	target=trades.stations[0]
	interact()
	assert(trades.page==1)
	trades.handle(KEY_8)
	trades.handle(KEY_ESCAPE)
	assert(data.iron==2 and data.coal==1)
	trades.handle(KEY_8)
	trades.animate_meter(.5/1.14)
	trades.handle(KEY_SPACE)
	assert(data.iron==0 and data.coal==0 and data.ingot==2)
	data.wood=4
	trades.handle(KEY_3)
	assert(trades.busy>0 and data.pick==0)
	trades.animate_meter(4.)
	trades.handle(KEY_3)
	assert(data.pick==1 and data.ingot==0 and data.wood==2 and trades.amount("iron")==2)
	data.iron=2
	data.coal=1
	trades.handle(KEY_8)
	trades.handle(KEY_SPACE)
	assert(data.ingot==1)
	trades.close()
	var hare=trades.animals.back()
	hero.position=hare.a.position+Vector3.BACK
	hero.rotation.y=0
	data.meat=0
	strike(false)
	assert(not hare.a.visible and data.meat==1 and data.hide==1)
	trades.tick(49.)
	assert(hare.a.visible and hare.hp==hare.life)
	hero.position=trades.stations[1].a.position
	trades.open(2)
	trades.handle(KEY_2)
	trades.animate_meter(4.)
	assert(data.skewer==1 and data.meat==0)
	trades.handle(KEY_RIGHT)
	hp=45
	trades.handle(KEY_2)
	assert(data.skewer==0 and trades.bonus(2) and hp==65)
	trades.close()
	var restored={}
	assert(ledger.load_into(savepath,restored))
	assert(restored.pick==1 and restored.remaining>0 and restored.buff==2)
	trades.tick(200.)
	assert(not trades.bonus(2))
	data.ingot=2
	data.deliveries=0
	var gold=data.gold
	trades.order()
	assert(data.deliveries==1 and data.gold==gold+26 and data.ingot==0)
	for key in trades.SUPPLIES+trades.GAME:
		trades.set_track(key)
		assert(trades.nearest()!=null)
	print("PASS gathering, regrowth, smithy, timed strikes, hunting, cooking, effects, orders, tracking and save reload")

func test_estates():
	var land=estates
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=KEY_P
	_input(e)
	assert(land.opened())
	data.gold=0
	land.handle(KEY_1)
	land.handle(KEY_ENTER)
	assert(not land.val(0,"owned"))
	data.gold=2000
	data.wood=60
	data.ingot=20
	land.handle(KEY_1)
	land.handle(KEY_ESCAPE)
	assert(data.gold==2000)
	land.handle(KEY_1)
	land.handle(KEY_ENTER)
	assert(land.val(0,"owned") and data.gold==1965 and data.seed_wheat==2)
	hero.position=roads.HOME
	land.handle(KEY_0)
	assert(not land.opened() and roads.nearest()==8 and hero.position.distance_to(roads.posts[1].a.position)<2)
	var bed=land.plots[0].beds[0]
	hero.position=bed.a.position
	target=bed
	interact()
	land.tick(12.)
	assert(land.val(0,"age0")==0 and data.seed_wheat==1)
	interact()
	land.tick(46.)
	assert(bed.phase==3)
	var wheat=data.wheat
	interact()
	assert(data.wheat==wheat+3 and data.farming==1)
	land.purchase(1,0,1)
	land.purchase(2,0,2)
	land.purchase(0,1,0)
	assert(data.wood==57 and land.busy(0)==0)
	var gold=data.gold
	land.purchase(1,1,0)
	land.purchase(0,2,2)
	assert(data.gold==gold and data.wood==57 and land.busy(2)<0)
	land.purchase(1,2,1)
	land.purchase(2,3,2)
	land.tick(.1)
	assert(land.workers[0].visible and land.workers[1].visible and land.workers[2].visible)
	land.tick(51.)
	assert(land.val(0,"house")==1 and land.count(1)==6 and land.val(2,"well")==1)
	land.tick(60.)
	assert(land.val(0,"rent")==3)
	land.open()
	gold=data.gold
	land.handle(KEY_9)
	land.handle(KEY_9)
	assert(data.gold==gold+4)
	land.handle(KEY_8)
	assert(land.val(0,"tile")==1)
	land.handle(KEY_TAB)
	land.handle(KEY_4)
	land.handle(KEY_5)
	assert(data.seed_cap==10)
	land.close()
	land.use(land.plots[2].beds[1])
	assert(land.val(2,"wet1")==1)
	land.purchase(2,2,1)
	land.tick(24.)
	land.purchase(2,5,2)
	land.tick(37.)
	assert(land.val(2,"glass")==1)
	land.tick(15.)
	assert(land.plots[2].beds[1].phase==3)
	land.use(land.plots[2].beds[1])
	land.purchase(2,4,1)
	land.tick(43.)
	land.current=2
	land.open()
	land.handle(KEY_TAB)
	gold=data.gold
	var caps=data.cap
	land.handle(KEY_6)
	assert(data.cap==caps-1 and data.gold==gold+6)
	land.close()
	land.purchase(0,1,0)
	land.tick(101.)
	land.purchase(0,1,2)
	land.tick(61.)
	assert(land.val(0,"house")==3)
	land.purchase(0,1,1)
	assert(land.val(0,"job")==0)
	land.tick(3600.)
	assert(land.val(0,"rent")==300)
	var restored={}
	save()
	assert(ledger.load_into(savepath,restored))
	assert(restored.lot0_house==3 and restored.lot2_glass==1 and restored.farming==2)
	print("PASS deeds, confirmations, paid crews, construction, rent, crops, irrigation, greenhouse, sales and save reload")

func test_contracts():
	for w in 3:
		var bill=estates.invoice(1,1,w)
		assert(bill.duration==[50,32,20][w])
		assert(bill.labor==[40,45,48][w])
		assert(bill.total==[72,77,80][w])
		assert(estates.invoice(1,5,w).labor>bill.labor)
	estates.current=1
	estates.open()
	estates.selected=1
	estates.handle(KEY_3)
	assert(estates.menu.get_combined_minimum_size().x<=estates.menu.size.x)
	var gold=data.gold
	estates.handle(KEY_ENTER)
	assert(data.gold==gold-77 and estates.val(1,"labor")==45)
	estates.close()
	estates.tick(8.)
	data.away_enabled=true
	data.away_since=100
	estates.resume_away(124)
	assert(estates.val(1,"house")==1 and data.gold==gold-77)
	estates.resume_away(300)
	assert(estates.val(1,"rent")==0)
	data.away_since=300
	estates.resume_away(9000)
	assert(estates.val(1,"rent")==48)
	hero.position=cabin.door(1)
	interact()
	assert(cabin.inside())
	hero.position=cabin.tenant.global_position+Vector3.BACK
	var wood=data.wood
	interact()
	assert(wood==data.wood)
	interact()
	assert(wood-1==data.wood and estates.rent_rate(1)==7)
	cabin.leave()
	assert(not cabin.inside() and hero.position.distance_to(cabin.door(1))<2)
	var restored={}
	assert(ledger.load_into(savepath,restored))
	assert(restored.lot1_favor==1 and restored.away_since==0)
	print("PASS hourly quotes, prepaid labor, capped away time, cottage entry and tenant requests")

func test_settlements():
	data.gold=3000
	data.wood=80
	data.ingot=50
	for i in 4: social.put(i,"friend",0)
	estates.purchase(3,6,0)
	assert(not estates.val(3,"job") and data.gold==3000)
	social.put(0,"friend",4)
	estates.current=3
	estates.selected=0
	estates.open()
	estates.handle(KEY_G)
	assert(estates.pending==6)
	assert(estates.menu.get_combined_minimum_size().y<=estates.menu.size.y)
	estates.handle(KEY_ENTER)
	estates.close()
	assert(estates.val(3,"job")==6 and not estates.val(3,"owned"))
	estates.tick(96.)
	assert(towns.halls[3]!=null and estates.val(3,"hall")==1)
	estates.purchase(3,6,1)
	assert(not estates.val(3,"job"))
	towns.credit(1)
	assert(estates.val(3,"stores")==0)
	towns.credit(0)
	assert(estates.val(3,"stores")==1)
	hero.position=towns.halls[3].position+Vector3.BACK*4
	var old=folk[0].a.position
	interact()
	assert(cabin.inside() and towns.attendance.size()==1 and towns.attendance.has(0))
	tick_folk(folk[0],.02)
	hero.position=towns.CENTER+Vector3.FORWARD*2.55
	var salt=data.salt
	interact()
	interact()
	assert(data.salt==salt+1 and estates.val(3,"stores")==0)
	cabin.leave()
	assert(not cabin.inside() and folk[0].a.position==old)
	social.put(1,"friend",4)
	estates.purchase(3,6,2)
	estates.tick(80.)
	assert(estates.val(3,"hall")==2)
	estates.purchase(3,0,1)
	estates.purchase(3,1,1)
	estates.tick(40.)
	assert(estates.val(3,"house")==1 and estates.val(3,"hall")==2)
	cabin.enter(3)
	assert(cabin.lot==3)
	cabin.leave()
	data.cores=6
	var gold=data.gold
	towns.open(0)
	towns.handle(KEY_1)
	towns.handle(KEY_ENTER)
	assert(data.cores==6 and data.gold==gold)
	towns.close()
	for i in 4:
		hero.position=towns.counters[i].a.position+Vector3.BACK*2
		towns.tick()
		towns.open(i)
		assert(towns.menu.get_combined_minimum_size().y<=towns.menu.size.y)
		towns.handle(KEY_5)
		towns.handle(KEY_ESCAPE)
		assert(data.gold==gold)
		towns.handle(KEY_1)
		towns.handle(KEY_ENTER)
		gold+=towns.RATES[i][0]+1
		assert(data.gold==gold)
		towns.close()
	assert(data.markets==15 and data.cores==2)
	data.shards=0
	data.sigils=0
	data.crests=0
	towns.loot(mobs[7])
	towns.loot(choir.foes.back())
	assert(data.shards==1 and data.sigils==1 and data.crests==1)
	save()
	var copy={}
	assert(ledger.load_into(savepath,copy))
	assert(copy.markets==15 and copy.lot3_hall==2 and copy.lot3_house==1 and copy.crests==1)
	print("PASS charter gates, hall upgrades, attendance, stores, fourth property, local sales, trophies and saves")

func test_card():
	assert(card.desks.size()==13)
	card.open()
	card.handle(KEY_1)
	assert(data.assignment==0)
	card.close()
	for i in 4: social.put(i,"friend",0)
	for i in 6:
		var counter=card.desks[i]
		hero.position=counter.a.position+Vector3.BACK*1.6
		target=counter
		interact()
		assert(branch.id==i and not card.opened())
		hero.position=branch.HALL+Vector3.FORWARD
		interact()
		assert(card.opened() and card.branch==i)
		card.handle(KEY_1+i)
		assert(data.assignment==i+1 and data.issuer==i)
		card.close()
		card.record(card.TYPES[(i+1)%6])
		assert(data.progress==0)
		for j in card.goal(i)+1: card.record(card.TYPES[i])
		assert(data.progress==card.goal(i))
		var gold=data.gold
		var reward=card.pay(i)
		card.open()
		card.handle(KEY_ENTER)
		assert(data.gold==gold)
		card.close()
		branch.leave()
		branch.enter(12)
		hero.position=branch.HALL+Vector3.FORWARD
		card.open(12)
		card.handle(KEY_ENTER)
		card.handle(KEY_ENTER)
		assert(data.gold==gold+reward+5 and data.assignment==0)
		card.close()
		if i<5: branch.leave()
	assert(card.level()==4 and card.rank_name()=="E" and card.points()==3)
	card.open(12)
	for k in [KEY_7,KEY_8,KEY_9,KEY_9]: card.handle(k)
	assert(data.swordcraft==1 and data.warding==1 and data.prospecting==1)
	card.handle(KEY_2)
	card.record("gather")
	card.handle(KEY_X)
	card.handle(KEY_ENTER)
	assert(data.assignment==0 and data.progress==0)
	card.handle(KEY_3)
	card.record("hunt")
	card.close()
	branch.leave()
	var input=InputEventKey.new()
	input.pressed=true
	mirror.open()
	input.keycode=KEY_RIGHT
	_input(input)
	input.keycode=KEY_ESCAPE
	_input(input)
	assert(data.look0==0)
	mirror.open()
	mirror.draft.adventurer_name="Vale Scout"
	mirror.draft.look3=2
	mirror.draft.look8=5
	mirror.draft.look14=1
	mirror.rebuild()
	input.keycode=KEY_ENTER
	_input(input)
	assert(data.look8==5 and data.coat==1 and not mirror.opened())
	var baseline=hero.body.get_child_count()
	data.coat=4
	data.guard=1
	data.boots=1
	mirror.sync()
	assert(hero.body.get_child_count()>baseline and hero.arms[0][1].get_child_count()>3)
	save()
	var copy={}
	assert(ledger.load_into(savepath,copy))
	assert(copy.contracts==6 and copy.assignment==3 and copy.progress==1)
	assert(copy.adventurer_name=="Vale Scout" and copy.look8==5 and copy.coat==4)
	print("PASS public contracts, level scaling, rank, points, appearance, armor and persistence")

func test_talents():
	var path="user://v09-migration-test.json"
	var legacy=data.duplicate()
	var new_keys={}
	talents.defaults(new_keys)
	for key in new_keys: legacy.erase(key)
	if FileAccess.file_exists(path+".v09.bak"): DirAccess.remove_absolute(path+".v09.bak")
	assert(ledger.write(path,legacy))
	var migrated={}
	assert(ledger.load_into(path,migrated))
	assert(migrated.talent_version==1 and migrated.tree0==0 and migrated.ev_kill==0)
	assert(migrated.contracts==legacy.contracts and migrated.warding==legacy.warding)
	assert(FileAccess.get_file_as_string(path+".v09.bak")==FileAccess.get_file_as_string(path))
	var names={}
	assert(talents.rows.size()==65 and talents.secrets.size()==50)
	for row in talents.rows:
		assert(row.size()==7)
		for j in 5:
			var item=row[j+2].split(":")
			assert(item[1] in data or item[1] in talents.EFFECT)
			assert(int(item[2])>0)
			names[item[0]]=true
	assert(names.size()==325)
	for h in talents.secrets:
		assert(h[2] in talents.by_event and (h[3] in data or h[3] in talents.EFFECT))
		names[h[0]]=true
	assert(names.size()==375)
	talents.page=1
	talents.cursor=1
	assert(talents.change(false).begins_with("Learn the"))
	talents.cursor=0
	assert(talents.change(false)=="Learned.")
	assert(talents.fire("first")==2)
	talents.cursor=1
	assert(talents.change(false)=="Learned.")
	talents.cursor=0
	assert(talents.change(true).begins_with("Refund dependent"))
	for i in 3: trades.harvest("iron")
	assert(data.tree26==1 and talents.points(5)>0)
	for key in ["bread","skewer","stew","soup","pie"]: talents.fire(key)
	assert(talents.known(26))
	talents.page=14
	talents.cursor=1
	talents.handle(KEY_ENTER)
	assert(data.slot0==27)
	var loaded={"ore":0,"cores":0,"quest":0,"party":false,"won":false,"kills":0}
	assert(ledger.load_into(savepath,loaded))
	assert(loaded.slot0==27 and loaded.tree5==3 and loaded.ev_iron==data.ev_iron)
	for key in talents.by_event: talents.fire(key,250)
	var old_gold=data.gold
	talents.fire("core_sale",10)
	assert(data.gold==old_gold+10)
	assert(not talents.valid({"tree2":16}))
	assert(not talents.valid({"slot1":3}))
	assert(not talents.valid({"secrets0":1,"slot0":1,"slot1":1}))
	for book in 13:
		talents.page=book
		for slot in 25:
			talents.cursor=slot
			talents.change(false)
			assert(data["tree"+str(book*5+int(slot/5.0))]&(1<<(slot%5)))
	for key in talents.by_event: talents.fire(key,250)
	assert(data.secrets0==33554431 and data.secrets1==33554431)
	print("PASS 325 skills, prerequisites, practice, 50 discoveries and loadout persistence")
