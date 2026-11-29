class_name AreaData
extends Resource
## One area of the barangay (GDD §2, §6). Lives in data/areas/<id>.tres. Areas open through story
## beats (flags), never through grinding pogs.

@export var id: StringName
@export var display_name: String = ""
## The scene that shows the area, e.g. "res://scenes/areas/court.tscn".
@export_file("*.tscn") var scene_path: String = ""
@export var lighting: AreaEnums.Lighting = AreaEnums.Lighting.GOLDEN_HOUR
## The GameState flag that opens the area. Empty means always open.
@export var gate_flag: StringName = &""
## More flags the area also needs, e.g. the barangay hall needs rivals 3, 4 and 5 beaten.
@export var also_requires: Array[StringName] = []
## What the player reads at a closed way in, e.g. "Sarado pa. Hanapin muna si Kuya Bong."
@export var closed_hint: String = ""


## Every flag that must be set before the area opens (gate_flag first). Empty means always open.
func required_flags() -> Array[StringName]:
	var flags: Array[StringName] = []
	for flag: StringName in [gate_flag] + also_requires:
		if flag != &"" and flag not in flags:
			flags.append(flag)
	return flags
