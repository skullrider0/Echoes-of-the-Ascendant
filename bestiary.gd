extends Node3D

const SPECIES=["Dew Slime","Rune Golem","Vampire Bat","Vampire"]
const DARK="201b38"
const GOLD="ecb363"
const RED="d92152"
var kind
var body
var arms=[]
var legs=[]
var mantle=[]
var wound=0.
var swing=0.
var phase=0.
var flash
var g

func form(p,x,y,z,rings,c,n=9):
	return preload("res://profiles.gd").form(p,x,y,z,rings,c,n,flash)

func gem(p,x,y,z,w,h,d,c,n=6):
	return form(p,x,y,z,[[-h,0,0],[-h*.48,w*.86,d*.86],[h*.28,w,d],[h,0,0]],c,n)

func build(world,type,accent,boss):
	g=world
	kind=type
	flash=StandardMaterial3D.new()
	flash.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	flash.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	flash.albedo_color=Color(1,.4,.45,0)
	body=g.group(self,Vector3.ZERO)
	phase=position.x+global_position.z
	match kind:
		0:
			form(body,0,0,0,[[.02,0,0],[.04,.54,.43],[.24,.72,.56],[.54,.61,.51],[.82,.43,.38],[.98,.16,.15,.1],[1.25,0,0,.3]],accent,18)
			form(body,0,.08,0,[[0,.56,.45],[.07,.68,.55],[.12,.69,.54]],"247694",18)
			gem(body,0,.41,-.555,.05,.028,.022,DARK)
			gem(body,-.29,.74,-.33,.104,.044,.028,"fffac7").rotation.z=.48
			for s in [-1,1]:
				gem(body,s*.206,.49,-.498,.069,.122,.036,DARK,10)
				gem(body,s*.191,.542,-.53,.023,.032,.01,"fffac7")
				gem(body,s*.333,.39,-.486,.074,.027,.018,"ffa2a3")
				gem(body,s*.52,.66,.03,.144,.33,.09,"65ffe5").rotation.z=-s*.84
		1:
			var slate="465272"
			form(body,0,0,0,[[.7,.24,.18],[1.13,.4,.29],[1.56,.71,.36],[1.77,.52,.3],[1.8,0,0]],slate,8)
			gem(body,0,1.4,-.35,.254,.37,.12,GOLD,4)
			gem(body,0,1.4,-.42,.164,.26,.105,"65ffe5",4)
			gem(body,0,1.92,-.1,.36,.41,.32,DARK)
			gem(body,0,1.95,-.41,.23,.055,.03,"65ffe5")
			for s in [-1,1]:
				gem(body,.28*s,2.11,0,.11,.41,.134,accent).rotation.z=-s*.36
				var arm=g.group(body,Vector3(s*.68,1.54,0))
				arms.append(arm)
				gem(arm,0,0,0,.4,.44,.4,accent,7)
				gem(arm,0,-.38,0,.19,.27,.2,"65ffe5")
				form(arm,0,-.42,0,[[-.77,0,0],[-.65,.34,.38,-.12],[-.21,.38,.36],[0,.18,.19]],slate,7)
				for j in 3: gem(arm,(j-1)*.17,-.96,-.35,.094,.17,.13,accent)
				var leg=g.group(self,Vector3(.31*s,.82,0))
				legs.append(leg)
				gem(leg,0,-.26,0,.21,.38,.22,DARK)
				form(leg,0,0,0,[[-.82,.3,.38,-.09],[-.54,.26,.3],[-.29,.28,.3],[-.24,0,0]],slate,7)
				gem(leg,0,-.38,-.28,.09,.16,.05,"65ffe5")
		2:
			gem(body,0,0,0,.36,.52,.3,"403153",12)
			gem(body,0,.1,-.12,.39,.33,.31,DARK,12)
			for s in [-1,1]:
				gem(body,s*.24,.4,0,.155,.47,.135,"593f78").rotation.z=-s*.37
				gem(body,s*.27,.49,-.105,.067,.248,.056,RED).rotation.z=-s*.37
				gem(body,s*.147,.114,-.402,.105,.044,.043,"ff3261").rotation.z=s*.4
				gem(body,s*.08,-.078,-.39,.037,.119,.037,"fffac7")
				var wing=g.group(body,Vector3(.27*s,.016,0))
				arms.append(wing)
				# Separate membrane panels with a scalloped trailing edge.
				for j in 3:
					var x=s*(.19+j*.39)
					var h=[.68,.8,.54][j]
					form(wing,x,.04+j*.04,0,[[-h*.7,.235,.018,.23],[-h*.32,.162,.027,.15],[h*.44,.24,.056],[h*.59,.1,.03]],"95345c" if j!=1 else "b34568",4)
					gem(wing,x+s*.18,.03,.06,.05,h*.73,.05,DARK).rotation.z=.23*s
				gem(wing,.58*s,.42,0,.72,.093,.087,DARK).rotation.z=.16*s
		3:
			form(body,0,0,0,[[.4,.44,.31,.09],[.92,.23,.16],[1.33,.31,.2],[1.46,.18,.14]],"262139",10)
			form(body,0,0,0,[[1.36,.31,.25,.08],[1.69,.55,.3,.18]],"8b1846",8)
			form(body,0,1.47,-.06,[[0,.04,.07,-.1],[.13,.16,.16],[.32,.17,.16],[.4,.08,.09]],"ffe2da",12)
			gem(body,0,1.8,.012,.226,.211,.23,"302344",12)
			gem(body,0,1.34,-.213,.077,.12,.053,"ff3261",4)
			for s in [-1,1]:
				gem(body,s*.079,1.672,-.213,.056,.017,.016,"ff3261").rotation.z=.17*s
				gem(body,s*.139,1.77,-.174,.057,.183,.054,DARK).rotation.z=s*.24
				gem(body,s*.175,1.69,-.025,.05,.14,.05,"ffe2da").rotation.z=-s*.89
				gem(body,s*.12,1.16,-.17,.028,.25,.021,GOLD).rotation.z=-s*.39
				var cape=g.group(body,Vector3(.17*s,1.35,.16))
				mantle.append(cape)
				form(cape,0,0,0,[[-1.24,.42,.056,.36],[-.86,.34,.09,.28],[0,.17,.1]],"851637",6).rotation.z=s*.29
				var arm=g.group(body,Vector3(s*.31,1.35,0))
				arms.append(arm)
				gem(arm,0,0,0,.17,.129,.19,GOLD)
				gem(arm,0,-.31,0,.105,.4,.13,DARK)
				gem(arm,0,-.689,-.062,.063,.153,.059,"ffe2da")
				var leg=g.group(self,Vector3(.129*s,.78,0))
				legs.append(leg)
				gem(leg,0,-.36,0,.102,.454,.11,DARK)
				gem(leg,0,-.7,-.06,.099,.093,.183,"362635")
	if boss:
		for j in 5:
			gem(body,(j-2)*.113,2.14,-.025,.079,.205 if j%2==0 else .14,.084,GOLD).rotation.z=(2-j)*.19
	pose(0,false,1.)

