extends Node

# Original procedural audio engine: 6 material scratch Foley banks, 4 ambient room loops,
# 5 sparse midnight music beds, 3 independent channels (music / ambient / sfx),
# dynamic ducking, priority alarm voice, separate RNG (Z5), and 5ms fade-out tails (Z6).
const MIX_RATE := 22050
const PENTA := [1.0, 1.125, 1.25, 1.5, 1.667, 2.0, 2.25, 2.5, 3.0]

var muted: bool = false
var sfx_volume: float = 0.75
var music_volume: float = 0.55
var ambient_volume: float = 0.60

var _streams: Dictionary = {}
var _music_streams: Dictionary = {}
var _ambient_streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _alarm_players: Array[AudioStreamPlayer] = []
var _next_alarm: int = 0
var _music_player: AudioStreamPlayer
var _ambient_player: AudioStreamPlayer
var _cur_scene: String = ""
var _duck_timer: float = 0.0
var _duck_db: float = 0.0
var _shred_hum_timer: float = 0.0
var _shred_hum_amt: float = 0.0
var _last_scratch_ms: int = 0
var _last_key_ms: Dictionary = {}
var _next_player: int = 0
var _audio_rng := RandomNumberGenerator.new()

const _THROTTLE_MS := {
	"shred": 90,
	"coin": 65,
	"slot_tick": 45,
	"tab": 40,
	"open_dup": 110,
}

const _PRIORITY_KEYS := ["audit", "jam", "ending_a", "ending_b", "ending", "slot_jackpot", "coax_knock"]

func _ready() -> void:
	_audio_rng.seed = 147777
	for i in range(10):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_players.append(p)
	for _ai in range(2):
		var ap := AudioStreamPlayer.new()
		ap.bus = "Master"
		add_child(ap)
		_alarm_players.append(ap)
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Master"
	add_child(_music_player)
	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.bus = "Master"
	add_child(_ambient_player)
	_build_cache()
	apply_volumes()

func _exit_tree() -> void:
	for p in _players:
		if p != null:
			p.stop()
			p.stream = null
	for ap in _alarm_players:
		if ap != null:
			ap.stop()
			ap.stream = null
	for sp in [_music_player, _ambient_player]:
		if sp != null:
			sp.stop()
			sp.stream = null
	_streams.clear()
	_music_streams.clear()
	_ambient_streams.clear()

func notify_shred_activity(dur: float = 1.2) -> void:
	_shred_hum_timer = maxf(_shred_hum_timer, dur)

func get_active_alarm_count() -> int:
	var cnt: int = 0
	for ap in _alarm_players:
		if ap != null and ap.playing:
			cnt += 1
	return cnt

func get_ambient_pitch() -> float:
	return _ambient_player.pitch_scale if _ambient_player != null else 1.0

func _process(delta: float) -> void:
	var dirty: bool = false
	if _duck_timer > 0.0:
		_duck_timer = maxf(0.0, _duck_timer - delta)
	var target_duck: float = -5.5 if _duck_timer > 0.0 else 0.0
	if absf(_duck_db - target_duck) > 0.05:
		_duck_db = lerpf(_duck_db, target_duck, minf(1.0, delta * 8.0))
		dirty = true
	if _shred_hum_timer > 0.0:
		_shred_hum_timer = maxf(0.0, _shred_hum_timer - delta)
	var target_hum: float = 1.0 if (_shred_hum_timer > 0.0 and (_cur_scene == "desk" or _cur_scene == "climax")) else 0.0
	if absf(_shred_hum_amt - target_hum) > 0.01:
		_shred_hum_amt = lerpf(_shred_hum_amt, target_hum, minf(1.0, delta * 5.0))
		dirty = true
	if dirty:
		_update_bed_volumes()

