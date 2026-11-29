class_name MatchEnums
extends RefCounted
## Enums shared across the match. Kept in their own dependency-free script because
## Godot 4.6 mis-types enums referenced from inside the class that declares them.

enum Side { PLAYER, OPPONENT }
## Bato-bato-pik hands.
enum Hand { BATO, PAPEL, GUNTING }
## How a pog ends a slam. Everything except FACE_DOWN is won by the slammer.
enum Landing { FACE_DOWN, FACE_UP, EDGE, KNOCKED_AWAY }
## A rival's house rule (GDD §4). Add rules only when a rival needs one.
enum HouseRule {
	NONE,
	## Each turn is two slams instead of one.
	TWO_SLAMS,
}
