extends RefCounted
# Share the rock shader and sample object-space stone grain across each outcrop.
static var materials={}
static func material(tint):
	if materials.has(tint): return materials[tint]
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
	render_mode cull_disabled;
	uniform vec3 mineral : source_color;
	varying vec3 p;
	float hash(vec3 q){
		q=fract(q*.1031);
		q+=dot(q,q.yzx+33.33);
		return fract((q.x+q.y)*q.z);
	}
	float noise3(vec3 v){
		vec3 i=floor(v);
		vec3 f=smoothstep(vec3(0.),vec3(1.),fract(v));
		vec2 d=vec2(0.,1.);
		return mix(mix(mix(hash(i),hash(i+d.yxx),f.x),mix(hash(i+d.xyx),hash(i+d.yyx),f.x),f.y),
			mix(mix(hash(i+d.xxy),hash(i+d.yxy),f.x),mix(hash(i+d.xyy),hash(i+d.yyy),f.x),f.y),f.z);
	}
	void vertex(){p=VERTEX;}
	void fragment(){
		float grit=noise3(p*79.);
		float grain=noise3(p*24.)*.36+noise3(p*7.)*.44+grit*.2;
		float fissure=abs(fract(p.y*2.+p.x*.7+grain*.98)-.5);
		float seam=smoothstep(.65,.73,noise3(p*3.4)+grain*.27-.08);
		vec3 stone=mix(vec3(.035,.036,.046),vec3(.37,.39,.4),grain*grain*1.6);
		stone*=.43+.57*smoothstep(.0,.048,fissure);
		ALBEDO=mix(stone,mineral*(.48+grit*.96),seam);
		METALLIC=seam*.53;
		ROUGHNESS=mix(.91,.32+grit*.32,seam);
		EMISSION=mineral*seam*.18;
	}"""
	mat.set_shader_parameter("mineral",Color(tint))
	materials[tint]=mat
	return mat

static func stone(parent,location,size,tint,index):
	var rng=RandomNumberGenerator.new()
	rng.seed=index+832
	var tool=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var last=[]
	for j in 8:
		var ring=[]
		for i in 12:
			var r=[.42,.51,.54,.48,.43,.32,.19,.015][j]*rng.randf_range(.8,1.17)
			var theta=i*TAU/12+.082*j
			ring.append(Vector3(r*cos(theta)-.016*j,float(j)/7.-.49+rng.randf_range(-.055,.055),r*sin(theta)))
		if last:
			for i in 12:
				var k=(i+1)%12
				for v in [last[i],last[k],ring[k],last[i],ring[k],ring[i]]: tool.add_vertex(v)
		last=ring
	tool.generate_normals()
	var m=MeshInstance3D.new()
	m.mesh=tool.commit()
	m.material_override=material(tint)
	parent.add_child(m)
	m.position=location
	m.scale=size
	m.rotation.y=rng.randf_range(-PI,PI)
	return m

static func deposit(parent,tint):
	stone(parent,Vector3(-.17,.52,0),Vector3(1.,1.44,1.08),tint,9)
	stone(parent,Vector3(.32,.28,.07),Vector3(.88,.98,.92),tint,12)
	stone(parent,Vector3(-.12,.09,.42),Vector3(.75,.51,.57),tint,16)
