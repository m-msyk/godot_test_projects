class_name ExitOption extends Button

signal exit_pressed

func _ready() -> void:
	_connect_signals()

func _connect_signals() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	exit_pressed.emit()

var _pill: StyleBoxFlat = null
var _no_style := StyleBoxEmpty.new()

func set_highlighted(highlighted: bool) -> void:
	add_theme_color_override("font_color", UIPalette.ACCENT if highlighted else UIPalette.TEXT)
	if _pill == null:
		_pill = UIPalette.highlight_style().duplicate()
		_pill.expand_margin_left = 6.0
		_pill.expand_margin_right = 6.0
		_pill.expand_margin_top = 1.0
		_pill.expand_margin_bottom = 1.0
	add_theme_stylebox_override("normal", _pill if highlighted else _no_style)

func activate() -> void:
	pressed.emit()
