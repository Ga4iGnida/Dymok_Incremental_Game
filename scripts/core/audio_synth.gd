extends Node

# Процедурный ретро-синтез через кэшированные AudioStreamWAV (ноль внешних аудиофайлов).
const MIX_RATE := 22050
const PENTA := [1.0, 1.125, 1.25, 1.5, 1.667, 2.0, 2.25, 2.5, 3.0]

var muted: bool = false
var sfx_volume: float = 0.75
var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _last_scratch_ms: int = 0
var _last_key_ms: Dictionary = {}
var _next_player: int = 0
var _rng := RandomNumberGenerator.new()

const _THROTTLE_MS := {
	"shred": 90,
	"coin": 65,
	"slot_tick": 45,
	"tab": 40,
}

func _ready() -> void:
	_rng.seed = 147777
	for i in range(10):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_players.append(p)
	_build_cache()

func _build_cache() -> void:
	_streams["scratch_paper"] = _gen_noise(0.055, 0.35, 0.25, 0.6)
	_streams["scratch_foil"] = _gen_noise(0.045, 0.85, 0.22, 0.9)
	_streams["scratch_metal"] = _gen_metal_scrape(0.06, 820.0, 0.22)
	_streams["seal"] = _gen_pop(0.11, 520.0, 110.0, 0.45)
	_streams["open_safe"] = _gen_arp([330.0, 440.0], 0.06, 0.28, false)
	_streams["open_euclid"] = _gen_arp([392.0, 494.0, 587.0], 0.06, 0.32, false)
	_streams["open_keter"] = _gen_arp([440.0, 554.0, 659.0, 880.0], 0.055, 0.36, true)
	_streams["open_thaumiel"] = _gen_arp([523.0, 659.0, 784.0, 1046.0], 0.06, 0.38, false)
	_streams["open_redacted"] = _gen_arp([220.0, 311.0, 440.0, 622.0, 880.0], 0.055, 0.40, true)
	_streams["shred"] = _gen_crunch(0.16, 0.30)
	_streams["jam"] = _gen_pop(0.18, 160.0, 65.0, 0.48)
	_streams["unjam"] = _gen_arp([262.0, 392.0, 523.0], 0.045, 0.38, true)
	_streams["coin"] = _gen_tone(0.08, 740.0, 1040.0, 0.22, false)
	_streams["buy"] = _gen_arp([440.0, 660.0], 0.045, 0.26, false)
	_streams["stamp"] = _gen_pop(0.09, 210.0, 52.0, 0.50)
	_streams["slot_tick"] = _gen_tone(0.03, 520.0, 480.0, 0.16, true)
	_streams["slot_win"] = _gen_arp([523.0, 659.0, 784.0], 0.06, 0.32, false)
	_streams["slot_jackpot"] = _gen_arp([523.0, 659.0, 784.0, 1046.0, 784.0, 1046.0], 0.065, 0.42, true)
	_streams["audit"] = _gen_arp([220.0, 196.0, 220.0, 196.0], 0.09, 0.36, true)
	_streams["error"] = _gen_tone(0.14, 175.0, 110.0, 0.30, true)
	_streams["ending"] = _gen_arp([262.0, 330.0, 392.0, 523.0, 659.0, 784.0], 0.11, 0.36, false)
	_streams["vent"] = _gen_noise(0.28, 0.45, 0.24, 0.25)
	_streams["tab"] = _gen_tone(0.035, 620.0, 460.0, 0.14, false)
	_streams["note_chime"] = _gen_arp([587.0, 880.0], 0.12, 0.24, false)
	_streams["krsk_surge"] = _gen_arp([440.0, 659.0, 880.0, 1175.0], 0.055, 0.30, false)
	_streams["pause"] = _gen_tone(0.045, 290.0, 210.0, 0.16, false)
	_streams["stamp_idle"] = _gen_pop(0.05, 190.0, 95.0, 0.18)

