class_name OpponentVisuals
extends Node3D

const OPPONENT_SURFACE_SHADER: Shader = preload("res://shaders/opponent_surface.gdshader")
const OPPONENT_SURFACE_PROFILES := {
	"dealer": {
		"obsidian": {"base_color": Color(0.055, 0.040, 0.075), "accent_color": Color(0.30, 0.16, 0.30), "metallic": 0.20, "roughness": 0.62, "detail_strength": 0.08, "grain_scale": 1.0, "edge_tint": 0.10, "rim_strength": 0.055, "emission_strength": 0.0},
		"wine": {"base_color": Color(0.22, 0.055, 0.105), "accent_color": Color(0.62, 0.15, 0.25), "metallic": 0.28, "roughness": 0.48, "detail_strength": 0.10, "grain_scale": 1.2, "edge_tint": 0.12, "rim_strength": 0.075, "emission_strength": 0.0},
		"gold": {"base_color": Color(0.60, 0.36, 0.13), "accent_color": Color(0.96, 0.70, 0.31), "metallic": 0.82, "roughness": 0.27, "detail_strength": 0.045, "grain_scale": 0.85, "edge_tint": 0.16, "rim_strength": 0.075, "emission_strength": 0.0},
		"ember": {"base_color": Color(0.48, 0.045, 0.065), "accent_color": Color(1.0, 0.28, 0.15), "metallic": 0.30, "roughness": 0.28, "detail_strength": 0.035, "grain_scale": 1.0, "edge_tint": 0.20, "rim_strength": 0.10, "emission_strength": 0.055}
	},
	"shark": {
		"deepsea": {"base_color": Color(0.035, 0.16, 0.21), "accent_color": Color(0.10, 0.47, 0.52), "metallic": 0.16, "roughness": 0.38, "detail_strength": 0.085, "grain_scale": 1.15, "edge_tint": 0.14, "rim_strength": 0.10, "emission_strength": 0.0},
		"silver": {"base_color": Color(0.46, 0.62, 0.66), "accent_color": Color(0.82, 0.94, 0.90), "metallic": 0.62, "roughness": 0.25, "detail_strength": 0.045, "grain_scale": 0.9, "edge_tint": 0.14, "rim_strength": 0.09, "emission_strength": 0.0},
		"ember": {"base_color": Color(0.55, 0.075, 0.035), "accent_color": Color(1.0, 0.34, 0.12), "metallic": 0.24, "roughness": 0.28, "detail_strength": 0.035, "grain_scale": 1.0, "edge_tint": 0.20, "rim_strength": 0.11, "emission_strength": 0.06},
		"fin": {"base_color": Color(0.025, 0.085, 0.12), "accent_color": Color(0.08, 0.31, 0.38), "metallic": 0.18, "roughness": 0.43, "detail_strength": 0.095, "grain_scale": 1.3, "edge_tint": 0.12, "rim_strength": 0.08, "emission_strength": 0.0},
		"gold": {"base_color": Color(0.48, 0.31, 0.12), "accent_color": Color(0.90, 0.66, 0.28), "metallic": 0.78, "roughness": 0.29, "detail_strength": 0.04, "grain_scale": 0.9, "edge_tint": 0.16, "rim_strength": 0.075, "emission_strength": 0.0}
	},
	"reaper": {
		"obsidian": {"base_color": Color(0.045, 0.035, 0.075), "accent_color": Color(0.24, 0.16, 0.36), "metallic": 0.20, "roughness": 0.60, "detail_strength": 0.085, "grain_scale": 1.0, "edge_tint": 0.13, "rim_strength": 0.075, "emission_strength": 0.0},
		"violet": {"base_color": Color(0.12, 0.065, 0.22), "accent_color": Color(0.48, 0.24, 0.70), "metallic": 0.34, "roughness": 0.40, "detail_strength": 0.085, "grain_scale": 1.1, "edge_tint": 0.17, "rim_strength": 0.10, "emission_strength": 0.015},
		"bone": {"base_color": Color(0.42, 0.34, 0.24), "accent_color": Color(0.64, 0.52, 0.36), "metallic": 0.08, "roughness": 0.68, "detail_strength": 0.07, "grain_scale": 0.8, "edge_tint": 0.05, "rim_strength": 0.025, "emission_strength": 0.0},
		"ember": {"base_color": Color(0.43, 0.035, 0.085), "accent_color": Color(1.0, 0.20, 0.24), "metallic": 0.22, "roughness": 0.27, "detail_strength": 0.035, "grain_scale": 1.0, "edge_tint": 0.20, "rim_strength": 0.11, "emission_strength": 0.065},
		"steel": {"base_color": Color(0.22, 0.29, 0.38), "accent_color": Color(0.68, 0.78, 0.88), "metallic": 0.86, "roughness": 0.22, "detail_strength": 0.04, "grain_scale": 0.8, "edge_tint": 0.18, "rim_strength": 0.12, "emission_strength": 0.0}
	}
}

var _opponent_surface_material_cache: Dictionary = {}
var model_root: Node3D
var idle_clock := 0.0
var current_opponent_name := "THE DEALER"
var attack_tween: Tween
var opponent_animation_player: AnimationPlayer
var dealer_defeated := false
var shark_defeated := false
var reaper_defeated := false
@export var initial_opponent_name := ""

func _ready() -> void:
	if not initial_opponent_name.is_empty():
		show_opponent(initial_opponent_name)

func show_opponent(opponent_name: String) -> void:
	stop_animations()
	opponent_animation_player = null
	dealer_defeated = false
	shark_defeated = false
	reaper_defeated = false
	current_opponent_name = opponent_name
	initial_opponent_name = opponent_name
	for child in get_children().duplicate():
		remove_child(child)
		child.free()
	model_root = Node3D.new()
	model_root.name = "OpponentModel"
	add_child(model_root)
	idle_clock = 0.0
	match opponent_name:
		"THE SHARK":
			_build_shark()
			_create_shark_animation_player()
		"THE REAPER":
			_build_reaper()
			_create_reaper_animation_player()
		_:
			_build_dealer()
			_create_dealer_animation_player()
	_build_boss_stage(opponent_name)

func stop_animations() -> void:
	if attack_tween != null and attack_tween.is_running():
		attack_tween.kill()
	attack_tween = null
	if opponent_animation_player != null and is_instance_valid(opponent_animation_player):
		opponent_animation_player.stop()

func _process(delta: float) -> void:
	if model_root == null or not is_instance_valid(model_root):
		return
	idle_clock += delta
	model_root.position.y = sin(idle_clock * 1.25) * 0.026
	model_root.rotation.y = sin(idle_clock * 0.72) * 0.018

