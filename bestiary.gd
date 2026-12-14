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
	var cache=preload("res://creature_mesh.gd")
	var key=str(kind,"/",accent if kind<2 else "", "/",boss)
	if not cache.templates.has(key):
		match kind:
			0: dew(accent)
			1: golem(accent)
			2: bat()
			3: vampire(boss)
		cache.remember(key,self)
		# Replace temporary authoring joints with the same runtime rig as
		# subsequent instances.
		for pivot in arms+legs+mantle: pivot.free()
		arms.clear()
		legs.clear()
		mantle.clear()
	cache.equip(key,self)
	pose(0,false,1.)

const Pen=preload("res://atelier_mesh.gd")
func dew(accent):
	var deep=Color(accent).darkened(.38)
	var jelly=form(body,0,0,0,[[.018,0,0],[.043,.46,.38],[.089,.59,.47],[.18,.679,.55],[.287,.698,.557],[.435,.64,.537],[.54,.607,.516],[.701,.523,.445],[.832,.412,.364],[.93,.272,.248],[.97,.168,.149,.043],[1.043,.086,.086,.096],[1.187,0,0,.216]],accent,32)
	jelly.material_override.rim_enabled=true
	jelly.material_override.rim=.79
	jelly.material_override.roughness=.23
	form(body,0,0,0,[[.044,.47,.394],[.088,.605,.479],[.156,.673,.54],[.187,.683,.55]],deep,32)
	for s in [-1,1]:
		var eye=g.group(body,Vector3(.207*s,.492,-.494))
		eye.rotation.y=-s*.29
		form(eye,0,0,0,[[-.123,0,0],[-.103,.049,.031],[-.043,.069,.045],[.063,.067,.044],[.11,.044,.029],[.124,0,0]],DARK,14)
		gem(eye,0,-.065,-.041,.042,.031,.008,"479ac9",12)
		gem(eye,-.018,.05,-.04,.024,.035,.013,"fffac7",10)
		gem(eye,.025,-.022,-.048,.01,.011,.009,"ffffff")
		gem(body,s*.334,.362,-.488,.069,.021,.016,"ff9899",10)
		Pen.stroke(body,Vector3(0,.389,-.559),Vector3(.041*s,.332,-.565),Vector3(.098*s,.394,-.557),.009,.008,DARK,Vector3.BACK,false)
		for j in 2:
			var base=Vector3(.406*s,.615,.04)
			var tip=Vector3((.63+.15*j)*s,1.056-.27*j,.033)
			Pen.stroke(body,base,Vector3(.623*s,.72,.085),tip,.116,.072,deep)
			Pen.stroke(body,base,Vector3(.625*s,.723,.04),tip,.08,.054,"65ffe5")
	for i in 4:
		gem(body,-.268+i*.078,.747+.036*i,-.346,.054-i*.012,.029-i*.006,.021,"fffac7",10).rotation.z=.45

