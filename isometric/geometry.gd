extends Node3D
## Parts use center positions. Only solid parts get physics shapes.

var paints: Dictionary[Color, StandardMaterial3D] = {}

func paint(color: Color) -> StandardMaterial3D:
	if not paints.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.88
		paints[color] = material
	return paints[color]

func part(mesh: Mesh, at: Vector3, color: Color) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.material_override = paint(color)
	piece.position = at
	add_child(piece)
	return piece

func box(at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return part(mesh, at, color)

func drum(at: Vector3, radius: float, height: float, color: Color, sides := 8) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = sides
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	return part(mesh, at, color)

func solid(at: Vector3, size: Vector3, layer := 1) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = at
	body.collision_layer = layer
	body.collision_mask = 0
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)
	add_child(body)
	return body

func luminous(color: Color) -> StandardMaterial3D:
	var material := paint(color)
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material

# Many static decorations share one unit cube. Batch them by color
# once after construction so each color takes just one draw call.
func batch_boxes() -> void:
	var groups := {}
	for child in get_children():
		if child is MeshInstance3D and child.mesh is BoxMesh:
			var material: StandardMaterial3D = child.material_override
			if not groups.has(material):
				groups[material] = []
			groups[material].append(child.transform.scaled_local(child.mesh.size))
			child.free()
	for material: StandardMaterial3D in groups:
		var pieces: Array = groups[material]
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = BoxMesh.new()
		batch.instance_count = pieces.size()
		for i in pieces.size():
			batch.set_instance_transform(i,pieces[i])
		var display := MultiMeshInstance3D.new()
		display.multimesh = batch
		display.material_override = material
		add_child(display)