func play_attack() -> void:
	if current_opponent_name == "THE DEALER" and opponent_animation_player != null:
		_play_dealer_animation("attack")
		return
	if current_opponent_name == "THE SHARK" and opponent_animation_player != null:
		_play_shark_animation("bite")
		return
	if current_opponent_name == "THE REAPER" and opponent_animation_player != null:
		_play_reaper_animation("attack")
		return
	if model_root == null or not is_instance_valid(model_root):
		return
	if attack_tween != null and attack_tween.is_running():
		attack_tween.kill()
	attack_tween = create_tween()
	var body_rest_z := model_root.position.z
	match current_opponent_name:
		"THE SHARK":
			var jaw := find_child("SharkLowerJaw", true, false) as Node3D
			if jaw == null:
				return
			var jaw_rest := jaw.position
			attack_tween.tween_property(model_root, "position:z", body_rest_z + 0.42, 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			attack_tween.parallel().tween_property(jaw, "position", jaw_rest + Vector3(0.0, -0.17, 0.09), 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			attack_tween.tween_property(model_root, "position:z", body_rest_z, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			attack_tween.parallel().tween_property(jaw, "position", jaw_rest, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_:
			var held_card := find_child("DealerHeldCard", true, false) as Node3D
			if held_card == null:
				return
			var card_rest := held_card.rotation_degrees
			attack_tween.tween_property(model_root, "position:z", body_rest_z + 0.42, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			attack_tween.parallel().tween_property(held_card, "rotation_degrees", card_rest + Vector3(0.0, 0.0, -34.0), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			attack_tween.tween_property(model_root, "position:z", body_rest_z, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			attack_tween.parallel().tween_property(held_card, "rotation_degrees", card_rest, 0.19).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func play_idle() -> void:
	if current_opponent_name == "THE DEALER" and opponent_animation_player != null and not dealer_defeated:
		opponent_animation_player.play("idle")
	elif current_opponent_name == "THE SHARK" and opponent_animation_player != null and not shark_defeated:
		opponent_animation_player.play("idle")
	elif current_opponent_name == "THE REAPER" and opponent_animation_player != null and not reaper_defeated:
		_play_reaper_animation("idle")


func play_hit() -> void:
	if current_opponent_name == "THE DEALER" and opponent_animation_player != null:
		dealer_defeated = false
		_play_dealer_animation("hit")
	elif current_opponent_name == "THE SHARK" and opponent_animation_player != null:
		shark_defeated = false
		_play_shark_animation("hit")
	elif current_opponent_name == "THE REAPER" and opponent_animation_player != null:
		reaper_defeated = false
		_play_reaper_animation("hit")


func play_defeat() -> void:
	if current_opponent_name == "THE DEALER" and opponent_animation_player != null:
		dealer_defeated = true
		_play_dealer_animation("defeat")
	elif current_opponent_name == "THE SHARK" and opponent_animation_player != null:
		shark_defeated = true
		_play_shark_animation("defeat")
	elif current_opponent_name == "THE REAPER" and opponent_animation_player != null:
		reaper_defeated = true
		_play_reaper_animation("defeat")


func _play_dealer_animation(animation_name: StringName) -> void:
	if opponent_animation_player == null or not is_instance_valid(opponent_animation_player):
		return
	if not opponent_animation_player.has_animation(animation_name):
		push_warning("Dealer animation is missing: %s" % animation_name)
		return
	opponent_animation_player.play(animation_name)


func _on_dealer_animation_finished(animation_name: StringName) -> void:
	if current_opponent_name != "THE DEALER" or dealer_defeated:
		return
	if animation_name == "attack" or animation_name == "hit":
		play_idle()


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
	if model_root != null and is_instance_valid(model_root):
		model_root.add_child(part)
	else:
		add_child(part)
	return part

func _add_named_mesh(node_name: String, mesh: Mesh, position: Vector3, scale: Vector3, material: Material, rotation_degrees: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var part := _add_mesh(mesh, position, scale, material, rotation_degrees)
	part.name = node_name
	return part

func _cone(radius: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	return mesh

func _torus(inner_radius: float, outer_radius: float) -> TorusMesh:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner_radius
	mesh.outer_radius = outer_radius
	mesh.rings = 32
	mesh.ring_segments = 8
	return mesh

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


func _extruded_polygon(points: PackedVector2Array, depth: float) -> ArrayMesh:
	var mesh_builder := SurfaceTool.new()
	mesh_builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var triangles := Geometry2D.triangulate_polygon(points)
	if triangles.is_empty():
		push_error("Opponent polygon mesh could not be triangulated.")
		return ArrayMesh.new()
	var half_depth := depth * 0.5
	for triangle_index in range(0, triangles.size(), 3):
		var a := points[triangles[triangle_index]]
		var b := points[triangles[triangle_index + 1]]
		var c := points[triangles[triangle_index + 2]]
		# Godot front faces use clockwise winding; reverse the triangulator's CCW front.
		_add_flat_triangle(mesh_builder, Vector3(a.x, a.y, half_depth), Vector3(c.x, c.y, half_depth), Vector3(b.x, b.y, half_depth))
		_add_flat_triangle(mesh_builder, Vector3(a.x, a.y, -half_depth), Vector3(b.x, b.y, -half_depth), Vector3(c.x, c.y, -half_depth))
	for edge_index in range(points.size()):
		var next_index := (edge_index + 1) % points.size()
		var start := points[edge_index]
		var finish := points[next_index]
		var front_start := Vector3(start.x, start.y, half_depth)
		var front_finish := Vector3(finish.x, finish.y, half_depth)
		var back_start := Vector3(start.x, start.y, -half_depth)
		var back_finish := Vector3(finish.x, finish.y, -half_depth)
		_add_flat_triangle(mesh_builder, front_start, back_start, back_finish)
		_add_flat_triangle(mesh_builder, front_start, back_finish, front_finish)
	mesh_builder.generate_normals()
	return mesh_builder.commit()

func _add_flat_triangle(builder: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	builder.set_smooth_group(-1)
	builder.add_vertex(a)
	builder.add_vertex(b)
	builder.add_vertex(c)

func _shark_dorsal_fin_mesh() -> ArrayMesh:
	return _extruded_polygon(PackedVector2Array([
		Vector2(-0.42, -0.50), Vector2(-0.22, -0.18), Vector2(-0.10, 0.20),
		Vector2(0.16, 0.52), Vector2(0.25, 0.47), Vector2(0.22, 0.15),
		Vector2(0.43, -0.50)
	]), 0.10)

func _shark_pectoral_fin_mesh() -> ArrayMesh:
	return _extruded_polygon(PackedVector2Array([
		Vector2(-0.50, 0.30), Vector2(0.48, 0.12), Vector2(0.30, -0.14),
		Vector2(-0.38, -0.50)
	]), 0.075)

func _shark_tail_fin_mesh() -> ArrayMesh:
	return _extruded_polygon(PackedVector2Array([
		Vector2(-0.10, -0.50), Vector2(-0.48, -0.05), Vector2(-0.44, 0.34),
		Vector2(-0.16, 0.17), Vector2(0.0, 0.02), Vector2(0.16, 0.17),
		Vector2(0.44, 0.34), Vector2(0.48, -0.05), Vector2(0.10, -0.50)
	]), 0.09)

func _reaper_scythe_blade_mesh() -> ArrayMesh:
	return _extruded_polygon(PackedVector2Array([
		Vector2(-0.18, -0.22), Vector2(0.12, -0.16), Vector2(0.42, -0.04),
		Vector2(0.70, 0.16), Vector2(0.94, 0.43), Vector2(1.08, 0.76),
		Vector2(1.04, 1.02), Vector2(0.88, 0.86), Vector2(0.72, 0.62),
		Vector2(0.51, 0.43), Vector2(0.26, 0.29), Vector2(0.02, 0.22),
		Vector2(-0.22, 0.15), Vector2(-0.34, 0.00)
	]), 0.085)


func _stage_material(color: Color, metallic: float = 0.72) -> StandardMaterial3D:
	var material := _material(color, metallic, 0.30)
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 0.55
	return material

func _add_stage_mesh(parent: Node3D, node_name: String, mesh: Mesh, position: Vector3, scale: Vector3, material: Material, rotation_degrees: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = node_name
	part.mesh = mesh
	part.position = position
	part.scale = scale
	part.rotation_degrees = rotation_degrees
	part.material_override = material
	parent.add_child(part)
	return part

func _build_boss_stage(opponent_name: String) -> void:
	var stage_root := Node3D.new()
	stage_root.name = "BossStage"
	add_child(stage_root)
	var accent := Color(0.92, 0.56, 0.20)
	var secondary := Color(0.40, 0.075, 0.12)
	match opponent_name:
		"THE SHARK":
			accent = Color(0.16, 0.76, 0.82)
			secondary = Color(0.035, 0.24, 0.31)
		"THE REAPER":
			accent = Color(0.82, 0.12, 0.24)
			secondary = Color(0.25, 0.025, 0.09)
	var outer_material := _stage_material(accent)
	var inner_material := _stage_material(secondary, 0.58)
	_add_stage_mesh(stage_root, "BossStageOuterRing", _torus(1.06, 1.14), Vector3(0, 0.075, 0), Vector3.ONE, outer_material)
	_add_stage_mesh(stage_root, "BossStageInnerRing", _torus(0.82, 0.88), Vector3(0, 0.085, 0), Vector3.ONE, inner_material)
	_build_opponent_arena_environment(stage_root, opponent_name, accent, secondary)
	var stage_light := OmniLight3D.new()
	stage_light.name = "BossStageLight"
	stage_light.light_color = accent
	stage_light.light_energy = 0.62
	stage_light.omni_range = 2.25
	stage_light.shadow_enabled = false
	stage_light.position = Vector3(0, 1.35, 0.12)
	stage_root.add_child(stage_light)
	match opponent_name:
		"THE SHARK":
			var bubble_material := _stage_material(Color(0.36, 0.88, 0.91), 0.25)
			var bubble_positions := [Vector3(-0.92, 0.16, -0.12), Vector3(0.92, 0.16, 0.12), Vector3(-0.12, 0.18, 0.92), Vector3(0.12, 0.18, -0.92)]
			for index in range(bubble_positions.size()):
				_add_stage_mesh(stage_root, "SharkStageBubble%d" % index, _sphere(0.065 if index % 2 == 0 else 0.045), bubble_positions[index], Vector3.ONE, bubble_material)
		"THE REAPER":
			var shard_material := _stage_material(Color(0.94, 0.20, 0.28), 0.82)
			var shard_mesh := _extruded_polygon(PackedVector2Array([
				Vector2(0.0, -0.25), Vector2(0.10, 0.04), Vector2(0.0, 0.30), Vector2(-0.10, 0.04)
			]), 0.035)
			var shard_positions := [Vector3(-0.98, 0.14, 0.0), Vector3(0.98, 0.14, 0.0), Vector3(0.0, 0.14, -0.98), Vector3(0.0, 0.14, 0.98)]
			for index in range(shard_positions.size()):
				_add_stage_mesh(stage_root, "ReaperStageShard%d" % index, shard_mesh, shard_positions[index], Vector3.ONE, shard_material, Vector3(90, 0, float(index) * 90.0))
		_:
			var sigil_material := _stage_material(Color(0.96, 0.73, 0.34), 0.78)
			var sigil_mesh := _extruded_polygon(PackedVector2Array([
				Vector2(0.0, -0.24), Vector2(0.15, 0.0), Vector2(0.0, 0.24), Vector2(-0.15, 0.0)
			]), 0.035)
			var sigil_positions := [Vector3(-0.98, 0.14, 0.0), Vector3(0.98, 0.14, 0.0), Vector3(0.0, 0.14, -0.98), Vector3(0.0, 0.14, 0.98)]
			for index in range(sigil_positions.size()):
				_add_stage_mesh(stage_root, "DealerStageSigil%d" % index, sigil_mesh, sigil_positions[index], Vector3.ONE, sigil_material, Vector3(90, 0, float(index) * 90.0))

func _build_opponent_arena_environment(stage_root: Node3D, opponent_name: String, accent: Color, secondary: Color) -> void:
	# One shared low-cost floor anchors every encounter; the rear silhouettes provide
	# opponent identity without entering the character/card readability zone.
	var floor_material := _material(Color(0.018, 0.022, 0.034), 0.82, 0.42)
	var floor := _add_stage_mesh(stage_root, "BossArenaFloor", _cylinder(2.58, 0.12), Vector3(0, -0.12, 0), Vector3.ONE, floor_material)
	floor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_stage_mesh(stage_root, "BossArenaOuterTrim", _torus(2.48, 2.58), Vector3(0, -0.035, 0), Vector3.ONE, _stage_material(secondary, 0.86))
	# The first ART-014 emulator capture proved that rear architecture can pass
	# node-presence tests yet disappear against the near-black preview world.
	# A restrained emissive wall plane makes the arena read in both preview and
	# gameplay cameras without adding lights or obscuring the opponent silhouette.
	var backdrop_mesh := BoxMesh.new()
	backdrop_mesh.size = Vector3(5.25, 4.35, 0.10)
	var backdrop_material := _material(Color(0.014, 0.018, 0.032), 0.28, 0.88)
	backdrop_material.emission_enabled = true
	backdrop_material.emission = secondary
	backdrop_material.emission_energy_multiplier = 0.12
	_add_stage_mesh(stage_root, "BossArenaBackdrop", backdrop_mesh, Vector3(0, 1.82, -3.05), Vector3.ONE, backdrop_material)
	var architecture_material := _material(secondary.darkened(0.30), 0.52, 0.54)
	var accent_material := _stage_material(accent, 0.76)
	match opponent_name:
		"THE SHARK":
			# Submerged gate: two tapered reef pylons and a suspended pressure ring.
			for side in [-1.0, 1.0]:
				var suffix := "Left" if side < 0.0 else "Right"
				_add_stage_mesh(stage_root, "SharkArenaPylon" + suffix, _cone(0.48, 3.0), Vector3(side * 1.78, 1.43, -2.25), Vector3(0.82, 1.0, 0.82), architecture_material, Vector3(0, 0, side * -7.0))
				_add_stage_mesh(stage_root, "SharkArenaCoralCap" + suffix, _shark_dorsal_fin_mesh(), Vector3(side * 1.78, 2.93, -2.25), Vector3(0.72, 0.82, 0.72), accent_material, Vector3(0, 0, side * -90.0))
			_add_stage_mesh(stage_root, "SharkArenaPressureGate", _torus(0.82, 0.91), Vector3(0, 1.85, -2.38), Vector3(1.72, 0.12, 1.42), accent_material, Vector3(90, 0, 0))
		"THE REAPER":
			# Crypt gate: broken stone uprights and a pair of crimson obelisks.
			for side in [-1.0, 1.0]:
				var suffix := "Left" if side < 0.0 else "Right"
				_add_stage_mesh(stage_root, "ReaperArenaCryptPillar" + suffix, _cylinder(0.24, 3.05), Vector3(side * 1.82, 1.48, -2.35), Vector3(1.0, 1.0, 1.0), architecture_material, Vector3(0, 0, side * 5.0))
				_add_stage_mesh(stage_root, "ReaperArenaObelisk" + suffix, _cone(0.30, 1.25), Vector3(side * 1.82, 3.48, -2.35), Vector3(0.72, 1.0, 0.72), accent_material, Vector3(0, 0, side * 8.0))
			var lintel_mesh := BoxMesh.new()
			lintel_mesh.size = Vector3(3.9, 0.18, 0.24)
			_add_stage_mesh(stage_root, "ReaperArenaBrokenLintel", lintel_mesh, Vector3(0, 3.02, -2.35), Vector3.ONE, architecture_material, Vector3(0, 0, 4.0))
		_:
			# Dealer's hall: a clockwork arch framed by brass columns and crown caps.
			for side in [-1.0, 1.0]:
				var suffix := "Left" if side < 0.0 else "Right"
				_add_stage_mesh(stage_root, "DealerArenaColumn" + suffix, _cylinder(0.16, 3.15), Vector3(side * 1.78, 1.52, -2.3), Vector3.ONE, architecture_material)
				_add_stage_mesh(stage_root, "DealerArenaCapital" + suffix, _cone(0.30, 0.42), Vector3(side * 1.78, 3.24, -2.3), Vector3(1.0, 0.85, 1.0), accent_material)
				_add_stage_mesh(stage_root, "DealerArenaColumnBand" + suffix, _torus(0.15, 0.19), Vector3(side * 1.78, 2.72, -2.3), Vector3.ONE, accent_material)
			_add_stage_mesh(stage_root, "DealerArenaClockworkArch", _torus(0.84, 0.94), Vector3(0, 2.12, -2.42), Vector3(1.82, 0.12, 1.52), accent_material, Vector3(90, 0, 0))

func _add_attachment_pivot(pivot_name: String) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = pivot_name
	model_root.add_child(pivot)
	return pivot

func _attach_to_pivot(part: Node3D, pivot: Node3D) -> void:
	if part == null or pivot == null:
		return
	# Preserve the authored model-space transform while establishing a stable
	# parent node for future skeletal or procedural animation tracks.
	part.reparent(pivot, true)

func _add_reaper_imported_core() -> Node3D:
	var model_path := "res://assets/models/opponents/reaper_body.obj"
	var imported_mesh := load(model_path) as Mesh
	if imported_mesh == null:
		push_error("Could not load imported Reaper body model: %s" % model_path)
		return null
	var core_root := Node3D.new()
	core_root.name = "ReaperImportedCore"
	model_root.add_child(core_root)
	var body_instance := MeshInstance3D.new()
	body_instance.name = "ReaperImportedBodyMesh"
	body_instance.mesh = imported_mesh
	body_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	core_root.add_child(body_instance)
	_apply_opponent_surface_materials(body_instance, "reaper")
	return core_root


func _add_reaper_imported_surface(model_path: String, node_name: String, scythe_pivot: Node3D) -> MeshInstance3D:
	var imported_mesh := load(model_path) as Mesh
	if imported_mesh == null:
		push_error("Could not load imported Reaper weapon surface: %s" % model_path)
		return null
	var surface_instance := MeshInstance3D.new()
	surface_instance.name = node_name
	surface_instance.mesh = imported_mesh
	surface_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	scythe_pivot.add_child(surface_instance)
	_apply_opponent_surface_materials(surface_instance, "reaper")
	return surface_instance


func _add_imported_core(model_key: String, node_name: String) -> MeshInstance3D:
	var model_path := "res://assets/models/opponents/%s.obj" % model_key
	var imported_mesh := load(model_path) as Mesh
	if imported_mesh == null:
		push_error("Could not load imported opponent core model: %s" % model_path)
		return null
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = imported_mesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	model_root.add_child(instance)
	_apply_opponent_surface_materials(instance, model_key)
	return instance


func _apply_opponent_surface_materials(instance: MeshInstance3D, opponent_key: String) -> void:
	if instance == null or instance.mesh == null:
		push_error("Cannot apply opponent surface materials without an imported mesh.")
		return
	var profiles: Dictionary = OPPONENT_SURFACE_PROFILES.get(opponent_key, {})
	if profiles.is_empty():
		push_error("Opponent surface material profile is missing: %s" % opponent_key)
		return
	for surface_index in range(instance.mesh.get_surface_count()):
		var surface_name := String(instance.mesh.surface_get_name(surface_index)).to_lower()
		var profile: Dictionary = profiles.get(surface_name, {})
		if profile.is_empty():
			push_error("Opponent surface profile '%s' is missing for %s." % [surface_name, opponent_key])
			continue
		var cache_key := "%s:%s" % [opponent_key, surface_name]
		var material := _opponent_surface_material_cache.get(cache_key) as ShaderMaterial
		if material == null:
			material = ShaderMaterial.new()
			material.shader = OPPONENT_SURFACE_SHADER
			for parameter_name in profile.keys():
				material.set_shader_parameter(parameter_name, profile[parameter_name])
			_opponent_surface_material_cache[cache_key] = material
		instance.set_surface_override_material(surface_index, material)

func _build_dealer() -> void:
	var robe := _material(Color(0.055, 0.045, 0.065), 0.18)
	var hood := _material(Color(0.12, 0.075, 0.08), 0.08)
	var mask := _material(Color(0.70, 0.54, 0.31), 0.72, 0.3)
	var glow := _material(Color(0.9, 0.12, 0.16), 0.15, 0.25)
	var gold := _material(Color(0.62, 0.36, 0.13), 0.7, 0.32)
	_add_imported_core("dealer", "DealerImportedCore")
	_add_named_mesh("DealerMaskPlate", _extruded_polygon(PackedVector2Array([
		Vector2(-0.30, -0.15), Vector2(-0.24, 0.13), Vector2(-0.12, 0.20),
		Vector2(0.12, 0.20), Vector2(0.24, 0.13), Vector2(0.30, -0.15),
		Vector2(0.0, -0.22)
	]), 0.075), Vector3(0, 1.98, 0.43), Vector3.ONE, mask)
	_add_named_mesh("DealerMantle", _extruded_polygon(PackedVector2Array([
		Vector2(-0.70, 0.10), Vector2(-0.52, 0.34), Vector2(-0.22, 0.22),
		Vector2(0.0, 0.08), Vector2(0.22, 0.22), Vector2(0.52, 0.34),
		Vector2(0.70, 0.10), Vector2(0.54, -0.34), Vector2(0.0, -0.18),
		Vector2(-0.54, -0.34)
	]), 0.065), Vector3(0, 1.55, -0.18), Vector3.ONE, hood)
	_add_named_mesh("DealerEyeLeft", _sphere(0.055), Vector3(-0.15, 2.02, 0.50), Vector3.ONE, glow)
	_add_named_mesh("DealerEyeRight", _sphere(0.055), Vector3(0.15, 2.02, 0.50), Vector3.ONE, glow)
	var tie := BoxMesh.new()
	tie.size = Vector3(0.13, 0.5, 0.08)
	_add_named_mesh("DealerTie", tie, Vector3(0, 1.28, 0.44), Vector3.ONE, gold)
	_add_named_mesh("DealerLeftArm", _capsule(0.15, 0.92), Vector3(-0.62, 1.18, 0), Vector3.ONE, robe, Vector3(0, 0, -22))
	_add_named_mesh("DealerRightArm", _capsule(0.15, 0.92), Vector3(0.62, 1.18, 0), Vector3.ONE, robe, Vector3(0, 0, 22))
	_add_mesh(_cylinder(0.58, 0.12), Vector3(0, 0.08, 0), Vector3.ONE, gold)
	_add_named_mesh("DealerLeftShoulder", _sphere(0.22), Vector3(-0.48, 1.52, 0.12), Vector3(1.25, 0.62, 0.92), gold)
	_add_named_mesh("DealerRightShoulder", _sphere(0.22), Vector3(0.48, 1.52, 0.12), Vector3(1.25, 0.62, 0.92), gold)
	_add_box(Vector3(0.72, 0.055, 0.08), Vector3(0, 1.62, 0.47), gold)
	_add_box(Vector3(0.20, 0.20, 0.08), Vector3(0, 1.40, 0.47), gold, Vector3(0, 0, 45))

	var hat_brim := _cylinder(0.68, 0.065)
	_add_named_mesh("DealerHatBrim", hat_brim, Vector3(0, 2.48, 0.02), Vector3(1.0, 0.78, 0.84), gold)
	var hat_crown := _cylinder(0.39, 0.48)
	_add_named_mesh("DealerHatCrown", hat_crown, Vector3(0, 2.72, 0.02), Vector3(1.0, 1.0, 0.82), robe)
	_add_named_mesh("DealerHatBand", _torus(0.32, 0.37), Vector3(0, 2.65, 0.02), Vector3(1.0, 1.0, 0.82), glow)
	_add_named_mesh("DealerCollarChain", _torus(0.29, 0.33), Vector3(0, 1.75, 0.02), Vector3(1.0, 0.76, 0.9), gold)
	_add_named_mesh("DealerHouseMedallion", _sphere(0.16), Vector3(0, 1.42, 0.55), Vector3(1.0, 1.0, 0.38), gold)
	_add_named_mesh("DealerLeftLapel", BoxMesh.new(), Vector3(-0.18, 1.46, 0.45), Vector3(0.46, 0.57, 0.08), gold, Vector3(0, 0, -22))
	_add_named_mesh("DealerRightLapel", BoxMesh.new(), Vector3(0.18, 1.46, 0.45), Vector3(0.46, 0.57, 0.08), gold, Vector3(0, 0, 22))
	var card_pivot := _add_attachment_pivot("DealerCardPivot")
	card_pivot.position = Vector3(0.62, 1.18, 0.0)
	var card_prop := BoxMesh.new()
	card_prop.size = Vector3(0.28, 0.44, 0.035)
	var held_card := _add_named_mesh("DealerHeldCard", card_prop, Vector3(0.75, 1.16, 0.40), Vector3.ONE, mask, Vector3(0, 0, -18))
	var card_seal := _add_named_mesh("DealerHeldCardSeal", _sphere(0.055), Vector3(0.75, 1.16, 0.426), Vector3(1.0, 1.0, 0.2), glow)
	_attach_to_pivot(held_card, card_pivot)
	_attach_to_pivot(card_seal, card_pivot)
	_build_dealer_rig_pivots()


func _build_dealer_rig_pivots() -> void:
	var torso_pivot := _add_attachment_pivot("DealerTorsoPivot")
	torso_pivot.position = Vector3(0.0, 1.25, 0.0)
	for child in model_root.get_children().duplicate():
		if child is MeshInstance3D:
			_attach_to_pivot(child, torso_pivot)

	var head_pivot := _add_attachment_pivot("DealerHeadPivot")
	head_pivot.position = Vector3(0.0, 2.12, 0.02)
	for part_name in ["DealerMaskPlate", "DealerHatBrim", "DealerHatCrown", "DealerHatBand", "DealerEyeLeft", "DealerEyeRight"]:
		_move_named_part_to_pivot(part_name, head_pivot)
	_attach_to_pivot(head_pivot, torso_pivot)

	var left_arm_pivot := _add_attachment_pivot("DealerLeftArmPivot")
	left_arm_pivot.position = Vector3(-0.62, 1.18, 0.0)
	_move_named_part_to_pivot("DealerLeftArm", left_arm_pivot)
	_attach_to_pivot(left_arm_pivot, torso_pivot)

	var right_arm_pivot := _add_attachment_pivot("DealerRightArmPivot")
	right_arm_pivot.position = Vector3(0.62, 1.18, 0.0)
	_move_named_part_to_pivot("DealerRightArm", right_arm_pivot)
	_attach_to_pivot(right_arm_pivot, torso_pivot)

	var card_pivot := model_root.find_child("DealerCardPivot", true, false) as Node3D
	if card_pivot != null:
		_attach_to_pivot(card_pivot, right_arm_pivot)


func _move_named_part_to_pivot(part_name: String, pivot: Node3D) -> void:
	var part := model_root.find_child(part_name, true, false) as Node3D
	if part != null and part != pivot:
		_attach_to_pivot(part, pivot)


func _create_dealer_animation_player() -> void:
	opponent_animation_player = AnimationPlayer.new()
	opponent_animation_player.name = "DealerAnimationPlayer"
	opponent_animation_player.root_node = NodePath("..")
	model_root.add_child(opponent_animation_player)

	var library := AnimationLibrary.new()
	library.add_animation("idle", _create_dealer_idle_animation())
	library.add_animation("attack", _create_dealer_attack_animation())
	library.add_animation("hit", _create_dealer_hit_animation())
	library.add_animation("defeat", _create_dealer_defeat_animation())
	opponent_animation_player.add_animation_library("", library)
	opponent_animation_player.animation_finished.connect(_on_dealer_animation_finished)
	opponent_animation_player.play("idle")


func _create_dealer_idle_animation() -> Animation:
	var animation := Animation.new()
	animation.length = 2.4
	animation.loop_mode = Animation.LOOP_LINEAR
	_add_dealer_value_track(animation, "DealerTorsoPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.6, Vector3(0.0, 1.2, 0.0)], [1.2, Vector3.ZERO], [1.8, Vector3(0.0, -1.2, 0.0)], [2.4, Vector3.ZERO]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerHeadPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.6, Vector3(-1.2, 0.0, 0.0)], [1.2, Vector3.ZERO], [1.8, Vector3(1.2, 0.0, 0.0)], [2.4, Vector3.ZERO]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerLeftArmPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [1.2, Vector3(0.0, 0.0, -1.5)], [2.4, Vector3.ZERO]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerRightArmPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [1.2, Vector3(0.0, 0.0, 1.5)], [2.4, Vector3.ZERO]
	])
	return animation


func _create_dealer_attack_animation() -> Animation:
	var animation := Animation.new()
	animation.length = 0.52
	animation.loop_mode = Animation.LOOP_NONE
	_add_dealer_value_track(animation, "DealerTorsoPivot:position:z", [
		[0.0, 0.0], [0.12, 0.24], [0.28, 0.38], [0.52, 0.0]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.12, Vector3(-4.0, 0.0, 0.0)], [0.28, Vector3(8.0, 0.0, 0.0)], [0.52, Vector3.ZERO]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerLeftArmPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.12, Vector3(0.0, 0.0, -22.0)], [0.28, Vector3(0.0, 0.0, -10.0)], [0.52, Vector3.ZERO]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerRightArmPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.12, Vector3(0.0, 0.0, 38.0)], [0.28, Vector3(0.0, 0.0, -12.0)], [0.52, Vector3.ZERO]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerRightArmPivot/DealerCardPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.12, Vector3(0.0, 0.0, -18.0)], [0.28, Vector3(0.0, 0.0, 12.0)], [0.52, Vector3.ZERO]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerRightArmPivot/DealerCardPivot/DealerHeldCard:rotation_degrees", [
		[0.0, Vector3(0.0, 0.0, -18.0)], [0.12, Vector3(0.0, 0.0, -52.0)], [0.28, Vector3(0.0, 0.0, 10.0)], [0.52, Vector3(0.0, 0.0, -18.0)]
	])
	return animation


func _create_dealer_hit_animation() -> Animation:
	var animation := Animation.new()
	animation.length = 0.36
	animation.loop_mode = Animation.LOOP_NONE
	_add_dealer_value_track(animation, "DealerTorsoPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.08, Vector3(8.0, 0.0, 6.0)], [0.2, Vector3(-2.0, 0.0, -2.0)], [0.36, Vector3.ZERO]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerHeadPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.08, Vector3(0.0, 0.0, 8.0)], [0.36, Vector3.ZERO]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerLeftArmPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.08, Vector3(0.0, 0.0, -15.0)], [0.36, Vector3.ZERO]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerRightArmPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.08, Vector3(0.0, 0.0, 15.0)], [0.36, Vector3.ZERO]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerRightArmPivot/DealerCardPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.08, Vector3(0.0, 0.0, 22.0)], [0.36, Vector3.ZERO]
	])
	return animation


func _create_dealer_defeat_animation() -> Animation:
	var animation := Animation.new()
	animation.length = 0.95
	animation.loop_mode = Animation.LOOP_NONE
	_add_dealer_value_track(animation, "DealerTorsoPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.25, Vector3(0.0, 0.0, -12.0)], [0.7, Vector3(0.0, 0.0, -55.0)], [0.95, Vector3(0.0, 0.0, -55.0)]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot:position:y", [
		[0.0, 1.25], [0.7, 1.0], [0.95, 1.0]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerHeadPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.5, Vector3(24.0, 0.0, 0.0)], [0.95, Vector3(24.0, 0.0, 0.0)]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerLeftArmPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.7, Vector3(0.0, 0.0, -55.0)], [0.95, Vector3(0.0, 0.0, -55.0)]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerRightArmPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.7, Vector3(0.0, 0.0, 55.0)], [0.95, Vector3(0.0, 0.0, 55.0)]
	])
	_add_dealer_value_track(animation, "DealerTorsoPivot/DealerRightArmPivot/DealerCardPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.45, Vector3(0.0, 0.0, -40.0)], [0.95, Vector3(0.0, 0.0, -90.0)]
	])
	return animation


func _add_dealer_value_track(animation: Animation, track_path: String, keyframes: Array) -> void:
	var track_index := animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(track_index, NodePath(track_path))
	animation.track_set_interpolation_type(track_index, Animation.INTERPOLATION_LINEAR)
	for keyframe in keyframes:
		animation.track_insert_key(track_index, float(keyframe[0]), keyframe[1])



func _create_shark_animation_player() -> void:
	var body_pivot := Node3D.new()
	body_pivot.name = "SharkBodyPivot"
	model_root.add_child(body_pivot)
	for child in model_root.get_children().duplicate():
		if child == body_pivot:
			continue
		if child is MeshInstance3D or child.name == "SharkJawPivot":
			_attach_to_pivot(child, body_pivot)

	var dorsal_pivot := Node3D.new()
	dorsal_pivot.name = "SharkDorsalFinPivot"
	dorsal_pivot.position = Vector3(0.0, 2.72, -0.12)
	body_pivot.add_child(dorsal_pivot)
	_move_named_part_to_pivot("SharkDorsalFin", dorsal_pivot)

	for fin_data in [
		["SharkLeftPectoralFinPivot", "SharkPectoralFinLeft", Vector3(-0.73, 0.94, 0.0)],
		["SharkRightPectoralFinPivot", "SharkPectoralFinRight", Vector3(0.73, 0.94, 0.0)],
		["SharkTailFinPivot", "SharkTailFin", Vector3(0.0, 0.56, -0.68)]
	]:
		var pivot := Node3D.new()
		pivot.name = fin_data[0]
		pivot.position = fin_data[2]
		body_pivot.add_child(pivot)
		_move_named_part_to_pivot(fin_data[1], pivot)

	opponent_animation_player = AnimationPlayer.new()
	opponent_animation_player.name = "SharkAnimationPlayer"
	opponent_animation_player.root_node = NodePath("..")
	model_root.add_child(opponent_animation_player)
	var library := AnimationLibrary.new()
	library.add_animation("idle", _create_shark_idle_animation())
	library.add_animation("bite", _create_shark_bite_animation())
	library.add_animation("hit", _create_shark_hit_animation())
	library.add_animation("defeat", _create_shark_defeat_animation())
	opponent_animation_player.add_animation_library("", library)
	opponent_animation_player.animation_finished.connect(_on_shark_animation_finished)
	opponent_animation_player.play("idle")


func _create_shark_idle_animation() -> Animation:
	var animation := Animation.new()
	animation.length = 1.8
	animation.loop_mode = Animation.LOOP_LINEAR
	_add_shark_value_track(animation, "SharkBodyPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.45, Vector3(0.0, 0.0, 1.6)], [0.9, Vector3.ZERO], [1.35, Vector3(0.0, 0.0, -1.6)], [1.8, Vector3.ZERO]
	])
	_add_shark_value_track(animation, "SharkBodyPivot/SharkJawPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.9, Vector3(2.0, 0.0, 0.0)], [1.8, Vector3.ZERO]
	])
	_add_shark_value_track(animation, "SharkBodyPivot/SharkTailFinPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.45, Vector3(0.0, 0.0, -7.0)], [0.9, Vector3.ZERO], [1.35, Vector3(0.0, 0.0, 7.0)], [1.8, Vector3.ZERO]
	])
	_add_shark_value_track(animation, "SharkBodyPivot/SharkLeftPectoralFinPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.9, Vector3(0.0, 0.0, -2.5)], [1.8, Vector3.ZERO]
	])
	_add_shark_value_track(animation, "SharkBodyPivot/SharkRightPectoralFinPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.9, Vector3(0.0, 0.0, 2.5)], [1.8, Vector3.ZERO]
	])
	return animation


