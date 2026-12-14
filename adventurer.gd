extends Node3D

# Local forward is -Z. The roll pivot is independent of the camera and aim.
var root
var body
var head
var cloth
var arms=[]
var legs=[]
var sword
var tail
var boots=[]
var phase=0.
var stride=0.
var armed=true
var game
const INK="222039"
const GOLD="ffcc71"
const SKIN="ffd7be"

func joint(parent,pos):
	return game.group(parent,pos)

func shape(parent,pos,size,c,k=1):
	return game.part(parent,pos,size,c,k)

func equip(parent):
	var grip=joint(parent,Vector3.ZERO)
	shape(grip,Vector3.ZERO,Vector3(.056,.35,.056),INK,3)
	shape(grip,Vector3.UP*.68,Vector3(.115,1.05,.042),"ceeaff",0)
	shape(grip,Vector3.UP*.71,Vector3(.037,1.08,.05),"32cdda",0)
	shape(grip,Vector3.UP*1.31,Vector3(.132,.22,.055),"edffff",2)
	for s in [-1,1]:
		shape(grip,Vector3(.105*s,.18,0),Vector3(.27,.055,.075),GOLD,0).rotation.z=.38*s
	shape(grip,Vector3.UP*.16,Vector3(.135,.135,.1),"00bdd6")
	shape(grip,-Vector3.UP*.19,Vector3.ONE*.085,GOLD)
	return grip

