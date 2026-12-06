class_name UIPalette extends RefCounted
## The UI colours in one place. Desaturated and pastel, to match the world: warm paper
## panels, dark brown-red text, no pure white or black. Scenes and theme files carry
## copies of these numbers (they can't read constants); scripts should use this.

## Panel background: an off-white yellow-brown.
const PAPER := Color(0.929, 0.878, 0.761)
## Hovered, selected or highlighted: a little darker than the panel.
const PAPER_DARK := Color(0.859, 0.792, 0.647)
## Pop-ups (tooltips, dropdowns) sit on top of a panel, so they're a little lighter than it.
const PAPER_LIGHT := Color(0.969, 0.937, 0.855)
## Normal text: a dark warm brown-red.
const TEXT := Color(0.42, 0.176, 0.149)
## Hover, focus and highlighted text and marks: a lighter rust.
const ACCENT := Color(0.66, 0.28, 0.18)
## Inactive or disabled text.
const MUTED := Color(0.62, 0.45, 0.38)

static var _highlight_style: StyleBoxFlat = null

## The soft pill drawn behind whatever is highlighted (a fish, a settings row...).
## Never antialiased, so its rounded corners are crisp pixels.
static func highlight_style() -> StyleBoxFlat:
	if _highlight_style == null:
		var style := StyleBoxFlat.new()
		style.bg_color = PAPER_DARK
		style.set_corner_radius_all(4)
		style.anti_aliasing = false
		_highlight_style = style
	return _highlight_style

## Draws the highlight pill behind a row. Call from a Control's _draw().
static func draw_row_highlight(control: Control) -> void:
	control.draw_style_box(highlight_style(), Rect2(Vector2(-4.0, -1.0), control.size + Vector2(8.0, 2.0)))

## A copy of a (white pixel-art) icon recoloured to `color`, keeping its shape.
static func tinted_icon(icon: Texture2D, color: Color) -> ImageTexture:
	var image := icon.get_image()
	if image == null:
		return null
	image = image.duplicate()
	image.convert(Image.FORMAT_RGBA8)
	for y in image.get_height():
		for x in image.get_width():
			var pixel := image.get_pixel(x, y)
			if pixel.a > 0.0:
				image.set_pixel(x, y, Color(color.r, color.g, color.b, pixel.a))
	return ImageTexture.create_from_image(image)

## Recolours a slider's pixel-art grabber and ticks to the text colour, and returns the
## two grabber looks so set_slider_focus can swap between them.
static func style_slider(slider: HSlider) -> Dictionary:
	var grabber: Texture2D = slider.get_theme_icon("grabber")
	var looks := {
		"normal": tinted_icon(grabber, TEXT),
		"focus": tinted_icon(grabber, ACCENT),
	}
	slider.add_theme_icon_override("grabber", looks["normal"])
	slider.add_theme_icon_override("grabber_highlight", looks["focus"])
	slider.add_theme_icon_override("tick", tinted_icon(slider.get_theme_icon("tick"), TEXT))
	return looks

## The selector tick turns rust while its row is selected.
static func set_slider_focus(slider: HSlider, looks: Dictionary, focused: bool) -> void:
	if looks.is_empty():
		return
	slider.add_theme_icon_override("grabber", looks["focus"] if focused else looks["normal"])
