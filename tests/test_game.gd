extends SceneTree

const CASE_BOOK := preload("res://scripts/case_book.gd")
const GAME := preload("res://main.tscn")

var failures := 0


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	test_cases()
	await test_solo()
	if failures == 0:
		print("Kolpamania tests passed")
	quit(1 if failures else 0)


func test_cases() -> void:
	var cases := CASE_BOOK.load_cases()
	check(cases.size() >= 6, "The archive must offer at least six cases")
	var ids := {}
	var consistent := 0
	var inconsistent := 0
	for case_file: Dictionary in cases:
		var id: String = case_file.id
		check(not ids.has(id), "Duplicate case id: " + id)
		ids[id] = true
		for field in ["title", "place", "claim", "explanation"]:
			check(not str(case_file[field]).strip_edges().is_empty(), id + " missing " + field)
		check(case_file.clues.size() == 3, id + " must have three clues")
		for clue: Array in case_file.clues:
			check(clue.size() == 2 and not clue[0].is_empty() and not clue[1].is_empty(), id + " has an incomplete clue")
		var answer: int = case_file.contradiction
		check(answer >= -1 and answer < 3, id + " has an invalid contradiction index")
		check(CASE_BOOK.is_correct(case_file, false, -1) == (answer == -1), id + " wrongly judged consistent")
		for index in 3:
			check(CASE_BOOK.is_correct(case_file, true, index) == (answer == index), id + " wrongly judged clue")
		if answer == -1:
			consistent += 1
		else:
			inconsistent += 1
	check(consistent == inconsistent, "Consistent and inconsistent cases should be balanced")


func test_solo() -> void:
	var game := GAME.instantiate()
	root.add_child(game)
	await process_frame
	press(game, "StartSolo")
	press(game, "Accuse")
	press(game, "Clue1")
	check(game.solo_score == 0, "Wrong clue must earn no points")
	press(game, "Advance")
	press(game, "Consistent")
	check(game.solo_score == 1, "Correct consistent verdict must earn a point")
	press(game, "Advance")
	while game.case_index < game.cases.size():
		var answer: int = game.cases[game.case_index].contradiction
		if answer == -1:
			press(game, "Consistent")
		else:
			press(game, "Accuse")
			press(game, "Clue%d" % answer)
		press(game, "Advance")
		if failures:
			break
	check(game.progress.best_solo >= game.cases.size() - 1, "The final score should persist")
	var restored := preload("res://scripts/progress.gd").new()
	restored.load_from_disk()
	check(restored.best_solo == game.progress.best_solo, "A fresh session should load the same best score")
	game.queue_free()
	await process_frame


func press(game: Node, button_name: String) -> void:
	var button := game.find_child(button_name, true, false) as Button
	check(button != null, "Missing button " + button_name)
	if button:
		button.pressed.emit()


func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)
