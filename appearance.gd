extends RefCounted

const FIELDS=["Face shape","Skin tone","Eye shape","Eye color","Brows","Nose","Mouth","Face detail","Hair style","Hair color","Ear style","Facial hair","Frame","Height","Coat color","Scarf","Trim","Mantle"]
const OPTIONS=[
	["Oval","Long","Round","Angular"],
	["Porcelain","Honey","Warm","Bronze","Umber","Espresso"],
	["Almond","Wide","Focused","Soft"],
	["Teal","Amber","Violet","Jade","Ice","Chestnut","Rose"],
	["Straight","Arched","Determined","Gentle"],
	["Small","Straight","Button"],
	["Neutral","Smile","Solemn","Full"],
	["None","Freckles","Star","Cheek stripe","Glasses"],
	["Windswept","Short crop","Long layers","Twin tails","Side sweep","High ponytail","Shaved"],
	["Moon silver","Ink","Cinnamon","Wheat","Indigo","Rose","Seafoam","Chestnut"],
	["Human","Elven","Gold drops","Crystal studs"],
	["None","Chin tuft","Short beard","Mustache"],
	["Balanced","Slender","Broad"],
	["Standard","Petite","Tall"],
	["Cobalt","Charcoal","Ivory","Pine","Garnet","Aubergine","Ocean"],
	["Crimson","Sapphire","Ivory","Marigold","Mint","Black"],
	["Gold","Silver","Copper","Aqua"],
	["Split tails","Long cloak","Short jacket"]]
const SKINS=["ffdbc4","efbc93","d79771","b77556","8e563e","603e36"]
const IRIS=["14869e","dd8f26","8b5ccb","278962","4f9fed","834735","c24470"]
const HAIR=["d3d7f5","242139","ac4a30","efc977","46458c","d87897","6dbba6","653b30"]
const COATS=["264989","23243a","e2dfd2","175552","8c283c","5e416e","146a89"]
const SCARVES=["c53451","518ddd","ffeccd","f5ae3d","43d6b2","282534"]
const METALS=["ffcc71","e5efff","e89d78","79edd9"]

static func defaults(d):
	for i in FIELDS.size():
		if not d.has("look"+str(i)): d["look"+str(i)]=0

static func valid(obj):
	for i in FIELDS.size():
		if obj.get("look"+str(i),0)>=OPTIONS[i].size(): return false
	return true

static func profile(d):
	var out=[]
	for i in FIELDS.size(): out.append(d.get("look"+str(i),0))
	return out

# Elliptic cross-sections taper to a swept tip instead of a spherical hair cap.
static func lock_of_hair(parent,start,delta,bend,width,depth,tint):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 6:
		var t=j/5.
		var spine=start+t*delta+4.*t*(1.-t)*bend
		var radius=[.49,.88,1.,.84,.47,.025][j]
		for k in 8:
			var angle=k*TAU/8.
			st.add_vertex(spine+Vector3(width*cos(angle),0,depth*sin(angle))*radius)
	for j in 5:
		for k in 8:
			var a=8*j+k
			var b=8*j+(k+1)%8
			for ix in [a,a+8,b,b,a+8,b+8]: st.add_index(ix)
	st.generate_normals()
	var obj=MeshInstance3D.new()
	obj.mesh=st.commit()
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(tint)
	mat.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
	mat.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	obj.material_override=mat
	parent.add_child(obj)