func _create_shark_bite_animation() -> Animation:
	var animation := Animation.new()
	animation.length = 0.58
	animation.loop_mode = Animation.LOOP_NONE
	_add_shark_value_track(animation, "SharkBodyPivot:position:z", [
		[0.0, 0.0], [0.14, -0.10], [0.30, 0.42], [0.58, 0.0]
	])
	_add_shark_value_track(animation, "SharkBodyPivot/SharkJawPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.14, Vector3(0.0, 0.0, 9.0)], [0.30, Vector3(0.0, 0.0, 38.0)], [0.46, Vector3(0.0, 0.0, 20.0)], [0.58, Vector3.ZERO]
	])
	_add_shark_value_track(animation, "SharkBodyPivot/SharkTailFinPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.14, Vector3(0.0, 0.0, -14.0)], [0.30, Vector3(0.0, 0.0, 12.0)], [0.58, Vector3.ZERO]
	])
	_add_shark_value_track(animation, "SharkBodyPivot/SharkLeftPectoralFinPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.14, Vector3(0.0, 0.0, -14.0)], [0.30, Vector3(0.0, 0.0, -25.0)], [0.58, Vector3.ZERO]
	])
	_add_shark_value_track(animation, "SharkBodyPivot/SharkRightPectoralFinPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.14, Vector3(0.0, 0.0, 14.0)], [0.30, Vector3(0.0, 0.0, 25.0)], [0.58, Vector3.ZERO]
	])
	return animation


