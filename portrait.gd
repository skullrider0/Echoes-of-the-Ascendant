extends RefCounted
const Pen=preload("res://atelier_mesh.gd")
const Shell=preload("res://profiles.gd")
const BLACK="191728"

static func windswept(a,hair,accent):
	var h=a.head
	var dark=Color(hair).darkened(.45)
	var mid=Color(hair).lightened(.065)
	Shell.form(h,0,0,0,[[.018,.121,.086,.117],[.119,.219,.147,.098],[.253,.239,.217,.039],[.346,.223,.219,.013],[.42,.177,.179,.01],[.466,.091,.119],[.479,0,0]],hair,32)
	# The nape stays clear of the jaw from both profile views.
	for i in range(-5,6):
		var u=i*.29
		var v=Vector3(sin(u),0,cos(u))
		Pen.stroke(h,Vector3.UP*.414+v*.125,Vector3.UP*.28+v*.327,Vector3.UP*(.004+.069*absf(sin(u))+.023*sin(3*i))+v*.196,.065,.052,dark if i%3==0 else hair,v)
	for s in [-1,1]:
		Pen.stroke(h,Vector3(.15*s,.394,-.042),Vector3(.255*s,.29,-.069),Vector3(.203*s,.053,-.082),.051,.042,hair)
		Pen.stroke(h,Vector3(.129*s,.411,-.061),Vector3(.229*s,.315,-.17),Vector3(.195*s,.121,-.145),.044,.033,dark)
	# Each layer has its own sweep and tip, including the colored undercut.
	for j in 5:
		Pen.stroke(h,Vector3(.123,.361,-.089),Vector3(-.13,.28+j*.034,.022),Vector3(-.265-j*.01,.091+j*.068,.045),.072,.103,mid if j%2 else hair)
	for j in 3:
		Pen.stroke(h,Vector3(.148,.353,-.121),Vector3(.207,.296+j*.025,-.137),Vector3(.249,.137+j*.043,-.026),.043,.037,hair)
	for j in 3:
		Pen.stroke(h,Vector3(.119,.37,-.143),Vector3(.117-j*.055,.279,-.241),Vector3(.024-j*.062,.19+j*.025,-.223),.034,.019,accent if j==0 else hair)
	Pen.stroke(h,Vector3(.133,.36,-.122),Vector3(-.036,.31,-.258),Vector3(-.219,.156,-.103),.052,.025,accent)
	Pen.stroke(h,Vector3(.14,.36,-.148),Vector3(-.06,.32,-.261),Vector3(-.234,.178,-.112),.036,.025,dark)
	Pen.stroke(h,Vector3(.13,.38,-.135),Vector3(-.092,.327,-.239),Vector3(-.243,.23,-.111),.053,.035,accent)
	for j in 4:
		Pen.stroke(h,Vector3(.131,.368,-.134),Vector3(.069,.228+.064*j,-.309),Vector3(-.324+j*.014,.342+.05*j,-.056+j*.063),.056,.046,mid if j==1 else hair)
	Pen.stroke(h,Vector3(.131,.361,-.161),Vector3(.042,.26,-.267),Vector3(-.242,.356,-.116),.004,.004,Color(hair).lightened(.21))
	Pen.stroke(h,Vector3(.117,.362,-.073),Vector3(.186,.462,-.024),Vector3(.031,.585,.041),.044,.062,hair)
	Pen.stroke(h,Vector3(.126,.37,-.088),Vector3(.086,.481,-.013),Vector3(-.183,.553,.126),.071,.082,mid)
	Pen.stroke(h,Vector3(.131,.35,-.171),Vector3(.18,.38,-.145),Vector3(.101,.419,-.102),.011,.009,accent)

static func eyes(a,v,s,tint,shade):
	var h=a.head
	var socket=a.joint(h,Vector3(.086*s,.172,-.188))
	socket.rotation.y=-s*.408
	socket.rotation.z=s*[.012,-.05,.128,-.115][v[2]]
	var eye=a.joint(socket,Vector3.ZERO)
	a.eyes.append(eye)
	a.openness=[.91,1.06,.72,.87][v[2]]
	eye.scale.y=a.openness
	a.shape(eye,Vector3.ZERO,Vector3(.116,.077,.02),"fff8f4")
	a.shape(eye,Vector3(-.002*s,.003,-.008),Vector3(.074,.084,.015),BLACK)
	a.shape(eye,Vector3(-.002*s,-.003,-.014),Vector3(.063,.069,.011),Color(tint).darkened(.31))
	a.shape(eye,Vector3(-.002*s,-.017,-.019),Vector3(.054,.04,.007),Color(tint).lightened(.26))
	a.shape(eye,Vector3(-.002*s,.006,-.022),Vector3(.031,.057,.005),BLACK)
	a.shape(eye,Vector3(.014,.019,-.027),Vector3(.016,.02,.004),"fffdf2")
	a.shape(eye,Vector3(-.013,-.019,-.026),Vector3(.009,.008,.003),"fffee9")
	Pen.stroke(eye,Vector3(.061*s,.024,-.019),Vector3(.014*s,.065,-.026),Vector3(-.061*s,.015,-.018),.007,.005,BLACK)
	Pen.stroke(eye,Vector3(.039*s,.034,-.021),Vector3(.054*s,.035,-.018),Vector3(.073*s,.043,-.016),.006,.004,BLACK)
	Pen.stroke(eye,Vector3(.047*s,-.019,-.013),Vector3(.043*s,-.031,-.016),Vector3(.018*s,-.034,-.015),.002,.002,"895050")
	var brow=a.joint(socket,Vector3(0,.071,.005))
	brow.rotation.z=[0.,.19,.34,-.21][v[4]]*s
	Pen.stroke(brow,Vector3(-.046*s,0,-.008),Vector3(.003*s,.022,-.015),Vector3(.062*s,-.003,-.006),.005,.003,shade)
	return socket
