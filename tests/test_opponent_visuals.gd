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
	_check(dealer_root != null and dealer_root.find_children("*", "MeshInstance3D", true, false).size() >= 20, "Dealer should include its imported core and detailed costume props beneath articulated pivots.")
	_check_imported_core(visuals, "DealerImportedCore", 3, 2.0, "Dealer")
	_check_surface_palette(visuals, "DealerImportedCore", "obsidian", Color(0.055, 0.040, 0.075), "Dealer")
	_check_surface_palette(visuals, "DealerImportedCore", "wine", Color(0.22, 0.055, 0.105), "Dealer")
	_check_surface_palette(visuals, "DealerImportedCore", "gold", Color(0.60, 0.36, 0.13), "Dealer")
	_check_surface_palette(visuals, "DealerImportedCore", "ember", Color(0.48, 0.045, 0.065), "Dealer")
	_check_attachment(visuals, "DealerCardPivot", ["DealerHeldCard", "DealerHeldCardSeal"], "Dealer card")
	_check(_named_mesh(visuals, "DealerHatCrown"), "Dealer top hat crown should be present.")
	_check(_named_mesh(visuals, "DealerHouseMedallion"), "Dealer house medallion should be present.")
	_check(_named_mesh(visuals, "DealerHeldCard"), "Dealer held card prop should be present.")
	_check(_custom_mesh(visuals, "DealerMaskPlate"), "Dealer mask should use a closed UV-mapped custom low-poly mesh.")
	_check_signature_mesh_material(visuals, "DealerMaskPlate", Color(0.60, 0.36, 0.13), "Dealer mask")
	_check(_custom_mesh(visuals, "DealerMantle"), "Dealer shoulder mantle should use a closed UV-mapped custom low-poly mesh.")
	_check_signature_mesh_material(visuals, "DealerMantle", Color(0.22, 0.055, 0.105), "Dealer mantle")
	_check_stage(visuals, "DealerStageSigil0", Color(0.92, 0.56, 0.20))
	_check(float(visuals.get("idle_clock")) > 0.0, "Opponent idle motion should advance while the model is active.")
	var dealer_card := visuals.find_child("DealerHeldCard", true, false) as Node3D
	var dealer_card_rest := dealer_card.rotation_degrees
	var dealer_torso := visuals.find_child("DealerTorsoPivot", true, false) as Node3D
	var dealer_head := visuals.find_child("DealerHeadPivot", true, false) as Node3D
	var dealer_animation_player := visuals.find_child("DealerAnimationPlayer", true, false) as AnimationPlayer
	_check(dealer_torso != null and dealer_head != null and dealer_animation_player != null, "Dealer should expose torso/head pivots and an AnimationPlayer.")
	if dealer_animation_player != null:
		for animation_name in ["idle", "attack", "hit", "defeat"]:
			_check(dealer_animation_player.has_animation(animation_name), "Dealer animation should exist: %s" % animation_name)
			if not dealer_animation_player.has_animation(animation_name):
				continue
			var animation := dealer_animation_player.get_animation(animation_name)
			_check(animation.length > 0.0 and animation.get_track_count() > 0, "Dealer animation should contain timed tracks: %s" % animation_name)
			var expected_loop := Animation.LOOP_LINEAR if animation_name == "idle" else Animation.LOOP_NONE
			_check(animation.loop_mode == expected_loop, "Dealer animation loop mode should be correct: %s" % animation_name)
			var animation_root := dealer_animation_player.get_node_or_null(dealer_animation_player.root_node)
			for track_index in range(animation.get_track_count()):
				var track_path := String(animation.track_get_path(track_index))
				var target_path := track_path.split(":")[0]
				_check(animation_root != null and animation_root.get_node_or_null(NodePath(target_path)) != null, "Dealer animation track target should resolve: %s" % track_path)
		_check(dealer_animation_player.current_animation == "idle", "Dealer idle animation should start automatically.")
	var dealer_torso_rest_z := dealer_torso.position.z if dealer_torso != null else 0.0
	visuals.call("play_attack")
	await create_timer(0.07).timeout
	_check(dealer_card != null and not dealer_card.rotation_degrees.is_equal_approx(dealer_card_rest), "Dealer attack should animate the held card into a forward strike.")
	_check(dealer_torso != null and dealer_torso.position.z > dealer_torso_rest_z + 0.10, "Dealer torso should lunge forward while striking with its card.")
	await create_timer(0.62).timeout
	_check(dealer_card != null and dealer_card.rotation_degrees.is_equal_approx(dealer_card_rest), "Dealer held card should return to its rest pose after attacking.")
	_check(dealer_torso != null and is_equal_approx(dealer_torso.position.z, dealer_torso_rest_z), "Dealer torso should return to its rest depth after attacking.")
	_check(dealer_animation_player != null and dealer_animation_player.current_animation == "idle", "Dealer attack should transition back to idle.")
	if dealer_head != null and dealer_animation_player != null:
		var head_rest := dealer_head.rotation_degrees
		visuals.call("play_hit")
		await create_timer(0.09).timeout
		_check(not dealer_head.rotation_degrees.is_equal_approx(head_rest), "Dealer hit reaction should animate the head pivot.")
		await create_timer(0.42).timeout
		_check(dealer_animation_player.current_animation == "idle", "Dealer hit reaction should transition back to idle.")
		visuals.call("play_defeat")
		await create_timer(0.12).timeout
		_check(dealer_animation_player.current_animation == "defeat", "Dealer defeat animation should start.")
		_check(bool(visuals.get("dealer_defeated")), "Dealer defeat state should be retained.")

	visuals.call("show_opponent", "THE SHARK")
	await process_frame
	var shark_root := visuals.get_node_or_null("OpponentModel") as Node3D
	_check(shark_root != null and shark_root.find_children("*", "MeshInstance3D", true, false).size() >= 26, "Shark should retain its complete detailed mesh hierarchy beneath the animation pivots.")
	_check_imported_core(visuals, "SharkImportedCore", 3, 2.0, "Shark")
	_check_surface_palette(visuals, "SharkImportedCore", "deepsea", Color(0.035, 0.16, 0.21), "Shark")
	_check_surface_palette(visuals, "SharkImportedCore", "silver", Color(0.46, 0.62, 0.66), "Shark")
	_check_surface_palette(visuals, "SharkImportedCore", "fin", Color(0.025, 0.085, 0.12), "Shark")
	_check_surface_palette(visuals, "SharkImportedCore", "gold", Color(0.48, 0.31, 0.12), "Shark")
	_check_surface_palette(visuals, "SharkImportedCore", "ember", Color(0.55, 0.075, 0.035), "Shark")
	_check_attachment(visuals, "SharkJawPivot", ["SharkJawShadow", "SharkLowerJaw", "SharkLowerTooth0", "SharkLowerTooth1", "SharkLowerTooth2", "SharkLowerTooth3"], "Shark jaw")
	_check(_named_mesh(visuals, "SharkTailFin"), "Shark tail fin should be present.")
	_check(_custom_mesh(visuals, "SharkDorsalFin"), "Shark dorsal fin should use a closed UV-mapped extruded silhouette.")
	_check_signature_mesh_material(visuals, "SharkDorsalFin", Color(0.025, 0.085, 0.12), "Shark dorsal fin")
	_check(_custom_mesh(visuals, "SharkPectoralFinLeft"), "Shark pectoral fins should use closed UV-mapped extruded silhouettes.")
	_check_signature_mesh_material(visuals, "SharkPectoralFinLeft", Color(0.025, 0.085, 0.12), "Shark left pectoral fin")
	_check(_custom_mesh(visuals, "SharkPectoralFinRight"), "Both shark pectoral fins should be closed UV-mapped custom meshes.")
	_check_signature_mesh_material(visuals, "SharkPectoralFinRight", Color(0.025, 0.085, 0.12), "Shark right pectoral fin")
	_check(_custom_mesh(visuals, "SharkTailFin"), "Shark tail should use a closed UV-mapped forked fin mesh.")
	_check_signature_mesh_material(visuals, "SharkTailFin", Color(0.025, 0.085, 0.12), "Shark tail fin")
	_check_stage(visuals, "SharkStageBubble0", Color(0.16, 0.76, 0.82))
	_check(visuals.find_child("DealerStageSigil0", true, false) == null, "Switching to Shark should remove the Dealer stage sigils.")
	_check(_named_mesh(visuals, "SharkJawShadow"), "Shark jaw detail should be present.")
	_check(_named_mesh(visuals, "SharkDebtMedallion"), "Shark debt medallion should be present.")
	_check(visuals.find_child("DealerHatCrown", true, false) == null, "Switching opponents should remove the previous Dealer model.")
	var shark_body_pivot := visuals.find_child("SharkBodyPivot", true, false) as Node3D
	var shark_jaw_pivot := visuals.find_child("SharkJawPivot", true, false) as Node3D
	var shark_tail_pivot := visuals.find_child("SharkTailFinPivot", true, false) as Node3D
	var shark_jaw := visuals.find_child("SharkLowerJaw", true, false) as Node3D
	var shark_animation_player := visuals.find_child("SharkAnimationPlayer", true, false) as AnimationPlayer
	_check(shark_body_pivot != null and shark_jaw_pivot != null and shark_tail_pivot != null and shark_animation_player != null, "Shark should expose body, jaw, tail pivots and a dedicated AnimationPlayer.")
	_check(shark_body_pivot != null and shark_body_pivot.get_node_or_null("SharkJawPivot") == shark_jaw_pivot, "Shark jaw pivot should be parented beneath its articulated body.")
	_check_attachment(visuals, "SharkDorsalFinPivot", ["SharkDorsalFin"], "Shark dorsal fin")
	_check_attachment(visuals, "SharkLeftPectoralFinPivot", ["SharkPectoralFinLeft"], "Shark left pectoral fin")
	_check_attachment(visuals, "SharkRightPectoralFinPivot", ["SharkPectoralFinRight"], "Shark right pectoral fin")
	_check_attachment(visuals, "SharkTailFinPivot", ["SharkTailFin"], "Shark tail fin")
	if shark_animation_player != null:
		for animation_name in ["idle", "bite", "hit", "defeat"]:
			_check(shark_animation_player.has_animation(animation_name), "Shark animation should exist: %s" % animation_name)
			if not shark_animation_player.has_animation(animation_name):
				continue
			var animation := shark_animation_player.get_animation(animation_name)
			_check(animation.length > 0.0 and animation.get_track_count() > 0, "Shark animation should contain timed tracks: %s" % animation_name)
			var expected_loop := Animation.LOOP_LINEAR if animation_name == "idle" else Animation.LOOP_NONE
			_check(animation.loop_mode == expected_loop, "Shark animation loop mode should be correct: %s" % animation_name)
			var animation_root := shark_animation_player.get_node_or_null(shark_animation_player.root_node)
			for track_index in range(animation.get_track_count()):
				var track_path := String(animation.track_get_path(track_index))
				var target_path := track_path.split(":")[0]
				_check(animation_root != null and animation_root.get_node_or_null(NodePath(target_path)) != null, "Shark animation track target should resolve: %s" % track_path)
	_check(shark_animation_player != null and shark_animation_player.current_animation == "idle", "Shark idle animation should start automatically.")
	var shark_body_rest_z := shark_body_pivot.position.z if shark_body_pivot != null else 0.0
	var shark_jaw_rest_rotation := shark_jaw_pivot.rotation_degrees if shark_jaw_pivot != null else Vector3.ZERO
	var shark_tail_rest_rotation := shark_tail_pivot.rotation_degrees if shark_tail_pivot != null else Vector3.ZERO
	visuals.call("play_attack")
	await create_timer(0.34).timeout
	print("SHARK_BITE_POSE_DIAGNOSTIC body_z=%s jaw_z=%s tail_z=%s animation=%s" % [shark_body_pivot.position.z if shark_body_pivot != null else "missing", shark_jaw_pivot.rotation_degrees.z if shark_jaw_pivot != null else "missing", shark_tail_pivot.rotation_degrees.z if shark_tail_pivot != null else "missing", shark_animation_player.current_animation if shark_animation_player != null else "missing"])
	_check(shark_jaw_pivot != null and not shark_jaw_pivot.rotation_degrees.is_equal_approx(shark_jaw_rest_rotation), "Shark bite should rotate the lower-jaw pivot open.")
	_check(shark_tail_pivot != null and not shark_tail_pivot.rotation_degrees.is_equal_approx(shark_tail_rest_rotation), "Shark bite should counter-swing its tail fin.")
	_check(shark_body_pivot != null and shark_body_pivot.position.z > shark_body_rest_z + 0.10, "Shark body should lunge forward during the bite.")
	await create_timer(0.30).timeout
	_check(shark_jaw_pivot != null and abs(shark_jaw_pivot.rotation_degrees.z) < 5.0, "Shark jaw should settle back near its idle rest pose after biting.")
	_check(shark_tail_pivot != null and abs(shark_tail_pivot.rotation_degrees.z) < 5.0, "Shark tail should settle back near its idle rest pose after biting.")
	_check(shark_body_pivot != null and is_equal_approx(shark_body_pivot.position.z, shark_body_rest_z), "Shark body should return to its rest depth after biting.")
	_check(shark_animation_player != null and shark_animation_player.current_animation == "idle", "Shark bite should transition back to idle.")
	if shark_animation_player != null and shark_body_pivot != null:
		var body_rest_rotation := shark_body_pivot.rotation_degrees
		visuals.call("play_hit")
		await create_timer(0.10).timeout
		_check(not shark_body_pivot.rotation_degrees.is_equal_approx(body_rest_rotation), "Shark hit reaction should recoil the articulated body.")
		await create_timer(0.45).timeout
		_check(shark_animation_player.current_animation == "idle", "Shark hit reaction should transition back to idle.")
		visuals.call("play_defeat")
		await create_timer(0.75).timeout
		_check(shark_animation_player.current_animation == "defeat", "Shark defeat animation should remain on its terminal clip.")
		_check(bool(visuals.get("shark_defeated")), "Shark defeat state should be retained.");

	visuals.call("show_opponent", "THE REAPER")
	await process_frame
	var reaper_root := visuals.get_node_or_null("OpponentModel") as Node3D
	_check(reaper_root != null and reaper_root.find_children("*", "MeshInstance3D", true, false).size() >= 20, "Reaper should retain its complete detailed mesh hierarchy beneath the animation pivots.")
	_check_imported_core(visuals, "ReaperImportedCore", 3, 2.5, "Reaper")
	_check_surface_palette(visuals, "ReaperImportedBodyMesh", "obsidian", Color(0.045, 0.035, 0.075), "Reaper")
	_check_surface_palette(visuals, "ReaperImportedBodyMesh", "violet", Color(0.12, 0.065, 0.22), "Reaper")
	_check_surface_palette(visuals, "ReaperImportedBodyMesh", "bone", Color(0.42, 0.34, 0.24), "Reaper")
	_check_surface_palette(visuals, "ReaperImportedBodyMesh", "ember", Color(0.43, 0.035, 0.085), "Reaper")
	_check_imported_surface_instance(visuals, "ReaperImportedSurface_ScytheShaft", "Reaper scythe shaft")
	_check_imported_surface_instance(visuals, "ReaperImportedSurface_BladeSocket", "Reaper blade socket")
	_check_attachment(visuals, "ReaperScythePivot", ["ReaperScytheBlade", "ReaperScytheBladeTip", "ReaperScytheSocket", "ReaperScytheRune"], "Reaper scythe")
	_check(_named_mesh(visuals, "ReaperBoneCrownCenter"), "Reaper bone crown should be present.")
	_check(_named_mesh(visuals, "ReaperChestSigil"), "Reaper chest sigil should be present.")
	_check(_named_mesh(visuals, "ReaperScytheBlade"), "Reaper scythe blade should be present.")
	_check(_custom_mesh(visuals, "ReaperScytheBlade"), "Reaper scythe blade should use a closed UV-mapped curved crescent mesh.")
	_check_signature_mesh_material(visuals, "ReaperScytheBlade", Color(0.22, 0.29, 0.38), "Reaper scythe blade")
	_check(_named_mesh(visuals, "ReaperScytheSocket"), "Reaper scythe should have an armored blade socket.")
	_check(_named_mesh(visuals, "ReaperScytheRune"), "Reaper scythe socket should carry a glowing rune.")
	_check_stage(visuals, "ReaperStageShard0", Color(0.82, 0.12, 0.24))
	_check(visuals.find_child("SharkStageBubble0", true, false) == null, "Switching to Reaper should remove the Shark stage bubbles.")
	_check(visuals.find_child("SharkTailFin", true, false) == null, "Switching opponents should remove the previous Shark model.")
	var reaper_body := visuals.find_child("ReaperBodyPivot", true, false) as Node3D
	var reaper_head := visuals.find_child("ReaperHeadPivot", true, false) as Node3D
	var reaper_chest := visuals.find_child("ReaperChestPivot", true, false) as Node3D
	var reaper_arm := visuals.find_child("ReaperScytheArmPivot", true, false) as Node3D
	var reaper_scythe := visuals.find_child("ReaperScythePivot", true, false) as Node3D
	var reaper_animation_player := visuals.find_child("ReaperAnimationPlayer", true, false) as AnimationPlayer
	_check(reaper_body != null and reaper_head != null and reaper_chest != null and reaper_arm != null and reaper_scythe != null and reaper_animation_player != null, "Reaper should expose body, head, chest, scythe-arm/scythe pivots and a dedicated AnimationPlayer.")
	_check(reaper_body != null and reaper_head != null and reaper_head.get_parent() == reaper_body, "Reaper head pivot should be parented beneath its articulated body.")
	_check(reaper_body != null and reaper_chest != null and reaper_chest.get_parent() == reaper_body, "Reaper chest pivot should be parented beneath its articulated body.")
	_check(reaper_body != null and reaper_arm != null and reaper_arm.get_parent() == reaper_body, "Reaper scythe arm should be parented beneath its articulated body.")
	_check(reaper_arm != null and reaper_scythe != null and reaper_scythe.get_parent() == reaper_arm, "Reaper scythe pivot should be parented beneath its scythe arm.")
	_check_attachment(visuals, "ReaperHeadPivot", ["ReaperBoneCrownCenter", "ReaperBoneCrownLeft", "ReaperBoneCrownRight"], "Reaper head")
	_check_attachment(visuals, "ReaperChestPivot", ["ReaperChestSigil", "ReaperChestCore"], "Reaper chest")
	_check_attachment(visuals, "ReaperLeftShoulderPivot", ["ReaperShoulderSpikeLeft"], "Reaper left shoulder")
	_check_attachment(visuals, "ReaperRightShoulderPivot", ["ReaperShoulderSpikeRight"], "Reaper right shoulder")
	_check_attachment(visuals, "ReaperScythePivot", ["ReaperScytheBlade", "ReaperScytheBladeTip", "ReaperScytheSocket", "ReaperScytheRune"], "Reaper scythe")
	var reaper_core := visuals.find_child("ReaperImportedCore", true, false) as Node3D
	var reaper_scythe_shaft := visuals.find_child("ReaperImportedSurface_ScytheShaft", true, false) as MeshInstance3D
	var reaper_blade_socket := visuals.find_child("ReaperImportedSurface_BladeSocket", true, false) as MeshInstance3D
	_check(reaper_body != null and reaper_core != null and reaper_core.get_parent() == reaper_body, "Reaper imported body surfaces should be grouped beneath the articulated body pivot.")
	_check(reaper_scythe != null and reaper_scythe_shaft != null and reaper_scythe_shaft.get_parent() == reaper_scythe, "Imported Reaper scythe shaft should move with the articulated scythe pivot.")
	_check(reaper_scythe != null and reaper_blade_socket != null and reaper_blade_socket.get_parent() == reaper_scythe, "Imported Reaper blade socket should move with the articulated scythe pivot.")
	_check(reaper_scythe_shaft != null and reaper_scythe_shaft.mesh != null and reaper_scythe_shaft.mesh.get_surface_count() > 0, "Imported Reaper scythe shaft should retain its original material surfaces.")
	_check(reaper_blade_socket != null and reaper_blade_socket.mesh != null and reaper_blade_socket.mesh.get_surface_count() > 0, "Imported Reaper blade socket should retain its original material surfaces.")
	if reaper_animation_player != null:
		for animation_name in ["idle", "attack", "hit", "defeat"]:
			_check(reaper_animation_player.has_animation(animation_name), "Reaper animation should exist: %s" % animation_name)
			if not reaper_animation_player.has_animation(animation_name):
				continue
			var animation := reaper_animation_player.get_animation(animation_name)
			_check(animation.length > 0.0 and animation.get_track_count() > 0, "Reaper animation should contain timed tracks: %s" % animation_name)
			var expected_loop := Animation.LOOP_LINEAR if animation_name == "idle" else Animation.LOOP_NONE
			_check(animation.loop_mode == expected_loop, "Reaper animation loop mode should be correct: %s" % animation_name)
			var animation_root := reaper_animation_player.get_node_or_null(reaper_animation_player.root_node)
			for track_index in range(animation.get_track_count()):
				var track_path := String(animation.track_get_path(track_index))
				var target_path := track_path.split(":")[0]
				_check(animation_root != null and animation_root.get_node_or_null(NodePath(target_path)) != null, "Reaper animation track target should resolve: %s" % track_path)
				_check(animation.track_get_key_count(track_index) >= 2, "Reaper animation track should contain at least two pose keys: %s" % track_path)
	_check(reaper_animation_player != null and reaper_animation_player.current_animation == "idle", "Reaper idle animation should start automatically.")
	if reaper_animation_player != null and reaper_body != null and reaper_head != null and reaper_scythe != null:
		reaper_animation_player.seek(0.8, true)
		_check(abs(reaper_body.rotation_degrees.y) > 0.05, "Reaper idle should animate its body pivot.")
		_check(abs(reaper_head.rotation_degrees.x) > 0.05, "Reaper idle should animate its head/crown pivot.")
		_check(abs(reaper_scythe.rotation_degrees.z) > 0.05, "Reaper idle should animate its scythe pivot.")
		reaper_animation_player.seek(0.0, true)
	var reaper_body_rest_z := reaper_body.position.z if reaper_body != null else 0.0
	var reaper_scythe_rest := reaper_scythe.rotation_degrees if reaper_scythe != null else Vector3.ZERO
	visuals.call("play_attack")
	_check(reaper_animation_player != null and reaper_animation_player.current_animation == "attack", "Reaper attack request should enter the attack clip.")
	if reaper_animation_player != null:
		reaper_animation_player.seek(0.08, true)
		_check(reaper_body != null and reaper_body.position.z < reaper_body_rest_z - 0.02, "Reaper attack should draw back during its anticipation phase.")
		reaper_animation_player.seek(0.34, true)
		_check(reaper_scythe != null and not reaper_scythe.rotation_degrees.is_equal_approx(reaper_scythe_rest), "Reaper attack should swing its articulated scythe through a visible arc.")
		_check(reaper_body != null and reaper_body.position.z > reaper_body_rest_z + 0.10, "Reaper body should lunge while swinging the scythe.")
	await create_timer(0.55).timeout
	_check(reaper_scythe != null and abs(reaper_scythe.rotation_degrees.z) < 5.0, "Reaper scythe should settle near its idle rest pose after the attack.")
	_check(reaper_body != null and is_equal_approx(reaper_body.position.z, reaper_body_rest_z), "Reaper body should return to its rest depth after attacking.")
	_check(reaper_animation_player != null and reaper_animation_player.current_animation == "idle", "Reaper attack should transition back to idle.")
	if reaper_animation_player != null and reaper_body != null:
		var body_rest_rotation := reaper_body.rotation_degrees
		visuals.call("play_hit")
		await create_timer(0.12).timeout
		_check(not reaper_body.rotation_degrees.is_equal_approx(body_rest_rotation), "Reaper hit reaction should recoil the articulated body.")
		await create_timer(0.48).timeout
		_check(reaper_animation_player.current_animation == "idle", "Reaper hit reaction should transition back to idle.")
		visuals.call("play_defeat")
		await create_timer(1.10).timeout
		_check(not reaper_animation_player.is_playing(), "Reaper defeat clip should finish without restarting idle or another animation.")
		_check(bool(visuals.get("reaper_defeated")), "Reaper defeat state should be retained.")
		_check(reaper_body.position.y < 1.0 and reaper_body.rotation_degrees.z < -40.0, "Reaper defeat should collapse the body into a terminal fallen pose.")

	if failures > 0:
		push_error("%d opponent visual test(s) failed." % failures)
	else:
		print("OPPONENT VISUAL TESTS: PASS (3 opponent models)")
	host.queue_free()
	quit(1 if failures > 0 else 0)