func _create_shark_hit_animation() -> Animation:
	var animation := Animation.new()
	animation.length = 0.42
	animation.loop_mode = Animation.LOOP_NONE
	_add_shark_value_track(animation, "SharkBodyPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.08, Vector3(7.0, 0.0, -8.0)], [0.22, Vector3(-2.0, 0.0, 3.0)], [0.42, Vector3.ZERO]
	])
	_add_shark_value_track(animation, "SharkBodyPivot/SharkJawPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.08, Vector3(0.0, 0.0, -14.0)], [0.42, Vector3.ZERO]
	])
	_add_shark_value_track(animation, "SharkBodyPivot/SharkTailFinPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.08, Vector3(0.0, 0.0, 12.0)], [0.42, Vector3.ZERO]
	])
	return animation


func _create_shark_defeat_animation() -> Animation:
	var animation := Animation.new()
	animation.length = 0.88
	animation.loop_mode = Animation.LOOP_NONE
	_add_shark_value_track(animation, "SharkBodyPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.25, Vector3(0.0, 0.0, -12.0)], [0.68, Vector3(0.0, 0.0, -48.0)], [0.88, Vector3(0.0, 0.0, -48.0)]
	])
	_add_shark_value_track(animation, "SharkBodyPivot:position:y", [
		[0.0, 0.0], [0.68, -0.38], [0.88, -0.38]
	])
	_add_shark_value_track(animation, "SharkBodyPivot/SharkJawPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.68, Vector3(0.0, 0.0, 30.0)], [0.88, Vector3(0.0, 0.0, 30.0)]
	])
	_add_shark_value_track(animation, "SharkBodyPivot/SharkTailFinPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.68, Vector3(0.0, 0.0, 25.0)], [0.88, Vector3(0.0, 0.0, 25.0)]
	])
	return animation


