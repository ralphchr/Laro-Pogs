class_name SlammerData
extends Resource
## A slammer (pamato). The only "loadout" in the game (GDD §3.3, §5).

@export var id: StringName
@export var display_name: String = ""
## Weight 0..1: more flip strength, narrower power sweet spot.
@export_range(0.0, 1.0) var bigat: float = 0.5
## Edge 0..1: wider power sweet spot, less flip strength.
@export_range(0.0, 1.0) var gilid: float = 0.5


static func make(p_id: StringName, p_name: String, p_bigat: float, p_gilid: float) -> SlammerData:
	var slammer := SlammerData.new()
	slammer.id = p_id
	slammer.display_name = p_name
	slammer.bigat = p_bigat
	slammer.gilid = p_gilid
	return slammer


## For the save file.
func to_dict() -> Dictionary:
	return {"id": String(id), "display_name": display_name, "bigat": bigat, "gilid": gilid}


static func from_dict(data: Dictionary) -> SlammerData:
	return SlammerData.make(StringName(data["id"]), data["display_name"], data["bigat"], data["gilid"])
