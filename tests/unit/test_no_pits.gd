extends GutTest
## Play-tested: falling into a pit is too hard for the audience. Every map a player
## meets (levels and COMMESSA chunks) has a continuous floor; the sandbox (tests and
## demos only) is the exception.

const SKIP := ["sandbox.txt"]


func _maps() -> Array[String]:
	var paths: Array[String] = []
	for dir in ["res://src/data/levels/", "res://src/data/commessa/chunks/"]:
		for file in DirAccess.get_files_at(dir):
			if file.ends_with(".txt") and not file in SKIP:
				paths.append(dir + file)
	return paths


func test_floors_have_no_holes() -> void:
	var maps := _maps()
	assert_gt(maps.size(), 5)
	for path in maps:
		var map := LevelMap.load_file(path)
		var bottom := map.rows[map.height - 1]
		for x in map.width:
			assert_true(LevelMap.SOLID_CHARS.contains(bottom[x]), "%s: hole in the floor at column %d" % [path.get_file(), x])