func _add_shark_value_track(animation: Animation, track_path: String, keyframes: Array) -> void:
	var track_index := animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(track_index, NodePath(track_path))
	animation.track_set_interpolation_type(track_index, Animation.INTERPOLATION_LINEAR)
	for keyframe in keyframes:
		animation.track_insert_key(track_index, float(keyframe[0]), keyframe[1])


func _play_shark_animation(animation_name: StringName) -> void:
	if opponent_animation_player == null or not is_instance_valid(opponent_animation_player):
		return
	if not opponent_animation_player.has_animation(animation_name):
		push_warning("Shark animation is missing: %s" % animation_name)
		return
	opponent_animation_player.play(animation_name)


func _on_shark_animation_finished(animation_name: StringName) -> void:
	if current_opponent_name != "THE SHARK" or shark_defeated:
		return
	if animation_name == "bite" or animation_name == "hit":
		play_idle()


func _build_shark() -> void:
	var skin := _material(Color(0.18, 0.31, 0.37), 0.12, 0.42)
	var belly := _material(Color(0.64, 0.70, 0.68), 0.0, 0.6)
	var fin := _material(Color(0.075, 0.16, 0.21), 0.18, 0.42)
	var eye := _material(Color(0.95, 0.20, 0.08), 0.15, 0.25)
	var gold := _material(Color(0.62, 0.36, 0.13), 0.7, 0.32)
	_add_imported_core("shark", "SharkImportedCore")
	_add_named_mesh("SharkDorsalFin", _shark_dorsal_fin_mesh(), Vector3(0, 2.72, -0.12), Vector3(0.78, 0.92, 0.42), fin, Vector3(0, 0, 8))
	_add_mesh(_capsule(0.16, 1.0), Vector3(-0.72, 1.16, 0), Vector3.ONE, skin, Vector3(0, 0, -26))
	_add_mesh(_capsule(0.16, 1.0), Vector3(0.72, 1.16, 0), Vector3.ONE, skin, Vector3(0, 0, 26))
	_add_mesh(_cylinder(0.62, 0.12), Vector3(0, 0.08, 0), Vector3.ONE, fin)
	_add_box(Vector3(0.48, 0.15, 0.08), Vector3(0, 1.64, 0.84), fin)
	var gill_material := _material(Color(0.055, 0.12, 0.16), 0.05, 0.8)
	for side in [-1.0, 1.0]:
		for index in range(3):
			_add_box(Vector3(0.035, 0.28, 0.045), Vector3(side * (0.43 + float(index) * 0.075), 1.76, 0.30), gill_material, Vector3(0, 0, side * -12.0))
	for index in range(4):
		var tooth := _cone(0.045, 0.12)
		_add_mesh(tooth, Vector3(-0.15 + float(index) * 0.10, 1.70, 0.89), Vector3.ONE, belly, Vector3(0, 0, 180))

	var jaw_pivot := _add_attachment_pivot("SharkJawPivot")
	var jaw_shadow := BoxMesh.new()
	jaw_shadow.size = Vector3(0.56, 0.11, 0.065)
	var jaw_shadow_mesh := _add_named_mesh("SharkJawShadow", jaw_shadow, Vector3(0, 1.67, 0.88), Vector3.ONE, fin)
	var lower_jaw := _capsule(0.12, 0.56)
	var lower_jaw_mesh := _add_named_mesh("SharkLowerJaw", lower_jaw, Vector3(0, 1.54, 0.79), Vector3(1.0, 0.38, 0.55), belly)
	_attach_to_pivot(jaw_shadow_mesh, jaw_pivot)
	_attach_to_pivot(lower_jaw_mesh, jaw_pivot)
	for index in range(4):
		var lower_tooth := _cone(0.032, 0.085)
		var lower_tooth_mesh := _add_named_mesh("SharkLowerTooth%d" % index, lower_tooth, Vector3(-0.15 + float(index) * 0.10, 1.61, 0.89), Vector3.ONE, belly)
		_attach_to_pivot(lower_tooth_mesh, jaw_pivot)
	_add_named_mesh("SharkPectoralFinLeft", _shark_pectoral_fin_mesh(), Vector3(-0.73, 0.94, 0.0), Vector3(0.85, 0.42, 0.68), fin, Vector3(0, 0, -58))
	_add_named_mesh("SharkPectoralFinRight", _shark_pectoral_fin_mesh(), Vector3(0.73, 0.94, 0.0), Vector3(0.85, 0.42, 0.68), fin, Vector3(0, 0, 58))
	_add_named_mesh("SharkTailFin", _shark_tail_fin_mesh(), Vector3(0, 0.56, -0.68), Vector3(0.95, 0.72, 0.54), fin, Vector3(0, 0, 180))
	_add_named_mesh("SharkDebtMedallion", _sphere(0.17), Vector3(0, 1.36, 0.55), Vector3(1.0, 1.0, 0.28), eye)
	_add_named_mesh("SharkNeckRing", _torus(0.42, 0.48), Vector3(0, 1.80, 0.0), Vector3(1.0, 0.75, 0.85), gold)


