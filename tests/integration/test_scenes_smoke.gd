extends TestCase
## Smoke test: every scene under res://scenes instantiates, enters the tree and survives 2 frames.
## Catches broken ext_resource paths, missing nodes (@onready), bad exports and failed asserts.

const SCENES_DIR: String = "res://scenes"
## Scenes whose _ready changes the running scene (would hijack the test run).
const SKIP_FILES: Array[String] = ["boot.tscn", "company_splash.tscn"]

func test_all_scenes_instantiate_and_run_two_frames() -> void:
	var paths: Array[String] = []
	_collect_scenes(SCENES_DIR, paths)
	assert_true(paths.size() > 0, "no scenes found under " + SCENES_DIR)
	for path in paths:
		if path.get_file() in SKIP_FILES:
			continue
		var node: Node = instantiate_scene(path)
		if node == null:
			continue
		add_to_tree(node)
		await await_frames(2)
		assert_true(is_instance_valid(node), "scene was freed unexpectedly: " + path)
		tree.paused = false
		if is_instance_valid(node):
			node.free()

func _collect_scenes(dir_path: String, out: Array[String]) -> void:
	for file_name in DirAccess.get_files_at(dir_path):
		if file_name.ends_with(".tscn"):
			out.append(dir_path.path_join(file_name))
	for sub_dir in DirAccess.get_directories_at(dir_path):
		_collect_scenes(dir_path.path_join(sub_dir), out)
