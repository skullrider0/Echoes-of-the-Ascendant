extends RefCounted
const Pen=preload("res://atelier_mesh.gd")
const Shell=preload("res://profiles.gd")
const NAVY="1e344d"
const BLUE="1ebfc7"
const EDGE="192237"

static func attire(a,coat,trim,lining,skin,rank):
	var b=a.body
	var shade=Color(coat).darkened(.26)
	var edge=Color(coat).darkened(.62)
	var pale=Color(coat).lightened(.16)
	# Interlocking waist lames follow the actor's frame and hip joints.
	for j in 3:
		var y=-.136+j*.065
		var w=.273-.021*j
		var d=.202-.013*j
		Shell.form(b,0,y,0,[[-.013,w,d],[.002,w+.002,d+.002],[.072,w-.029,d-.02]],shade if j%2 else coat,20)
		Shell.form(b,0,y,0,[[-.017,w,d],[-.01,w+.001,d+.002]],edge,20)
		for s in [-1,1]:
			Pen.stroke(b,Vector3(0,y-.034,-d),Vector3(.088*s,y-.017,-d),Vector3(.194*s,y+.025,-d*.67),.005,.005,edge,Vector3.BACK,false)
	Shell.form(b,0,0,0,[[.029,.233,.177],[.078,.228,.178],[.084,.212,.154]],NAVY,24)
	Shell.form(b,0,0,0,[[.073,.192,.152],[.145,.181,.15],[.298,.237,.173],[.36,.241,.142],[.402,.183,.12]],coat,24)
	for s in [-1,1]:
		var shoulder=a.arms[int(s>0)][0]
		var forearm=a.arms[int(s>0)][1]
		var wrist=a.arms[int(s>0)][2]
		# Ribbed sleeves, overlapping pauldrons and rivets.
		for j in 3:
			var r=.084+j*.007
			Shell.form(shoulder,0,-.236+.05*j,0,[[-.004,r,r],[.006,r+.003,r+.003],[.058,r-.008,r-.008]],shade if j%2 else coat,14)
		Shell.form(shoulder,0,0,0,[[-.132,.119,.136],[-.074,.144,.151],[.023,.134,.139],[.092,.095,.114],[.118,.036,.042],[.119,0,0]],coat,16)
		Shell.form(shoulder,0,0,0,[[-.132,.123,.14],[-.119,.13,.145],[-.105,.133,.148]],edge,16)
		Shell.form(shoulder,0,0,0,[[-.116,.132,.147],[-.109,.134,.149]],trim,16)
		for side in [-1,1]:
			Pen.stroke(shoulder,Vector3(-.059*s,.064,.112*side),Vector3(.016*s,-.018,.18*side),Vector3(.091*s,-.107,.115*side),.009,.005,NAVY,Vector3.BACK,false)
			Pen.stroke(shoulder,Vector3(-.04*s,-.025,.151*side),Vector3(.021*s,-.03,.157*side),Vector3(.084*s,-.016,.125*side),.008,.004,NAVY,Vector3.BACK,false)
			a.shape(shoulder,Vector3(.025*s,-.086,.151*side),Vector3(.036,.071,.012),trim)
		for j in 6:
			var r=.068+.011*sin(j*.53)
			var wrap=Shell.form(forearm,0,-.238+j*.038,0,[[0,r,r+.005],[.007,r+.005,r+.009],[.044,r,r+.005]],pale if j%2 else coat,14)
			wrap.rotation.z=s*(.11 if j<3 else -.13)
		Shell.form(wrist,0,0,0,[[-.073,.046,.052],[-.022,.068,.065],[.038,.067,.065],[.06,.06,.06]],NAVY,12)
		for j in 4:
			a.shape(wrist,Vector3(0,-.064,(j-1.5)*.024),Vector3(.079,.085,.023),skin,1)
		a.shape(wrist,Vector3(-.048*s,-.021,-.035),Vector3(.044,.083,.04),skin)
		var boot=a.legs[int(s>0)][1]
		Shell.form(boot,0,0,0,[[-.412,.078,.09],[-.321,.067,.083],[-.16,.091,.106],[-.075,.094,.098]],NAVY,14)
		for j in 2:
			Shell.form(boot,0,-.125-.167*j,0,[[0,.094-.012*j,.11-.014*j],[.026,.096-.012*j,.112-.014*j]],trim if j==0 else shade,14)
		Pen.shield(boot,[Vector3(-.072,-.104,-.073),Vector3(0,-.061,-.104),Vector3(.072,-.104,-.073),Vector3(.047,-.218,-.102),Vector3(0,-.281,-.091),Vector3(-.047,-.218,-.102)],Vector3(0,-.144,-.134),coat)
		# Contrast seams and lapel.
		Pen.stroke(b,Vector3(.213*s,.335,-.081),Vector3(.132*s,.204,-.159),Vector3(.122*s,.081,-.134),.006,.005,edge,Vector3.BACK,false)
		Pen.stroke(b,Vector3(.154*s,.382,-.118),Vector3(.093*s,.271,-.184),Vector3(0,.258,-.184),.009,.006,NAVY,Vector3.BACK,false)
		Pen.shield(b,[Vector3(0,.285,-.184),Vector3(.131*s,.393,-.131),Vector3(.196*s,.341,-.114),Vector3(.107*s,.285,-.176)],Vector3(.104*s,.324,-.193),pale)
		a.shape(b,Vector3(.151*s,.053,-.141),Vector3(.049,.094,.036),trim)
	# High neck, clasp, diagonal strap and enamel brooch.
	Shell.form(b,0,0,0,[[.337,.194,.167],[.387,.216,.191],[.437,.205,.191]],lining,24)
	Shell.form(b,0,0,0,[[.425,.206,.192],[.459,.221,.208],[.467,.212,.199]],coat,24)
	for j in 2:
		Pen.stroke(b,Vector3(.199,.39,-.163-j*.008),Vector3(-.015,.225,-.299-j*.008),Vector3(-.181,.054,-.14-j*.008),.023-j*.006,.008,EDGE if not j else "634b48",Vector3.BACK,false)
	for j in 3:
		a.shape(b,Vector3(-.097,.147,-.218-j*.009),Vector3(.072-j*.016,.087-j*.016,.015),[NAVY,trim,BLUE][j],0).rotation.z=.7854
	a.shape(b,Vector3(0,.051,-.187),Vector3(.083,.055,.016),trim,0)
	a.shape(b,Vector3(0,.051,-.2),Vector3(.058,.03,.014),NAVY,0)
	for j in rank:
		a.shape(b,Vector3(.079+j*.023,.255,-.178+j*.006),Vector3(.014,.022,.008),trim,0).rotation.z=.785

