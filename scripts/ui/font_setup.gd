extends Node
## Autoload "FontSetup". Uses the owner's INKORIA font for every interface text (menus, dialogue, HUD,
## prompts) when its file is on this machine. The font is free for personal use only and may not be
## published, so it lives in the git-ignored assets/fonts/local/ and the game falls back to Godot's
## default font without it (CI, other machines). Text painted into the world is pixel art and is unaffected.

const FONT_PATH := "res://assets/fonts/local/INKORIA.ttf"
## INKORIA's letters are small for their point size, so every interface font size is multiplied by this
## while it is in use. Without the font nothing is scaled.
const SCALE := 1.3
## Project themes whose font sizes are scaled at startup. Scenes with their own embedded theme call
## scale_theme() on it.
const THEMES: Array[String] = [
	"res://scenes/screens/screens_theme.tres",
	"res://scenes/ui/match_theme.tres",
]
const _SCALED_META := &"font_scaled"

## Keeps the scaled themes alive so the resource cache hands out the same scaled instances.
var _themes: Array[Theme] = []


func _init() -> void:
	var font := load_font()
	if font:
		# Both: the built-in theme's own default font wins over the fallback for most controls.
		ThemeDB.fallback_font = font
		ThemeDB.get_default_theme().default_font = font
		ThemeDB.fallback_font_size = scaled(ThemeDB.fallback_font_size)
		scale_theme(ThemeDB.get_default_theme())
		for path: String in THEMES:
			var theme := load(path) as Theme
			scale_theme(theme)
			_themes.append(theme)


## The personal-use font if its file is present, else null.
static func load_font() -> Font:
	return load(FONT_PATH) as Font if ResourceLoader.exists(FONT_PATH) else null


## The factor in force: SCALE with the personal font, 1.0 without it.
static func scale() -> float:
	return SCALE if load_font() else 1.0


## A font size multiplied by the factor in force (unchanged without the font).
static func scaled(size: int) -> int:
	return roundi(size * scale())


## Multiplies a theme's default font size and every font-size item by `factor`, once per theme
## (a repeat call is ignored, so a scene may call it on each instance).
static func scale_theme(theme: Theme, factor: float = scale()) -> void:
	if theme.has_meta(_SCALED_META):
		return
	theme.set_meta(_SCALED_META, true)
	if theme.default_font_size > 0:
		theme.default_font_size = roundi(theme.default_font_size * factor)
	for type: StringName in theme.get_font_size_type_list():
		for item: StringName in theme.get_font_size_list(type):
			theme.set_font_size(item, type, roundi(theme.get_font_size(item, type) * factor))
