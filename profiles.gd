extends RefCounted

# Profile rings specify height, width radius, depth radius and front offset.
static func form(p,x,y,z,rings,c,n=9,flash=null):
	var tool=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev=[]
	for r in rings:
		var loop=[]
		for i in n:
			var a=(i+.5)*TAU/n
			loop.append(Vector3(sin(a)*r[1],r[0],-cos(a)*r[2]+(r[3] if r.size()>3 else 0.)))
		if prev:
			for j in n:
				var k=(j+1)%n
				for pt in [prev[j],prev[k],loop[k],prev[j],loop[k],loop[j]]: tool.add_vertex(pt)
		prev=loop
	if n>=12: tool.index()
	tool.generate_normals()
	var node=MeshInstance3D.new()
	node.mesh=tool.commit()
	p.add_child(node)
	node.position=Vector3(x,y,z)
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(c)
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
	mat.roughness=.84
	if c in ["65ffe5","ff3261","fffac7"]:
		mat.emission_enabled=true
		mat.emission=Color(c)
		mat.emission_energy_multiplier=1.6
	node.material_override=mat
	node.material_overlay=flash
	return node
