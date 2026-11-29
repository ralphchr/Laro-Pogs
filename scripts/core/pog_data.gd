class_name PogData
extends Resource
## One pog. Pogs have no gameplay stats (GDD §5): only identity, rarity and looks.

enum Rarity { COMMON, UNCOMMON, RARE, LEGENDARY }

@export var id: StringName
@export var display_name: String = ""
@export var rarity: Rarity = Rarity.COMMON
## Placeholder face colour for the grey-box prototype.
@export var color: Color = Color.WHITE
## Real face art; null in the prototype.
@export var face_texture: Texture2D


static func make(p_id: StringName, p_name: String, p_rarity: Rarity = Rarity.COMMON, p_color: Color = Color.WHITE) -> PogData:
	var pog := PogData.new()
	pog.id = p_id
	pog.display_name = p_name
	pog.rarity = p_rarity
	pog.color = p_color
	return pog


## For the save file. face_texture is not saved: faces are regenerated from id.
func to_dict() -> Dictionary:
	return {"id": String(id), "display_name": display_name, "rarity": rarity, "color": color.to_html()}


static func from_dict(data: Dictionary) -> PogData:
	return PogData.make(StringName(data["id"]), data["display_name"], data["rarity"] as Rarity, Color.html(data["color"]))
