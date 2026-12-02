extends Control

const CaseBook := preload("res://scripts/case_book.gd")
const Duel := preload("res://scripts/duel.gd")
const Progress := preload("res://scripts/progress.gd")
const Style := preload("res://scripts/archive_style.gd")
const ICON := preload("res://assets/icon.png")
const DESK := preload("res://assets/archive-desk.webp")

var cases: Array
var duel_cases: Array
var duel: Duel
var progress := Progress.new()
var case_index: int = 0
var solo_score: int = 0
var scroll: ScrollContainer
var column: VBoxContainer
var screen: VBoxContainer
var hero_layout: BoxContainer


func _ready() -> void:
	theme = Style.create_theme()
	cases = CaseBook.load_cases()
	duel_cases = cases.filter(func(case_file: Dictionary) -> bool: return case_file.has("alternative"))
	progress.load_from_disk()
	_build_frame()
	show_menu()


func _build_frame() -> void:
	var background := ColorRect.new()
	background.color = Style.INK
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margins := MarginContainer.new()
	margins.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]:
		margins.add_theme_constant_override("margin_" + side, 24)
	scroll.add_child(margins)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	margins.add_child(row)
	row.add_spacer(false)

	column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 24)
	row.add_child(column)
	row.add_spacer(false)
	resized.connect(_fit_column)
	_fit_column()

	var masthead := HBoxContainer.new()
	masthead.add_theme_constant_override("separation", 10)
	column.add_child(masthead)
	var mark := TextureRect.new()
	mark.texture = ICON
	mark.custom_minimum_size = Vector2(42, 42)
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	masthead.add_child(mark)
	var brand := _label(masthead, "KOLPAMANIA", 19, Style.PAPER)
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var version: String = ProjectSettings.get_setting("application/config/version")
	var version_label := _label(masthead, "v" + version, 15, Style.MUTED)
	version_label.autowrap_mode = TextServer.AUTOWRAP_OFF

	screen = VBoxContainer.new()
	screen.add_theme_constant_override("separation", 16)
	column.add_child(screen)


func _fit_column() -> void:
	column.custom_minimum_size.x = minf(840.0, maxf(0.0, size.x - 64.0))
	if is_instance_valid(hero_layout) and hero_layout.is_inside_tree():
		hero_layout.vertical = size.x < 685.0


func _clear_screen() -> void:
	for item in screen.get_children():
		screen.remove_child(item)
		item.queue_free()
	scroll.set_deferred("scroll_vertical", 0)


func _label(parent: Container, words: String, point_size: int, color: Color, heading := false) -> Label:
	var label := Label.new()
	label.text = words
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", point_size)
	label.add_theme_color_override("font_color", color)
	if heading:
		label.add_theme_font_override("font", Style.HEADING_FONT)
	parent.add_child(label)
	return label


func _button(parent: Container, caption: String, action: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 58.0
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if primary:
		button.theme_type_variation = &"PrimaryButton"
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func _panel(parent: Container, fill: Color, stroke: Color, inset := 17) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Style.box(fill, stroke, 12, inset))
	parent.add_child(panel)
	var contents := VBoxContainer.new()
	contents.add_theme_constant_override("separation", 8)
	panel.add_child(contents)
	return contents


