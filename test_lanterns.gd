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

func desk(id):
	game.branch.enter(id)
	game.hero.position=game.branch.HALL+Vector3.FORWARD*3
	game.card.open(id)
	ui.guild_tab(6)

func outside():
	game.card.close()
	game.branch.leave()

func run():
	var path="user://lantern-test.json"
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	game=load("res://vale.tscn").instantiate()
	game.savepath=path
	root.add_child(game)
	ui=game.menu_ui
	ui.key(KEY_ESCAPE)
	ui.key(KEY_ESCAPE)
	var d=game.data
	var q=game.story
	var t=game.towns
	desk(0)
	ui.guild_tab(1)
	game.card.handle(KEY_1)
	await click(120,610)
	assert(game.card.book.page==6)
	await click(505,560)
	assert(d.lantern_step==1 and d.assignment==1)
	outside()
	game.hero.position=Vector3.ZERO
	q.tick(5.)
	assert(q.courier.position==q.PATH[0])
	for i in 300:
		game.hero.position=q.courier.position
		q.tick(.1)
		if d.lantern_path==4: break
	assert(d.lantern_path==4)
	desk(0)
	q.submit()
	q.submit(1)
	assert(d.lantern_step==2)
	d.iron=2
	d.herb=3
	await click(510,558)
	var copy={}
	assert(game.ledger.load_into(path,copy) and copy.lantern_choice==1 and copy.ingot==2)
	d.lantern_step=2
	d.lantern_choice=0
	d.herb=3
	d.iron=2
	await click(930,558)
	copy={}
	assert(game.ledger.load_into(path,copy) and copy.lantern_choice==2 and copy.flasks==5 and copy.assignment==1)
	print("PASS clickable story, escort leash, checkpoints, regular contract and both saved outcomes")
	outside()
	d.cores=4
	for i in [1,0]:
		game.hero.position=t.counters[i].a.position
		t.open(i)
		t.sale=0
		t.amount=2
		t.handle(KEY_ENTER)
		assert(d.lantern_sales==(2 if i==0 else 0))
		t.close()
	desk(0)
	q.submit()
	assert(d.lantern_step==3)
	outside()
	desk(1)
	d.dew_wins=2
	d.vesper_wins=3
	q.submit()
	assert(not q.ready())
	d.dew_wins+=1
	q.submit()
	assert(not q.ready())
	d.vesper_wins+=1
	q.submit()
	assert(d.lantern_step==6 and not q.ready())
	d.dew_wins+=1
	q.submit()
	d.soup=2
	q.submit()
	d.ingot=3
	q.submit()
	assert(d.lantern_runs==3 and d.lantern_step==6 and not q.ready() and d.ingot==0 and d.soup==0)
	print("PASS exchange location, fresh boss credit and repeatable rotation")
	outside()
	var unaided=game.social.work_time(3)
	game.social.put(1,"quests",1)
	assert(game.social.work_time(3)<unaided)
	d.hour=2.
	game.social.jobs[0].pause=0.
	var mira=game.folk[0]
	mira.a.position=mira.home
	assert(game.social.target(0,.1)==mira.home)
	d.hour=9.
	assert(game.social.target(0,.1)!=mira.home)
	game.social.put(2,"friend",4)
	d.active=3
	game.folk[2].a.position=game.hero.position
	game.hp=40
	game.social.support=0.
	game.tick_folk(game.folk[2],.1)
	assert(game.hp==58)
	game.domains.seal.position=game.hero.position
	game.domains.seal.show()
	var jun=game.folk[2].a
	var start=jun.position
	game.tick_folk(game.folk[2],.1)
	assert(jun.position.distance_to(game.hero.position)>start.distance_to(game.hero.position))
	print("PASS coordinated work, hazard response, overnight rest, morning departure and Jun’s remembered healing bonus")
	quit()