func _build_cache() -> void:
	# Z2: 6 distinct material Foley scratch streams
	_streams["scratch_kraft"] = _gen_noise(0.060, 0.34, 0.25, 0.65)
	_streams["scratch_foil"] = _gen_noise(0.048, 0.88, 0.22, 0.95)
	_streams["scratch_twine"] = _gen_noise(0.062, 0.22, 0.26, 0.45)
	_streams["scratch_tin"] = _gen_metal_scrape(0.064, 920.0, 0.22)
	_streams["scratch_folder"] = _gen_noise(0.052, 0.56, 0.23, 0.72)
	_streams["scratch_steel"] = _gen_metal_scrape(0.072, 620.0, 0.24)
	# Legacy aliases kept for compatibility
	_streams["scratch_paper"] = _streams["scratch_kraft"]
	_streams["scratch_metal"] = _streams["scratch_tin"]

	_streams["seal"] = _gen_pop(0.11, 520.0, 110.0, 0.45)
	_streams["latch"] = _gen_metal_scrape(0.085, 510.0, 0.32)
	_streams["open_dup"] = _gen_tone(0.055, 420.0, 520.0, 0.16, false)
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
	_streams["ending_a"] = _gen_arp([262.0, 330.0, 392.0, 494.0, 523.0], 0.14, 0.32, false)
	_streams["ending_b"] = _gen_arp([294.0, 370.0, 440.0, 587.0, 659.0, 880.0], 0.10, 0.34, true)
	_streams["vent"] = _gen_noise(0.28, 0.45, 0.24, 0.25)
	_streams["tab"] = _gen_tone(0.035, 620.0, 460.0, 0.14, false)
	_streams["note_chime"] = _gen_arp([587.0, 880.0], 0.12, 0.24, false)
	_streams["krsk_surge"] = _gen_arp([440.0, 659.0, 880.0, 1175.0], 0.055, 0.30, false)
	_streams["pause"] = _gen_tone(0.045, 290.0, 210.0, 0.16, false)
	_streams["stamp_idle"] = _gen_pop(0.05, 190.0, 95.0, 0.18)
	_streams["coax_knock"] = _gen_arp([420.0, 0.0, 420.0], 0.085, 0.44, false)

	# Z1: 4 long ambient room loops (16-20s seamless WAV assets, fallback to procedural synth)
	var amb_defs := {
		"title": [3.0, 52.0, 0.18, 0.09],
		"desk": [3.0, 60.0, 0.08, 0.07],
		"777": [3.0, 74.0, 0.12, 0.10],
		"krsk": [3.0, 44.0, 0.26, 0.11],
	}
	for ak in amb_defs.keys():
		var ap: String = "res://assets/audio/amb_%s.wav" % String(ak)
		var loaded_a: AudioStreamWAV = load(ap) as AudioStreamWAV if ResourceLoader.exists(ap) else null
		if loaded_a != null:
			loaded_a.loop_mode = AudioStreamWAV.LOOP_FORWARD
			_ambient_streams[ak] = loaded_a
		else:
			var d: Array = amb_defs[ak]
			_ambient_streams[ak] = _gen_ambient_loop(float(d[0]), float(d[1]), float(d[2]), float(d[3]))

	# Z1: 5 long-form original midnight procedural music beds (32-48s seamless WAV assets)
	var mus_defs := {
		"title": [[146.83, 0.0, 220.0, 174.61, 0.0, 196.0, 146.83, 0.0], 0.50, 110.0, 0.14],
		"shift": [[130.81, 164.81, 0.0, 196.0, 146.83, 0.0, 174.61, 164.81], 0.50, 98.0, 0.12],
		"climax": [[110.0, 130.81, 164.81, 0.0, 146.83, 130.81, 123.47, 0.0], 0.50, 82.4, 0.14],
		"end_a": [[130.81, 196.0, 246.94, 0.0, 164.81, 196.0, 0.0, 0.0], 0.55, 65.4, 0.12],
		"end_b": [[146.83, 220.0, 293.66, 329.63, 0.0, 261.63, 220.0, 0.0], 0.45, 73.4, 0.13],
	}
	for mk in mus_defs.keys():
		var mp: String = "res://assets/audio/mus_%s.wav" % String(mk)
		var loaded_m: AudioStreamWAV = load(mp) as AudioStreamWAV if ResourceLoader.exists(mp) else null
		if loaded_m != null:
			loaded_m.loop_mode = AudioStreamWAV.LOOP_FORWARD
			_music_streams[mk] = loaded_m
		else:
			var md: Array = mus_defs[mk]
			_music_streams[mk] = _gen_music_loop(md[0], float(md[1]), float(md[2]), float(md[3]))