func golem(accent):
	var stone="485575"
	var pale=Color(accent).lerp(Color("adb3cd"),.56)
	form(body,0,0,0,[[.7,.24,.18],[1.13,.4,.29],[1.56,.71,.36],[1.77,.52,.3],[1.8,0,0]],DARK,10)
	for i in 3:
		var w=.37+.048*i
		form(body,0,.834+i*.115,0,[[-.061,w-.063,.26],[.02,w,.34],[.052,w,.34],[.078,w-.023,.31]],stone,10)
	form(body,0,0,0,[[1.691,.175,.199,-.12],[1.88,.31,.31,-.12],[2.16,.325,.27,-.063],[2.32,.129,.12],[2.36,0,0]],stone,10)
	gem(body,0,1.987,-.419,.279,.124,.052,DARK,8)
	gem(body,0,1.972,-.467,.189,.037,.014,"65ffe5")
	for j in 3:
		gem(body,0,1.412,-.394-.072*j,.358-j*.064,.425-j*.067,.126,[GOLD,DARK,"65ffe5"][j],6)
	for s in [-1,1]:
		Pen.stroke(body,Vector3(.213*s,2.083,0),Vector3(.42*s,2.213,.02),Vector3(.51*s,2.56,.097),.126,.14,pale)
		Pen.shield(body,[Vector3(.028*s,2.051,-.46),Vector3(.347*s,2.26,-.205),Vector3(.295*s,2.051,-.286),Vector3(.082*s,2.011,-.456)],Vector3(.21*s,2.131,-.426),GOLD)
		for j in 2:
			var plate=g.group(body,Vector3(.388*s,1.33+j*.21,-.228))
			plate.rotation.z=.44*s
			Pen.shield(plate,[Vector3(-.272,.038,-.041),Vector3(-.218,.159,0),Vector3(.247,.13,0),Vector3(.29,-.052,.027),Vector3(.02,-.17,-.055)],Vector3(0,.022,-.226),stone if j==0 else pale)
			gem(plate,0,-.106,-.124,.186,.023,.026,"65ffe5")
		var arm=g.group(body,Vector3(s*.735,1.564,0))
		arms.append(arm)
		gem(arm,0,-.342,0,.193,.294,.195,"65ffe5")
		form(arm,0,0,0,[[-.261,.261,.252],[-.158,.382,.394],[.134,.368,.371],[.332,.261,.242],[.392,0,0]],stone,7)
		for j in 3:
			gem(arm,s*(.073+.117*j),.257-j*.074,0,.142,.293-j*.031,.175,pale).rotation.z=-s*(.34+j*.26)
		for j in 3: gem(arm,0,0,-.343-j*.04,.21-.066*j,.22-.07*j,.054,[GOLD,DARK,"65ffe5"][j],4)
		for j in 2:
			form(arm,0,-.505-j*.235,0,[[-.176,.285,.33,-.09],[.033,.349,.351],[.136,.241,.25]],stone if j else pale,8)
			form(arm,0,-.505-j*.235,0,[[-.06,.349,.361,-.043],[-.033,.36,.373,-.033]],GOLD if j else DARK,8)
		for j in 4: gem(arm,(j-1.5)*.145,-.986,-.211,.098,.204,.196,stone,7)
		var leg=g.group(self,Vector3(.31*s,.82,0))
		legs.append(leg)
		gem(leg,0,-.234,0,.209,.398,.227,DARK)
		form(leg,0,0,0,[[-.82,.298,.404,-.116],[-.704,.32,.392,-.086],[-.555,.224,.246],[-.298,.27,.301],[-.218,.166,.165]],stone,8)
		gem(leg,0,-.369,-.266,.199,.202,.091,pale)
		gem(leg,0,-.381,-.352,.072,.113,.03,"65ffe5",4)
		for j in 3: gem(leg,.154*(j-1),-.717,-.403,.117,.146,.192,stone)

func membrane(wing,s):
	var points=[Vector3(0,-.28,.12),Vector3(.376,-.55,.136),Vector3(.817,-.413,.088),Vector3(1.299,-.202,.035),Vector3(1.476,.609,-.095)]
	var wrist=Vector3(.524,.45,-.062)
	for i in 4:
		var left=points[i]
		var right=points[i+1]
		var mesh=SurfaceTool.new()
		mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in 13:
			var u=k/12.
			var edge=left.lerp(right,u)+Vector3(-.117 if i==3 else 0.,.172 if i<3 else .082,.039)*sin(u*PI)
			for h in 6:
				var v=h/5.
				var p=wrist.lerp(edge,v)
				p.z+=.132*sin(u*PI)*sin(v*PI)
				p.x*=s
				mesh.add_vertex(p)
		for k in 12:
			for j in 5:
				var a=k*6+j
				for idx in [a,a+1,a+7,a,a+7,a+6]: mesh.add_index(idx)
		Pen.finish(mesh,wing,["64224e","8d2556","af3461","78204f"][i])
	wrist.x*=s
	for pt in points:
		pt.x*=s
		Pen.stroke(wing,wrist,wrist.lerp(pt,.52),pt,.041,.036,DARK)
	Pen.stroke(wing,Vector3.ZERO,Vector3(.192*s,.457,-.064),wrist,.071,.084,"46305b",Vector3.BACK,false)
	Pen.stroke(wing,wrist,Vector3(.898*s,.365,-.062),Vector3(1.476*s,.609,-.095),.069,.071,DARK)
	Pen.stroke(wing,wrist,Vector3(.482*s,.588,-.07),Vector3(.616*s,.724,-.03),.048,.048,"f0b787")

