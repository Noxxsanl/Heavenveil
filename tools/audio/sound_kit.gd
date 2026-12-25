extends RefCounted
## Bộ dụng cụ tổng hợp âm ngắn: ồn lọc dải, dao động tắt dần, tiếng thụp. Mỗi hàm cộng thêm một lớp vào
## samples. Dùng bởi tools/audio/build_sfx.gd.

const RATE := 44100

## Tín hiệu đang dựng, một kênh, biên độ chưa chuẩn hóa.
var samples: PackedFloat32Array = []

var _rng := RandomNumberGenerator.new()


## random_seed cố định để dựng lại vẫn ra đúng âm cũ.
func _init(seconds: float, random_seed: int) -> void:
	samples.resize(int(seconds * RATE))
	_rng.seed = random_seed


## Tiếng gió: ồn qua bộ lọc dải, tần số giữa dải đi từ freqs[0] qua freqs[1] tới freqs[2], to nhất ở
## phần peak của độ dài. width: bề rộng dải, 0,2 là hẹp và ngân, 1,5 là rộng và xì.
func add_whoosh(
		start: float, seconds: float, freqs: Vector3, width: float, peak: float, gain: float
) -> void:
	var low := 0.0
	var band := 0.0
	var first := int(start * RATE)
	var count := mini(int(seconds * RATE), samples.size() - first)
	for i: int in count:
		var part := float(i) / count
		var freq := (
				lerpf(freqs.x, freqs.y, part / peak) if part < peak
				else lerpf(freqs.y, freqs.z, (part - peak) / (1.0 - peak)))
		var step := 2.0 * sin(PI * freq / RATE)
		low += step * band
		band += step * (_rng.randf_range(-1.0, 1.0) - low - width * band)
		var shape := (
				smoothstep(0.0, peak, part) if part < peak else 1.0 - smoothstep(peak, 1.0, part))
		samples[first + i] += band * shape * shape * gain


## Tiếng nổ ngắn của ồn, tắt theo hàm mũ sau decay giây.
func add_burst(start: float, decay: float, freq: float, width: float, gain: float) -> void:
	var low := 0.0
	var band := 0.0
	var first := int(start * RATE)
	var step := 2.0 * sin(PI * freq / RATE)
	for i: int in mini(int(decay * 7.0 * RATE), samples.size() - first):
		low += step * band
		band += step * (_rng.randf_range(-1.0, 1.0) - low - width * band)
		samples[first + i] += band * exp(-i / (decay * RATE)) * _attack(i, 0.001) * gain


## Vật cứng ngân lên: nhiều dao động cùng tắt dần, mỗi cái là (tần số, thời gian tắt, độ to).
func add_partials(start: float, partials: Array[Vector3], gain: float) -> void:
	var first := int(start * RATE)
	for partial: Vector3 in partials:
		var turn := TAU * partial.x / RATE
		var phase := _rng.randf() * TAU
		for i: int in mini(int(partial.y * 7.0 * RATE), samples.size() - first):
			var fade := exp(-i / (partial.y * RATE)) * _attack(i, 0.0006)
			samples[first + i] += sin(turn * i + phase) * fade * partial.z * gain


## Tiếng thụp: một dao động tụt tần số nhanh, cho cảm giác nặng.
func add_thump(start: float, from: float, to: float, decay: float, gain: float) -> void:
	var first := int(start * RATE)
	var phase := 0.0
	for i: int in mini(int(decay * 6.0 * RATE), samples.size() - first):
		var fade := exp(-i / (decay * RATE))
		phase += TAU * lerpf(to, from, exp(-i / (decay * 0.35 * RATE))) / RATE
		samples[first + i] += sin(phase) * fade * _attack(i, 0.002) * gain


## Tiếng kêu ngắn "hự": họa âm của giọng tô đậm quanh ba dải cộng hưởng, cao độ tụt dần.
func add_grunt(start: float, seconds: float, pitch: Vector2, gain: float) -> void:
	var formants: Array[Vector2] = [Vector2(520, 110), Vector2(1180, 160), Vector2(2450, 260)]
	var weights: Array[float] = [1.0, 0.55, 0.22]
	var middle := (pitch.x + pitch.y) * 0.5
	var harmonics: PackedFloat32Array = []
	for h: int in range(1, 18):
		var level := 0.0
		for f: int in formants.size():
			var off := (h * middle - formants[f].x) / formants[f].y
			level += weights[f] * exp(-off * off)
		harmonics.append(level + 0.04 / h)
	var first := int(start * RATE)
	var count := mini(int(seconds * RATE), samples.size() - first)
	var phase := 0.0
	for i: int in count:
		var part := float(i) / count
		phase += TAU * lerpf(pitch.x, pitch.y, sqrt(part)) * (1.0 + 0.02 * sin(i * 0.0041)) / RATE
		var value := 0.0
		for h: int in harmonics.size():
			value += sin(phase * (h + 1)) * harmonics[h]
		samples[first + i] += value * smoothstep(0.0, 0.08, part) * pow(1.0 - part, 1.6) * gain


## Nối đuôi vào đầu trong overlap giây, để âm lặp liền không có tiếng "tách".
func make_loop(overlap: float) -> void:
	var count := int(overlap * RATE)
	var length := samples.size() - count
	for i: int in count:
		var part := float(i) / count
		samples[i] = samples[i] * sqrt(part) + samples[length + i] * sqrt(1.0 - part)
	samples.resize(length)


## Chuẩn hóa cho đỉnh bằng peak (0..1) rồi ghi file WAV 16 bit một kênh. drive trên 0 làm âm dày và
## nén lại; fade_out giây cuối tắt dần, để hết âm không có tiếng "tách".
func save(path: String, peak: float, drive := 0.0, fade_out := 0.01) -> Error:
	var loudest := 0.0
	for i: int in samples.size():
		loudest = maxf(loudest, absf(samples[i]))
	var bytes: PackedByteArray = []
	bytes.resize(samples.size() * 2)
	var fade_count := maxi(int(fade_out * RATE), 1)
	for i: int in samples.size():
		var value := samples[i] / loudest
		if drive > 0.0:
			value = tanh(value * drive) / tanh(drive)
		if fade_out > 0.0:
			value *= minf(float(samples.size() - 1 - i) / fade_count, 1.0)
		bytes.encode_s16(i * 2, roundi(clampf(value * peak, -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = bytes
	return wav.save_to_wav(path)


## Vào tiếng trong seconds giây, để đầu âm không có tiếng "tách".
func _attack(i: int, seconds: float) -> float:
	return minf(i / (seconds * RATE), 1.0)
