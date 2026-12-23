extends RefCounted

## Runs the tests of a long suite by name. ONLY=_test_a,_test_b runs just those; PART=1/3 runs one in
## three, so three processes share the suite out:
##   for i in 1 2 3; do PART=$i/3 tools/t.sh guard_metal_playtest & done; wait
static func run(suite: Node, names: Array[String]) -> void:
	var only := OS.get_environment("ONLY")
	var part := OS.get_environment("PART").split("/")
	for i in names.size():
		if only != "" and not names[i] in only.split(","):
			continue
		if part.size() == 2 and i % int(part[1]) != int(part[0]) - 1:
			continue
		await suite.call(names[i])
