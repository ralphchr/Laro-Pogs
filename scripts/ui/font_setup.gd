extends Node
## Autoload "FontSetup". Uses the owner's INKORIA font for every interface text (menus, dialogue, HUD,
## prompts) when its file is on this machine. The font is free for personal use only and may not be
## published, so it lives in the git-ignored assets/fonts/local/ and the game falls back to Godot's
## default font without it (CI, other machines). Text painted into the world is pixel art and is unaffected.

const FONT_PATH := "res://assets/fonts/local/INKORIA.ttf"


func _init() -> void:
	var font := load_font()
	if font:
		# Both: the built-in theme's own default font wins over the fallback for most controls.
		ThemeDB.fallback_font = font
		ThemeDB.get_default_theme().default_font = font


## The personal-use font if its file is present, else null.
static func load_font() -> Font:
	return load(FONT_PATH) as Font if ResourceLoader.exists(FONT_PATH) else null