func _check_imported_core(parent: Node, node_name: String, minimum_surfaces: int, minimum_extent: float, label: String) -> void:
	var instance := parent.find_child(node_name, true, false) as Node3D
	_check(instance != null, "%s must load its original imported OBJ core mesh." % label)
	if instance == null:
		return
	var surface_instances: Array[MeshInstance3D] = []
	if instance is MeshInstance3D:
		surface_instances.append(instance as MeshInstance3D)
	else:
		for surface_node in instance.find_children("*", "MeshInstance3D", true, false):
			var mesh_instance := surface_node as MeshInstance3D
			if mesh_instance != null:
				surface_instances.append(mesh_instance)
	var surface_count := 0
	var combined_bounds := AABB()
	var has_bounds := false
	var surface_names: PackedStringArray = []
	for mesh_instance in surface_instances:
		if mesh_instance.mesh == null:
			continue
		surface_count += mesh_instance.mesh.get_surface_count()
		var surface_bounds := mesh_instance.mesh.get_aabb()
		combined_bounds = surface_bounds if not has_bounds else combined_bounds.merge(surface_bounds)
		has_bounds = true
		for surface_index in range(mesh_instance.mesh.get_surface_count()):
			surface_names.append(mesh_instance.mesh.surface_get_name(surface_index))
			_check_imported_surface_material(mesh_instance, surface_index, label)
	print("%s imported OBJ surface names: %s" % [label, surface_names])
	_check(surface_count >= minimum_surfaces, "%s imported core should retain separate material surfaces." % label)
	_check(has_bounds and combined_bounds.size.length() >= minimum_extent, "%s imported core should have a non-trivial 3D silhouette." % label)