func build(world,hair,coat,style):
	game=world
	var dark=Color(coat).darkened(.46)
	var shade=Color(hair).darkened(.32)
	var lining=["d33e52","ffc058","58e6cb","ffabc8","ffce63"][style]
	root=joint(self,Vector3.UP*.91)
	body=joint(root,Vector3.ZERO)
	shape(body,Vector3.UP*.185,Vector3(.43,.5,.285),dark,3)
	shape(body,Vector3.UP*.33,Vector3(.48,.29,.305),coat)
	shape(body,Vector3.UP*.41,Vector3(.17,.22,.16),SKIN,3)
	# Embroidered split coat, belt, cross-body sash and satchel
	shape(body,Vector3(0,-.045,0),Vector3(.54,.26,.39),coat,3)
	shape(body,Vector3(0,-.165,0),Vector3(.55,.035,.4),GOLD,3)
	shape(body,Vector3(0,.23,-.144),Vector3(.068,.49,.04),"63394a",0).rotation.z=.78
	shape(body,Vector3.UP*.052,Vector3(.467,.093,.355),INK,3)
	shape(body,Vector3(0,.05,-.169),Vector3(.105,.09,.04),GOLD,0)
	shape(body,Vector3(-.215,.025,.075),Vector3(.13,.155,.15),"984e36",0)
	cloth=joint(body,Vector3(0,.375,.118))
	for s in [-1,1]:
		var flap=joint(cloth,Vector3(.084*s,0,0))
		flap.rotation.z=s*.15
		shape(flap,Vector3(0,-.385,0),Vector3(.244,.78,.055),dark,3)
		shape(flap,Vector3(0,-.761,0),Vector3(.245,.042,.056),GOLD,3)
		shape(flap,Vector3(0,-.5,.033),Vector3(.084,.084,.015),lining,0).rotation.z=.785
	for i in 2:
		var ribbon=joint(cloth,Vector3(.025,.058,.085))
		ribbon.rotation.z=.41+i*.34
		var size=.49-i*.135
		shape(ribbon,Vector3.DOWN*size*.5,Vector3(.093,size,.034),lining,0)
		shape(ribbon,Vector3.DOWN*(size-.039),Vector3(.095,.024,.036),GOLD,0)
	shape(body,Vector3.UP*.437,Vector3(.435,.145,.39),lining)
	shape(body,Vector3(0,.406,-.192),Vector3(.103,.105,.04),GOLD,0).rotation.z=.785
	head=joint(body,Vector3.UP*.487)
	shape(head,Vector3.UP*.169,Vector3(.445,.45,.411),SKIN)
	shape(head,Vector3(0,.241,.044),Vector3(.534,.524,.492),hair)
	shape(head,Vector3(0,.179,.102),Vector3(.491,.43,.383),shade)
	shape(head,Vector3(0,.098,-.19),Vector3(.054,.011,.013),"ae595e")
	for s in [-1,1]:
		var eye=joint(head,Vector3(.089*s,.167,-.185))
		eye.rotation.y=-s*.39
		shape(eye,Vector3.ZERO,Vector3(.106,.099,.034),"fff8f8")
		shape(eye,Vector3(0,0,-.014),Vector3(.069,.1,.025),INK)
		shape(eye,Vector3(0,-.012,-.025),Vector3(.055,.061,.011),"199eb4")
		shape(eye,Vector3(0,.007,-.031),Vector3(.029,.064,.009),INK)
		shape(eye,Vector3(-.011,.021,-.037),Vector3.ONE*.017,"ffffff")
		shape(eye,Vector3(0,.045,-.009),Vector3(.132,.021,.037),INK).rotation.z=.12*s
		shape(eye,Vector3(0,.078,.004),Vector3(.105,.015,.021),shade).rotation.z=.16*s
		shape(eye,Vector3(.034*s,-.055,0),Vector3(.064,.019,.012),"ffab9d")
		shape(head,Vector3(.204*s,.158,-.082),Vector3(.094,.35,.149),hair,1).rotation.z=PI-.12*s
		shape(head,Vector3(.229*s,.055,-.065),Vector3(.036,.086,.036),GOLD,3)
	for i in range(-3,4):
		var lock=shape(head,Vector3(i*.052,.338,-.154+.009*i*i),Vector3(.138,.196+.013*abs(i),.13),hair,1)
		shape(head,lock.position+Vector3(0,.076,.014),Vector3(.128,.144,.119),hair)
		lock.rotation=Vector3(.28,0,PI+.43-.12*i)
	for i in 11:
		var ang=i*.384-1.92
		var lock=shape(head,Vector3(.186*sin(ang),.241,.19*cos(ang)),Vector3(.147,.365,.166),hair if i%2 else shade,1)
		shape(head,lock.position+Vector3.UP*.157,Vector3(.155,.159,.16),hair if i%2 else shade)
		lock.rotation=Vector3(PI-.28*cos(ang),0,.3*sin(ang))
	tail=joint(head,Vector3(0,.31,.225))
	shape(tail,Vector3.ZERO,Vector3(.132,.135,.115),lining)
	shape(head,Vector3(.19,.325,-.142),Vector3(.062,.062,.044),GOLD,0).rotation.z=.78
	var length=[.34,.18,.22,.57,.12][style]
	shape(tail,Vector3(0,-length*.41,.065),Vector3(.171,length,.17),hair,3)
	shape(head,Vector3(.061,.463,.024),Vector3(.064,.194,.061),hair,2).rotation.z=-.9
	if style==3:
		shape(head,Vector3.UP*.375,Vector3(.87,.068,.81),dark)
		shape(head,Vector3.UP*.614,Vector3(.531,.57,.51),coat,2).rotation.z=-.23
	if style==1:
		shape(body,Vector3(0,.131,-.176),Vector3(.317,.489,.034),"874637",0)
	for s in [-1,1]:
		var hip=joint(root,Vector3(.122*s,-.02,0))
		shape(hip,Vector3.DOWN*.19,Vector3(.182,.424,.19),INK,3)
		var knee=joint(hip,Vector3.DOWN*.405)
		shape(knee,Vector3.DOWN*.191,Vector3(.149,.398,.164),"392940",3)
		shape(knee,Vector3.DOWN*.095,Vector3(.17,.052,.185),GOLD,3)
		boots.append(shape(knee,Vector3(0,-.403,-.047),Vector3(.165,.153,.286),INK))
		legs.append([hip,knee])
		var shoulder=joint(body,Vector3(.248*s,.34,0))
		shape(shoulder,Vector3.DOWN*.116,Vector3(.142,.32,.162),coat,3)
		shape(shoulder,Vector3.DOWN*.025,Vector3(.204,.195,.22),dark)
		shape(shoulder,Vector3.DOWN*.075,Vector3(.203,.04,.218),GOLD,3)
		var elbow=joint(shoulder,Vector3.DOWN*.286)
		shape(elbow,Vector3.DOWN*.126,Vector3(.123,.26,.138),INK,3)
		shape(elbow,Vector3.DOWN*.204,Vector3(.135,.047,.148),GOLD,3)
		var wrist=joint(elbow,Vector3.DOWN*.275)
		shape(wrist,Vector3.ZERO,Vector3(.114,.137,.134),INK)
		arms.append([shoulder,elbow,wrist])
	sword=equip(arms[1][2])
	armed=style in [0,2,4]
	pose(0.,false,0.,0,-1.)

