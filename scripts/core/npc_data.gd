class_name NpcData
extends Resource
## One resident of the barangay (GDD §4, §6). Lives in data/npcs/<id>.tres.

@export var id: StringName
@export var display_name: String = ""
@export var look: CharacterLook
## A Dialogue Manager DialogueResource (.dialogue file). Typed as Resource so core does not depend on the addon.
@export var dialogue: Resource
@export var dialogue_start: String = "start"

@export_group("Pogs")
## Null for NPCs who don't play pogs.
@export var opponent: OpponentTemplate
@export var is_rival: bool = false
@export var house_rule: MatchEnums.HouseRule = MatchEnums.HouseRule.NONE
## Shown to the player before the match, e.g. "Concrete".
@export var surface_name: String = "Concrete"
## Added to every pog's flip probability in matches against this NPC.
@export_range(-0.2, 0.2) var surface_bonus: float = 0.0

@export_group("Post-game")
## The harder house rule for rematches after the fiesta tournament is won (GDD §6). NONE keeps house_rule.
@export var postgame_house_rule: MatchEnums.HouseRule = MatchEnums.HouseRule.NONE
## A stronger opponent for those rematches. Null keeps opponent.
@export var postgame_opponent: OpponentTemplate
