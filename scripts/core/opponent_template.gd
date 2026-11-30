class_name OpponentTemplate
extends Resource
## How an NPC plays (GDD §4). Regular NPCs use one of 4 templates: newbie, steady, risky, sharp.

@export var id: StringName
@export var display_name: String = ""
## Mean of sampled aim_accuracy and power_accuracy, 0..1.
@export_range(0.0, 1.0) var accuracy_mean: float = 0.5
## Spread (standard deviation) of the sampled accuracies.
@export_range(0.0, 0.5) var accuracy_spread: float = 0.15
## Stake range per side the opponent accepts (n).
@export var min_stake: int = 2
@export var max_stake: int = 5
@export var slammer: SlammerData
@export var refusal_too_small: String = "That's too few. Add more!"
@export var refusal_too_big: String = "Whoa, that's a lot! No way, I could lose them all."