func apply_volumes() -> void:
	if muted:
		for p in _players:
			p.stop()
		for ap in _alarm_players:
			ap.stop()
	_update_bed_volumes()

func _update_bed_volumes() -> void:
	if _music_player != null:
		if muted or music_volume <= 0.001:
			if _music_player.playing:
				_music_player.stop()
			_music_player.volume_db = -80.0
		else:
			_music_player.volume_db = -14.0 + _duck_db + linear_to_db(clampf(music_volume, 0.001, 1.0))
			if _music_player.stream != null and not _music_player.playing:
				_music_player.play()
	if _ambient_player != null:
		if muted or ambient_volume <= 0.001:
			if _ambient_player.playing:
				_ambient_player.stop()
			_ambient_player.volume_db = -80.0
			_ambient_player.pitch_scale = 1.0
		else:
			_ambient_player.volume_db = -16.0 + _duck_db * 0.65 + (_shred_hum_amt * 2.0) + linear_to_db(clampf(ambient_volume, 0.001, 1.0))
			_ambient_player.pitch_scale = 1.0 + _shred_hum_amt * 0.08
			if _ambient_player.stream != null and not _ambient_player.playing:
				_ambient_player.play()

func set_scene_audio(scene_key: String) -> void:
	if scene_key == _cur_scene:
		return
	_cur_scene = scene_key
	var amb_key: String = "desk"
	var mus_key: String = "shift"
	match scene_key:
		"title":
			amb_key = "title"
			mus_key = "title"
		"777":
			amb_key = "777"
			mus_key = "shift"
		"krsk":
			amb_key = "krsk"
			mus_key = "climax"
		"end_a":
			amb_key = "desk"
			mus_key = "end_a"
		"end_b":
			amb_key = "777"
			mus_key = "end_b"
		"climax":
			amb_key = "krsk"
			mus_key = "climax"
		_:
			amb_key = "desk"
			mus_key = "shift"
	if _ambient_player != null and _ambient_streams.has(amb_key):
		if _ambient_player.stream != _ambient_streams[amb_key]:
			if _ambient_player.playing:
				_ambient_player.stop()
			_ambient_player.stream = _ambient_streams[amb_key]
	if _music_player != null and _music_streams.has(mus_key):
		if _music_player.stream != _music_streams[mus_key]:
			if _music_player.playing:
				_music_player.stop()
			_music_player.stream = _music_streams[mus_key]
	_update_bed_volumes()

func trigger_duck(dur: float = 0.85) -> void:
	_duck_timer = maxf(_duck_timer, dur)

func play(key: String, pitch: float = 1.0, vol_db: float = -4.0) -> void:
	if muted or sfx_volume <= 0.001 or not _streams.has(key):
		return
	if _THROTTLE_MS.has(key):
		var now: int = Time.get_ticks_msec()
		var last: int = int(_last_key_ms.get(key, 0))
		if now - last < int(_THROTTLE_MS[key]):
			return
		_last_key_ms[key] = now
	var is_prio: bool = _PRIORITY_KEYS.has(key)
	var target_p: AudioStreamPlayer
	if is_prio:
		target_p = _alarm_players[_next_alarm]
		for ap in _alarm_players:
			if not ap.playing:
				target_p = ap
				break
		_next_alarm = (_next_alarm + 1) % maxi(1, _alarm_players.size())
		trigger_duck(1.0)
	else:
		target_p = _players[_next_player]
		_next_player = (_next_player + 1) % _players.size()
	target_p.stream = _streams[key]
	target_p.pitch_scale = clampf(pitch, 0.5, 2.8)
	target_p.volume_db = vol_db + linear_to_db(clampf(sfx_volume, 0.001, 1.0))
	target_p.play()

