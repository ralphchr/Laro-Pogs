class_name CharacterLook
extends Resource
## How a character's code-generated pixel sprite looks (GDD §7). PixelSprites turns it into frames.

@export var skin: Color = Color("c68a5a")
@export var hair: Color = Color("1e1612")
@export var shirt: Color = Color("e04848")
@export var shorts: Color = Color("2f4a7a")
## 0 short, 1 long, 2 cap, 3 bald. PixelSprites defines how each looks.
@export_range(0, 3) var hair_style: int = 0
## Adults (titas, manongs) are drawn taller than kids.
@export var is_adult: bool = false