func _build_reaper_rig_pivots() -> void:
	var body_pivot := _add_attachment_pivot("ReaperBodyPivot")
	body_pivot.position = Vector3(0.0, 1.25, 0.0)
	for child in model_root.get_children().duplicate():
		if child is MeshInstance3D or child.name == "ReaperImportedCore":
			_attach_to_pivot(child, body_pivot)

	var head_pivot := _add_attachment_pivot("ReaperHeadPivot")
	head_pivot.global_position = Vector3(0.0, 2.55, 0.02)
	for part_name in ["ReaperBoneCrownCenter", "ReaperBoneCrownLeft", "ReaperBoneCrownRight"]:
		_move_named_part_to_pivot(part_name, head_pivot)
	_attach_to_pivot(head_pivot, body_pivot)

	var chest_pivot := _add_attachment_pivot("ReaperChestPivot")
	chest_pivot.global_position = Vector3(0.0, 1.70, 0.56)
	for part_name in ["ReaperChestSigil", "ReaperChestCore"]:
		_move_named_part_to_pivot(part_name, chest_pivot)
	_attach_to_pivot(chest_pivot, body_pivot)

	for shoulder_data in [
		["ReaperLeftShoulderPivot", "ReaperShoulderSpikeLeft", Vector3(-0.67, 1.73, 0.03)],
		["ReaperRightShoulderPivot", "ReaperShoulderSpikeRight", Vector3(0.67, 1.73, 0.03)]
	]:
		var shoulder_pivot := _add_attachment_pivot(shoulder_data[0])
		shoulder_pivot.global_position = shoulder_data[2]
		_move_named_part_to_pivot(shoulder_data[1], shoulder_pivot)
		_attach_to_pivot(shoulder_pivot, body_pivot)

	var scythe_arm_pivot := _add_attachment_pivot("ReaperScytheArmPivot")
	scythe_arm_pivot.global_position = Vector3(0.56, 1.56, 0.0)
	_attach_to_pivot(scythe_arm_pivot, body_pivot)

	var scythe_pivot := model_root.find_child("ReaperScythePivot", true, false) as Node3D
	if scythe_pivot != null:
		var scythe_parts := scythe_pivot.get_children().duplicate()
		for part in scythe_parts:
			_attach_to_pivot(part, model_root)
		scythe_pivot.global_position = Vector3(0.56, 1.56, 0.0)
		_attach_to_pivot(scythe_pivot, scythe_arm_pivot)
		for part in scythe_parts:
			_attach_to_pivot(part, scythe_pivot)