func show_menu() -> void:
	duel = null
	_clear_screen()
	var hero := _panel(screen, Style.PANEL, Style.PANEL_BORDER, 22)
	hero_layout = BoxContainer.new()
	hero_layout.add_theme_constant_override("separation", 20)
	hero.add_child(hero_layout)
	var introduction := VBoxContainer.new()
	introduction.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	introduction.add_theme_constant_override("separation", 8)
	hero_layout.add_child(introduction)
	_label(introduction, "VAKA ARŞİVİ", 16, Style.AMBER)
	_label(introduction, "Kolpa Avcısı", 42, Style.PAPER, true)
	_label(introduction, "Kanıtları incele. Bir kolpa varsa hangi ayrıntının onu ele verdiğini göster.", 21, Style.MUTED)
	var artwork := TextureRect.new()
	artwork.texture = DESK
	artwork.custom_minimum_size.y = 174.0
	artwork.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_layout.add_child(artwork)
	_fit_column()
	var solo := _panel(screen, Style.PANEL, Style.PANEL_BORDER)
	_label(solo, "Tek kişilik soruşturma", 24, Style.PAPER, true)
	_label(solo, "%d vaka  ·  En iyi skor %d" % [cases.size(), progress.best_solo], 17, Style.MUTED)
	if cases.is_empty():
		_label(solo, "Vaka arşivi yüklenemedi. Oyunu yeniden aç.", 19, Style.CORAL)
		return
	var start := _button(solo, "Soruşturmayı başlat", start_solo, true)
	start.name = "StartSolo"

	if duel_cases.size() >= Duel.ROUND_COUNT:
		var versus := _panel(screen, Style.PANEL, Style.PANEL_BORDER)
		_label(versus, "Yerel düello", 24, Style.PAPER, true)
		_label(versus, "2 oyuncu  ·  6 tur  ·  Aynı cihaz", 17, Style.MUTED)
		var start_versus := _button(versus, "Düelloyu başlat", start_duel)
		start_versus.name = "StartDuel"


func start_solo() -> void:
	case_index = 0
	solo_score = 0
	cases.shuffle()
	_show_case()


func start_duel() -> void:
	duel = Duel.new(duel_cases)
	_show_duel_setup()


func _show_duel_setup() -> void:
	_clear_screen()
	var case_file: Dictionary = duel.deck[duel.round_index]
	_label(screen, "TUR %d / %d" % [duel.round_index + 1, Duel.ROUND_COUNT], 15, Style.AMBER)
	_label(screen, "Oyuncu %d · Kolpacı" % (duel.liar + 1), 32, Style.PAPER, true)
	_label(screen, "%s · %s" % [case_file.title, case_file.place], 19, Style.MUTED)
	_label(screen, "Kanıtları oku. Avcıya göstereceğin iddiayı seç.", 21, Style.PAPER)
	_show_clues(case_file)
	_duel_option(case_file.claim, false)
	_duel_option(case_file.alternative.claim, true)
	_button(screen, "Ana menü", show_menu)


func _duel_option(claim: String, alternative: bool) -> void:
	var option := _panel(screen, Style.PANEL, Style.PANEL_BORDER)
	_label(option, claim, 20, Style.PAPER)
	var choose := _button(option, "Bu iddiayı kilitle", _lock_claim.bind(alternative), true)
	choose.name = "AlternativeClaim" if alternative else "FirstClaim"


func _lock_claim(alternative: bool) -> void:
	duel.choose_alternative(alternative)
	_show_handoff(
		"Cihazı Oyuncu %d’ye ver" % (duel.hunter + 1),
		"Bir sonraki ekranda seçilen iddiayı ve kanıtları yalnızca Avcı incelesin.",
		_show_case
	)


func _show_handoff(title: String, hint: String, next_action: Callable) -> void:
	_clear_screen()
	_label(screen, "CİHAZ DEĞİŞİMİ", 15, Style.AMBER)
	_label(screen, title, 35, Style.PAPER, true)
	_label(screen, hint, 21, Style.MUTED)
	var proceed := _button(screen, "Hazırım", next_action, true)
	proceed.name = "AcceptHandoff"
	proceed.grab_focus()


func _active_case() -> Dictionary:
	return duel.selected_case if duel != null else cases[case_index]


func _show_case(selecting_clue := false) -> void:
	_clear_screen()
	var case_file := _active_case()
	if duel != null:
		_label(screen, "TUR %02d · OYUNCU %d / KOLPA AVCISI" % [
			duel.round_index + 1, duel.hunter + 1
		], 15, Style.AMBER)
	else:
		_label(screen, "%s   /   DOSYA %02d · %02d" % [
			case_file.place, case_index + 1, cases.size()
		], 15, Style.AMBER)
	_label(screen, case_file.title, 34, Style.PAPER, true)
	var statement := _panel(screen, Style.PAPER, Style.AMBER)
	_label(statement, "İDDİA", 15, Style.PAPER_INK)
	_label(statement, case_file.claim, 22, Style.PAPER_INK)
	_label(screen, "Çelişen kanıtı seç" if selecting_clue else "Kanıtlar", 22, Style.PAPER, true)

	_show_clues(case_file, selecting_clue)

	if selecting_clue:
		_button(screen, "Karara dön", _show_case)
	else:
		var decisions := HBoxContainer.new()
		decisions.add_theme_constant_override("separation", 10)
		screen.add_child(decisions)
		var consistent := _button(decisions, "Tutarlı", _judge.bind(false, -1))
		consistent.name = "Consistent"
		consistent.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var accuse := _button(decisions, "Kolpa", _show_case.bind(true), true)
		accuse.name = "Accuse"
		accuse.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(screen, "Ana menü", show_menu)