func _check_imported_surface_instance(parent: Node, node_name: String, label: String) -> void:
	var instance := parent.find_child(node_name, true, false) as MeshInstance3D
	_check(instance != null and instance.mesh != null, "%s should load its imported mesh." % label)
	if instance == null or instance.mesh == null:
		return
	for surface_index in range(instance.mesh.get_surface_count()):
		_check_imported_surface_material(instance, surface_index, label)


func _check_imported_surface_material(instance: MeshInstance3D, surface_index: int, label: String) -> void:
	var surface_name := String(instance.mesh.surface_get_name(surface_index)).to_lower()
	var material := instance.get_surface_override_material(surface_index) as ShaderMaterial
	_check(material != null, "%s surface '%s' must have an explicit opponent material override." % [label, surface_name])
	if material == null:
		return
	_check(material.shader != null and material.shader.resource_path == "res://shaders/opponent_surface.gdshader", "%s surface '%s' should use the shared opponent surface shader." % [label, surface_name])
	_check(typeof(material.get_shader_parameter("base_color")) == TYPE_COLOR, "%s surface '%s' should expose its opponent-specific base color." % [label, surface_name])
	_check(typeof(material.get_shader_parameter("roughness")) == TYPE_FLOAT, "%s surface '%s' should expose a PBR roughness value." % [label, surface_name])
	var surface_format: int = instance.mesh.surface_get_format(surface_index)
	_check((surface_format & Mesh.ARRAY_FORMAT_TEX_UV) != 0, "%s surface '%s' should retain UV coordinates for procedural material detail." % [label, surface_name])