func _create_reaper_animation_player() -> void:
	opponent_animation_player = AnimationPlayer.new()
	opponent_animation_player.name = "ReaperAnimationPlayer"
	opponent_animation_player.root_node = NodePath("..")
	model_root.add_child(opponent_animation_player)
	var library := AnimationLibrary.new()
	library.add_animation("idle", _create_reaper_idle_animation())
	library.add_animation("attack", _create_reaper_attack_animation())
	library.add_animation("hit", _create_reaper_hit_animation())
	library.add_animation("defeat", _create_reaper_defeat_animation())
	opponent_animation_player.add_animation_library("", library)
	opponent_animation_player.animation_finished.connect(_on_reaper_animation_finished)
	opponent_animation_player.play("idle")


func _create_reaper_idle_animation() -> Animation:
	var animation := Animation.new()
	animation.length = 2.6
	animation.loop_mode = Animation.LOOP_LINEAR
	_add_reaper_value_track(animation, "ReaperBodyPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.65, Vector3(0.0, 1.4, 0.8)], [1.3, Vector3.ZERO], [1.95, Vector3(0.0, -1.4, -0.8)], [2.6, Vector3.ZERO]
	])
	_add_reaper_value_track(animation, "ReaperBodyPivot/ReaperHeadPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.65, Vector3(-2.0, 0.0, -1.2)], [1.3, Vector3.ZERO], [1.95, Vector3(2.0, 0.0, 1.2)], [2.6, Vector3.ZERO]
	])
	_add_reaper_value_track(animation, "ReaperBodyPivot/ReaperScytheArmPivot/ReaperScythePivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.65, Vector3(0.0, 0.0, -2.5)], [1.3, Vector3.ZERO], [1.95, Vector3(0.0, 0.0, 2.5)], [2.6, Vector3.ZERO]
	])
	_add_reaper_value_track(animation, "ReaperBodyPivot/ReaperChestPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [1.3, Vector3(0.0, 0.0, 1.5)], [2.6, Vector3.ZERO]
	])
	return animation


func _create_reaper_attack_animation() -> Animation:
	var animation := Animation.new()
	animation.length = 0.78
	animation.loop_mode = Animation.LOOP_NONE
	_add_reaper_value_track(animation, "ReaperBodyPivot:position:z", [
		[0.0, 0.0], [0.16, -0.08], [0.34, 0.42], [0.78, 0.0]
	])
	_add_reaper_value_track(animation, "ReaperBodyPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.16, Vector3(0.0, 0.0, -5.0)], [0.34, Vector3(0.0, 0.0, 8.0)], [0.78, Vector3.ZERO]
	])
	_add_reaper_value_track(animation, "ReaperBodyPivot/ReaperScytheArmPivot/ReaperScythePivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.16, Vector3(0.0, 0.0, 24.0)], [0.34, Vector3(0.0, 0.0, -62.0)], [0.54, Vector3(0.0, 0.0, -28.0)], [0.78, Vector3.ZERO]
	])
	_add_reaper_value_track(animation, "ReaperBodyPivot/ReaperHeadPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.16, Vector3(-3.0, 0.0, 0.0)], [0.34, Vector3(5.0, 0.0, 0.0)], [0.78, Vector3.ZERO]
	])
	_add_reaper_value_track(animation, "ReaperBodyPivot/ReaperChestPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.34, Vector3(0.0, 0.0, -8.0)], [0.78, Vector3.ZERO]
	])
	return animation


