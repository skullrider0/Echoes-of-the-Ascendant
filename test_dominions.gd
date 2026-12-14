extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var path="user://dominion-test.json"
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	var g=load("res://vale.tscn").instantiate()
	g.savepath=path
	root.add_child(g)
	g.menu_ui.key(KEY_ESCAPE)
	g.menu_ui.key(KEY_ESCAPE)
	var z=g.domains
	var c=g.choir
	var old=c.foes
	var slimes=g.mobs.filter(func(m): return m.has("meadow"))
	assert(slimes.size()==9 and not z.king.a.visible)
	g.hero.position=g.mine.PLAIN
	g.mobs[0].marked=true
	g.hit(g.mobs[0],999,null)
	assert(g.data.dew_marks==0)
	for i in z.NEED:
		assert(not z.king.a.visible)
		slimes[i].marked=true
		g.hit(slimes[i],999,null)
	assert(z.king.a.visible)
	var state={}
	assert(g.ledger.load_into(path,state) and state.dew_marks==8)
	z.field_tick(2.)
	assert(z.seal.visible)
	g.hero.position+=Vector3.RIGHT*6
	z.field_tick(1.1)
	assert(g.hp==100)
	g.hit(z.king,999,null)
	g.tick_enemy(z.king,30.)
	assert(not z.king.a.visible and not g.data.won and g.data.dew_marks==0 and g.data.dew_wins==1)
	print("PASS field kills, saved summon, area dodge, crest and reset")
	g.hero.position=z.GATE
	g._process(.01)
	g.menu_ui.key(KEY_E)
	assert(z.castle and c.wave==1 and c.foes[0].rig.kind==2)
	g.menu_ui.key(KEY_R)
	assert(not z.castle and not c.wave and c.foes==old)
	z.enter()
	g.hurt(999)
	assert(not z.castle and g.hp==100 and not g.data.vesper_wins)
	print("PASS castle entry, retreat and defeat restore outdoor state")
	z.enter()
	for room in [1,2,3]:
		assert(c.wave==room and z.rooms[room-1].visible)
		c.tick(.01)
		if room==3:
			var count=c.foes.back()
			count.a.position=g.hero.position+Vector3.FORWARD
			count.hp=300
			count.cool=.01
			c.tick(.02)
			assert(count.hp==316 and g.hp<100)
			c.countdown=1.
			c.tick(.01)
			assert(z.warning.visible)
			c.tick(1.)
			assert(not z.warning.visible and c.countdown==2.6)
		for f in c.foes:
			if f.a.visible:
				f.marked=true
				g.hit(f,999,null)
		c.tick(.01)
		if room<3: c.tick(1.6)
	assert(not c.wave and not z.castle and g.data.vesper_wins==1 and g.data.crests==2)
	assert(not g.data.won and not g.data.clears and c.foes==old)
	g.data.won=true
	c.enter()
	assert(c.wave==1 and c.stage.visible and not z.castle)
	c.leave()
	print("PASS vampire rooms, Count drain, frenzy, clear rewards and Choir isolation")
	quit()