func _check_surface_palette(parent: Node, node_name: String, surface_name: String, expected_color: Color, opponent_label: String) -> void:
	var actual_color := _surface_base_color(parent, node_name, surface_name)
	_check(actual_color.is_equal_approx(expected_color), "%s surface '%s' should use its authored opponent-specific palette." % [opponent_label, surface_name])


func _surface_base_color(parent: Node, node_name: String, target_surface_name: String) -> Color:
	var instance := parent.find_child(node_name, true, false) as MeshInstance3D
	if instance == null or instance.mesh == null:
		return Color.MAGENTA
	for surface_index in range(instance.mesh.get_surface_count()):
		if String(instance.mesh.surface_get_name(surface_index)).to_lower() == target_surface_name:
			var material := instance.get_surface_override_material(surface_index) as ShaderMaterial
			if material != null and typeof(material.get_shader_parameter("base_color")) == TYPE_COLOR:
				var base_color: Color = material.get_shader_parameter("base_color")
				return base_color
	return Color.MAGENTA


func _check_attachment(parent: Node, pivot_name: String, part_names: Array[String], label: String) -> void:
	var pivot := parent.find_child(pivot_name, true, false) as Node3D
	_check(pivot != null, "%s should expose a stable animation attachment pivot." % label)
	if pivot == null:
		return
	for part_name in part_names:
		var part := parent.find_child(part_name, true, false) as Node3D
		_check(part != null and part.get_parent() == pivot, "%s part %s should be parented beneath its animation pivot." % [label, part_name])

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
	if mesh.get_surface_count() != 1 or mesh.get_aabb().size.length() <= 0.01:
		return false
	var surface_format: int = mesh.surface_get_format(0)
	if (surface_format & Mesh.ARRAY_FORMAT_TEX_UV) == 0 or mesh.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
		return false
	var surface_arrays: Array = mesh.surface_get_arrays(0)
	if surface_arrays.size() <= Mesh.ARRAY_TEX_UV or surface_arrays.size() <= Mesh.ARRAY_VERTEX:
		return false
	var vertices: PackedVector3Array = surface_arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = surface_arrays[Mesh.ARRAY_TEX_UV]
	if vertices.size() < 12 or vertices.size() % 3 != 0 or uvs.size() != vertices.size():
		return false
	for uv in uvs:
		if is_nan(uv.x) or is_inf(uv.x) or is_nan(uv.y) or is_inf(uv.y):
			return false
		if uv.x < -0.001 or uv.x > 1.001 or uv.y < -0.001 or uv.y > 1.001:
			return false
	return _mesh_is_closed(vertices)


