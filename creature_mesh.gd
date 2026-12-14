extends RefCounted

# A cached entry contains resources and transforms only. Poses and hit flashes
# belong to the instance. Keep articulated joints separate when combining parts.
static var templates={}

static func collect(node,transform,bones,groups):
	for child in node.get_children():
		if child in bones: continue
		var local=transform*child.transform
		if not child is MeshInstance3D:
			collect(child,local,bones,groups)
			continue
		var mat=child.get_active_material(0)
		var key=mat.emission.to_html() if mat.emission_enabled else ("jelly" if mat.rim_enabled else "matte")
		if not groups.has(key):
			var tool=SurfaceTool.new()
			tool.begin(Mesh.PRIMITIVE_TRIANGLES)
			var paint=mat.duplicate()
			paint.vertex_color_use_as_albedo=true
			paint.vertex_color_is_srgb=true
			paint.albedo_color=Color.WHITE
			tool.set_material(paint)
			groups[key]=tool
		var surface=groups[key]
		var arrays=child.mesh.surface_get_arrays(0)
		var verts=arrays[Mesh.ARRAY_VERTEX]
		var normals=arrays[Mesh.ARRAY_NORMAL]
		var indices=arrays[Mesh.ARRAY_INDEX]
		var normal_basis=local.basis.inverse().transposed()
		for i in (indices if indices!=null and indices.size() else range(verts.size())):
			surface.set_normal((normal_basis*normals[i]).normalized())
			surface.set_color(mat.albedo_color)
			surface.add_vertex(local*verts[i])

static func remember(key,rig):
	var bones=[rig.body]+rig.arms+rig.legs+rig.mantle
	var model=[]
	for bone in bones:
		var groups={}
		collect(bone,Transform3D.IDENTITY,bones,groups)
		for child in bone.get_children():
			if child not in bones: child.free()
		var meshes=[]
		for tool in groups.values():
			tool.index()
			meshes.append(tool.commit())
		model.append([bone.transform,meshes])
	templates[key]=[rig.arms.size(),rig.legs.size(),rig.mantle.size(),model]

static func equip(key,rig):
	var src=templates[key]
	var bones=[rig.body]
	for j in 3:
		var parts=[rig.arms,rig.legs,rig.mantle][j]
		for i in src[j]:
			var joint=Node3D.new()
			if j==1: rig.add_child(joint)
			else: rig.body.add_child(joint)
			parts.append(joint)
			bones.append(joint)
	for i in bones.size():
		bones[i].transform=src[3][i][0]
		for mesh in src[3][i][1]:
			var part=MeshInstance3D.new()
			bones[i].add_child(part)
			part.mesh=mesh
			part.material_overlay=rig.flash
			part.visibility_range_end=85.
