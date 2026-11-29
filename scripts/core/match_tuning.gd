class_name MatchTuning
extends Resource
## Every tunable number of the match (GDD §3.3). Edited live from the tuning panel.
## Defaults here are the starting point; do not hard-code these numbers anywhere else.

@export_group("Outcome")
@export_range(0.0, 1.0) var base_p: float = 0.10
@export_range(0.0, 1.0) var skill_weight: float = 0.45
@export_range(0.0, 1.0) var min_p: float = 0.05
@export_range(0.0, 1.0) var max_p: float = 0.85
## Bonus for the top pog; fades linearly to 0 over top_bonus_depth pogs.
@export_range(0.0, 0.5) var top_bonus: float = 0.15
@export_range(1, 20) var top_bonus_depth: int = 3

@export_group("Slammer")
## Flip-probability bonus per unit of bigat.
@export_range(0.0, 0.5) var bigat_strength: float = 0.10
## Flip-probability penalty per unit of gilid.
@export_range(0.0, 0.5) var gilid_penalty: float = 0.05
## Power sweet spot width (fraction of the meter) before slammer modifiers.
@export_range(0.01, 1.0) var sweet_spot_base_width: float = 0.20
## How much bigat narrows / gilid widens the sweet spot (fraction of base width per unit).
@export_range(0.0, 1.0) var bigat_narrow: float = 0.40
@export_range(0.0, 1.0) var gilid_widen: float = 0.60

@export_group("Input")
## Aim target drift speed (stack radii per second).
@export_range(0.1, 5.0) var aim_drift_speed: float = 1.0
## Power meter speed (full sweeps per second).
@export_range(0.1, 5.0) var power_meter_speed: float = 1.2


## Shared by the slam input (to draw the sweet spot) and the rules (to score it).
func sweet_spot_width(slammer: SlammerData) -> float:
	var scale := 1.0 + slammer.gilid * gilid_widen - slammer.bigat * bigat_narrow
	return clampf(sweet_spot_base_width * scale, 0.01, 1.0)
