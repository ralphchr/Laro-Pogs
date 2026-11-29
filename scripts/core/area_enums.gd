class_name AreaEnums
extends RefCounted
## Enums shared by the areas of the barangay. Kept in their own dependency-free script, like
## MatchEnums, because Godot 4.6 mis-types enums referenced from inside the class that declares them.

## The lighting an area or scene picks (GDD §2). There is no clock: the story, not the time, chooses it.
enum Lighting { MORNING, GOLDEN_HOUR, RAINY_AFTERNOON, FIESTA_NIGHT }