func play_shred() -> void:
	notify_shred_activity(1.2)
	play("shred", _audio_rng.randf_range(0.9, 1.15), -9.0)

func play_scratch(material: int, combo: float) -> void:
	if muted or sfx_volume <= 0.001:
		return
	var now: int = Time.get_ticks_msec()
	if now - _last_scratch_ms < 58:
		return
	_last_scratch_ms = now
	var keys := ["scratch_kraft", "scratch_foil", "scratch_twine", "scratch_tin", "scratch_folder", "scratch_steel"]
	var key: String = String(keys[clampi(material, 0, keys.size() - 1)])
	var idx: int = clampi(int(combo * 1.5), 0, PENTA.size() - 1)
	var pitch: float = 0.85 + (float(PENTA[idx]) - 1.0) * 0.35 + _audio_rng.randf_range(-0.06, 0.06)
	play(key, pitch, -9.0)

func play_open(rarity: String, is_new: bool = true) -> void:
	if not is_new:
		play("open_dup", _audio_rng.randf_range(0.92, 1.08), -9.0)
		return
	var key: String = "open_" + rarity
	if not _streams.has(key):
		key = "open_safe"
	if rarity in ["keter", "thaumiel", "redacted"]:
		trigger_duck(0.9)
	play(key, 1.0, -3.0)

func play_coin(combo: float) -> void:
	var idx: int = clampi(int(combo * 2.0), 0, PENTA.size() - 1)
	play("coin", 0.85 + float(PENTA[idx]) * 0.22, -7.0)

func export_ci_mix_wav(abs_path: String) -> bool:
	# Synthesizes a short 4.0s deterministic preview mixing desk ambient, shift music & 6 material cues for CI inspection
	var n: int = int(4.0 * MIX_RATE)
	var mix := PackedFloat32Array()
	mix.resize(n)
	var amb: PackedFloat32Array = _extract_samples(_ambient_streams.get("desk"))
	var mus: PackedFloat32Array = _extract_samples(_music_streams.get("shift"))
	for i in range(n):
		var a: float = amb[i % maxi(1, amb.size())] if not amb.is_empty() else 0.0
		var m: float = mus[i % maxi(1, mus.size())] if not mus.is_empty() else 0.0
		mix[i] = clampf(a * 0.45 + m * 0.55, -0.95, 0.95)
	var cues := ["scratch_kraft", "scratch_foil", "scratch_twine", "scratch_tin", "scratch_folder", "scratch_steel", "seal", "open_thaumiel"]
	for c_idx in range(cues.size()):
		var cs: PackedFloat32Array = _extract_samples(_streams.get(cues[c_idx]))
		var start_i: int = int(float(c_idx) * 0.45 * MIX_RATE)
		for j in range(cs.size()):
			var idx: int = start_i + j
			if idx >= n:
				break
			mix[idx] = clampf(mix[idx] + cs[j] * 0.7, -0.95, 0.95)
	_apply_fade_tail(mix, 120)
	var wav: AudioStreamWAV = _make_wav(mix, false)
	return wav.save_to_wav(abs_path) == OK

