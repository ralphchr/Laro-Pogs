class_name Interactable
extends Area3D
## Something the player can interact with: an NPC, a junk pickup, a shop counter.
## The player finds the nearest Interactable in reach, shows its prompt, and calls interact().
## Give it a CollisionShape3D child. It sits on physics layer 2 ("interactable").

signal interacted

const LAYER_INTERACTABLE := 2

## Shown above the object when the player is in reach, e.g. "Kausapin" or "Pulutin".
@export var prompt: String = "Kausapin"


func _init() -> void:
	collision_layer = LAYER_INTERACTABLE
	collision_mask = 0
	monitoring = false


func interact() -> void:
	interacted.emit()
