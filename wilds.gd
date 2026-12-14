extends RefCounted

static func build(g,field):
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
	varying vec2 pos;
	void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xz;}
	float hash(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
	float meadow(vec2 p){
		vec2 f=smoothstep(vec2(0.),vec2(1.),fract(p));
		vec2 a=floor(p);
		return mix(mix(hash(a),hash(a+vec2(1,0)),f.x),mix(hash(a+vec2(0,1)),hash(a+vec2(1,1)),f.x),f.y);
	}
	void fragment(){
		float grass=meadow(pos*.071)*.62+meadow(pos*.66)*.27+meadow(pos*8.)*.11;
		ALBEDO=mix(vec3(.075,.24,.17),vec3(.53,.72,.22),grass);
		ROUGHNESS=1.;
	}"""
	field.material_override=mat
	var rng=RandomNumberGenerator.new()
	rng.seed=372
	var blades=[]
	for j in 9:
		var p=g.mine.PLAIN+Vector3(j%3*5-5,0,int(j/3.)*5-5)
		var slime=g.mobs[0].duplicate()
		slime.merge({"a":g.group(g,p),"home":p,"region":0,"species":0,"meadow":true},true)
		slime.label=g.tag(slime.a,"",2.)
		g.mobs.append(slime)
	for j in 56:
		var v=Vector3.FORWARD.rotated(Vector3.UP,j*2.4)
		var p=g.mine.GROVE+v*(11.+j%9)
		if absf(v.z)<.15: continue
		g.part(g,p+Vector3.UP*2.7,Vector3(.68,5.4,.68),"49383c",3)
		for k in 3: g.part(g,p+Vector3(k-1,5+k,0),Vector3(6,6,5),["245354","398357","779a47"][k],1)
	for spot in [[g.mine.PLAIN,"Glasswind Plains"],[g.mine.GROVE,"Fernwood"],[g.mine.MEADOW,"Hartfield"]]:
		var post=g.group(g,spot[0]+Vector3.RIGHT*8)
		g.part(post,Vector3.UP,Vector3(.19,2,.2),"563e3a")
		g.part(post,Vector3.UP*1.8,Vector3(2,.52,.18),"a25f42")
		g.tag(post,spot[1],2.6)
	for town in g.estates.POS:
		var gate=town+Vector3.BACK*13
		var start=gate.normalized()*33
		var path=g.part(g,(start+gate)*.5+Vector3.UP*.012,Vector3(3.4,.015,start.distance_to(gate)),"ceb890")
		path.look_at(gate+Vector3.UP*.012)
	for i in 8:
		var axis=g.frontier.location(i).normalized()
		for j in 17:
			var pos=axis*(45+j*21)
			var side=axis.cross(Vector3.UP)*(1 if j%2 else -1)
			if j%3==0:
				var home=pos+side*5
				var mob=g.mobs[0].duplicate()
				mob.a=g.group(g,home)
				mob.home=home
				mob.region=i
				mob.label=g.tag(mob.a,"",2.)
				mob.hp=65+j*3
				mob.max=mob.hp
				g.mobs.append(mob)
			for k in 5:
				var p=pos+side*rng.randf_range(9,29)+axis*rng.randf_range(-7,7)
				if g.estates.reserved(p) or p.distance_to(g.mine.GATE)<19 or p.distance_to(g.mine.PLAIN)<15 or p.distance_to(g.mine.MEADOW)<15: continue
				var h=rng.randf_range(3.3,8.)
				g.part(g,p+Vector3.UP*h*.28,Vector3(.46,h*.56,.46),"54414a",3)
				for tier in 3:
					var w=h*(.62-tier*.11)
					g.part(g,p+Vector3.UP*h*(.56+tier*.18),Vector3(w,h*.61,w),["25545b","32736a","559467"][tier],2)
			for j2 in 34:
				var a=pos+axis*rng.randf_range(-10,10)+side*rng.randf_range(2.,14.)
				for k in 9:
					var transform=Transform3D(Basis(Vector3.UP,rng.randf_range(0,TAU)),a+Vector3(rng.randf_range(-.6,.6),.16,rng.randf_range(-.6,.6)))
					blades.append(transform.rotated_local(Vector3.RIGHT,rng.randf_range(-.6,.6)))
	var field_grass=MultiMeshInstance3D.new()
	field_grass.multimesh=MultiMesh.new()
	var mm=field_grass.multimesh
	mm.transform_format=MultiMesh.TRANSFORM_3D
	var blade=CylinderMesh.new()
	blade.radial_segments=3
	blade.bottom_radius=.064
	blade.top_radius=0.
	blade.height=.4
	blade.material=StandardMaterial3D.new()
	blade.material.albedo_color=Color("85ab51")
	mm.mesh=blade
	mm.instance_count=blades.size()
	for i in blades.size(): mm.set_instance_transform(i,blades[i])
	field_grass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(field_grass)