func play(key: String, pitch: float = 1.0, vol_db: float = -4.0) -> void:
	if muted or sfx_volume <= 0.001 or not _streams.has(key):
		return
	if _THROTTLE_MS.has(key):
		var now: int = Time.get_ticks_msec()
		var last: int = int(_last_key_ms.get(key, 0))
		if now - last < int(_THROTTLE_MS[key]):
			return
		_last_key_ms[key] = now
	var p := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	p.stream = _streams[key]
	p.pitch_scale = clampf(pitch, 0.5, 2.8)
	p.volume_db = vol_db + linear_to_db(clampf(sfx_volume, 0.001, 1.0))
	p.play()

func play_scratch(material: int, combo: float) -> void:
	if muted or sfx_volume <= 0.001:
		return
	var now := Time.get_ticks_msec()
	if now - _last_scratch_ms < 58:
		return
	_last_scratch_ms = now
	var key := "scratch_paper"
	if material == 1 or material == 4:
		key = "scratch_foil"
	elif material >= 3:
		key = "scratch_metal"
	var idx := clampi(int(combo * 1.5), 0, PENTA.size() - 1)
	var pitch: float = 0.85 + (float(PENTA[idx]) - 1.0) * 0.35 + _rng.randf_range(-0.06, 0.06)
	play(key, pitch, -9.0)

func play_open(rarity: String) -> void:
	var key := "open_" + rarity
	if not _streams.has(key):
		key = "open_safe"
	play(key, 1.0, -3.0)

func play_coin(combo: float) -> void:
	var idx := clampi(int(combo * 2.0), 0, PENTA.size() - 1)
	play("coin", 0.85 + PENTA[idx] * 0.22, -7.0)

func _make_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		var v := clampi(int(round(clampf(samples[i], -1.0, 1.0) * 32767.0)), -32768, 32767)
		bytes.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = bytes
	return wav

func _gen_noise(dur: float, brightness: float, amp: float, decay: float) -> AudioStreamWAV:
	var n := int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var prev := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		var env := pow(1.0 - t, 1.2 + decay * 2.0)
		var white := _rng.randf_range(-1.0, 1.0)
		var sig := lerpf(prev, white, brightness)
		prev = sig
		out[i] = (white - prev * (1.0 - brightness) * 0.5) * env * amp
	return _make_wav(out)

func _gen_crunch(dur: float, amp: float) -> AudioStreamWAV:
	var n := int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var hold := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		if i % 9 == 0:
			hold = _rng.randf_range(-1.0, 1.0)
		var gate := 1.0 if ((i / 180) % 2 == 0) else 0.45
		out[i] = hold * gate * (1.0 - t * 0.7) * amp
	return _make_wav(out)

func _gen_metal_scrape(dur: float, freq: float, amp: float) -> AudioStreamWAV:
	var n := int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t := float(i) / float(n)
		var env := (1.0 - t) * (1.0 - t)
		var sq := 1.0 if sin(TAU * freq * float(i) / MIX_RATE) > 0.0 else -1.0
		out[i] = (sq * 0.4 + _rng.randf_range(-0.6, 0.6)) * env * amp
	return _make_wav(out)

func _gen_pop(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n := int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		var f := lerpf(f0, f1, t)
		phase += TAU * f / MIX_RATE
		var env := pow(1.0 - t, 1.8)
		out[i] = (sin(phase) * 0.7 + _rng.randf_range(-0.25, 0.25) * (1.0 - t)) * env * amp
	return _make_wav(out)

func _gen_tone(dur: float, f0: float, f1: float, amp: float, square: bool) -> AudioStreamWAV:
	var n := int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		phase += TAU * lerpf(f0, f1, t) / MIX_RATE
		var s := sin(phase)
		if square:
			s = 0.75 if s >= 0.0 else -0.75
		out[i] = s * (1.0 - t) * amp
	return _make_wav(out)

func _gen_arp(freqs: Array, step_dur: float, amp: float, square: bool) -> AudioStreamWAV:
	var step_n := int(step_dur * MIX_RATE)
	var n := step_n * freqs.size()
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for idx in range(freqs.size()):
		var f := float(freqs[idx])
		for j in range(step_n):
			var t := float(j) / float(step_n)
			phase += TAU * f / MIX_RATE
			var s := sin(phase)
			if square:
				s = 0.65 if s >= 0.0 else -0.65
			var env := clampf((1.0 - t * 0.85), 0.0, 1.0)
			out[idx * step_n + j] = s * env * amp
	return _make_wav(out)
