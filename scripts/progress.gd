extends RefCounted

const SAVE_PATH := "user://progress.cfg"
const SAVE_SECTION := "archive"

var best_solo: int = 0


func load_from_disk() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		best_solo = maxi(0, int(config.get_value(SAVE_SECTION, "best_solo", 0)))


func record_solo(score: int) -> void:
	if score <= best_solo:
		return
	best_solo = score
	var config := ConfigFile.new()
	config.set_value(SAVE_SECTION, "best_solo", best_solo)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Kolpamania could not save progress: %s" % error_string(error))
