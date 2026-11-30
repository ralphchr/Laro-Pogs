class_name SfxSynth
extends RefCounted
## Owner: feat/audio. PROVISIONAL placeholder sound effects made in code, until the owner's recordings
## of real pogs and cardboard replace them (GDD §8).

## Samples per second.
const MIX_RATE := 44100
## Seconds a note takes to start and a sound takes to end, so neither begins or ends on a pop.
const _ATTACK := 0.001
const _RELEASE := 0.01


## The placeholder for a sound effect id (Audio.SFX_*), or null for an unknown id. Every call makes
## the same samples.
static func make(id: StringName) -> AudioStreamWAV:
	match id:
		&"slam":
			return _slam()
		&"flip":
			return _flutter()
		&"win_pog":
			# A bright tick: two high partials that die at once.
			return _notes([1760.0, 2637.0], 0.0, 0.03, 0.12, 0.5)
		&"ui_move":
			return _notes([660.0], 0.0, 0.006, 0.03, 0.15)
		&"ui_confirm":
			return _notes([880.0], 0.0, 0.012, 0.06, 0.25)
		&"ui_back":
			return _notes([440.0], 0.0, 0.015, 0.07, 0.25)
		&"pickup":
			return _notes([1319.0, 1760.0], 0.07, 0.08, 0.3, 0.4)
		&"buy":
			return _notes([1047.0, 1319.0, 1568.0], 0.08, 0.1, 0.45, 0.45)
	return null


## The thwack: a low thud falling in pitch, under a burst of cardboard snap.
static func _slam() -> AudioStreamWAV:
	var rng := _noise_source()
	var samples := _silence(0.32)
	var phase := 0.0
	var last := 0.0
	for i: int in samples.size():
		var t := float(i) / MIX_RATE
		phase += TAU * (55.0 + 110.0 * exp(-t / 0.025)) / MIX_RATE
		var noise := rng.randf_range(-1.0, 1.0)
		var thud := sin(phase) * exp(-t / 0.08)
		# The difference of neighbouring noise samples keeps only the crisp highs.
		var snap := (noise - last) * 0.5 * exp(-t / 0.012)
		var clack := sin(TAU * 850.0 * t) * 0.35 * exp(-t / 0.02)
		last = noise
		# Driven into a soft clip, for punch.
		samples[i] = tanh(1.6 * (thud + snap + clack))
	return _wav(samples, 0.95)


## A light flutter: muffled noise in quick flaps that swell and fade.
static func _flutter() -> AudioStreamWAV:
	var rng := _noise_source()
	var samples := _silence(0.22)
	var muffled := 0.0
	for i: int in samples.size():
		var t := float(i) / MIX_RATE
		muffled = lerpf(muffled, rng.randf_range(-1.0, 1.0), 0.35)
		var flap := pow(maxf(sin(TAU * 24.0 * t), 0.0), 2.0)
		samples[i] = muffled * flap * sin(PI * i / samples.size())
	return _wav(samples, 0.35)


## Decaying tones, each starting gap seconds after the one before: clicks, ticks and chimes.
static func _notes(pitches: Array[float], gap: float, decay: float, length: float, peak: float) -> AudioStreamWAV:
	var samples := _silence(length)
	for n: int in pitches.size():
		for i: int in range(roundi(n * gap * MIX_RATE), samples.size()):
			var t := float(i) / MIX_RATE - n * gap
			samples[i] += sin(TAU * pitches[n] * t) * exp(-t / decay) * minf(t / _ATTACK, 1.0)
	return _wav(samples, peak)


## Seeded, so a placeholder sounds the same on every run.
static func _noise_source() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1996
	return rng


static func _silence(length: float) -> PackedFloat32Array:
	var samples := PackedFloat32Array()
	samples.resize(roundi(length * MIX_RATE))
	return samples


## A 16-bit mono stream of the samples, scaled so the loudest one is at peak (0 to 1).
static func _wav(samples: PackedFloat32Array, peak: float) -> AudioStreamWAV:
	var loudest := 0.0
	for sample: float in samples:
		loudest = maxf(loudest, absf(sample))
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i: int in samples.size():
		var fade := minf((samples.size() - 1 - i) / (_RELEASE * MIX_RATE), 1.0)
		data.encode_s16(i * 2, roundi(samples[i] / loudest * peak * fade * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.data = data
	return wav