func bat():
	form(body,0,0,0,[[-.567,0,0],[-.29,.248,.262],[.107,.355,.31],[.336,.258,.266],[.434,0,0]],"392552",16)
	form(body,0,.085,-.12,[[-.222,.058,.059,-.108],[-.125,.345,.275],[.081,.363,.298],[.228,.26,.229],[.282,0,0]],DARK,16)
	for s in [-1,1]:
		var wing=g.group(body,Vector3(.225*s,.024,0))
		arms.append(wing)
		membrane(wing,s)
		for j in 2:
			Pen.stroke(body,Vector3(s*.207,.151,-.01-.058*j),Vector3(s*.302,.395,-.059-.087*j),Vector3(s*.456,.752,-.048),.184-.063*j,.124-.069*j,"5c4176" if not j else "de6481")
		gem(body,s*.154,.114,-.399,.113,.085,.043,"ff3261",12).rotation.z=s*.36
		gem(body,s*.141,.118,-.441,.026,.066,.011,DARK)
		gem(body,s*.168,.15,-.44,.021,.024,.008,"fffac7")
		gem(body,s*.074,-.078,-.372,.035,.123,.036,"fffac7")
		for j in 3:
			Pen.stroke(body,Vector3(s*.161,-.08,-.232),Vector3(s*(.049+.132*j),-.169,-.29),Vector3(s*(.065+.149*j),-.367+.116*j,-.215),.09,.056,"744367")
			gem(body,s*(.07+.039*j),-.419,-.084,.029,.123,.063,"e4bba7")
	gem(body,0,.021,-.411,.068,.048,.033,"d97c8f")
	gem(body,0,-.202,-.339,.074,.105,.036,"ff3261",4)