static func hairdo(a,style,hair,shade):
	var head=a.head
	a.tail=a.joint(head,Vector3(0,.305,.196))
	if style==6: return
	a.shape(head,Vector3(0,.29,.072),Vector3(.515,.461,.457),hair)
	a.shape(head,Vector3(0,.2,.112),Vector3(.476,.394,.34),shade)
	for j in 13:
		var theta=(j-6)*.274
		var side=Vector3(sin(theta),0,cos(theta))
		var length=(.79 if style==2 else (.29 if style==1 else .415))+.052*sin(j*4.)
		lock_of_hair(head,Vector3.UP*.425+side*.12,Vector3.DOWN*length+side*.127,side*.093,.075,.074,shade if j%3==0 else hair)
	for i in range(-4,5):
		var length=.218+.023*cos(i*3.1)+abs(i)*.001
		if style==1: length*=.67
		if style==4 and i>1: length+=.105
		var dx=(-.114 if style==4 else .063)*cos(i*.31)
		var start=Vector3(i*.041-dx*.55,.471-.004*i*i,-.077+.002*i*i)
		lock_of_hair(head,start,Vector3(dx,-length,-.15+.003*i*i),Vector3(.012,0,-.048),.064,.041,hair if i%3 else Color(hair).lightened(.12))
	for s in [-1,1]:
		lock_of_hair(head,Vector3(s*.176,.392,-.057),Vector3(s*.029,-.364,-.063),Vector3(s*.042,0,-.015),.053,.063,hair)
	if style in [3,5]:
		for s in ([-1,1] if style==3 else [0]):
			var base=Vector3(s*.209,.057,0)
			a.shape(a.tail,base,Vector3(.122,.107,.118),"ffc362")
			for j in range(-1,2):
				lock_of_hair(a.tail,base,Vector3(s*.12+.041*j,-.64+.04*j,.08),Vector3(s*.086+.025*j,0,.135),.079,.084,hair if j else shade)
	if style==0:
		lock_of_hair(head,Vector3(.19,.555,.011),Vector3(-.19,-.155,.02),Vector3(-.034,.046,.01),.033,.036,hair)

static func face(a,v,hair,shade,metal):
	var h=a.head
	var skin=SKINS[v[1]]
	h.scale=Vector3([.92,.875,1.,.98][v[0]],[.93,1.,.91,.94][v[0]],.96)
	# Broad cheekbones, tapered chin and a rounded cranium.
	preload("res://profiles.gd").form(h,0,0,0,[[-.048,.016,.019,-.081],[-.02,.085,.107,-.045],[.06,.171,.175,-.01],[.137,.215,.2],[.208,.222,.202],[.314,.182,.168],[.39,.045,.055],[.395,.0,.0]],skin,28)
	if v[0]==3: a.shape(h,Vector3.UP*.089,Vector3(.378,.246,.316),skin)
	var nose=[.031,.052,.04][v[5]]
	a.shape(h,Vector3(0,.128,-.203),Vector3(nose,nose*1.15,.029),Color(skin).darkened(.09))
	for s in [-1,1]:
		a.shape(h,Vector3(s*.019,.079,-.191),Vector3(.045,.011 if v[6]!=3 else .022,.011),"a34d59").rotation.z=s*[0.,.21,-.21,0.][v[6]]
		var eye=a.joint(h,Vector3(.089*s,.164,-.194))
		eye.rotation.y=-s*.39
		eye.rotation.z=s*[.045,0.,.19,-.15][v[2]]
		eye.scale.y=[.89,1.07,.7,.91][v[2]]
		a.shape(eye,Vector3.ZERO,Vector3(.106,.099,.034),"fff8f8")
		a.shape(eye,Vector3(0,0,-.014),Vector3(.076,.097,.023),"21192e")
		a.shape(eye,Vector3(0,-.007,-.024),Vector3(.064,.08,.013),IRIS[v[3]])
		a.shape(eye,Vector3(0,.007,-.031),Vector3(.03,.059,.008),"21192e")
		a.shape(eye,Vector3(-.012,.024,-.038),Vector3.ONE*.019,"ffffff")
		a.shape(eye,Vector3(.011,-.028,-.034),Vector3.ONE*.009,"fffbee")
		a.shape(eye,Vector3(0,.045,-.009),Vector3(.13,.019,.037),"21192e").rotation.z=.12*s
		a.shape(eye,Vector3(.055*s,.048,-.011),Vector3(.048,.012,.017),"21192e").rotation.z=.41*s
		a.shape(eye,Vector3(.003,-.026,-.032),Vector3(.035,.011,.005),Color(IRIS[v[3]]).lightened(.5))
		a.shape(eye,Vector3(0,.079,.002),Vector3(.111,.017,.021),shade).rotation.z=[0.,.19,.34,-.21][v[4]]*s
		if v[7]==1:
			for i in 4: a.shape(eye,Vector3((.002+i*.012)*s,-.055+.008*sin(i*2.),-.006),Vector3.ONE*.009,Color(skin).darkened(.31))
		if v[7]==4:
			for y in [-1,1]:
				a.shape(eye,Vector3(0,.056*y,-.055),Vector3(.149,.009,.009),"29273b",0)
				a.shape(eye,Vector3(.073*y,0,-.055),Vector3(.01,.116,.009),"29273b",0)
		a.shape(h,Vector3(s*.221,.155,0),Vector3(.079,.121,.077),skin)
		if v[10]==1:
			a.shape(h,Vector3(s*.279,.189,0),Vector3(.084,.226,.068),skin,2).rotation.z=-s*1.05
		if v[10]>=2:
			a.shape(h,Vector3(s*.249,.083,-.061),Vector3(.043,.122 if v[10]==2 else .046,.045),metal if v[10]==2 else "49efee")
		if v[11]==3:
			a.shape(h,Vector3(.04*s,.099,-.199),Vector3(.096,.028,.023),shade).rotation.z=-.19*s
	if v[7]==2: a.shape(h,Vector3(.116,.104,-.17),Vector3(.032,.032,.016),metal,0).rotation.z=.785
	if v[7]==3: a.shape(h,Vector3(-.119,.11,-.168),Vector3(.022,.077,.017),"a34348",0).rotation.z=-.57
	if v[7]==4: a.shape(h,Vector3(0,.168,-.244),Vector3(.065,.011,.012),"29273b",0)
	if v[11] in [1,2]:
		a.shape(h,Vector3(0,.003,-.116),Vector3(.11 if v[11]==1 else .284,.109,.156),shade)
	hairdo(a,v[8],hair,shade)