func _measure_pcm_bytes(wav_bytes: PackedByteArray) -> Dictionary:
	# Standard 44-byte PCM WAV header -> 16-bit mono little-endian samples
	if wav_bytes.size() <= 46:
		return {"dur_s": 0.0, "peak": 0.0, "rms": 0.0, "seam": 0.0, "tail": 0.0, "wrap_jump": 0.0, "wrap_rms_diff": 0.0}
	var rate: int = maxi(1, int(wav_bytes.decode_u32(24)))
	var data_off: int = 44
	var count: int = (wav_bytes.size() - data_off) / 2
	var peak: float = 0.0
	var sq_sum: float = 0.0
	var first_v: float = float(wav_bytes.decode_s16(data_off)) / 32768.0
	var last_v: float = float(wav_bytes.decode_s16(data_off + (count - 1) * 2)) / 32768.0
	var tail: float = 0.0
	var w_n: int = mini(256, count / 2)
	var rms_head_sq: float = 0.0
	var rms_tail_sq: float = 0.0
	for i in range(count):
		var v: float = float(wav_bytes.decode_s16(data_off + i * 2)) / 32768.0
		var av: float = absf(v)
		if av > peak: peak = av
		sq_sum += v * v
		if i < w_n: rms_head_sq += v * v
		if i >= count - w_n: rms_tail_sq += v * v
		if i >= count - 4 and av > tail: tail = av
	var wrap_jump: float = absf(first_v - last_v)
	var b_n: int = mini(16, count / 2)
	for bi in range(b_n - 1):
		var a0: float = float(wav_bytes.decode_s16(data_off + (count - b_n + bi) * 2)) / 32768.0
		var a1: float = float(wav_bytes.decode_s16(data_off + (count - b_n + bi + 1) * 2)) / 32768.0
		wrap_jump = maxf(wrap_jump, absf(a1 - a0))
		var h0: float = float(wav_bytes.decode_s16(data_off + bi * 2)) / 32768.0
		var h1: float = float(wav_bytes.decode_s16(data_off + (bi + 1) * 2)) / 32768.0
		wrap_jump = maxf(wrap_jump, absf(h1 - h0))
	var wrap_rms_diff: float = absf(sqrt(rms_head_sq / float(maxi(1, w_n))) - sqrt(rms_tail_sq / float(maxi(1, w_n))))
	return {
		"dur_s": float(count) / float(rate),
		"peak": peak,
		"rms": sqrt(sq_sum / float(maxi(1, count))),
		"seam": absf(first_v - last_v),
		"tail": tail,
		"wrap_jump": wrap_jump,
		"wrap_rms_diff": wrap_rms_diff,
	}

func _measure_wav(stream: AudioStreamWAV) -> Dictionary:
	var s: PackedFloat32Array = _extract_samples(stream)
	if s.is_empty():
		return {"dur_s": 0.0, "peak": 0.0, "rms": 0.0, "seam": 0.0, "tail": 0.0, "wrap_jump": 0.0, "wrap_rms_diff": 0.0}
	var peak: float = 0.0
	var sq_sum: float = 0.0
	var sz: int = s.size()
	var w_n: int = mini(256, sz / 2)
	var rms_head_sq: float = 0.0
	var rms_tail_sq: float = 0.0
	for i in range(sz):
		var v: float = s[i]
		var av: float = absf(v)
		if av > peak: peak = av
		sq_sum += v * v
		if i < w_n: rms_head_sq += v * v
		if i >= sz - w_n: rms_tail_sq += v * v
	var seam: float = absf(s[0] - s[sz - 1])
	var wrap_jump: float = seam
	var b_n: int = mini(16, sz / 2)
	for bi in range(b_n - 1):
		wrap_jump = maxf(wrap_jump, absf(s[sz - b_n + bi + 1] - s[sz - b_n + bi]))
		wrap_jump = maxf(wrap_jump, absf(s[bi + 1] - s[bi]))
	var wrap_rms_diff: float = absf(sqrt(rms_head_sq / float(maxi(1, w_n))) - sqrt(rms_tail_sq / float(maxi(1, w_n))))
	var tail: float = get_tail_peak(stream)
	return {"dur_s": float(sz) / float(maxi(1, stream.mix_rate)), "peak": peak, "rms": sqrt(sq_sum / float(sz)), "seam": seam, "tail": tail, "wrap_jump": wrap_jump, "wrap_rms_diff": wrap_rms_diff}

