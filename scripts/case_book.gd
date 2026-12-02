extends RefCounted

const DATA_PATH := "res://data/cases.json"


static func load_cases() -> Array:
	var content: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	if content is Array:
		return content
	push_error("Kolpamania could not load the case archive.")
	return []


static func is_correct(case_file: Dictionary, accusation: bool, clue_index: int) -> bool:
	var contradiction: int = case_file.contradiction
	if not accusation:
		return contradiction == -1
	return contradiction != -1 and contradiction == clue_index
