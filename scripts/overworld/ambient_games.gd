class_name AmbientGames
extends RefCounted
## Owner: feat/ambient-games. Places the background street games (GDD §2) in the areas that suit
## them. Each area calls one function. The groups sit away from the player's way, the exits and
## the NpcSpots markers, and are never interactable.

const SKINS: Array[Color] = [Color("c68a5a"), Color("a86a42"), Color("d9a679"), Color("8a5a38")]
const SHIRTS: Array[Color] = [PixelTextures.YELLOW, PixelTextures.GREEN, PixelTextures.PINK, PixelTextures.BLUE, PixelTextures.RED]


## Sipa on the court: one kid keeps it in the air, another waits for a turn.
static func add_court(parent: Node3D) -> Array[AmbientKid]:
	return [
		_kid(parent, 0, AmbientKid.Act.KEEP_UP, [Vector3(2.6, 0.0, -2.9)], AmbientTextures.sipa()),
		_kid(parent, 1, AmbientKid.Act.WAIT, [Vector3(3.7, 0.0, -3.2)]),
	]


## Holen and patintero in the school yard.
static func add_school_yard(parent: Node3D) -> Array[AmbientKid]:
	var kids: Array[AmbientKid] = [
		_kid(parent, 0, AmbientKid.Act.CROUCH, [Vector3(-7.0, 0.0, -2.6)], AmbientTextures.marble(PixelTextures.BLUE)),
		_kid(parent, 1, AmbientKid.Act.CROUCH, [Vector3(-5.4, 0.0, -2.6)], AmbientTextures.marble(PixelTextures.RED)),
		# Patintero: two guards walk their lines while a runner dodges between them.
		_kid(parent, 2, AmbientKid.Act.PATROL, [Vector3(4.8, 0.0, 2.3), Vector3(8.0, 0.0, 2.3)]),
		_kid(parent, 3, AmbientKid.Act.PATROL, [Vector3(4.8, 0.0, 3.4), Vector3(8.0, 0.0, 3.4)]),
		_kid(parent, 4, AmbientKid.Act.PATROL, [Vector3(5.5, 0.0, 2.85), Vector3(7.3, 0.0, 2.85)]),
	]
	kids[3].head_start = 1.5
	kids[4].head_start = 0.7
	return kids


## Teks in the alley: a pile of cards on the ground and a kid flicking at it.
static func add_alley(parent: Node3D) -> Array[AmbientKid]:
	var pile := Sprite3D.new()
	pile.texture = AmbientTextures.teks_pile()
	pile.pixel_size = AmbientKid.PROP_PIXEL_SIZE
	pile.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	pile.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	pile.shaded = false
	pile.position = Vector3(-1.4, 0.1, 1.65)
	parent.add_child(pile)
	return [
		_kid(parent, 1, AmbientKid.Act.CROUCH, [Vector3(-2.1, 0.0, 1.6)], AmbientTextures.teks_card()),
		_kid(parent, 3, AmbientKid.Act.WAIT, [Vector3(-0.6, 0.0, 1.7)]),
	]


## Patintero at the plaza's edge, far from the tournament table.
static func add_plaza(parent: Node3D) -> Array[AmbientKid]:
	var kids: Array[AmbientKid] = [
		_kid(parent, 2, AmbientKid.Act.PATROL, [Vector3(5.8, 0.0, 2.1), Vector3(9.2, 0.0, 2.1)]),
		_kid(parent, 3, AmbientKid.Act.PATROL, [Vector3(5.8, 0.0, 3.1), Vector3(9.2, 0.0, 3.1)]),
		_kid(parent, 0, AmbientKid.Act.PATROL, [Vector3(6.6, 0.0, 2.6), Vector3(8.4, 0.0, 2.6)]),
	]
	kids[1].head_start = 1.5
	kids[2].head_start = 0.7
	return kids


static func _kid(parent: Node3D, index: int, act: AmbientKid.Act, points: Array[Vector3], prop: Texture2D = null) -> AmbientKid:
	var kid := AmbientKid.new()
	kid.look = CharacterLook.new()
	kid.look.skin = SKINS[index % SKINS.size()]
	kid.look.shirt = SHIRTS[index % SHIRTS.size()]
	kid.look.hair_style = index % 3
	kid.act = act
	kid.path = PackedVector3Array(points)
	kid.prop_texture = prop
	kid.head_start = index * 0.4
	kid.name = "AmbientKid%d" % index
	parent.add_child(kid)
	return kid
