class_name SettingsMenu
extends MenuScreen
## Owner: feat/pause-menu. Music and sound volumes and fullscreen. Changes apply at once and are
## saved when the screen closes. Opens from the title screen and the pause menu.

## Where closing saves. Tests point it elsewhere.
var save_path: String = Settings.PATH

@onready var _music: HSlider = %Music
@onready var _sfx: HSlider = %Sfx
@onready var _fullscreen: CheckButton = %Fullscreen


## Shows a menu on top of host. covered is hidden meanwhile, so focus can't wander behind the menu.
## Closing it frees it, shows covered again and focuses back_to.
static func open_over(host: Node, menu: MenuScreen, covered: Control, back_to: Control) -> void:
	covered.hide()
	host.add_child(menu)
	menu.closed.connect(func() -> void:
		menu.queue_free()
		covered.show()
		back_to.grab_focus())
	menu.open()


func _ready() -> void:
	super()
	_music.value_changed.connect(func(value: float) -> void:
		Settings.music_volume = value
		Settings.apply())
	_sfx.value_changed.connect(func(value: float) -> void:
		Settings.sfx_volume = value
		Settings.apply())
	_fullscreen.toggled.connect(func(on: bool) -> void:
		Settings.fullscreen = on
		Settings.apply())
	for slider: HSlider in [_music, _sfx]:
		slider.draw.connect(_draw_focus.bind(slider))


func open() -> void:
	super()
	# MenuScreen focuses the first button; the first control here is a slider.
	_music.grab_focus.call_deferred()


func close() -> void:
	Settings.write(save_path)
	super()


func _refresh() -> void:
	_music.set_value_no_signal(Settings.music_volume)
	_sfx.set_value_no_signal(Settings.sfx_volume)
	_fullscreen.set_pressed_no_signal(Settings.fullscreen)


## Sliders have no focus style of their own, so they borrow the buttons' ring.
func _draw_focus(slider: HSlider) -> void:
	if slider.has_focus():
		slider.draw_style_box(get_theme_stylebox(&"focus", &"Button"), Rect2(Vector2.ZERO, slider.size))
