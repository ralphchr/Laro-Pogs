class_name JunkPickup
extends Interactable
## Owner: feat/overworld. Junk lying in the street, picked up once and traded to the magbobote
## (GDD §5).

const PROMPT_HEIGHT := 2.4

## &"bote", &"dyaryo" or &"tansan".
@export var kind: StringName = &"bote"
## Unique across the game; the flag "junk_<pickup_id>" remembers that it was taken.
@export var pickup_id: StringName

## Where the pickup reports to. Null means the GameState autoload; tests pass a spy.
var game_state: Node


func _ready() -> void:
	if _state().has_flag(flag()):
		queue_free()
		return
	set_meta(&"prompt_height", PROMPT_HEIGHT)
	var sprite: Sprite3D = $Sprite
	BlockKit.stand_up(sprite, PixelTextures.TILE)
	sprite.texture = PixelTextures.junk(kind)


## The GameState flag that marks this pickup as taken.
func flag() -> StringName:
	return StringName("junk_%s" % pickup_id)


func interact() -> void:
	if is_queued_for_deletion():
		return
	_state().add_junk(kind)
	_state().set_flag(flag())
	Audio.play_sfx(Audio.SFX_PICKUP)
	super()
	queue_free()


func _state() -> Node:
	return game_state if game_state else GameState
