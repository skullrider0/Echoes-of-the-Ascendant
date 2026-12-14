extends Control

var g
const Map=preload("res://frontier.gd")
const Guild=preload("res://social.gd")
const C=Vector2(332,352)
const GOLD=Color("ffda89")
const PALE=Color("daf8ff")
var note=""

func project(v):
	return C+Vector2(v.x,v.z)*.55

func label(pos,txt,color=PALE,size_px=16):
	draw_string(ThemeDB.fallback_font,pos,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,color)

func _draw():
	if not g: return
	draw_rect(Rect2(18,16,1244,688),Color("0c1726fc"))
	draw_circle(C,292,Color("142e39"))
	draw_arc(C,292,0,TAU,128,Color("507581"),2.)
	draw_arc(C,80,0,TAU,64,Color("86aba4"),1.)
	label(Vector2(52,55),"BELLFLOWER   /   WAYSTONES",GOLD,20)
	for i in 8:
		var p=project(Map.location(i))
		draw_line(C,p,Color("52707b"),3.)
		draw_line(p,project(Map.location((i+1)%8)),Color("52707b"),2.)
	for i in 8:
		var p=project(Map.location(i))
		var known=g.data.visited & (1<<i)
		var col=GOLD if known else Color("a1bcc7")
		draw_circle(p,8,col)
		label(p+Vector2(-61,-16),str(i+1)+"  "+Map.NAMES[i],col,15)
		label(Vector2(678,140+i*29),"%d    %-4s    %s"%[i+1,Map.DIR[i],Map.NAMES[i]],col)
		var resources=PackedStringArray()
		for k in g.trades.PATCHES[i]:
			if not resources.has(g.trades.title(k)): resources.append(g.trades.title(k))
		label(Vector2(895,140+i*29),", ".join(resources)+"   /   "+g.trades.title(g.trades.GAME[i]),col,14)
	for i in 4:
		var lot=project(g.estates.POS[i])
		var c=GOLD if g.roads.known(8+i) else PALE
		draw_rect(Rect2(lot-Vector2(5,5),Vector2(10,10)),c)
		label(lot+Vector2(-37,21),g.towns.NAMES[i],c,13)
	label(C+Vector2(-60,-5),"0   Home",GOLD)
	for i in 4:
		var f=g.folk[i]
		var p=project(f.a.position)
		draw_circle(p,5,Color("7df3bf"))
		if f.a.position.length()>120: label(p+Vector2(6,12+i*4),Guild.NAMES[i],Color("7df3bf"),14)
		var delta=f.a.position-g.hero.position
		label(Vector2(678,418+34*i),"%s    %dm    %s"%[Guild.NAMES[i],delta.length(),g.social.objective(i)],PALE,14)
	draw_circle(project(g.hero.position),6,Color.WHITE)
	label(Vector2(678,62),"TRAVEL    /    Tab closes",GOLD,23)
	label(Vector2(678,98),"0   Return to Bellflower     •     1–8   Travel to a linked stone")
	label(Vector2(678,379),"PEOPLE    /    N opens their skill trees",GOLD,19)
	for spot in [[g.mine.GATE,"Iron mine",12],[g.mine.GROVE,"Herbs",-77],[g.mine.MEADOW,"Deer",6],[g.mine.PLAIN,"Slimes",-47],[g.domains.GATE,"Castle Vesper",-98]]:
		var p=project(spot[0])
		draw_circle(p,3,Color("a3ffbd"))
		label(p+Vector2(spot[2],2),spot[1],Color("a3ffbd"),13)
	var origin=g.roads.nearest()
	var free=origin!=-2 and g.roads.known(origin)
	label(Vector2(678,578),"Travel free from this waystone" if free else "Travel costs one teleport stone    /    Held %d"%g.data.teleport_stones,GOLD)
	label(Vector2(678,605),"Click a settlement square or a linked waystone.")
	label(Vector2(678,633),note if note!="" else "Press E at each waystone to unlock it.",GOLD)

func travel(i):
	if not g.roads.travel(i):
		note=g.roads.message
		queue_redraw()
		return
	hide()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
