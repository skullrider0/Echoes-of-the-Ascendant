extends SceneTree
var game
var ui

func _initialize():
	call_deferred("run")

func click(x,y):
	await process_frame
	await process_frame
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=Vector2(x,y)
	e.pressed=true
	game._input(e)

func run():
	game=load("res://vale.tscn").instantiate()
	game.savepath="user://interface-test.json"
	if FileAccess.file_exists(game.savepath): DirAccess.remove_absolute(game.savepath)
	root.add_child(game)
	ui=game.menu_ui
	assert(ui.screen()=="mirror")
	await click(508,62)
	assert(game.mirror.draft.look9==8 and game.mirror.draft.look14==2)
	assert(game.data.look9==0 and game.mirror.zoom)
	assert(game.mirror.draft.coat==game.data.coat)
	for style in 7:
		game.mirror.draft.look8=style
		game.mirror.rebuild()
		var actor=game.mirror.preview
		assert(actor.eyes.size()==2)
		actor.pose(.08,false,0.,0,-1.)
		assert(actor.eyes[0].scale.y<.1)
		actor.pose(.08,false,0.,0,-1.)
		assert(actor.eyes[1].scale.y>.7)
	game.mirror.raven()
	var first=game.mobs[0].rig
	var second=game.mobs[1].rig
	assert(first.body.get_child(0).mesh==second.body.get_child(0).mesh)
	assert(first.flash!=second.flash)
	for enemy in game.mobs:
		var count=enemy.rig.find_children("*","MeshInstance3D",true,false).size()
		assert(count>0 and count<=14)
	print("PASS preset, seven hair options, blinking, shared meshes and independent hit flashes")
	await click(563,149)
	assert(game.mirror.draft.look0==1)
	await click(578,642)
	assert(ui.screen()=="guide")
	for i in 4: await click(980,486)
	assert(ui.screen()=="" and game.data.introduced)
	for obj in game.trades.objects+game.rocks:
		for wall in game.walls:
			var delta=obj.a.global_position-wall.global_position
			if absf(delta.x)<3.45 and absf(delta.z)<3.9:
				print("Overlap ",obj.title," ",obj.a.position," ",wall.position)
				assert(false)
	assert(game.frontier.location(0).length()>420)
	for lot in game.estates.POS: assert(lot.length()>190)
	assert(game.trades.animals.filter(func(a): return a.key=="stag" and a.home.distance_to(game.mine.MEADOW)<12).size()>=8)
	for i in [0,2,4,5]:
		var m=game.mobs[i]
		var start=m.rig.body.transform
		m.rig.pose(.06,true,1.)
		assert(m.rig.body.transform!=start)
		game.hit(m,1,null)
		m.rig.pose(.12,false,.35)
		assert(m.rig.wound>0 and m.rig.flash.albedo_color.a>0)
		game.hero.position=m.a.position+Vector3.BACK
		m.cool=.01
		game.tick_enemy(m,.03)
		assert(m.rig.swing>0)
		m.rig.pose(.09,false,1.)
		assert(m.rig.body.position.z<0.)
	game.hp=100
	game.choir.warp(Vector3.BACK*17)
	print("PASS creation, tutorial, building clearance, distances, deer and four creature animations")
	ui.key(KEY_ESCAPE)
	await click(734,179)
	assert(ui.screen()=="guild")
	for i in 6:
		await click(109+202*i,140)
		assert(game.card.book.page==i)
	await click(1210,55)
	game.branch.enter(0)
	game.hero.position=game.branch.HALL+Vector3.FORWARD
	game.interact()
	await click(655,291)
	assert(game.data.assignment==1)
	await click(1112,622)
	await click(955,623)
	assert(not game.data.assignment)
	await click(1212,54)
	ui.key(KEY_R)
	assert(game.branch.id<0)
	print("PASS branch, clickable tabs, taking and returning a quest")
	game.hero.position=game.trades.stations[0].a.position
	game.data.iron=2
	game.data.coal=1
	ui.key(KEY_B)
	await click(363,25)
	await click(403,201)
	assert(game.trades.busy>0)
	await click(988,634)
	assert(game.trades.busy==0 and game.data.iron==2)
	await click(403,201)
	game.trades.animate_meter(4.)
	assert(game.data.ingot==1)
	await click(533,24)
	await click(1054,25)
	assert(not game.trades.opened())
	ui.key(KEY_P)
	game.data.gold=100
	await click(83,696)
	assert(game.estates.pending==0)
	await click(932,692)
	assert(game.data.gold==100)
	await click(85,691)
	await click(252,690)
	assert(game.estates.val(0,"owned")==1)
	await click(1153,21)
	assert(ui.screen()=="")
	print("PASS crafting, cancellation and property confirmations")
	ui.key(KEY_T)
	await click(887,46)
	await click(144,152)
	await click(960,644)
	assert(game.data.tree5==1)
	await click(1024,44)
	ui.key(KEY_TAB)
	await click(1192,51)
	assert(ui.screen()=="")
	for k in [KEY_L,KEY_N,KEY_J]:
		ui.key(k)
		await process_frame
		await process_frame
		assert(ui.actions.size()>=5)
		ui.key(KEY_ESCAPE)
	game.save()
	game.queue_free()
	await process_frame
	game=load("res://vale.tscn").instantiate()
	game.savepath="user://interface-test.json"
	root.add_child(game)
	assert(not game.mirror.opened() and game.data.look0==1 and game.data.look9==8 and game.data.look14==2)
	print("PASS skill, map, merchant, roster, journal and returning character")
	quit()