func export_ci_audio_pack(dir_res_path: String) -> Dictionary:
	var abs_dir: String = ProjectSettings.globalize_path(dir_res_path)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var stats: Dictionary = {}
	for mk in _music_streams.keys():
		var src_p: String = "res://assets/audio/mus_%s.wav" % String(mk)
		var dst_p: String = abs_dir.path_join("mus_%s.wav" % String(mk))
		if FileAccess.file_exists(src_p):
			var raw: PackedByteArray = FileAccess.get_file_as_bytes(src_p)
			var wf := FileAccess.open(dst_p, FileAccess.WRITE)
			if wf != null:
				wf.store_buffer(raw)
				wf.close()
				stats["mus_" + String(mk)] = _measure_pcm_bytes(raw)
		else:
			var st: AudioStreamWAV = _music_streams[mk]
			if st != null and st.save_to_wav(dst_p) == OK:
				stats["mus_" + String(mk)] = _measure_wav(st)
	for ak in _ambient_streams.keys():
		var src_a: String = "res://assets/audio/amb_%s.wav" % String(ak)
		var dst_a: String = abs_dir.path_join("amb_%s.wav" % String(ak))
		if FileAccess.file_exists(src_a):
			var raw_a: PackedByteArray = FileAccess.get_file_as_bytes(src_a)
			var wf_a := FileAccess.open(dst_a, FileAccess.WRITE)
			if wf_a != null:
				wf_a.store_buffer(raw_a)
				wf_a.close()
				stats["amb_" + String(ak)] = _measure_pcm_bytes(raw_a)
		else:
			var st2: AudioStreamWAV = _ambient_streams[ak]
			if st2 != null and st2.save_to_wav(dst_a) == OK:
				stats["amb_" + String(ak)] = _measure_wav(st2)
	# Combined foley_pack.wav: 6 material scratch + seal + latch + open_dup + ending_a + ending_b (separate from music)
	var cues := ["scratch_kraft", "scratch_foil", "scratch_twine", "scratch_tin", "scratch_folder", "scratch_steel", "seal", "latch", "open_dup", "ending_a", "ending_b"]
	var total_n: int = int(float(cues.size()) * 0.55 * MIX_RATE) + MIX_RATE
	var buf := PackedFloat32Array()
	buf.resize(total_n)
	for ci in range(cues.size()):
		var cs: PackedFloat32Array = _extract_samples(_streams.get(cues[ci]))
		var off: int = int(float(ci) * 0.55 * MIX_RATE)
		for j in range(cs.size()):
			if off + j < total_n:
				buf[off + j] = clampf(buf[off + j] + cs[j], -0.98, 0.98)
	var foley_wav: AudioStreamWAV = _make_wav(buf, false)
	if foley_wav.save_to_wav(abs_dir.path_join("foley_pack.wav")) == OK:
		stats["foley_pack"] = _measure_wav(foley_wav)
	return stats

func get_tail_peak(stream: AudioStreamWAV) -> float:
	var s: PackedFloat32Array = _extract_samples(stream)
	if s.is_empty():
		return 0.0
	var peak: float = 0.0
	var start_i: int = maxi(0, s.size() - 4)
	for i in range(start_i, s.size()):
		peak = maxf(peak, absf(s[i]))
	return peak

func _extract_samples(stream: AudioStreamWAV) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	if stream == null or stream.data.is_empty():
		return out
	var count: int = stream.data.size() / 2
	out.resize(count)
	for i in range(count):
		out[i] = float(stream.data.decode_s16(i * 2)) / 32768.0
	return out

func _apply_fade_tail(samples: PackedFloat32Array, fade_n: int = 110) -> void:
	var sz: int = samples.size()
	var fn: int = mini(fade_n, sz / 2)
	for i in range(fn):
		var k: float = float(i) / maxf(1.0, float(fn))
		samples[sz - 1 - i] *= k

func _make_wav(samples: PackedFloat32Array, looped: bool = false) -> AudioStreamWAV:
	if not looped:
		_apply_fade_tail(samples, 110) # ~5ms tail to prevent clicks (Z6)
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		var v: int = clampi(int(round(clampf(samples[i], -1.0, 1.0) * 32767.0)), -32768, 32767)
		bytes.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = bytes
	if looped:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = samples.size()
	return wav

func _gen_noise(dur: float, brightness: float, amp: float, decay: float) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var prev: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var env: float = pow(1.0 - t, 1.2 + decay * 2.0)
		var white: float = _audio_rng.randf_range(-1.0, 1.0)
		var sig: float = lerpf(prev, white, brightness)
		prev = sig
		out[i] = (white - prev * (1.0 - brightness) * 0.5) * env * amp
	return _make_wav(out)

