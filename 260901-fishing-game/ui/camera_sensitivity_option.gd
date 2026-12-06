class_name CameraSensitivityOption extends HBoxContainer

## Emits the camera's rotation speed directly, in degrees/sec.
signal sensitivity_changed(value: float)

@onready var slider: HSlider = $HSlider
@onready var label: Label = $Label

var _highlighted: bool = false
var _grabber_looks: Dictionary = {}

func _ready() -> void:
	_grabber_looks = UIPalette.style_slider(slider)
	slider.value_changed.connect(_on_slider_changed)
	sensitivity_changed.emit(slider.value)

func _on_slider_changed(value: float) -> void:
	sensitivity_changed.emit(value)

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