func vampire(boss):
	var pale="f1d2d1"
	var wine="811940" if not boss else "611d68"
	form(body,0,0,0,[[.434,.34,.227,.047],[.839,.19,.156],[1.071,.186,.165],[1.322,.304,.178],[1.438,.174,.127]],"242035",18)
	form(body,0,0,0,[[1.339,.207,.166,.053],[1.469,.354,.195,.115],[1.704,.452,.273,.223]],wine,16)
	form(body,0,1.474,-.061,[[-.042,.018,.02,-.077],[.018,.098,.119,-.021],[.119,.148,.148],[.241,.164,.154],[.34,.108,.102],[.359,0,0]],pale,24)
	form(body,0,1.5,0,[[.061,.137,.106,.078],[.226,.189,.185,.046],[.348,.154,.153],[.431,.024,.022]],"252036",20)
	for j in 3:
		form(body,0,.9+j*.033,0,[[0,.213,.174],[.026,.212,.174]],GOLD if j==1 else wine,18)
	for j in 5:
		gem(body,0,1.031+j*.062,-.179,.015,.016,.013,GOLD)
	for s in [-1,1]:
		gem(body,s*.073,1.629,-.202,.051,.026,.013,"ff3261",12).rotation.z=s*.19
		gem(body,s*.07,1.629,-.218,.012,.023,.005,DARK)
		Pen.stroke(body,Vector3(s*.031,1.648,-.22),Vector3(s*.071,1.678,-.221),Vector3(s*.141,1.658,-.18),.008,.006,DARK)
		Pen.stroke(body,Vector3(.132*s,1.604,-.058),Vector3(.197*s,1.598,-.009),Vector3(.26*s,1.766,.03),.043,.043,pale)
		gem(body,s*.172,1.539,-.07,.024,.066,.025,GOLD,4)
		for j in 4:
			Pen.stroke(body,Vector3(s*.013,1.874,-.071),Vector3(s*(.047+j*.047),1.831,-.248+j*.031),Vector3(s*(.082+j*.037),1.688-j*.091,-.181+j*.045),.058,.043,"363049" if j%2 else DARK)
		Pen.stroke(body,Vector3(s*.18,1.374,-.123),Vector3(s*.086,1.189,-.213),Vector3(0,1.07,-.186),.034,.018,wine)
		Pen.stroke(body,Vector3(s*.196,1.379,-.127),Vector3(s*.109,1.153,-.214),Vector3(0,1.064,-.194),.006,.006,GOLD,Vector3.BACK,false)
		Pen.stroke(body,Vector3(s*.092,.893,-.158),Vector3(s*.121,.62,-.221),Vector3(s*.257,.305,-.192),.087,.033,wine)
		var cape=g.group(body,Vector3(.132*s,1.386,.124))
		mantle.append(cape)
		for j in 4:
			Pen.stroke(cape,Vector3(.031*j*s,0,.024),Vector3(.128*j*s,-.899,.303),Vector3((.123+j*.167)*s,-1.294+.053*j,.502),.166,.062,wine if j%2 else Color(wine).darkened(.27))
		var arm=g.group(body,Vector3(s*.293,1.34,0))
		arms.append(arm)
		form(arm,0,0,0,[[-.612,.076,.078],[-.337,.069,.08],[-.116,.115,.138],[.052,.088,.123]],DARK,12)
		for j in 2:
			form(arm,0,-.048*j,0,[[-.047,.149,.147],[-.028,.151,.151],[.088,.087,.096],[.104,0,0]],GOLD if not j else wine,10)
			form(arm,0,-.601+j*.048,0,[[0,.091,.09],[.026,.094,.089]],GOLD if j else wine,12)
		gem(arm,0,-.661,-.026,.066,.104,.066,pale)
		for j in 4: gem(arm,0,-.733,j*.022-.059,.026,.081,.015,pale)
		var leg=g.group(self,Vector3(.127*s,.79,0))
		legs.append(leg)
		form(leg,0,0,0,[[-.753,.079,.083],[-.407,.067,.078],[-.126,.103,.109],[.05,.085,.103]],DARK,12)
		form(leg,0,-.41,0,[[0,.09,.109],[.046,.103,.112]],GOLD,12)
		gem(leg,0,-.705,-.063,.103,.098,.185,"362635")
	Pen.stroke(body,Vector3(-.039,1.546,-.201),Vector3(0,1.54,-.221),Vector3(.043,1.562,-.202),.004,.004,RED)
	for j in 2: gem(body,0,1.321,-.206-j*.019,.067-j*.025,.104-j*.036,.034,GOLD if not j else "ff3261",4)
	if boss:
		for j in 7:
			gem(body,(j-3)*.068,1.954,-.052,.056,.197 if j%2 else .104,.079,GOLD).rotation.z=(3-j)*.178
		gem(body,0,1.955,-.135,.053,.087,.046,"ff3261",4)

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
		body.position.y+=1.16+.16*sin(phase)-.54*hit
		for i in 2: arms[i].rotation.z=(1 if i else -1)*(.72*sin(phase*2.4)+wind*.45-hit)
	else:
		for i in 2:
			var sign_side=1 if i else -1
			legs[i].rotation.x=step*.67*sign_side
			arms[i].rotation.x=-step*.62*sign_side+wind*2.4+hit*1.45-recoil*.4
			arms[i].rotation.z=sign_side*(.14+wind*.56)
			if mantle: mantle[i].rotation.x=-.22*absf(step)-.4*hit-.1*sin(phase)
