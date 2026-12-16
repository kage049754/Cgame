extends SceneTree

const OpponentVisualsScript = preload("res://scripts/opponent_visuals.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var host := Node3D.new()
	root.add_child(host)
	var visuals := OpponentVisualsScript.new()
	host.add_child(visuals)

	visuals.call("show_opponent", "THE DEALER")
	for frame_index in range(3):
		await process_frame
	var dealer_root := visuals.get_node_or_null("OpponentModel") as Node3D
	_check(dealer_root != null, "Dealer should be built under a dedicated opponent model root.")
	_check(dealer_root != null and dealer_root.get_child_count() >= 20, "Dealer should include its imported core and detailed costume props.")
	_check_imported_core(visuals, "DealerImportedCore", 3, 2.0, "Dealer")
	var dealer_card_pivot := visuals.find_child("DealerCardPivot", true, false) as Node3D
	var dealer_card_component := visuals.find_child("DealerHeldCard", true, false) as Node3D
	var dealer_card_seal := visuals.find_child("DealerHeldCardSeal", true, false) as Node3D
	_check(dealer_card_pivot != null and dealer_card_pivot.get_parent() == dealer_root, "Dealer card pivot should be a stable child of the opponent model root.")
	_check(dealer_card_component != null and dealer_card_component.get_parent() == dealer_card_pivot and dealer_card_seal != null and dealer_card_seal.get_parent() == dealer_card_pivot, "Dealer held card and seal should move as one pivoted assembly.")
	_check(_named_mesh(visuals, "DealerHatCrown"), "Dealer top hat crown should be present.")
	_check(_named_mesh(visuals, "DealerHouseMedallion"), "Dealer house medallion should be present.")
	_check(_named_mesh(visuals, "DealerHeldCard"), "Dealer held card prop should be present.")
	_check(_custom_mesh(visuals, "DealerMaskPlate"), "Dealer mask should use a closed custom low-poly mesh.")
	_check(_custom_mesh(visuals, "DealerMantle"), "Dealer shoulder mantle should use a closed custom low-poly mesh.")
	_check_stage(visuals, "DealerStageSigil0", Color(0.92, 0.56, 0.20))
	_check(float(visuals.get("idle_clock")) > 0.0, "Opponent idle motion should advance while the model is active.")
	var dealer_card_rest := dealer_card_pivot.rotation_degrees if dealer_card_pivot != null else Vector3.ZERO
	var dealer_body_rest_z := dealer_root.position.z
	visuals.call("play_attack")
	await create_timer(0.07).timeout
	_check(dealer_card_pivot != null and not dealer_card_pivot.rotation_degrees.is_equal_approx(dealer_card_rest), "Dealer attack should animate the held-card pivot into a forward strike.")
	_check(dealer_root != null and dealer_root.position.z > dealer_body_rest_z + 0.10, "Dealer body should lunge forward while striking with its card.")
	await create_timer(0.35).timeout
	_check(dealer_card_pivot != null and dealer_card_pivot.rotation_degrees.is_equal_approx(dealer_card_rest), "Dealer held-card pivot should return to its rest pose after attacking.")
	_check(dealer_root != null and is_equal_approx(dealer_root.position.z, dealer_body_rest_z), "Dealer body should return to its rest depth after attacking.")

	visuals.call("show_opponent", "THE SHARK")
	await process_frame
	var shark_root := visuals.get_node_or_null("OpponentModel") as Node3D
	_check(shark_root != null and shark_root.get_child_count() >= 27, "Shark should build a complete detailed model hierarchy.")
	_check_imported_core(visuals, "SharkImportedCore", 3, 2.0, "Shark")
	var shark_jaw_pivot := visuals.find_child("SharkJawPivot", true, false) as Node3D
	var shark_tail_pivot := visuals.find_child("SharkTailPivot", true, false) as Node3D
	var shark_lower_jaw_component := visuals.find_child("SharkLowerJaw", true, false) as Node3D
	var shark_tail_component := visuals.find_child("SharkTailFin", true, false) as Node3D
	_check(shark_jaw_pivot != null and shark_jaw_pivot.get_parent() == shark_root and shark_lower_jaw_component != null and shark_lower_jaw_component.get_parent() == shark_jaw_pivot, "Shark lower jaw should be attached to its stable jaw pivot.")
	for tooth_index in range(4):
		var tooth := visuals.find_child("SharkLowerTooth%d" % tooth_index, true, false) as Node3D
		_check(tooth != null and tooth.get_parent() == shark_jaw_pivot, "Shark lower teeth should move with the jaw pivot.")
	_check(shark_tail_pivot != null and shark_tail_pivot.get_parent() == shark_root and shark_tail_component != null and shark_tail_component.get_parent() == shark_tail_pivot, "Shark tail fin should be attached to its stable tail pivot.")
	_check(_named_mesh(visuals, "SharkTailFin"), "Shark tail fin should be present.")
	_check(_custom_mesh(visuals, "SharkDorsalFin"), "Shark dorsal fin should use a custom extruded silhouette.")
	_check(_custom_mesh(visuals, "SharkPectoralFinLeft"), "Shark pectoral fins should use custom extruded silhouettes.")
	_check(_custom_mesh(visuals, "SharkPectoralFinRight"), "Both shark pectoral fins should be custom meshes.")
	_check(_custom_mesh(visuals, "SharkTailFin"), "Shark tail should use a custom forked fin mesh.")
	_check_stage(visuals, "SharkStageBubble0", Color(0.16, 0.76, 0.82))
	_check(visuals.find_child("DealerStageSigil0", true, false) == null, "Switching to Shark should remove the Dealer stage sigils.")
	_check(_named_mesh(visuals, "SharkJawShadow"), "Shark jaw detail should be present.")
	_check(_named_mesh(visuals, "SharkDebtMedallion"), "Shark debt medallion should be present.")
	_check(visuals.find_child("DealerHatCrown", true, false) == null, "Switching opponents should remove the previous Dealer model.")
	var shark_jaw_rest := shark_jaw_pivot.rotation_degrees if shark_jaw_pivot != null else Vector3.ZERO
	var shark_body_rest_z := shark_root.position.z
	visuals.call("play_attack")
	await create_timer(0.07).timeout
	_check(shark_jaw_pivot != null and not shark_jaw_pivot.rotation_degrees.is_equal_approx(shark_jaw_rest), "Shark attack should rotate the lower-jaw pivot into a bite.")
	_check(shark_root != null and shark_root.position.z > shark_body_rest_z + 0.10, "Shark body should lunge with its jaw during a bite.")
	await create_timer(0.35).timeout
	_check(shark_jaw_pivot != null and shark_jaw_pivot.rotation_degrees.is_equal_approx(shark_jaw_rest), "Shark jaw pivot should return to its rest pose after biting.")
	_check(shark_root != null and is_equal_approx(shark_root.position.z, shark_body_rest_z), "Shark body should return to its rest depth after biting.")

	visuals.call("show_opponent", "THE REAPER")
	await process_frame
	var reaper_root := visuals.get_node_or_null("OpponentModel") as Node3D
	_check(reaper_root != null and reaper_root.get_child_count() >= 21, "Reaper should build a complete detailed model hierarchy.")
	_check_imported_core(visuals, "ReaperImportedCore", 3, 2.5, "Reaper")
	var reaper_scythe_pivot := visuals.find_child("ReaperScythePivot", true, false) as Node3D
	var reaper_blade_component := visuals.find_child("ReaperScytheBlade", true, false) as Node3D
	var reaper_blade_tip_component := visuals.find_child("ReaperScytheBladeTip", true, false) as Node3D
	var reaper_assembly_component := visuals.find_child("ReaperScytheAssembly", true, false) as MeshInstance3D
	var reaper_rune_component := visuals.find_child("ReaperScytheRune", true, false) as Node3D
	_check(reaper_scythe_pivot != null and reaper_scythe_pivot.get_parent() == reaper_root, "Reaper scythe pivot should be a stable child of the opponent model root.")
	_check(reaper_assembly_component != null and reaper_assembly_component.get_parent() == reaper_scythe_pivot and reaper_assembly_component.mesh != null and reaper_assembly_component.mesh.get_surface_count() >= 2 and reaper_assembly_component.get_aabb().size.length() > 1.0, "Imported Reaper scythe shaft and socket should load as a separate two-material attachment mesh.")
	_check(reaper_blade_component != null and reaper_blade_component.get_parent() == reaper_scythe_pivot and reaper_blade_tip_component != null and reaper_blade_tip_component.get_parent() == reaper_scythe_pivot and reaper_rune_component != null and reaper_rune_component.get_parent() == reaper_scythe_pivot, "Reaper scythe shaft, blade, tip and rune should form one pivoted assembly.")
	_check(_named_mesh(visuals, "ReaperBoneCrownCenter"), "Reaper bone crown should be present.")
	_check(_named_mesh(visuals, "ReaperChestSigil"), "Reaper chest sigil should be present.")
	_check(_named_mesh(visuals, "ReaperScytheBlade"), "Reaper scythe blade should be present.")
	_check(_custom_mesh(visuals, "ReaperScytheBlade"), "Reaper scythe blade should use a curved crescent mesh.")
	_check(_named_mesh(visuals, "ReaperScytheRune"), "Reaper scythe socket should carry a glowing rune.")
	_check_stage(visuals, "ReaperStageShard0", Color(0.82, 0.12, 0.24))
	_check(visuals.find_child("SharkStageBubble0", true, false) == null, "Switching to Reaper should remove the Shark stage bubbles.")
	_check(visuals.find_child("SharkTailFin", true, false) == null, "Switching opponents should remove the previous Shark model.")
	var reaper_blade_rest := reaper_scythe_pivot.rotation_degrees if reaper_scythe_pivot != null else Vector3.ZERO
	var reaper_body_rest_z := reaper_root.position.z
	visuals.call("play_attack")
	await create_timer(0.07).timeout
	_check(reaper_scythe_pivot != null and not reaper_scythe_pivot.rotation_degrees.is_equal_approx(reaper_blade_rest), "Reaper attack should swing the complete scythe assembly through an attack arc.")
	_check(reaper_root != null and reaper_root.position.z > reaper_body_rest_z + 0.10, "Reaper body should lunge while swinging the scythe.")
	await create_timer(0.36).timeout
	_check(reaper_scythe_pivot != null and reaper_scythe_pivot.rotation_degrees.is_equal_approx(reaper_blade_rest), "Reaper scythe should return to its rest pose after swinging.")
	_check(reaper_root != null and is_equal_approx(reaper_root.position.z, reaper_body_rest_z), "Reaper body should return to its rest depth after swinging.")

	if failures > 0:
		push_error("%d opponent visual test(s) failed." % failures)
	else:
		print("OPPONENT VISUAL TESTS: PASS (3 opponent models)")
	host.queue_free()
	quit(1 if failures > 0 else 0)

func _check_imported_core(parent: Node, node_name: String, minimum_surfaces: int, minimum_extent: float, label: String) -> void:
	var instance := parent.find_child(node_name, true, false) as MeshInstance3D
	_check(instance != null and instance.mesh != null, "%s must load its original imported OBJ core mesh." % label)
	if instance == null or instance.mesh == null:
		return
	_check(instance.mesh.get_surface_count() >= minimum_surfaces, "%s imported core should retain separate material surfaces." % label)
	_check(instance.mesh.get_aabb().size.length() >= minimum_extent, "%s imported core should have a non-trivial 3D silhouette." % label)

func _check_stage(parent: Node, detail_name: String, expected_light_color: Color) -> void:
	var stage := parent.get_node_or_null("BossStage") as Node3D
	_check(stage != null, "Every opponent should own a separate BossStage root.")
	if stage == null:
		return
	var outer_ring := stage.get_node_or_null("BossStageOuterRing") as MeshInstance3D
	var inner_ring := stage.get_node_or_null("BossStageInnerRing") as MeshInstance3D
	_check(outer_ring != null and outer_ring.mesh is TorusMesh, "Boss stage outer ring should use a TorusMesh.")
	_check(inner_ring != null and inner_ring.mesh is TorusMesh, "Boss stage inner ring should use a TorusMesh.")
	var outer_material := outer_ring.material_override as StandardMaterial3D if outer_ring != null else null
	_check(outer_material != null and outer_material.emission_enabled, "Boss stage rings should use emissive materials.")
	var stage_light := stage.get_node_or_null("BossStageLight") as OmniLight3D
	_check(stage_light != null and stage_light.light_color.is_equal_approx(expected_light_color), "Boss stage should use its unique accent light color.")
	_check(stage.find_child(detail_name, true, false) != null, "Boss stage should contain its opponent-specific decorative detail.")

func _named_mesh(parent: Node, node_name: String) -> bool:
	var part := parent.find_child(node_name, true, false) as MeshInstance3D
	return part != null and part.mesh != null and part.material_override != null


func _custom_mesh(parent: Node, node_name: String) -> bool:
	var part := parent.find_child(node_name, true, false) as MeshInstance3D
	if part == null or not (part.mesh is ArrayMesh):
		return false
	var mesh := part.mesh as ArrayMesh
	return mesh.get_surface_count() == 1 and mesh.get_aabb().size.length() > 0.01

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)
