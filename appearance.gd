extends RefCounted
const Portrait=preload("res://portrait.gd")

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
	["Moon silver","Ink","Cinnamon","Wheat","Indigo","Rose","Seafoam","Chestnut","Raven / teal","Ash / rose","Midnight / lilac"],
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
const HAIR=["d3d7f5","242139","ac4a30","efc977","46458c","d87897","6dbba6","653b30","21262e","3b3345","20203b"]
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
	if style==0:
		var accents={"21262e":"00aca7","3b3345":"f6839d","20203b":"b490ff"}
		Portrait.windswept(a,hair,accents.get(hair,Color(hair).lightened(.22)))
		return
	preload("res://profiles.gd").form(head,0,0,0,[[.061,.177,.103,.119],[.188,.22,.171,.079],[.292,.237,.222,.03],[.402,.168,.17,.013],[.47,.091,.114],[.493,0,0]],hair,24)
	for j in 13:
		var theta=(j-6)*.274
		var side=Vector3(sin(theta),0,cos(theta))
		var length=(.79 if style==2 else (.29 if style==1 else .415))+.052*sin(j*4.)
		lock_of_hair(head,Vector3.UP*.425+side*.12,Vector3.DOWN*length+side*.127,side*.042,.071,.054,shade if j%3==0 else hair)
	for i in range(-4,5):
		var length=.209+.023*cos(i*3.1)+abs(i)*.001
		if style==1: length*=.67
		if style==4 and i>1: length+=.043
		var dx=(-.107 if style==4 else .063)*cos(i*.31)
		var start=Vector3(i*.041-dx*.55,.46-.004*i*i,-.077+.002*i*i)
		lock_of_hair(head,start,Vector3(dx,-length,-.15+.003*i*i),Vector3(.012,0,-.048),.064,.041,hair if i%3 else Color(hair).lightened(.12))
	for s in [-1,1]:
		lock_of_hair(head,Vector3(s*.176,.392,-.057),Vector3(s*.029,-.364,-.063),Vector3(s*.042,0,-.015),.053,.063,hair)
	if style in [3,5]:
		for s in ([-1,1] if style==3 else [0]):
			var base=Vector3(s*.209,.057,0)
			a.shape(a.tail,base,Vector3(.122,.107,.118),"ffc362")
			for j in range(-1,2):
				lock_of_hair(a.tail,base,Vector3(s*.12+.041*j,-.64+.04*j,.08),Vector3(s*.086+.025*j,0,.135),.079,.084,hair if j else shade)


static func face(a,v,hair,shade,metal):
	var h=a.head
	var skin=SKINS[v[1]]
	h.scale=Vector3([.92,.875,1.,.98][v[0]],[.93,1.,.91,.94][v[0]],.96)
	# Broad cheekbones, tapered chin and a rounded cranium.
	preload("res://profiles.gd").form(h,0,0,0,[[-.054,.008,.012,-.104],[-.029,.072,.087,-.067],[.021,.143,.161,-.02],[.091,.192,.19,-.004],[.137,.211,.2],[.208,.222,.202],[.314,.182,.168],[.39,.045,.055],[.395,.0,.0]],skin,28)
	if v[0]==3: a.shape(h,Vector3.UP*.089,Vector3(.378,.246,.316),skin)
	var nose=[.013,.024,.018][v[5]]
	a.shape(h,Vector3(0,.111,-.197),Vector3(nose,nose*1.15,.015),Color(skin).darkened(.09))
	preload("res://atelier_mesh.gd").stroke(h,Vector3(-.04,.051,-.188),Vector3(0,[.047,.031,.066,.045][v[6]],-.201),Vector3(.041,.051,-.188),.0023 if v[6]!=3 else .005,.002,"914545",Vector3.BACK,false)
	for s in [-1,1]:
		var eye=Portrait.eyes(a,v,s,IRIS[v[3]],shade)
		if v[7]==1:
			for i in 4: a.shape(eye,Vector3((.002+i*.012)*s,-.051+.009*sin(i*2.),-.006),Vector3.ONE*.005,Color(skin).darkened(.31))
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
	var steel=["a8b7c6","b08465","839aba","74b6b7","b6c3de"][rank]
	if rank or d.guard:
		for s in [-1,1]:
			var p=a.arms[int(s>0)][0]
			for j in maxi(1,rank):
				var y=.087-j*.055
				var r=.132+.017*sin(j*1.2)
				preload("res://profiles.gd").form(p,0,y,0,[[-.052,r,r+.018],[-.047,r+.005,r+.021],[-.012,r,r+.01],[.016,r-.027,r-.018]],steel,16)
			if d.guard:
				preload("res://profiles.gd").form(a.arms[int(s>0)][1],0,-.13,0,[[-.11,.083,.091],[.09,.091,.103]],"b1c7d6",14)
		if rank>=3: a.shape(a.body,Vector3(0,.22,-.201),Vector3(.05,.05,.025),"7ffbfa",0).rotation.z=.785
	if d.boots:
		for pair in a.legs:
			a.shape(pair[1],Vector3(0,-.196,0),Vector3(.183,.39,.201),"824833",3)
			a.shape(pair[1],Vector3.DOWN*.033,Vector3(.194,.054,.216),trim,3)
	if d.prism: a.shape(a.body,Vector3(0,.412,-.223),Vector3(.07,.098,.061),"70ffff")