# Each cut goes from guard to wind-up to follow-through and back.
static func swing(u):
	var wind=smoothstep(0.,.26,u)
	var cut=smoothstep(.26,.66,u)
	var recover=1.-smoothstep(.67,1.,u)
	return Vector2((wind-2.*cut)*recover,wind*recover)

func pose(dt,moving,roll,combo,u):
	stride=move_toward(stride,float(moving),dt*8.)
	phase+=dt*(3.+stride*9.)
	var step=sin(phase)*stride
	var tuck=smoothstep(0.,.24,roll)*(1.-smoothstep(.72,1.,roll))
	var spin=TAU*smoothstep(.07,.93,roll)
	root.position.y=.91+.04*abs(step)+.009*sin(phase)-.29*tuck+.36*sin(spin*.5)*tuck
	root.basis=Basis(Vector3.RIGHT,-spin)
	var swing_data=swing(u)
	var x=swing_data.x*(-1 if combo==1 else 1)
	var w=swing_data.y
	var high=combo==2
	body.rotation=Vector3(-.13*stride-.58*tuck+(.34*x if high else .06*x),-.115*step-(.18 if high else .68)*x,.055*step-.1*w)
	head.rotation=Vector3(.095*stride-.5*tuck,.37*x,0)
	cloth.rotation.x=-.21-.44*stride-.07*sin(phase*2)+.95*tuck
	tail.rotation.x=-.45-.47*stride+.16*sin(phase)
	for i in 2:
		var s=2*i-1
		legs[i][0].rotation.x=lerpf(.66*step*s+.14*stride,1.8+s*.13,tuck)
		legs[i][1].rotation.x=lerpf(-.06-.94*max(0.,s*cos(phase))*stride,-2.18,tuck)
		var shoulder=arms[i][0]
		shoulder.rotation=Vector3(-s*step*.49,.0,s*.127)
		arms[i][1].rotation.x=.27+.37*stride
		if i==1:
			shoulder.rotation=shoulder.rotation.lerp(Vector3(1.22+(.94*x if high else .21*x),(-.22 if high else -.84)*x,.19),w)
			arms[i][1].rotation.x+=.24*w
		else:
			shoulder.rotation.z-=.55*w
		shoulder.rotation.x=lerpf(shoulder.rotation.x,1.26,tuck)
		arms[i][1].rotation.x=lerpf(arms[i][1].rotation.x,1.34,tuck)
	# Orient in actor space but anchor the hilt at the moving wrist.
	var rest=Basis.from_euler(Vector3(-1.94,0,-.34))
	var attack=Basis(Vector3.UP,(-.23 if high else -1.32)*x)*Basis(Vector3.RIGHT,-1.57+(.96*x if high else .32*x))
	sword.global_basis=global_basis*rest.slerp(attack,w)
	if tuck>0.:
		# Keep the tumbling silhouette above the ground through toe-off and landing.
		var floor_y=global_position.y
		var low=head.global_position.y-.49
		for boot in boots: low=min(low,boot.global_position.y-.116)
		root.position.y+=max(0.,floor_y-low)*smoothstep(0.,.35,tuck)
	sword.visible=armed and tuck<.16