func _create_reaper_hit_animation() -> Animation:
	var animation := Animation.new()
	animation.length = 0.48
	animation.loop_mode = Animation.LOOP_NONE
	_add_reaper_value_track(animation, "ReaperBodyPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.09, Vector3(8.0, 0.0, -11.0)], [0.24, Vector3(-2.0, 0.0, 4.0)], [0.48, Vector3.ZERO]
	])
	_add_reaper_value_track(animation, "ReaperBodyPivot/ReaperHeadPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.09, Vector3(10.0, 0.0, 6.0)], [0.48, Vector3.ZERO]
	])
	_add_reaper_value_track(animation, "ReaperBodyPivot/ReaperScytheArmPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.09, Vector3(0.0, 0.0, -16.0)], [0.48, Vector3.ZERO]
	])
	_add_reaper_value_track(animation, "ReaperBodyPivot/ReaperChestPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.09, Vector3(0.0, 0.0, 9.0)], [0.48, Vector3.ZERO]
	])
	return animation


func _create_reaper_defeat_animation() -> Animation:
	var animation := Animation.new()
	animation.length = 1.05
	animation.loop_mode = Animation.LOOP_NONE
	_add_reaper_value_track(animation, "ReaperBodyPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.30, Vector3(0.0, 0.0, -14.0)], [0.82, Vector3(0.0, 0.0, -48.0)], [1.05, Vector3(0.0, 0.0, -48.0)]
	])
	_add_reaper_value_track(animation, "ReaperBodyPivot:position:y", [
		[0.0, 1.25], [0.82, 0.82], [1.05, 0.82]
	])
	_add_reaper_value_track(animation, "ReaperBodyPivot/ReaperHeadPivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.82, Vector3(18.0, 0.0, -10.0)], [1.05, Vector3(18.0, 0.0, -10.0)]
	])
	_add_reaper_value_track(animation, "ReaperBodyPivot/ReaperScytheArmPivot/ReaperScythePivot:rotation_degrees", [
		[0.0, Vector3.ZERO], [0.82, Vector3(0.0, 0.0, 42.0)], [1.05, Vector3(0.0, 0.0, 42.0)]
	])
	return animation


func _add_reaper_value_track(animation: Animation, track_path: String, keyframes: Array) -> void:
	var track_index := animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(track_index, NodePath(track_path))
	animation.track_set_interpolation_type(track_index, Animation.INTERPOLATION_LINEAR)
	for keyframe in keyframes:
		animation.track_insert_key(track_index, float(keyframe[0]), keyframe[1])


func _play_reaper_animation(animation_name: StringName) -> void:
	if opponent_animation_player == null or not is_instance_valid(opponent_animation_player):
		return
	if not opponent_animation_player.has_animation(animation_name):
		push_warning("Reaper animation is missing: %s" % animation_name)
		return
	opponent_animation_player.play(animation_name)


func _on_reaper_animation_finished(animation_name: StringName) -> void:
	if current_opponent_name != "THE REAPER" or reaper_defeated:
		return
	if animation_name == "attack" or animation_name == "hit":
		play_idle()


func _build_reaper() -> void:
	var cloak := _material(Color(0.045, 0.035, 0.075), 0.2, 0.48)
	var hood := _material(Color(0.10, 0.07, 0.13), 0.1, 0.4)
	var bone := _material(Color(0.78, 0.72, 0.59), 0.12, 0.5)
	var glow := _material(Color(0.95, 0.08, 0.10), 0.1, 0.2)
	var steel := _material(Color(0.46, 0.51, 0.58), 0.82, 0.25)
	var scythe_pivot := _add_attachment_pivot("ReaperScythePivot")
	_add_reaper_imported_core()
	_add_reaper_imported_surface("res://assets/models/opponents/reaper_scythe_shaft.obj", "ReaperImportedSurface_ScytheShaft", scythe_pivot)
	_add_reaper_imported_surface("res://assets/models/opponents/reaper_blade_socket.obj", "ReaperImportedSurface_BladeSocket", scythe_pivot)
	var scythe_blade := _add_named_mesh("ReaperScytheBlade", _reaper_scythe_blade_mesh(), Vector3(1.22, 2.48, 0.05), Vector3(0.72, 0.72, 0.50), steel, Vector3(0, 0, -34))
	_attach_to_pivot(scythe_blade, scythe_pivot)
	_add_mesh(_cylinder(0.62, 0.12), Vector3(0, 0.08, 0), Vector3.ONE, steel)
	_add_box(Vector3(0.38, 0.13, 0.08), Vector3(0, 1.82, 0.64), bone)
	for index in range(5):
		_add_mesh(_capsule(0.035, 0.62), Vector3(0, 1.18 + float(index) * 0.15, 0.43), Vector3(1.0, 0.22, 0.48), bone, Vector3(0, 0, 90))
	_add_box(Vector3(0.20, 0.72, 0.10), Vector3(-0.34, 0.48, 0.34), cloak, Vector3(0, 0, -12))
	_add_box(Vector3(0.20, 0.72, 0.10), Vector3(0.34, 0.48, 0.34), cloak, Vector3(0, 0, 12))

	_add_named_mesh("ReaperBoneCrownCenter", _cone(0.13, 0.52), Vector3(0, 2.76, 0.04), Vector3(0.85, 1.0, 0.8), bone)
	_add_named_mesh("ReaperBoneCrownLeft", _cone(0.10, 0.40), Vector3(-0.30, 2.57, 0.02), Vector3(0.8, 1.0, 0.8), bone, Vector3(0, 0, -18))
	_add_named_mesh("ReaperBoneCrownRight", _cone(0.10, 0.40), Vector3(0.30, 2.57, 0.02), Vector3(0.8, 1.0, 0.8), bone, Vector3(0, 0, 18))
	_add_named_mesh("ReaperShoulderSpikeLeft", _cone(0.15, 0.56), Vector3(-0.67, 1.73, 0.03), Vector3(1.0, 0.78, 0.75), bone, Vector3(0, 0, -55))
	_add_named_mesh("ReaperShoulderSpikeRight", _cone(0.15, 0.56), Vector3(0.67, 1.73, 0.03), Vector3(1.0, 0.78, 0.75), bone, Vector3(0, 0, 55))
	_add_named_mesh("ReaperChestSigil", _torus(0.12, 0.18), Vector3(0, 1.70, 0.56), Vector3(1.0, 1.0, 0.3), glow)
	_add_named_mesh("ReaperChestCore", _sphere(0.075), Vector3(0, 1.70, 0.58), Vector3.ONE, glow)
	var scythe_tip := _add_named_mesh("ReaperScytheBladeTip", _cone(0.16, 0.55), Vector3(1.52, 2.40, 0.0), Vector3(1.1, 0.65, 0.55), steel, Vector3(0, 0, -65))
	var scythe_socket := _add_named_mesh("ReaperScytheSocket", _sphere(0.11), Vector3(1.10, 2.43, 0.08), Vector3(1.0, 1.0, 0.62), bone)
	var scythe_rune := _add_named_mesh("ReaperScytheRune", _sphere(0.045), Vector3(1.10, 2.43, 0.15), Vector3.ONE, glow)
	_attach_to_pivot(scythe_tip, scythe_pivot)
	_attach_to_pivot(scythe_socket, scythe_pivot)
	_attach_to_pivot(scythe_rune, scythe_pivot)
	_build_reaper_rig_pivots()