static func cloak(p,style,dark,lining,trim):
	var length=[.79,1.15,.42][style]
	var cloth_color=Color(NAVY).lerp(dark,.31)
	# Continuous pleated fabric. Split pieces are independent across the hem.
	for side in [-1,1]:
		var mesh=SurfaceTool.new()
		mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
		var border=[]
		for col in 15:
			var u=col/14.
			var hem=Vector3.ZERO
			for row in 11:
				var t=row/10.
				var gap=.061*t*t if style==0 else 0.
				var x=side*(u*(.198+.112*t)+gap)
				var z=.019+.039*sin(u*PI*3)*(.3+t)+.149*t-.084*u*u
				hem=Vector3(x,-length*t*(1.-.11*u+.036*sin(PI*u*3)),z)
				mesh.add_vertex(hem)
			border.append(hem)
		for col in 14:
			for row in 10:
				var a=col*11+row
				for i in [a,a+1,a+12,a,a+12,a+11]: mesh.add_index(i)
		Pen.finish(mesh,p,cloth_color)
		for j in 7:
			Pen.stroke(p,border[j*2],border[j*2+1],border[j*2+2],.006,.006,trim,Vector3.BACK,false,3)
		Pen.stroke(p,Vector3(.045*side,0,.043),Vector3(.098*side,-.276,.161),Vector3(.139*side,-.558*length,.179),.039,.016,lining)
		Pen.stroke(p,Vector3(0,-.369*length,.152),Vector3(.095*side,-.23*length,.128),Vector3(.158*side,-.175*length,.092),.016,.007,trim)
