extends SceneTree
var g
var path="user://field-test.json"

func _initialize():
	call_deferred("run")

func input_button(id,x=640,y=360):
	var e=InputEventMouseButton.new()
	e.button_index=id
	e.position=Vector2(x,y)
	e.pressed=true
	g._input(e)

func run():
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	g=load("res://vale.tscn").instantiate()
	g.savepath=path
	root.add_child(g)
	var ui=g.menu_ui
	ui.key(KEY_ESCAPE)
	ui.key(KEY_ESCAPE)
	assert(ui.screen()=="")
	for m in g.mobs: assert(g.roads.area(m.home)==-1)
	for i in g.roads.centers.size():
		var center=g.roads.centers[i]
		g.hero.position=center
		var mob=g.mobs[0]
		mob.a.position=center
		mob.cool=.01
		g.tick_enemy(mob,.03)
		assert(mob.a.position==mob.home and g.hp==100)
	var original=g.mobs.size()
	assert(g.roads.start_invasion(0,1.))
	assert(g.mobs.size()==original+4)
	var raider=g.mobs.back()
	g.tick_enemy(raider,.1)
	assert(raider.a.position.z>raider.home.z)
	assert(not g.roads.safe(g.roads.HOME) and g.roads.safe(g.estates.POS[1]))
	g.roads.tick(1.1)
	assert(g.roads.safe(g.roads.HOME) and g.mobs.size()==original)
	print("PASS hostile spawn clearance, 13 sanctuaries and local invasion expiry")
	for p in g.trades.objects: assert(not g.trades.mineral(p.get("key","")))
	var minerals={}
	for v in g.mine.veins:
		assert(absf(v.a.position.x)>4 and v.a.global_position.distance_to(g.mine.CENTER)<22)
		minerals[v.key]=true
	assert(minerals.size()==4 and g.trades.herds.size()==4)
	for herd in g.trades.herds:
		var first=herd.members[0]
		g.hero.position=first.a.position+Vector3.RIGHT
		var start=herd.center
		g.trades.tick(.25)
		assert(herd.alarm>0 and herd.center.distance_to(start)>.5)
		g.hero.position=start+Vector3.RIGHT*32
		for i in 220: g.trades.tick(.1)
		assert(herd.alarm<=0 and herd.center.distance_to(start)>2.)
		for f in herd.members: assert(f.a.position.distance_to(herd.center)<7.)
	print("PASS four wall minerals and coordinated deer flight, travel and regrouping")
	g.hero.position=Vector3.RIGHT*90
	g.data.markets=1
	g.towns.open(0)
	g.towns.handle(KEY_0)
	assert(g.towns.opened() and g.hero.position.x==90)
	g.towns.close()
	g.estates.open()
	g.estates.handle(KEY_0)
	assert(g.estates.opened() and g.hero.position.x==90)
	g.estates.close()
	assert(not g.roads.travel(-1))
	g.branch.enter(0)
	g.hero.position=g.branch.HALL+Vector3.FORWARD
	g.interact()
	g.data.gold=40
	ui.guild_tab(3)
	await process_frame
	await process_frame
	input_button(MOUSE_BUTTON_LEFT,500,450)
	assert(g.data.gold==20 and g.data.teleport_stones==1)
	assert(not g.roads.travel(-1))
	g.card.close()
	g.branch.leave()
	g.hero.position=Vector3.RIGHT*90
	assert(not g.roads.travel(5) and g.data.teleport_stones==1)
	assert(g.roads.travel(-1) and g.data.teleport_stones==0)
	assert(g.roads.travel(8) and g.roads.nearest()==8)
	assert(g.roads.travel(-1) and g.roads.nearest()==-1)
	var copy={}
	assert(g.ledger.load_into(path,copy) and copy.teleport_stones==0)
	print("PASS registrar purchase, blocked shortcuts, one-use travel and free links")
	ui.key(KEY_ESCAPE)
	await process_frame
	await process_frame
	assert(g.belt.ITEMS.all(func(k): return g.belt.find_slot(k)==-1))
	ui.key(KEY_I)
	await process_frame
	await process_frame
	input_button(MOUSE_BUTTON_LEFT,396,675)
	await process_frame
	await process_frame
	input_button(MOUSE_BUTTON_LEFT,410,160)
	assert(g.belt.item(1)=="pick")
	ui.key(KEY_ESCAPE)
	g.belt.assign(0,"sword")
	ui.key(KEY_ESCAPE)
	await process_frame
	await process_frame
	input_button(MOUSE_BUTTON_LEFT,396,675)
	assert(g.belt.slot==1 and g.mine.hand_pick.visible)
	ui.key(KEY_1)
	assert(g.belt.timer==.65)
	input_button(MOUSE_BUTTON_LEFT)
	ui.key(KEY_Q)
	assert(g.cd<=0 and g.burst<=0)
	g.belt.animate(.66)
	input_button(MOUSE_BUTTON_LEFT)
	assert(g.cd>0)
	g.cd=0.
	g.hp=41
	g.data.bread=1
	g.belt.assign(3,"bread")
	ui.key(KEY_4)
	input_button(MOUSE_BUTTON_LEFT)
	assert(g.hp==71 and g.data.bread==0)
	input_button(MOUSE_BUTTON_WHEEL_UP)
	assert(g.belt.slot==1)
	g.data.sickle=1
	g.belt.assign(2,"sickle")
	ui.key(KEY_3)
	assert(g.belt.slot==2 and g.belt.tools[3].visible)
	ui.key(KEY_V)
	g.belt.animate(.31)
	assert(g.belt.tools[1].visible)
	print("PASS clickable hotbar, mouse wheel, sword draw, meals and tool visibility")
	for k in ["ore","ingot"]:
		g.data[k]=5
		g.belt.assign(8,k)
		ui.key(KEY_9)
		ui.key(KEY_X)
		assert(g.data[k]==4)
		g.belt.toss(true)
		assert(g.data[k]==0)
		var restored={}
		assert(g.ledger.load_into(path,restored) and restored[k]==5 and restored.quick_8==g.data.quick_8)
		ui.key(KEY_E)
		ui.key(KEY_E)
		assert(g.data[k]==5 and g.belt.drops.is_empty())
		g.belt.assign(8,"")
		assert(g.belt.active()=="")
	print("PASS editable slots, ore and ingot toss, pickup and save recovery")
	quit()
