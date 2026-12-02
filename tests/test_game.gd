extends SceneTree

const CASE_BOOK := preload("res://scripts/case_book.gd")
const GAME := preload("res://main.tscn")

var failures := 0


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	test_cases()
	await test_solo()
	await test_duel()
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
	var deliberately_wrong := false
	while game.case_index < game.cases.size():
		var answer: int = game.cases[game.case_index].contradiction
		if answer >= 0 and not deliberately_wrong:
			press(game, "Accuse")
			var previous_score: int = game.solo_score
			press(game, "Clue%d" % ((answer + 1) % 3))
			check(game.solo_score == previous_score, "Wrong clue must earn no points")
			deliberately_wrong = true
		else:
			answer_case(game, answer)
		press(game, "Advance")
		if failures:
			break
	check(game.solo_score == game.cases.size() - 1, "Only a correct verdict should earn a point")
	check(game.progress.best_solo >= game.solo_score, "The final score should persist")
	var restored := preload("res://scripts/progress.gd").new()
	restored.load_from_disk()
	check(restored.best_solo == game.progress.best_solo, "A fresh session should load the same best score")
	game.queue_free()
	await process_frame


func test_duel() -> void:
	var game := GAME.instantiate()
	root.add_child(game)
	await process_frame
	press(game, "StartDuel")
	var liar_count: Array[int] = [0, 0]
	var expected: Array[int] = [0, 0]
	for index in 6:
		var liar: int = game.duel.liar
		liar_count[liar] += 1
		var case_file: Dictionary = game.duel.deck[index]
		var alternative := index % 2 == 0
		var chosen: Dictionary = case_file.alternative if alternative else case_file
		var answer: int = chosen.contradiction
		check((int(case_file.alternative.contradiction) == -1) != (int(case_file.contradiction) == -1), "Duel claims must have opposite verdicts")
		press(game, "AlternativeClaim" if alternative else "FirstClaim")
		check(not rendered_text(game.screen).contains(chosen.claim), "The handoff screen must hide the claim")
		press(game, "AcceptHandoff")
		check(rendered_text(game.screen).contains(chosen.claim), "The hunter must see the chosen claim")
		var hunter_correct := index < 4
		if hunter_correct:
			answer_case(game, answer)
		elif answer == -1:
			press(game, "Accuse")
			press(game, "Clue0")
		else:
			press(game, "Consistent")
		expected[1 - liar if hunter_correct else liar] += 1
		check(game.duel.scores == expected, "Award a point to the round winner")
		press(game, "Advance")
	check(liar_count == [3, 3], "Both players must play Kolpacı three times")
	check(rendered_text(game.screen).contains("DÜELLO TAMAMLANDI"), "The duel must end after six rounds")
	game.queue_free()
	await process_frame


func answer_case(game: Node, answer: int) -> void:
	if answer == -1:
		press(game, "Consistent")
	else:
		press(game, "Accuse")
		press(game, "Clue%d" % answer)


func rendered_text(node: Node) -> String:
	var words := ""
	if node is Label:
		words = node.text
	for child in node.get_children():
		words += rendered_text(child)
	return words


func press(game: Node, button_name: String) -> void:
	var button := game.find_child(button_name, true, false) as Button
	check(button != null, "Missing button " + button_name)
	if button:
		button.pressed.emit()


func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)