func pose(dt,running,cool):
	phase+=dt*(11. if running else 3.)
	wound=maxf(0,wound-dt)
	swing=maxf(0,swing-dt)
	var recoil=sin(PI*wound/.29)
	var wind=clampf(1.-cool/.52,0.,1.)
	var hit=sin(PI*swing/.32)
	var step=sin(phase)*float(running)
	var bob=absf(step)*.11+.017*sin(phase)
	body.position=Vector3(0,bob,.24*recoil+.14*wind-.46*hit)
	body.rotation=Vector3(.23*wind-.61*hit+.38*recoil,.13*step,.15*recoil)
	flash.albedo_color=Color(1,.48,.46,.52*recoil)
	if kind==0:
		body.position.y+=absf(step)*.21
		var squash=1.+.11*sin(phase*2)-.34*wind+.27*hit-.21*recoil
		body.scale=Vector3(1./sqrt(squash),squash,1./sqrt(squash))
	elif kind==2:
		body.position.y+=1.37+.16*sin(phase)-.54*hit
		for i in 2: arms[i].rotation.z=(1 if i else -1)*(.72*sin(phase*2.4)+wind*.45-hit)
	else:
		for i in 2:
			var sign_side=1 if i else -1
			legs[i].rotation.x=step*.67*sign_side
			arms[i].rotation.x=-step*.62*sign_side+wind*2.4+hit*1.45-recoil*.4
			arms[i].rotation.z=sign_side*(.14+wind*.56)
			if mantle: mantle[i].rotation.x=-.22*absf(step)-.4*hit-.1*sin(phase)
