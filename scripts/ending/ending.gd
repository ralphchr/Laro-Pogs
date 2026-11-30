class_name Ending
extends Control
## Owner: feat/plaza-finale. The ending (GDD §6): four still pictures with a few words, shown once
## after the fiesta final. It moves on by itself, Next hurries it and Skip (or ui_cancel) ends it.
## The World shows it over the plaza and the post-game carries on afterwards.

## The last beat is over, or the player skipped.
signal finished

## Set once the ending has been seen, so it plays only once.
const PLAYED_FLAG := &"fiesta_ending_played"
const BEAT_SECONDS := 9.0

var _beat := 0
var _elapsed := 0.0
var _done := false

@onready var _picture: TextureRect = %Picture
@onready var _words: Label = %Words
@onready var _next: Button = %Next
@onready var _skip: Button = %Skip


## Whether the player has won the fiesta and not seen the ending yet.
static func is_due() -> bool:
	return GameState.has_flag(Tournament.WON_FLAG) and not GameState.has_flag(PLAYED_FLAG)


## What each beat says, in order. title is the reputation the player has earned.
static func beats(player_name: String, title: String) -> Array[String]:
	return [
		"Fiesta night. The banderitas sway over the plaza, and the whole barangay squeezes in around one long table.",
		"One last slam. THWACK! \"You win!\" The titas, the gang and your old rivals are all shouting your name.",
		"From the first pog on the street to the fiesta crown: %s, %s." % [player_name, title],
		"Summer is ending and classes start soon. The street will still be there, and someone will want a rematch.\nLaro, pogs!",
	]


func _ready() -> void:
	_next.pressed.connect(advance)
	_skip.pressed.connect(finish)
	_show_beat()
	_next.grab_focus.call_deferred()


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= BEAT_SECONDS:
		advance()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		accept_event()
		finish()


## On to the next beat; after the last one the ending is over.
func advance() -> void:
	if _beat + 1 >= beats("", "").size():
		finish()
		return
	_beat += 1
	_show_beat()


## Ends the ending, now or when the last beat is over. Only the first call counts.
func finish() -> void:
	if _done:
		return
	_done = true
	set_process(false)
	GameState.set_flag(PLAYED_FLAG)
	finished.emit()


func _show_beat() -> void:
	_elapsed = 0.0
	var words := beats(GameState.player_name, GameState.reputation_title())
	_words.text = words[_beat]
	_picture.texture = EndingArt.picture(_beat)
	_next.text = "Back to the plaza" if _beat == words.size() - 1 else "Next"