static func gear(a,d,trim):
	var rank=d.coat
	var steel=["47435c","7f5b4c","455980","628687","54388b"][rank]
	if rank or d.guard:
		a.shape(a.body,Vector3.UP*.252,Vector3(.494,.288,.352),steel,3)
		for s in [-1,1]:
			a.shape(a.body,Vector3(s*.09,.285,-.161),Vector3(.178,.032,.031),trim,0).rotation.z=.43*s
			a.shape(a.body,Vector3(s*.094,.268,.152),Vector3(.213,.035,.053),trim,0).rotation.z=-.53*s
		for i in 2:
			var shoulder=a.arms[i][0]
			a.shape(shoulder,Vector3.DOWN*.034,Vector3(.241,.214,.272),steel)
			a.shape(shoulder,Vector3.DOWN*.084,Vector3(.242,.047,.279),trim,3)
			for j in rank:
				a.shape(shoulder,Vector3.DOWN*(.09+j*.04),Vector3(.204,.065,.212),steel,3)
			if d.guard: a.shape(a.arms[i][1],Vector3.DOWN*.134,Vector3(.157,.196,.165),"b1c7d6",3)
		if rank>=3: a.shape(a.body,Vector3(0,.22,-.195),Vector3(.084,.084,.028),"7ffbfa",0).rotation.z=.785
	if d.boots:
		for pair in a.legs:
			a.shape(pair[1],Vector3(0,-.196,0),Vector3(.183,.39,.201),"824833",3)
			a.shape(pair[1],Vector3.DOWN*.033,Vector3(.194,.054,.216),trim,3)
	if d.prism: a.shape(a.body,Vector3(0,.412,-.223),Vector3(.07,.098,.061),"70ffff")