func _mesh_is_closed(vertices: PackedVector3Array) -> bool:
	var edge_counts: Dictionary = {}
	for triangle_index in range(0, vertices.size(), 3):
		var a := vertices[triangle_index]
		var b := vertices[triangle_index + 1]
		var c := vertices[triangle_index + 2]
		if (b - a).cross(c - a).length_squared() <= 0.00000001:
			return false
		_count_mesh_edge(edge_counts, a, b)
		_count_mesh_edge(edge_counts, b, c)
		_count_mesh_edge(edge_counts, c, a)
	for edge_count in edge_counts.values():
		if int(edge_count) != 2:
			return false
	return not edge_counts.is_empty()


func _count_mesh_edge(edge_counts: Dictionary, a: Vector3, b: Vector3) -> void:
	var a_key := "%.4f,%.4f,%.4f" % [a.x, a.y, a.z]
	var b_key := "%.4f,%.4f,%.4f" % [b.x, b.y, b.z]
	var edge_key := a_key + "|" + b_key if a_key < b_key else b_key + "|" + a_key
	edge_counts[edge_key] = int(edge_counts.get(edge_key, 0)) + 1


func _check_signature_mesh_material(parent: Node, node_name: String, expected_color: Color, label: String) -> void:
	var part := parent.find_child(node_name, true, false) as MeshInstance3D
	_check(part != null and part.material_override is ShaderMaterial, "%s should use a cached opponent ShaderMaterial." % label)
	if part == null:
		return
	var material := part.material_override as ShaderMaterial
	if material == null:
		return
	_check(material.shader != null and material.shader.resource_path == "res://shaders/opponent_surface.gdshader", "%s should use the shared opponent surface shader." % label)
	var base_color_value: Variant = material.get_shader_parameter("base_color")
	_check(typeof(base_color_value) == TYPE_COLOR, "%s should expose its opponent-specific base color." % label)
	if typeof(base_color_value) == TYPE_COLOR:
		var base_color: Color = base_color_value
		_check(base_color.is_equal_approx(expected_color), "%s should use its intended opponent surface palette." % label)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

# ART-013: Reaper bone material is deliberately darker to preserve facial detail under stage lighting.
