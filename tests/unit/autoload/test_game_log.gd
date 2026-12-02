extends TestCase
## GameLog: ghi file log, F9 dump gọi các hàm đã đăng ký.

var _dumped: int = 0

func _on_dump() -> void:
	_dumped += 1
	GameLog.info("test", "dump được gọi")

func test_log_file_is_created_and_contains_lines() -> void:
	GameLog.info("test", "dòng thử nghiệm")
	var path: String = GameLog.get_log_path()
	assert_true(FileAccess.file_exists(path), "file log tồn tại: %s" % path)
	var text: String = FileAccess.get_file_as_string(path)
	assert_true(text.contains("dòng thử nghiệm"))
	assert_true(text.contains("[test]"))

func test_dump_calls_registered_callables() -> void:
	_dumped = 0
	GameLog.register_dump(_on_dump)
	GameLog.dump("kiểm thử")
	assert_eq(_dumped, 1)
	GameLog.unregister_dump(_on_dump)
	GameLog.dump("kiểm thử 2")
	assert_eq(_dumped, 1)
