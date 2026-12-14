extends RefCounted

# Swept, elliptical sections follow quadratic strokes. The second axis is
# projected onto the tangent plane to keep it stable on curving strands.
static func stroke(p,a,b,c,width,depth,color,axis=Vector3.BACK,taper=true,steps=10):
	var tool=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in steps+1:
		var t=float(j)/steps
		var m=a.lerp(b,t)
		var n=b.lerp(c,t)
		var pos=m.lerp(n,t)
		var tangent=(n-m).normalized()
		var side=tangent.cross(axis)
		if side.length_squared()<.00001: side=tangent.cross(Vector3.UP)
		side=side.normalized()
		var face=tangent.cross(side).normalized()
		var radius=(.025+.975*pow(1.-t,.72)*(.72+1.92*t)) if taper else 1.
		for i in 8:
			var angle=TAU*i/8.
			tool.add_vertex(pos+radius*(side*width*cos(angle)+face*depth*sin(angle)))
	for j in steps:
		for i in 8:
			var v=8*j+i
			var w=8*j+(i+1)%8
			for idx in [v,v+8,w,w,v+8,w+8]: tool.add_index(idx)
	return finish(tool,p,color)

static func finish(tool,p,color):
	tool.generate_normals()
	var obj=MeshInstance3D.new()
	p.add_child(obj)
	obj.mesh=tool.commit()
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(color)
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
	mat.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
	obj.material_override=mat
	return obj

# Closed plate with a raised ridge. Points follow the border.
static func shield(p,points,ridge,color):
	var tool=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in points.size():
		var a=points[i]
		var b=points[(i+1)%points.size()]
		if (b-a).cross(ridge-a).z>0:
			tool.add_vertex(a)
			tool.add_vertex(b)
		else:
			tool.add_vertex(b)
			tool.add_vertex(a)
		tool.add_vertex(ridge)
	return finish(tool,p,color)
