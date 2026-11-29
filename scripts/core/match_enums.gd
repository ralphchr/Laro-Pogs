class_name MatchEnums
extends RefCounted
## Enums shared across the match. Kept in their own dependency-free script because
## Godot 4.6 mis-types enums referenced from inside the class that declares them.

enum Side { PLAYER, OPPONENT }
## Bato-bato-pik hands.
enum Hand { BATO, PAPEL, GUNTING }
## How a pog ends a slam. Everything except FACE_DOWN is won by the slammer.
enum Landing { FACE_DOWN, FACE_UP, EDGE, KNOCKED_AWAY }
## A rival's house rule (GDD §4). Add rules only when a rival needs one. New values go at the end: saved .tres files store the numbers.
enum HouseRule {
	NONE,
	## Each turn is two slams instead of one.
	TWO_SLAMS,
	## A slam that wins no pog (a miss) hands the whole remaining stack to the other side.
	MISS_HANDS_STACK,
	## "Double-height stack": each side stakes twice as many pogs, so the stack is twice as tall.
	DOUBLE_STACK,
	## The player chooses which of their staked pogs go on top of the stack.
	CHOOSE_TOP,
	## PROVISIONAL (rival 5, owner may veto): two slams per turn, but a miss hands the stack over.
	TWO_SLAMS_MISS_HANDS,
	## PROVISIONAL (rival 6, owner may veto): double-height stack, and the player chooses the top.
	DOUBLE_CHOOSE_TOP,
}
