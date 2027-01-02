extends Node

# Original procedural Foley & quiet midnight room bed for DYM'OK V2 P1.
const MIX_RATE := 22050

var muted: bool = false
var sfx_volume: float = 0.75
var ambient_volume: float = 0.50
var music_volume: float = 0.45

var _sfx: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _amb_player: AudioStreamPlayer
var _mus_player: AudioStreamPlayer
var _next_idx: int = 0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.seed = 202702
	for _i in range(6):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_players.append(p)
	_amb_player = AudioStreamPlayer.new()
	_amb_player.bus = "Master"
	add_child(_amb_player)
	_mus_player = AudioStreamPlayer.new()
	_mus_player.bus = "Master"
	add_child(_mus_player)
	_build_banks()

func set_muted(m: bool) -> void:
	muted = m
	apply_volumes()

func start_room_audio() -> void:
	var amb_path := "res://assets/audio/amb_desk.wav"
	if ResourceLoader.exists(amb_path) and _amb_player.stream == null:
		var a := load(amb_path) as AudioStreamWAV
		if a != null:
			a.loop_mode = AudioStreamWAV.LOOP_FORWARD
			_amb_player.stream = a
	var mus_path := "res://assets/audio/mus_shift.wav"
	if ResourceLoader.exists(mus_path) and _mus_player.stream == null:
		var m := load(mus_path) as AudioStreamWAV
		if m != null:
			m.loop_mode = AudioStreamWAV.LOOP_FORWARD
			_mus_player.stream = m
	apply_volumes()

func _exit_tree() -> void:
	for p in _players:
		if p != null:
			p.stop()
			p.stream = null
	for sp in [_amb_player, _mus_player]:
		if sp != null:
			sp.stop()
			sp.stream = null
	_sfx.clear()

func _build_banks() -> void:
	_sfx["tape_grab"] = _tone(0.05, 320.0, 480.0, 0.22)
	_sfx["tape_rip"] = _noise(0.14, 0.55, 0.28)
	_sfx["paper_step"] = _noise(0.06, 0.75, 0.20)
	_sfx["receipt_match"] = _arp([440.0, 587.0], 0.055, 0.25)
	_sfx["receipt_post"] = _arp([392.0, 523.0, 659.0], 0.055, 0.26)
	_sfx["clamp_buy"] = _arp([262.0, 392.0, 523.0], 0.06, 0.30)
	_sfx["soft_nudge"] = _tone(0.08, 190.0, 150.0, 0.18)
	_sfx["shiftmate_tick"] = _tone(0.045, 520.0, 620.0, 0.12)
	_sfx["ui_click"] = _tone(0.03, 560.0, 420.0, 0.14)
	_sfx["tag_peel"] = _noise(0.11, 0.80, 0.24)
	_sfx["camera_click"] = _tone(0.045, 1180.0, 640.0, 0.22)
	_sfx["latch_pop"] = _tone(0.06, 260.0, 420.0, 0.24)
	_sfx["shred_crunch"] = _noise(0.22, 0.42, 0.26)
	_sfx["pack_buy"] = _arp([330.0, 440.0], 0.04, 0.20)
	_sfx["mistake_buzz"] = _tone(0.16, 155.0, 110.0, 0.24)
	_sfx["handover_chime"] = _arp([294.0, 370.0, 440.0, 587.0], 0.08, 0.26)
	_sfx["sig_unlock"] = _arp([440.0, 554.0, 659.0], 0.06, 0.26)
	_sfx["note_flip"] = _noise(0.055, 0.85, 0.16)

func apply_volumes() -> void:
	if muted:
		for p in _players:
			if p != null:
				p.stop()
		if _amb_player != null:
			_amb_player.stop()
		if _mus_player != null:
			_mus_player.stop()
		return
	if _amb_player != null:
		_amb_player.volume_db = -19.0 + linear_to_db(maxf(0.001, ambient_volume)) if ambient_volume > 0.001 else -80.0
		if ambient_volume > 0.001 and _amb_player.stream != null and not _amb_player.playing:
			_amb_player.play()
		elif ambient_volume <= 0.001 and _amb_player.playing:
			_amb_player.stop()
	if _mus_player != null:
		_mus_player.volume_db = -17.0 + linear_to_db(maxf(0.001, music_volume)) if music_volume > 0.001 else -80.0
		if music_volume > 0.001 and _mus_player.stream != null and not _mus_player.playing:
			_mus_player.play()
		elif music_volume <= 0.001 and _mus_player.playing:
			_mus_player.stop()

func play(key: String, vol_db: float = 0.0) -> void:
	if muted or sfx_volume <= 0.001 or not _sfx.has(key):
		return
	var p: AudioStreamPlayer = _players[_next_idx % _players.size()]
	_next_idx += 1
	p.stream = _sfx[key]
	p.volume_db = vol_db + linear_to_db(clampf(sfx_volume, 0.001, 1.0))
	p.play()

func _pack_pcm(samples: PackedFloat32Array) -> AudioStreamWAV:
	var n: int = samples.size()
	var fade: int = mini(n, int(MIX_RATE * 0.005))
	for i in range(fade):
		samples[n - 1 - i] *= float(i) / float(maxi(1, fade))
	var bytes := PackedByteArray()
	bytes.resize(n * 2)
	for i in range(n):
		var v: int = clampi(int(round(samples[i] * 32767.0)), -32767, 32767)
		bytes.encode_s16(i * 2, v)
	var st := AudioStreamWAV.new()
	st.format = AudioStreamWAV.FORMAT_16_BITS
	st.mix_rate = MIX_RATE
	st.stereo = false
	st.data = bytes
	return st

func _tone(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(16, int(dur * MIX_RATE))
	var arr := PackedFloat32Array()
	arr.resize(n)
	var ph: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		ph += TAU * lerpf(f0, f1, t) / MIX_RATE
		arr[i] = sin(ph) * amp * (1.0 - t * 0.85)
	return _pack_pcm(arr)

func _noise(dur: float, bright: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(16, int(dur * MIX_RATE))
	var arr := PackedFloat32Array()
	arr.resize(n)
	var prev: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var r: float = _rng.randf_range(-1.0, 1.0)
		prev = lerpf(prev, r, bright)
		arr[i] = prev * amp * sin(t * PI)
	return _pack_pcm(arr)

func _arp(freqs: Array, step_dur: float, amp: float) -> AudioStreamWAV:
	var step_n: int = maxi(16, int(step_dur * MIX_RATE))
	var arr := PackedFloat32Array()
	arr.resize(step_n * freqs.size())
	var ph: float = 0.0
	for si in range(freqs.size()):
		var f: float = float(freqs[si])
		for i in range(step_n):
			var t: float = float(i) / float(step_n)
			ph += TAU * f / MIX_RATE
			arr[si * step_n + i] = sin(ph) * amp * (1.0 - t * 0.65)
	return _pack_pcm(arr)
