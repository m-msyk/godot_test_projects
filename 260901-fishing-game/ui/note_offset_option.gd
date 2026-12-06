class_name NoteOffsetOption extends HBoxContainer

signal note_offset_changed(value: float)

const DEFAULT_OFFSET: float = 0.25

@onready var slider: HSlider = $HSlider
@onready var value_label: Label = $ValueLabel
@onready var label: Label = $Label

var _highlighted: bool = false
var _grabber_looks: Dictionary = {}

func _ready() -> void:
	_grabber_looks = UIPalette.style_slider(slider)
	slider.min_value = -0.25   # 0ms effective
	slider.max_value = 0.75    # 500ms effective
	slider.step = 0.01
	slider.value = PlayerData.note_offset
	slider.value_changed.connect(_on_slider_changed)
	_update_label(PlayerData.note_offset)

func _on_slider_changed(value: float) -> void:
	print("slider changed to: ", value, " | note_offset now: ", value)
	PlayerData.note_offset = value
	_update_label(value)
	note_offset_changed.emit(value)

func _update_label(value: float) -> void:
	var relative := (value - DEFAULT_OFFSET) * 1000
	value_label.text = "%+.0fms" % relative

func set_highlighted(highlighted: bool) -> void:
	_highlighted = highlighted
	label.add_theme_color_override("font_color", UIPalette.ACCENT if highlighted else UIPalette.TEXT)
	UIPalette.set_slider_focus(slider, _grabber_looks, highlighted)
	queue_redraw()

func _draw() -> void:
	if _highlighted:
		UIPalette.draw_row_highlight(self)

func adjust(direction: int) -> void:
	slider.value += direction * slider.step
