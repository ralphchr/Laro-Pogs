class_name SlamOutcome
extends RefCounted
## What one slam did. Produced by MatchRules, animated by StackView.

var slammer_side: MatchEnums.Side = MatchEnums.Side.PLAYER
var attempt: SlamAttempt
## The stack as it was before the slam. Index 0 = top.
var stack_before: Array[PogData] = []
## One Landing per pog in stack_before, same order.
var landings: Array[MatchEnums.Landing] = []
## Pogs the slammer won (every landing except FACE_DOWN).
var won: Array[PogData] = []
## Pogs handed to the other side by a miss (MISS_HANDS_STACK rules); empty otherwise. Not in stack_before order.
var handed_over: Array[PogData] = []
