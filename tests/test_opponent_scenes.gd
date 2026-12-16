extends SceneTree

const OPPONENT_SCENES := [
	{"scene": preload("res://scenes/opponents/dealer.tscn"), "name": "THE DEALER", "part": "DealerMaskPlate"},
	{"scene": preload("res://scenes/opponents/shark.tscn"), "name": "THE SHARK", "part": "SharkDorsalFin"},
	{"scene": preload("res://scenes/opponents/reaper.tscn"), "name": "THE REAPER", "part": "ReaperScytheBlade"}
]

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	for case_data in OPPONENT_SCENES:
		var packed_scene := case_data["scene"] as PackedScene
		var expected_name := str(case_data["name"])
		var expected_part := str(case_data["part"])
		var instance := packed_scene.instantiate() as Node3D
		root.add_child(instance)
		await process_frame
		_check(str(instance.get("initial_opponent_name")) == expected_name, "%s scene should declare its opponent identity." % expected_name)
		_check(str(instance.get("current_opponent_name")) == expected_name, "%s scene should build the correct opponent model." % expected_name)
		_check(instance.get_node_or_null("OpponentModel") != null, "%s scene should contain its generated model root." % expected_name)
		var part := instance.find_child(expected_part, true, false) as MeshInstance3D
		_check(part != null and part.mesh != null, "%s scene should contain its signature 3D model detail." % expected_name)
		instance.queue_free()
		await process_frame
	if failures > 0:
		push_error("%d opponent scene test(s) failed." % failures)
	else:
		print("OPPONENT SCENE TESTS: PASS (Dealer, Shark, Reaper)")
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)
