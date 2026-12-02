extends RefCounted

const ROUND_COUNT := 6

var round_index := 0
var scores: Array[int] = [0, 0]
var deck: Array
var selected_case: Dictionary
var liar: int:
	get:
		return round_index % 2
var hunter: int:
	get:
		return 1 - liar


func _init(available_cases: Array) -> void:
	deck = available_cases.duplicate()
	deck.shuffle()


func choose_alternative(alternative: bool) -> void:
	selected_case = deck[round_index].duplicate()
	if alternative:
		selected_case.merge(selected_case.alternative, true)


func score_round(correct: bool) -> void:
	scores[hunter if correct else liar] += 1
