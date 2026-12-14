extends Control

var g
const C=Vector2(100,100)
const GOLD=Color("ffcd67")

func point(v):
	var origin=g.choir.CENTER if g.choir.wave else Vector3.ZERO
	var p=v-origin
	return C+Vector2(p.x,p.z)*(6. if g.choir.wave else 3.)

func _draw():
	if not is_instance_valid(g): return
	draw_circle(C,96,Color("101829dd"))
	draw_arc(C,95,0,TAU,96,Color("efdb9b"),1.5,true)
	draw_arc(C,74,0,TAU,96,Color("ffffff25"),1.,true)
	if not g.choir.wave:
		draw_line(Vector2(100,15),Vector2(100,185),Color("d8b68066"),10)
		for h in g.walls:
			draw_rect(Rect2(point(h.position)-Vector2(8,9),Vector2(16,18)),Color("775e62"))
		for r in g.rocks:
			if r.a.visible: draw_circle(point(r.a.position),3.,Color.CYAN)
		for f in g.folk:
			draw_circle(point(f.a.position),4.,Color("9df5ae"))
		var goal=g.folk[0].a if g.data.quest<2 else g.choir.gate.a
		draw_arc(point(goal.position),7,0,TAU,24,GOLD,2.,true)
	else:
		if g.choir.warning.visible:
			draw_circle(point(g.choir.warning.global_position),27,Color("ff367781"))
	if g.data.party: draw_circle(point(g.folk[1].a.position),4.,Color("9afad5"))
	for m in (g.choir.foes if g.choir.wave else g.mobs):
		if m.a.visible: draw_circle(point(m.a.position),5. if m.boss or m.get("elite",false) else 3.,Color("ff7178"))
	var p=point(g.hero.position)
	var forward=Vector2.UP.rotated(-g.yaw)
	draw_circle(p,6,Color("151431"))
	draw_colored_polygon(PackedVector2Array([p+forward*10,p+forward.rotated(2.42)*7,p+forward.rotated(-2.42)*7]),Color.WHITE)
