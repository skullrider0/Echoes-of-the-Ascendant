extends Control

var g
const C=Vector2(100,100)
const GOLD=Color("ffcd67")

func point(v):
	var origin=g.choir.CENTER if g.choir.wave else g.hero.position
	var p=v-origin
	return C+(Vector2(p.x,p.z)*(6. if g.choir.wave else 2.6)).limit_length(89)

func _draw():
	if not is_instance_valid(g): return
	draw_circle(C,96,Color("101829dd"))
	draw_arc(C,95,0,TAU,96,Color("efdb9b"),1.5,true)
	draw_arc(C,74,0,TAU,96,Color("ffffff25"),1.,true)
	if not g.choir.wave:
		if g.data.lantern_step==1:
			draw_arc(point(g.story.courier.position),6,0,TAU,20,Color("80ffd5"),3.)
		for desk in g.card.desks:
			if desk.a.position.distance_to(g.hero.position)<36:
				var center=point(desk.a.position)
				draw_colored_polygon(PackedVector2Array([center+Vector2.UP*5,center+Vector2.RIGHT*5,center+Vector2.DOWN*5,center+Vector2.LEFT*5]),Color("68b5ff"))
		for i in 4:
			var broker=g.towns.counters[i].a.position
			if broker.distance_to(g.hero.position)<34: draw_circle(point(broker),4,Color("ff8b3c"))
			if g.towns.tracking==i: draw_arc(point(broker),7,0,TAU,24,Color("ff8b3c"),3.)
			if g.towns.halls[i]!=null and g.towns.halls[i].position.distance_to(g.hero.position)<32:
				draw_circle(point(g.towns.halls[i].position),5,Color("b0a3ff"))
		for obj in g.estates.objects:
			if obj.a.visible and obj.a.position.distance_to(g.hero.position)<34:
				var col=GOLD if obj.bed<0 else Color("a4e46d" if obj.phase==3 else "bb866a")
				draw_rect(Rect2(point(obj.a.position)-Vector2(2,2),Vector2(4,4)),col)
		for site in g.frontier.shrines:
			var loc=site.a.global_position
			if loc.distance_to(g.hero.position)<39: draw_circle(point(loc),5,GOLD)
		for h in g.walls:
			if h.position.distance_to(g.hero.position)>32: continue
			draw_rect(Rect2(point(h.position)-Vector2(8,9),Vector2(16,18)),Color("775e62"))
		for post in g.roads.posts:
			if post.a.position.distance_to(g.hero.position)<38: draw_circle(point(post.a.position),5,GOLD)
		for obj in g.trades.objects:
			if obj.a.visible and obj.a.position.distance_to(g.hero.position)<33:
				var color=Color("ffa83d") if obj.has("station") else Color("dbf793")
				draw_rect(Rect2(point(obj.a.position)-Vector2(2,2),Vector2(4,4)),color)
		for a in g.trades.animals:
			if a.a.visible and a.a.position.distance_to(g.hero.position)<32:
				draw_circle(point(a.a.position),3.,Color("f4bd94"))
		if g.trades.track!="":
			var tracked=g.trades.nearest()
			if tracked: draw_arc(point(tracked.position),6,0,TAU,20,Color("ff78dd"),3.)
		for f in g.folk:
			draw_circle(point(f.a.position),4.,Color("9df5ae"))
		var goal=g.folk[0].a
		if g.data.quest==1 and g.data.ore<2: goal=g.mine.entrance
		elif g.data.quest==1 and g.data.cores<2: goal=g.mobs[0].a if g.mobs[0].a.visible else g.mobs[1].a
		elif g.data.quest==2: goal=g.choir.gate.a if g.data.won else g.mobs[6].a
		draw_arc(point(goal.position),7,0,TAU,24,GOLD,2.,true)
	else:
		var danger=g.domains.warning if g.domains.castle else g.choir.warning
		if danger.visible:
			draw_circle(point(danger.global_position),27,Color("ff367781"))
	if g.data.active: draw_circle(point(g.folk[g.data.active-1].a.position),4.,Color("9afad5"))
	for m in (g.choir.foes if g.choir.wave else g.mobs):
		if m.a.visible and m.a.position.distance_to(g.hero.position)<34: draw_circle(point(m.a.position),5. if m.boss or m.get("elite",false) or m.has("king") or m.get("count",false) else 3.,Color("ff7178"))
	var p=point(g.hero.position)
	var forward=Vector2.UP.rotated(-g.yaw)
	draw_circle(p,6,Color("151431"))
	draw_colored_polygon(PackedVector2Array([p+forward*10,p+forward.rotated(2.42)*7,p+forward.rotated(-2.42)*7]),Color.WHITE)
