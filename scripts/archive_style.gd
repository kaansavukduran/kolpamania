extends RefCounted

const INK := Color("#101c18")
const PANEL := Color("#1b2b24")
const PANEL_BORDER := Color("#3b5043")
const PAPER := Color("#f2e5cb")
const PAPER_INK := Color("#2d251a")
const MUTED := Color("#b6c3ae")
const AMBER := Color("#ebc184")
const GREEN := Color("#abdbad")
const CORAL := Color("#ffc0a4")
const BODY_FONT := preload("res://assets/OpenSans-Regular.ttf")
const HEADING_FONT := preload("res://assets/DejaVuSerif-Bold.ttf")


static func box(fill: Color, stroke: Color, radius: int = 12, inset: int = 16) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = stroke
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = inset
	style.content_margin_right = inset
	style.content_margin_top = inset
	style.content_margin_bottom = inset
	return style


static func create_theme() -> Theme:
	var design := Theme.new()
	design.default_font = BODY_FONT
	design.default_font_size = 19
	design.set_color("font_color", "Label", PAPER)
	design.set_color("font_color", "Button", PAPER)
	design.set_color("font_hover_color", "Button", PAPER)
	design.set_color("font_pressed_color", "Button", PAPER)
	design.set_color("font_focus_color", "Button", PAPER)
	design.set_stylebox("normal", "Button", box(PANEL, PANEL_BORDER, 9, 13))
	design.set_stylebox("hover", "Button", box(Color("#2a3d32"), AMBER, 9, 13))
	design.set_stylebox("pressed", "Button", box(Color("#31483a"), AMBER, 9, 13))
	var focus := box(Color.TRANSPARENT, AMBER, 9, 0)
	focus.set_border_width_all(3)
	design.set_stylebox("focus", "Button", focus)
	design.set_type_variation("PrimaryButton", "Button")
	for color_name in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		design.set_color(color_name, "PrimaryButton", PAPER_INK)
	design.set_stylebox("normal", "PrimaryButton", box(AMBER, AMBER, 9, 13))
	design.set_stylebox("hover", "PrimaryButton", box(Color("#ffe0a8"), AMBER, 9, 13))
	design.set_stylebox("pressed", "PrimaryButton", box(Color("#d9ab6c"), AMBER, 9, 13))
	var primary_focus := focus.duplicate() as StyleBoxFlat
	primary_focus.border_color = Color("#ffffff")
	primary_focus.set_expand_margin_all(3.0)
	design.set_stylebox("focus", "PrimaryButton", primary_focus)
	return design
