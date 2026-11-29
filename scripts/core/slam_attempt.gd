class_name SlamAttempt
extends RefCounted
## The result of one slam's input, from the player or the AI (GDD §3.2).

## 1.0 = dead centre of the stack, 0.0 = edge or miss.
var aim_accuracy: float = 0.0
## 1.0 = centre of the power sweet spot, 0.0 = outside it.
var power_accuracy: float = 0.0


static func make(p_aim: float, p_power: float) -> SlamAttempt:
	var attempt := SlamAttempt.new()
	attempt.aim_accuracy = clampf(p_aim, 0.0, 1.0)
	attempt.power_accuracy = clampf(p_power, 0.0, 1.0)
	return attempt
