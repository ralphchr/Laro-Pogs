class_name Npc
extends Node3D
## One resident of the barangay standing in the world (GDD §4, §6): a billboard sprite the player
## can talk to. The origin is at the feet.

## The conversation is about to open. Freeze the player here.
signal talk_started(npc: Npc)
## The balloon has closed.
signal talk_finished(npc: Npc)

const BALLOON: PackedScene = preload("res://scenes/npc/balloon.tscn")

## Who this is. Set it before the NPC enters the tree.
@export var data: NpcData

var _talking: bool = false

@onready var _sprite: AnimatedSprite3D = $Sprite


func _ready() -> void:
	($Interactable as Interactable).interacted.connect(talk)
	_sprite.sprite_frames = PixelSprites.character_frames(data.look)
	_sprite.offset.y = _sprite.sprite_frames.get_frame_texture(&"idle_down", 0).get_height() / 2.0
	_sprite.play(&"idle_down")


## Opens this NPC's conversation. Does nothing while it is already open.
## Pass the player's position to make the NPC turn to them first.
func talk(player_position: Vector3 = Vector3.INF) -> void:
	if _talking:
		return
	_talking = true
	if player_position.is_finite():
		face(player_position)
	talk_started.emit(self)
	var balloon: Node = DialogueManager.show_dialogue_balloon_scene(
		BALLOON, data.dialogue as DialogueResource, data.dialogue_start)
	balloon.tree_exited.connect(_on_balloon_closed)


## Turns the sprite to look at a world position.
func face(world_position: Vector3) -> void:
	_sprite.play(facing_animation(world_position - global_position))


## The idle animation that looks along offset, with +Z towards the camera.
static func facing_animation(offset: Vector3) -> StringName:
	if absf(offset.x) > absf(offset.z):
		return &"idle_right" if offset.x > 0.0 else &"idle_left"
	return &"idle_down" if offset.z >= 0.0 else &"idle_up"


func _on_balloon_closed() -> void:
	_talking = false
	talk_finished.emit(self)