func _show_clues(case_file: Dictionary, selecting_clue := false) -> void:
	for index in case_file.clues.size():
		var clue: Array = case_file.clues[index]
		var card := _panel(screen, Style.PANEL, Style.PANEL_BORDER, 12)
		_label(card, "%02d  %s" % [index + 1, clue[0]], 18, Style.AMBER)
		_label(card, clue[1], 19, Style.PAPER)
		if selecting_clue:
			var select := _button(card, "%02d numaralı kanıtı seç" % (index + 1), _judge.bind(true, index), true)
			select.name = "Clue%d" % index


func _judge(accusation: bool, clue_index: int) -> void:
	var case_file := _active_case()
	var correct := CaseBook.is_correct(case_file, accusation, clue_index)
	_clear_screen()
	if duel != null:
		duel.score_round(correct)
		_label(screen, "TUR %02d · SONUÇ" % (duel.round_index + 1), 15, Style.AMBER)
	else:
		if correct:
			solo_score += 1
		_label(screen, "DOSYA %02d · SONUÇ" % (case_index + 1), 15, Style.AMBER)
	_label(screen, "Doğru karar" if correct else "Karar hatalı", 34, Style.GREEN if correct else Style.CORAL, true)
	var result := _panel(screen, Style.PAPER, Style.AMBER)
	_label(result, "Tutarlı" if int(case_file.contradiction) == -1 else "Kolpa", 24, Style.PAPER_INK, true)
	_label(result, case_file.explanation, 21, Style.PAPER_INK)
	var caption: String
	var next_action: Callable
	if duel != null:
		_label(screen, _duel_score(), 20, Style.MUTED)
		caption = "Sıradaki tur" if duel.round_index + 1 < Duel.ROUND_COUNT else "Sonucu gör"
		next_action = _advance_duel
	else:
		_label(screen, "Skor  %d / %d" % [solo_score, case_index + 1], 20, Style.MUTED)
		caption = "Sıradaki vaka" if case_index + 1 < cases.size() else "Sonucu gör"
		next_action = _advance
	var next_case := _button(screen, caption, next_action, true)
	next_case.name = "Advance"
	next_case.grab_focus()


func _advance() -> void:
	case_index += 1
	if case_index < cases.size():
		_show_case()
		return
	progress.record_solo(solo_score)
	_clear_screen()
	_label(screen, "SORUŞTURMA TAMAMLANDI", 16, Style.AMBER)
	_label(screen, "%d / %d" % [solo_score, cases.size()], 52, Style.PAPER, true)
	_label(screen, "En iyi skor  %d" % progress.best_solo, 21, Style.MUTED)
	_button(screen, "Yeniden oyna", start_solo, true)
	_button(screen, "Ana menü", show_menu)


func _duel_score() -> String:
	return "Oyuncu 1  %d  ·  %d  Oyuncu 2" % duel.scores


func _advance_duel() -> void:
	duel.round_index += 1
	if duel.round_index < Duel.ROUND_COUNT:
		_show_duel_setup()
		return
	_clear_screen()
	_label(screen, "DÜELLO TAMAMLANDI", 16, Style.AMBER)
	var winner := "Berabere"
	if duel.scores[0] != duel.scores[1]:
		winner = "Oyuncu %d kazandı" % (1 if duel.scores[0] > duel.scores[1] else 2)
	_label(screen, winner, 39, Style.PAPER, true)
	_label(screen, _duel_score(), 21, Style.MUTED)
	_button(screen, "Yeni düello", start_duel, true)
	_button(screen, "Ana menü", show_menu)
