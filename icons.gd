extends Control

const GOLD="ffd276"
const WHITE="f0f6ff"
const SEA="65e7d2"

func text_at(x,y,s,px=17,color=WHITE,width=900,center=false):
	var font=ThemeDB.fallback_font
	while px>10 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width: px-=1
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT,width,px,Color(color))

func plate(x,y,w,h,c="101e32e8",radius=9):
	var style=StyleBoxFlat.new()
	style.bg_color=Color(c)
	style.set_corner_radius_all(radius)
	draw_style_box(style,Rect2(x,y,w,h))

func line(a,b,c,w=3):
	draw_line(Vector2(a[0],a[1]),Vector2(b[0],b[1]),Color(c),w,true)

func poly(points,c):
	var pts=PackedVector2Array()
	for p in points: pts.append(Vector2(p[0],p[1]))
	draw_colored_polygon(pts,Color(c))

func icon(key,x,y,size_px=42):
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*size_px/48.)
	match key:
		"sword":
			poly([[-11,7],[11,-19],[21,-21],[19,-11],[-7,12]],"9ce1ef")
			poly([[-10,9],[21,-21],[11,-19]],WHITE)
			line([-18,18],[-7,7],"b9794c",5)
			line([-17,1],[-1,17],GOLD,4)
			draw_circle(Vector2(-9,9),3,Color(SEA))
		"ingot","iron":
			poly([[-21,9],[-12,-7],[16,-15],[22,1],[12,12],[-12,17]],"57758e")
			poly([[-21,9],[-12,-7],[16,-15],[8,1]],"d5e9f2")
			poly([[-21,9],[8,1],[12,12],[-12,17]],"81b3ce")
			line([-9,-5],[10,-11],WHITE,2)
		"coal","prism","pulse":
			var c="53647d" if key=="coal" else "39cbd4"
			poly([[-19,-6],[-8,-17],[10,-18],[20,-3],[1,20]],c)
			poly([[-19,-6],[1,20],[-7,-3]],"203454")
			poly([[1,20],[20,-3],[6,-4]],"33548c")
			poly([[-8,-17],[6,-4],[-7,-3]],"beddec")
			line([-16,-5],[16,-4],WHITE,1.5)
		"pick","sickle":
			line([-15,18],[9,-10],"a96037",7)
			line([-15,16],[8,-11],GOLD,2)
			if key=="pick": poly([[-14,-20],[3,-17],[18,-4],[22,12],[9,-2],[-1,-9]],"bfe4fb")
			else: draw_arc(Vector2(3,-4),14,-2.7,1.1,24,Color("ceefff"),6,true)
		"boots":
			for i in [-6,7]:
				poly([[i-12,-16],[i+1,-16],[i+1,4],[i+13,10],[i+13,16],[i-11,16]],"a05539" if i<0 else "d28454")
				line([i-11,-13],[i+1,-13],GOLD,5)
				line([i-10,16],[i+12,16],"552c38",4)
		"guard":
			poly([[0,-21],[18,-13],[14,8],[0,22],[-14,8],[-18,-13]],GOLD)
			poly([[0,-16],[13,-10],[10,6],[0,16],[-10,6],[-13,-10]],"427cb4")
			poly([[0,-16],[13,-10],[10,6],[0,16]],"85cfe2")
		"flask":
			draw_circle(Vector2(0,5),15,Color("cef4ff"))
			draw_circle(Vector2(0,7),12,Color("ea4766"))
			plate(-6,-16,12,13,"b9e4ed",2)
			line([-7,-17],[7,-17],"bb7343",6)
			line([-9,4],[-6,0],WHITE,3)
		"roll":
			draw_arc(Vector2.ZERO,15,-2.65,2.5,30,Color(SEA),4,true)
			poly([[-18,-3],[-14,-18],[-3,-7]],WHITE)
		"bread":
			draw_circle(Vector2(-7,0),13,Color("d48142"))
			draw_circle(Vector2(7,0),13,Color("eca754"))
			plate(-19,-7,38,17,"efad5a")
			for i in [-9,0,9]: line([i+3,-9],[i-2,-1],"fff0b1",3)
		"skewer":
			line([-17,19],[17,-19],GOLD,3)
			for i in [-10,0,10]:
				plate(i-6,-i-6,13,13,"cf6641" if i else "87b445",4)
				line([i-3,-i-3],[i+2,-i-3],"ffdf8c",2)
		"pie":
			poly([[-19,-3],[19,-3],[14,13],[-14,13]],"bc6547")
			plate(-21,-10,42,12,"ffbb60")
			for i in [-10,0,10]: line([i,-8],[i+3,-3],"a84840")
		"soup","stew":
			poly([[-21,-2],[21,-2],[13,15],[-13,15]],"8cd6e9")
			plate(-21,-5,42,9,"e59240" if key=="stew" else "87bb68")
			for i in [-9,0,9]: line([i,-10],[i+3,-18],WHITE,2)
	draw_set_transform(Vector2.ZERO)

func dial(key,x,y,left,total,binding):
	var p=Vector2(x,y)
	draw_circle(p,27,Color("0b172aea"))
	draw_arc(p,25,-PI/2,TAU*(1-clampf(left/total,0.,1.))-PI/2,42,Color(SEA if left<=0 else GOLD),2.6,true)
	icon(key,x,y,32)
	if left>0:
		draw_circle(p,21,Color("0a162baf"))
		text_at(x-23,y+6,str(ceili(left)),18,WHITE,46,true)
	text_at(x-30,y+42,binding,13,WHITE,60,true)