func _gen_crunch(dur: float, amp: float) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var hold: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		if i % 9 == 0:
			hold = _audio_rng.randf_range(-1.0, 1.0)
		var gate: float = 1.0 if ((i / 180) % 2 == 0) else 0.45
		out[i] = hold * gate * (1.0 - t * 0.7) * amp
	return _make_wav(out)

func _gen_metal_scrape(dur: float, freq: float, amp: float) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t: float = float(i) / float(n)
		var env: float = (1.0 - t) * (1.0 - t)
		var sq: float = 1.0 if sin(TAU * freq * float(i) / MIX_RATE) > 0.0 else -1.0
		out[i] = (sq * 0.4 + _audio_rng.randf_range(-0.6, 0.6)) * env * amp
	return _make_wav(out)

func _gen_pop(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var f: float = lerpf(f0, f1, t)
		phase += TAU * f / MIX_RATE
		var env: float = pow(1.0 - t, 1.8)
		out[i] = (sin(phase) * 0.7 + _audio_rng.randf_range(-0.25, 0.25) * (1.0 - t)) * env * amp
	return _make_wav(out)

func _gen_tone(dur: float, f0: float, f1: float, amp: float, square: bool) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		phase += TAU * lerpf(f0, f1, t) / MIX_RATE
		var s: float = sin(phase)
		if square:
			s = 0.75 if s >= 0.0 else -0.75
		out[i] = s * (1.0 - t) * amp
	return _make_wav(out)

func _gen_arp(freqs: Array, step_dur: float, amp: float, square: bool) -> AudioStreamWAV:
	var step_n: int = int(step_dur * MIX_RATE)
	var n: int = step_n * freqs.size()
	var out := PackedFloat32Array()
	out.resize(n)
	var phase: float = 0.0
	for idx in range(freqs.size()):
		var f: float = float(freqs[idx])
		for j in range(step_n):
			var t: float = float(j) / float(step_n)
			phase += TAU * f / MIX_RATE
			var s: float = sin(phase)
			if square:
				s = 0.65 if s >= 0.0 else -0.65
			var env: float = clampf(1.0 - t * 0.85, 0.0, 1.0)
			out[idx * step_n + j] = s * env * amp
	return _make_wav(out)

func _gen_ambient_loop(dur: float, hum_hz: float, hiss_amp: float, hum_amp: float) -> AudioStreamWAV:
	var n: int = int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var lfo: float = 0.75 + 0.25 * sin(TAU * t)
		var hum: float = sin(TAU * hum_hz * float(i) / MIX_RATE) * 0.65 + sin(TAU * hum_hz * 2.0 * float(i) / MIX_RATE) * 0.25
		lp = lerpf(lp, _audio_rng.randf_range(-1.0, 1.0), 0.06)
		out[i] = (hum * hum_amp + lp * hiss_amp) * lfo
	# Seamless crossfade edge
	var xf: int = mini(600, n / 8)
	for i in range(xf):
		var k: float = float(i) / float(xf)
		out[i] = lerpf(out[n - xf + i], out[i], k)
	return _make_wav(out, true)

func _gen_music_loop(notes: Array, step_dur: float, drone_hz: float, amp: float) -> AudioStreamWAV:
	var step_n: int = int(step_dur * MIX_RATE)
	var n: int = step_n * notes.size()
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var step_i: int = mini(notes.size() - 1, i / maxi(1, step_n))
		var local_t: float = float(i % maxi(1, step_n)) / float(maxi(1, step_n))
		var freq: float = float(notes[step_i])
		var drone: float = sin(TAU * drone_hz * float(i) / MIX_RATE) * 0.32
		var voice: float = 0.0
		if freq > 0.0:
			var env: float = minf(1.0, local_t * 14.0) * pow(1.0 - local_t, 1.9)
			voice = (sin(TAU * freq * float(i) / MIX_RATE) * 0.75 + sin(TAU * freq * 2.0 * float(i) / MIX_RATE) * 0.20) * env
		out[i] = (drone + voice) * amp
	return _make_wav(out, true)
