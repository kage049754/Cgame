class_name OpponentVisuals
extends Node3D

func show_opponent(opponent_name: String) -> void:
	for child in get_children().duplicate():
		remove_child(child)
		child.free()
	match opponent_name:
		"THE SHARK":
			_build_shark()
		"THE REAPER":
			_build_reaper()
		_:
			_build_dealer()

func _material(color: Color, metallic: float = 0.0, roughness: float = 0.72) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material

func _add_mesh(mesh: Mesh, position: Vector3, scale: Vector3, material: Material, rotation_degrees: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = position
	part.scale = scale
	part.rotation_degrees = rotation_degrees
	part.material_override = material
	add_child(part)
	return part

func _capsule(radius: float, height: float) -> CapsuleMesh:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	return mesh

func _sphere(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 16
	mesh.rings = 8
	return mesh

func _cylinder(radius: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	return mesh

func _add_box(size: Vector3, position: Vector3, material: Material, rotation_degrees: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add_mesh(mesh, position, Vector3.ONE, material, rotation_degrees)

func _build_dealer() -> void:
	var robe := _material(Color(0.055, 0.045, 0.065), 0.18)
	var hood := _material(Color(0.12, 0.075, 0.08), 0.08)
	var mask := _material(Color(0.70, 0.54, 0.31), 0.72, 0.3)
	var glow := _material(Color(0.9, 0.12, 0.16), 0.15, 0.25)
	var gold := _material(Color(0.62, 0.36, 0.13), 0.7, 0.32)
	_add_mesh(_capsule(0.55, 1.65), Vector3(0, 0.92, 0), Vector3(1, 1, 0.78), robe)
	_add_mesh(_sphere(0.55), Vector3(0, 1.72, 0), Vector3(1.05, 0.82, 0.82), hood)
	_add_mesh(_sphere(0.43), Vector3(0, 2.0, 0.08), Vector3(0.95, 1.15, 0.85), robe)
	var face := BoxMesh.new()
	face.size = Vector3(0.56, 0.34, 0.09)
	_add_mesh(face, Vector3(0, 1.98, 0.43), Vector3.ONE, mask)
	_add_mesh(_sphere(0.055), Vector3(-0.15, 2.02, 0.50), Vector3.ONE, glow)
	_add_mesh(_sphere(0.055), Vector3(0.15, 2.02, 0.50), Vector3.ONE, glow)
	var tie := BoxMesh.new()
	tie.size = Vector3(0.13, 0.5, 0.08)
	_add_mesh(tie, Vector3(0, 1.28, 0.44), Vector3.ONE, gold)
	_add_mesh(_capsule(0.15, 0.92), Vector3(-0.62, 1.18, 0), Vector3.ONE, robe, Vector3(0, 0, -22))
	_add_mesh(_capsule(0.15, 0.92), Vector3(0.62, 1.18, 0), Vector3.ONE, robe, Vector3(0, 0, 22))
	_add_mesh(_cylinder(0.58, 0.12), Vector3(0, 0.08, 0), Vector3.ONE, gold)
	_add_mesh(_sphere(0.22), Vector3(-0.48, 1.52, 0.12), Vector3(1.25, 0.62, 0.92), gold)
	_add_mesh(_sphere(0.22), Vector3(0.48, 1.52, 0.12), Vector3(1.25, 0.62, 0.92), gold)
	_add_box(Vector3(0.72, 0.055, 0.08), Vector3(0, 1.62, 0.47), gold)
	_add_box(Vector3(0.20, 0.20, 0.08), Vector3(0, 1.40, 0.47), gold, Vector3(0, 0, 45))

func _build_shark() -> void:
	var skin := _material(Color(0.18, 0.31, 0.37), 0.12, 0.42)
	var belly := _material(Color(0.64, 0.70, 0.68), 0.0, 0.6)
	var fin := _material(Color(0.075, 0.16, 0.21), 0.18, 0.42)
	var eye := _material(Color(0.95, 0.20, 0.08), 0.15, 0.25)
	_add_mesh(_capsule(0.62, 1.7), Vector3(0, 0.98, 0), Vector3(1, 1, 0.78), skin)
	_add_mesh(_sphere(0.52), Vector3(0, 2.0, 0.12), Vector3(1.0, 0.86, 1.15), skin)
	var snout := CylinderMesh.new()
	snout.top_radius = 0.0
	snout.bottom_radius = 0.34
	snout.height = 0.78
	snout.radial_segments = 12
	_add_mesh(snout, Vector3(0, 1.88, 0.58), Vector3(1, 0.72, 1.0), belly, Vector3(90, 0, 0))
	_add_mesh(_sphere(0.07), Vector3(-0.25, 2.08, 0.43), Vector3.ONE, eye)
	_add_mesh(_sphere(0.07), Vector3(0.25, 2.08, 0.43), Vector3.ONE, eye)
	var dorsal := CylinderMesh.new()
	dorsal.top_radius = 0.0
	dorsal.bottom_radius = 0.42
	dorsal.height = 0.92
	dorsal.radial_segments = 8
	_add_mesh(dorsal, Vector3(0, 2.72, -0.12), Vector3(0.78, 1, 0.42), fin, Vector3(0, 0, 8))
	_add_mesh(_capsule(0.16, 1.0), Vector3(-0.72, 1.16, 0), Vector3.ONE, skin, Vector3(0, 0, -26))
	_add_mesh(_capsule(0.16, 1.0), Vector3(0.72, 1.16, 0), Vector3.ONE, skin, Vector3(0, 0, 26))
	_add_mesh(_cylinder(0.62, 0.12), Vector3(0, 0.08, 0), Vector3.ONE, fin)
	_add_box(Vector3(0.48, 0.15, 0.08), Vector3(0, 1.64, 0.84), fin)
	var gill_material := _material(Color(0.055, 0.12, 0.16), 0.05, 0.8)
	for side in [-1.0, 1.0]:
		for index in range(3):
			_add_box(Vector3(0.035, 0.28, 0.045), Vector3(side * (0.43 + float(index) * 0.075), 1.76, 0.30), gill_material, Vector3(0, 0, side * -12.0))
	for index in range(4):
		var tooth := _cylinder(0.025, 0.10)
		_add_mesh(tooth, Vector3(-0.15 + float(index) * 0.10, 1.70, 0.89), Vector3.ONE, belly, Vector3(0, 0, 180))

func _build_reaper() -> void:
	var cloak := _material(Color(0.045, 0.035, 0.075), 0.2, 0.48)
	var hood := _material(Color(0.10, 0.07, 0.13), 0.1, 0.4)
	var bone := _material(Color(0.78, 0.72, 0.59), 0.12, 0.5)
	var glow := _material(Color(0.95, 0.08, 0.10), 0.1, 0.2)
	var steel := _material(Color(0.46, 0.51, 0.58), 0.82, 0.25)
	_add_mesh(_capsule(0.58, 1.85), Vector3(0, 0.98, 0), Vector3(1, 1.12, 0.82), cloak)
	_add_mesh(_sphere(0.53), Vector3(0, 2.08, 0), Vector3(1.0, 1.12, 0.9), hood)
	_add_mesh(_sphere(0.32), Vector3(0, 2.03, 0.37), Vector3(0.88, 1.1, 0.55), bone)
	_add_mesh(_sphere(0.065), Vector3(-0.13, 2.08, 0.55), Vector3.ONE, glow)
	_add_mesh(_sphere(0.065), Vector3(0.13, 2.08, 0.55), Vector3.ONE, glow)
	_add_mesh(_capsule(0.13, 0.9), Vector3(-0.62, 1.35, 0), Vector3.ONE, cloak, Vector3(0, 0, -28))
	_add_mesh(_capsule(0.13, 0.9), Vector3(0.62, 1.35, 0), Vector3.ONE, cloak, Vector3(0, 0, 28))
	_add_mesh(_cylinder(0.045, 2.2), Vector3(0.95, 1.58, 0), Vector3.ONE, steel, Vector3(0, 0, -18))
	var blade := SphereMesh.new()
	blade.radius = 0.45
	blade.height = 0.25
	blade.radial_segments = 12
	_add_mesh(blade, Vector3(1.22, 2.55, 0), Vector3(1.0, 0.42, 0.32), steel, Vector3(0, 0, -35))
	_add_mesh(_cylinder(0.62, 0.12), Vector3(0, 0.08, 0), Vector3.ONE, steel)
	_add_box(Vector3(0.38, 0.13, 0.08), Vector3(0, 1.82, 0.64), bone)
	for index in range(5):
		_add_mesh(_capsule(0.035, 0.62), Vector3(0, 1.18 + float(index) * 0.15, 0.43), Vector3(1.0, 0.22, 0.48), bone, Vector3(0, 0, 90))
	_add_box(Vector3(0.20, 0.72, 0.10), Vector3(-0.34, 0.48, 0.34), cloak, Vector3(0, 0, -12))
	_add_box(Vector3(0.20, 0.72, 0.10), Vector3(0.34, 0.48, 0.34), cloak, Vector3(0, 0, 12))
