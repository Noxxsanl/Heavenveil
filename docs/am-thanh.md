# Âm thanh

> **Mục đích:** cách tổ chức bus, cách phát âm thanh trong code, quy ước file, danh sách SFX và nhạc cần cho tới hết Giai đoạn 2. Mục 10–12 là sản phẩm của việc S2-09 (moodboard nhạc và danh sách SFX).
> **Dùng khi:** S2-09; S3 (âm vung, âm trúng đòn tạm); S5 (`AudioManager`, S5-09); S6 (âm UI); S12 (cài đặt âm lượng).
> **Nguồn:** [thiet-ke.md](thiet-ke.md), mục "Hướng nghệ thuật & cách làm 2.5D" và "Kiến trúc kỹ thuật trên Godot 4"; [sprint-gd0-gd2.md](sprint-gd0-gd2.md).
> **Cập nhật:** 26/12/2026

## 1. Hướng âm thanh

- **Thiết kế:** cổ tranh, sáo trúc, nhị, tỳ bà, trống trận pha ambient; mỗi boss một bài riêng. Tiếng đòn đánh phải "nặng": hitstop, tiếng kim loại, tiếng va chạm theo vật liệu.
- **Âm báo gameplay luôn nghe rõ hơn nhạc** (mục 9). Người chơi phải nghe được đòn đỏ sắp tới, kể cả lúc nhạc boss to nhất.
- Âm nào lặp nhiều (vung, trúng, bước chân) có 2–4 biến thể và lệch cao độ ngẫu nhiên, để đánh 20 lần không nghe ra lặp.
- Khám phá dùng âm nền là chính, nhạc nhẹ hoặc không nhạc; nhạc mạnh dành cho boss.

## 2. Bus

| Bus | Gửi vào | Hiệu ứng | Khóa trong cài đặt |
|---|---|---|---|
| `Master` | — | Hard Limiter (`AudioEffectHardLimiter`, có từ Godot 4.3) để không rè khi nhiều âm chồng nhau | `master` |
| `Music` | Master | Số 0: Low Pass Filter, cắt ở 800 Hz, mặc định tắt (mục 6) | `music` |
| `SFX` | Master | — | `sfx` |
| `Ambient` | Master | Số 0: Low Pass Filter, cắt ở 800 Hz, mặc định tắt | `ambient` |
| `UI` | Master | — | `ui` |

- Bố cục bus lưu ở `res://default_bus_layout.tres` (tên mặc định của Godot) và commit vào repo.
- Âm lượng do người chơi đặt: [dac-ta/luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 7. Mặc định: Master 80, Music 70, SFX 80, Ambient 70, UI 70.

## 3. AudioManager (S5)

Autoload thứ 8 ([kien-truc.md](kien-truc.md), mục 4). Trước S5, âm thanh phát thẳng từ node `AudioStreamPlayer3D` của nhân vật.

| Hàm | Việc |
|---|---|
| `play_music(stream, fade := 1.5)` | Chuyển nhạc, hai bài đan chéo nhau |
| `stop_music(fade := 1.5)` | Tắt nhạc dần |
| `play_ambient(stream, fade := 2.0)` | Đổi âm nền khu vực |
| `play_sfx_3d(stream, at, volume_db := 0.0)` | Âm một lần tại một điểm, lấy từ bể 16 player |
| `play_hit(surface, at)` | Âm trúng đòn theo chất liệu của Hurtbox |
| `play_ui(stream)` | Âm giao diện, vẫn kêu khi game tạm dừng |
| `play_alert(stream, at)` | Âm báo gameplay; hạ nhạc 4 dB trong 0,6 giây (mục 9) |
| `muffle(id, on)` | Làm nghẹt nhạc và âm nền; nhiều yêu cầu chồng nhau không xóa nhau |

```gdscript
# autoload/audio_manager.gd — autoload tên AudioManager (thứ 8), không đặt class_name
extends Node

const POOL_SIZE := 16
const MUFFLE_BUSES: Array[StringName] = [&"Music", &"Ambient"]
const BUS_OF_KEY := {"master": &"Master", "music": &"Music", "sfx": &"SFX", "ambient": &"Ambient", "ui": &"UI"}
const DEFAULT_VOLUMES := {"master": 80, "music": 70, "sfx": 80, "ambient": 70, "ui": 70}

# Âm trúng đòn theo chất liệu của Hurtbox; mỗi file là một AudioStreamRandomizer (mục 7)
const HIT_SOUNDS := {
	&"thit": preload("res://audio/sfx/sfx_hit_thit.tres"),
	&"kim_loai": preload("res://audio/sfx/sfx_hit_kim_loai.tres"),
	&"go": preload("res://audio/sfx/sfx_hit_go.tres"),
	&"da": preload("res://audio/sfx/sfx_hit_da.tres"),
	&"nuoc": preload("res://audio/sfx/sfx_hit_nuoc.tres"),
}

var _music: Array[AudioStreamPlayer] = []
var _music_index := 0
var _music_tween: Tween
var _ui: AudioStreamPlayer
var _pool: Array[AudioStreamPlayer3D] = []
var _pool_next := 0
var _muffle_requests: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		_music.append(_make_player(&"Music"))
	_ui = _make_player(&"UI")
	for i in POOL_SIZE:
		var p := AudioStreamPlayer3D.new()
		p.bus = &"SFX"
		p.max_distance = 25.0
		p.process_mode = Node.PROCESS_MODE_PAUSABLE  # dừng theo game khi tạm dừng
		add_child(p)
		_pool.append(p)
	_apply_volumes()
	# Từ S12: EventBus.settings_changed.connect(_on_settings_changed)


# Tween chạy theo thời gian game: lúc đang chậm thì fade cũng chậm theo, chấp nhận được.
func play_music(stream: AudioStream, fade := 1.5) -> void:
	var current := _music[_music_index]
	if current.stream == stream and current.playing:
		return
	if _music_tween:
		_music_tween.kill()
	_music_index = 1 - _music_index
	var next := _music[_music_index]
	next.stream = stream
	next.volume_db = -40.0
	next.play()
	_music_tween = create_tween().set_parallel()
	_music_tween.tween_property(next, "volume_db", 0.0, fade)
	_music_tween.tween_property(current, "volume_db", -40.0, fade)
	_music_tween.chain().tween_callback(current.stop)


# Dùng cho âm phải kêu tiếp sau khi node phát ra nó bị giải phóng: địch chết, tên cắm, cầu lửa nổ.
func play_sfx_3d(stream: AudioStream, at: Vector3, volume_db := 0.0) -> void:
	var p := _pool[_pool_next]
	_pool_next = (_pool_next + 1) % POOL_SIZE
	p.stream = stream
	p.volume_db = volume_db
	p.global_position = at
	p.play()


func play_hit(surface: StringName, at: Vector3) -> void:
	play_sfx_3d(HIT_SOUNDS.get(surface, HIT_SOUNDS[&"thit"]), at)


func play_ui(stream: AudioStream) -> void:
	_ui.stream = stream
	_ui.play()


func muffle(id: StringName, on: bool) -> void:
	if on:
		_muffle_requests[id] = true
	else:
		_muffle_requests.erase(id)
	var enabled := not _muffle_requests.is_empty()
	for bus_name in MUFFLE_BUSES:
		AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index(bus_name), 0, enabled)


func _apply_volumes() -> void:
	for key in BUS_OF_KEY:
		var v: int = DEFAULT_VOLUMES[key]
		# Từ S6 đọc cài đặt: v = Settings.get_value("audio", key, v)
		var bus := AudioServer.get_bus_index(BUS_OF_KEY[key])
		AudioServer.set_bus_volume_db(bus, linear_to_db(v / 100.0))
		AudioServer.set_bus_mute(bus, v == 0)


func _make_player(bus_name: StringName) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus_name
	add_child(p)
	return p
```

`stop_music`, `play_ambient` và `play_alert` viết theo cùng kiểu; bể player cho âm 3D quay vòng, khi cả 16 đang kêu thì âm cũ nhất bị cắt.

## 4. Âm 3D nghe từ đâu

Mặc định Godot nghe âm 3D tại camera. Camera đặt xa và cao nên âm của mọi thứ quanh nhân vật đều nhỏ như nhau. Vì vậy Player có một `AudioListener3D` làm con (S3):

`actors/player/player_listener.gd`: đứng ở chỗ nhân vật, cao 1 m, nhưng quay như camera, nên bên trái màn hình là loa trái.

- `AudioStreamPlayer3D`: `max_distance` 25 m; `unit_size` chỉnh bằng tai. Âm báo của boss đặt `unit_size` lớn để ở đâu trong đấu trường 12 m cũng nghe rõ.

## 5. Âm thanh gắn vào gameplay

| Loại | Cách phát |
|---|---|
| Vung đòn | Track Audio Playback trong AnimationPlayer của đòn, phát qua `AudioStreamPlayer3D` con của nhân vật ([kien-truc.md](kien-truc.md), mục 8) |
| Bước chân | `HumanModel` báo bằng signal `foot_planted` mỗi lần chân chạm đất (hai lần mỗi chu kỳ sải chân); Player nghe rồi phát âm. S3 dùng tiếng bùn cho mọi mặt đường; chọn theo mặt đường ở S5 |
| Trúng đòn | `AudioManager.play_hit(hurtbox.surface, vị trí trúng)`; Hurtbox có `@export var surface: StringName = &"thit"`. Trước S5, `vfx/hit_impact.tscn` trong scene của mục tiêu phát âm này |
| Địch chết, tên cắm, cầu lửa nổ | `AudioManager.play_sfx_3d()`, vì node bị giải phóng sẽ cắt âm đang kêu. Trước S5 vẫn phát từ chính node đó: xác nằm 2 giây rồi mới xóa, mũi tên dùng lại chứ không xóa, nên kịp kêu hết |
| Âm báo (mục 9) | `AudioManager.play_alert()` |
| Nhạc boss | `BossBase` gọi `play_music()` khi vào trận, `stop_music()` khi boss chết hoặc người chơi chết |
| Âm nền | Level gọi `play_ambient()` trong `_ready()`; từ S11 nghe `EventBus.area_entered` |

Giá trị `surface`: `thit`, `kim_loai`, `go`, `da`, `nuoc`. Thủy tặc là `thit`; Lính Chấp Pháp mặc giáp là `kim_loai`; Hà Bá là `nuoc`.

## 6. Thời gian chậm và âm thanh

`Engine.time_scale` không đổi tốc độ phát âm thanh. Vì vậy hitstop và slow-mo không làm méo tiếng, và thanh trượt tốc độ game 70–100% cũng không làm nhạc chậm lại.

| Lúc | Âm thanh |
|---|---|
| Hitstop (0,05–0,10 giây) | Giữ nguyên. Tiếng va chạm kêu đủ trong lúc hình đứng lại chính là cảm giác "nặng" |
| Né Chuẩn (chậm 0,3 trong 0,5 giây thực) | `muffle(&"perfect_dodge", true)`, sau 0,5 giây thực thì tắt; tiếng chuông trên bus SFX vẫn rõ |
| Vòng chọn Pháp mở | `muffle(&"radial", true)`; đóng thì tắt |
| Menu tạm dừng | `muffle(&"pause", true)`; bể SFX tự dừng theo game |

Hẹn giờ theo giây thực: `get_tree().create_timer(0.5, true, false, true)` (tham số cuối là bỏ qua `time_scale`). Không dùng `AudioServer.playback_speed_scale`, vì nó đổi tốc độ toàn bộ âm thanh, kể cả nhạc.

## 7. Định dạng, đặt tên, nhập vào Godot

| Loại | Định dạng | Kênh | Thư mục | Tiền tố |
|---|---|---|---|---|
| Nhạc | OGG Vorbis, bật Loop khi nhập | Stereo | `audio/music/` | `mus_` |
| Âm nền | OGG Vorbis, bật Loop | Stereo | `audio/ambient/` | `amb_` |
| SFX | WAV 44,1 hoặc 48 kHz, 16 bit | Mono nếu phát trong 3D | `audio/sfx/` | `sfx_` |
| UI | WAV | Mono hoặc stereo | `audio/sfx/` | `ui_` |

- Biến thể đánh số: `sfx_kiem_vung_01.wav`, `sfx_kiem_vung_02.wav`… Gom các biến thể vào một `AudioStreamRandomizer` lưu thành `sfx_kiem_vung.tres` cùng thư mục; code và animation chỉ trỏ tới file `.tres`.
- `AudioStreamRandomizer`: `random_pitch` 1,05–1,1; `random_volume_offset_db` 1–2; chế độ Random (Avoid Repeats).
- Cắt hết khoảng lặng ở đầu file SFX: trễ 50 ms là đã thấy đòn "dính" chậm.
- File gốc (dự án Audacity, bản thu thô) để ngoài repo hoặc trong thư mục có `.gdignore`.

## 8. Độ to (đề xuất)

- Nhạc và âm nền chuẩn hóa về khoảng −20 LUFS trước khi nhập (Audacity: Effect → Volume and Compression → Loudness Normalization).
- SFX: đỉnh không quá −1 dBFS.
- Sau đó chỉnh `volume_db` trong game bằng tai, khi đang đánh nhau thật, cả bằng loa laptop lẫn tai nghe.

## 9. Âm báo gameplay

Những âm này mang thông tin cho người chơi, nên **không dùng lại cho việc khác** và phải nghe rõ lúc nhạc to nhất. Mỗi âm đi kèm một tín hiệu hình ảnh, để người tắt tiếng vẫn chơi được. Cột cuối là mục trong [dac-ta/chien-dau.md](dac-ta/chien-dau.md).

| ID | Khi nào | Đi kèm hình ảnh | Mục |
|---|---|---|---|
| `sfx_bao_do` | 0,4 giây trước khung hiệu lực của đòn đỏ | Chớp đỏ, vòng tròn trên đất | 13 |
| `sfx_ne_chuan` | Né Chuẩn thành công | Vệt sáng, thời gian chậm | 6 |
| `sfx_pha_the` | Địch bị Phá Thế (tiếng cồng) | Địch choáng, sẵn sàng Đoạt Mệnh | 8 |
| `sfx_phan_kich` | Đòn Phản kích trúng | Hitstop dài hơn | 6, 12 |
| `sfx_het_the_luc` | Thiếu Thể Lực để né hoặc tụ lực; Thể Lực vừa về 0 | Thanh Thể Lực nhấp nháy | 7 |
| `sfx_ho_lo_can` | Uống khi hồ lô đã hết | Biểu tượng hồ lô xám | 9 |

Đòn trắng của địch không có âm báo riêng; tiếng vung của chính đòn đó là đủ.

## 10. Danh sách SFX tới hết Giai đoạn 2 (S2-09)

Cột "Biến thể" là số file cần có. Lúc đầu dùng âm tạm: S3 tự tổng hợp (mục 13), sau này thay bằng bản thu thật. Cột trạng thái để trống, điền khi có file.

**Chiến đấu của người chơi (S3–S4)**

| ID | Âm | Sprint | Biến thể | Trạng thái |
|---|---|---|---|---|
| `sfx_kiem_vung` | Vung kiếm, đòn 1–2 | S3 | 3 | Tạm (25/12/2026) |
| `sfx_kiem_vung_nang` | Đòn 3, xả tụ lực | S3 | 2 | Tạm (25/12/2026) |
| `sfx_tu_luc`, `sfx_tu_luc_day` | Đang tụ lực (lặp); tiếng "ting" khi đầy | S3 | 1 + 1 | Tạm (25/12/2026) |
| `sfx_ne` | Lướt né: gió, vạt áo | S3 | 2 | Tạm (25/12/2026) |
| `sfx_buoc_chan_bun` | Bước chân trên bùn đất | S3 | 4 | Tạm (25/12/2026) |
| `sfx_buoc_chan_co`, `sfx_buoc_chan_go`, `sfx_buoc_chan_da` | Bước chân trên cỏ, cầu ván, đường đá (đề xuất 25/12/2026: góc đầm của S2-08 có ba mặt đường này) | S5 | 4 mỗi loại | |
| `sfx_nguoi_choi_trung` | Người chơi trúng đòn: va chạm và tiếng kêu | S3 | 3 | Tạm (25/12/2026) |
| `sfx_hit_thit`, `sfx_hit_kim_loai`, `sfx_hit_go`, `sfx_hit_da`, `sfx_hit_nuoc` | Trúng đòn theo chất liệu | S3 tạm, S5-09 bản tốt | 2–3 mỗi loại | Tạm (25/12/2026) |
| `sfx_het_the_luc` | Âm báo thiếu Thể Lực (mục 9) | S3 | 1 | Tạm (25/12/2026) |
| `sfx_ne_chuan`, `sfx_pha_the`, `sfx_phan_kich`, `sfx_bao_do` | Âm báo (mục 9) | S4 | 1 mỗi loại | Tạm (26/12/2026) |
| `sfx_doat_menh` | Đòn Đoạt Mệnh | S4 | 1 | Tạm (26/12/2026) |

**Kẻ địch và boss (S4–S5)**

| ID | Âm | Sprint | Biến thể | Trạng thái |
|---|---|---|---|---|
| `sfx_dich_phat_hien` | Địch phát hiện người chơi: tiếng quát | S4 | 2 | Tạm (26/12/2026) |
| `sfx_dich_vung` | Thủy tặc chém ngang, lao tới đâm | S4 | 2 | Tạm (26/12/2026) |
| `sfx_ten_ban`, `sfx_ten_cam` | Lính Chấp Pháp bắn tên; tên cắm vào đất, vách | S4 | 2 + 1 | Tạm (26/12/2026) |
| `sfx_cu_da` | Lính Chấp Pháp tung cú đá | S4 | 1 | Tạm (26/12/2026) |
| `sfx_dich_chet` | Địch ngã xuống bùn, nước | S4 | 2 | Tạm (26/12/2026) |
| `sfx_ha_ba_gam` | Hà Bá gầm: mở trận và đổi phase (S5-09) | S5 | 2 | |
| `sfx_ha_ba_dap` | Vồ, quật xuống nước | S5 | 2 | |
| `sfx_ha_ba_phun` | Phun nước | S5 | 1 | |
| `sfx_ha_ba_song` | Sóng lan | S5 | 1 | |
| `sfx_ha_ba_xoay` | Xoáy nước (lặp) | S5 | 1 | |
| `sfx_ha_ba_chet` | Hà Bá chết | S5 | 1 | |
| `sfx_cua_suong` | Bước qua cửa sương | S5 | 1 | |

**Tiến trình và vật thể (S5–S11)**

| ID | Âm | Sprint | Biến thể | Trạng thái |
|---|---|---|---|---|
| `sfx_ho_lo_uong`, `sfx_ho_lo_can` | Uống hồ lô; hồ lô đã hết | S5 | 1 mỗi loại | |
| `sfx_linh_dai` | Thắp, nghỉ ở Linh Đài | S5 | 1 | |
| `sfx_tan_niem_nhat` | Nhặt lại Tàn Niệm | S5 | 1 | |
| `sfx_linh_thach` | Nhận Linh Thạch | S5 | 1 | |
| `sfx_thap_sao`, `sfx_dot_pha` | Thắp sao trên Tinh Đồ; đột phá cảnh giới | S8 | 1 mỗi loại | |
| `sfx_doi_vu_khi` | Đổi vũ khí | S9 | 1 | |
| `sfx_nhat_thiem` | Bí Kỹ Nhất Thiểm (Bí Kỹ khác dùng tạm âm này) | S9 | 1 | |
| `sfx_hoa_phu_ban`, `sfx_hoa_phu_no` | Thi triển Hỏa Phù; cầu lửa nổ (Pháp khác dùng tạm) | S9 | 1 mỗi loại | |
| `sfx_ren`, `sfx_cuong_hoa` | Búa rèn; cường hóa thành công | S10 | 2 + 1 | |
| `sfx_luyen_dan` | Luyện đan | S10 | 1 | |
| `sfx_nhat_do`, `sfx_thu_thap` | Nhặt vật phẩm; hái ở điểm thu thập | S10 | 1 mỗi loại | |
| `sfx_truyen_tong` | Truyền tống | S11 | 1 | |

**Giao diện (S6–S12)**

| ID | Âm | Sprint | Trạng thái |
|---|---|---|---|
| `ui_di_chuyen`, `ui_chon`, `ui_tro_lai`, `ui_khong_duoc` | Di chuyển con trỏ; xác nhận; quay lại; thao tác không hợp lệ | S6 | |
| `ui_mo_menu`, `ui_dong_menu` | Mở, đóng menu | S6 | |
| `ui_trang_bi`, `ui_vong_chon` | Đổi trang bị; mở vòng chọn | S9 | |
| `ui_mua_ban` | Mua, bán | S10 | |
| `ui_nhiem_vu_moi`, `ui_nhiem_vu_xong` | Nhiệm vụ mới, cập nhật; hoàn thành | S11 | |
| `ui_chu_thoai` | Chữ hội thoại hiện ra (tùy chọn) | S11 | |

## 11. Âm nền và nhạc tới hết Giai đoạn 2

Nhạc trong Giai đoạn 2 là **nhạc tạm** (miễn phí, giấy phép CC0 hoặc CC BY, hoặc tự làm). Nhạc thật cho Demo thuê hoặc mua giấy phép từ tuần 27 ([thiet-ke.md](thiet-ke.md), mục "Việc cần chuẩn bị trước"); moodboard ở mục 12 là thứ gửi cho người soạn nhạc.

| ID | Dùng ở | Sprint | Ghi chú |
|---|---|---|---|
| `amb_dam_sang` | Bản đồ thử đầm lầy | S5 | Nước vỗ, gió qua lau, chim; lặp liền mạch |
| `amb_linh_dai` | Quanh Linh Đài (âm 3D) | S5 | Ngân nhẹ, chuông gió |
| `amb_dau_truong_nuoc` | Đấu trường Hà Bá trước khi vào trận | S5 | Nước sâu, tiếng ục ục |
| `mus_boss_ha_ba` | Trận Hà Bá | S5 | Phase 2 tăng nhịp hoặc thêm lớp trống (mục 12) |
| `mus_sting_chet` | Người chơi chết | S5 | Đoạn ngắn 2–3 giây |
| `mus_sting_thang` | Hạ boss | S5 | Đoạn ngắn |
| `mus_menu` | Menu chính | S12 | |
| `mus_kham_pha_dam` | Khám phá (tùy chọn) | S11–S12 | Thưa, nhẹ; có thể không cần |

## 12. Moodboard nhạc (S2-09)

**Nhạc cụ chính:** cổ tranh (đàn tranh), sáo trúc, nhị, tỳ bà; trống trận cho boss; nền ambient.

| Tham khảo | Lấy gì | Dùng cho |
|---|---|---|
| Nhạc phim Thủy Hử (1998), bài "Hảo hán ca" | Chất hảo hán, khí thế đông người | Chủ đề chính, Thủy Trại |
| Black Myth: Wukong (OST) | Nhạc cụ dân tộc phương Đông pha dàn nhạc; nhạc boss nhiều đoạn | Nhạc boss |
| Sekiro: Shadows Die Twice (OST) | Trống, khoảng lặng giữa các đợt | Nhịp trận boss |
| Ghost of Tsushima (OST) | Sáo, gió, âm nền thưa | Khám phá, Linh Đài |
| _(tự thêm)_ | | |

- Nghe xong mỗi bài, ghi một dòng "lấy gì" vào bảng; link để ngoài bảng nếu dài.
- Nhạc boss nhiều phase: Godot 4.3+ có `AudioStreamSynchronized` (phát nhiều lớp cùng nhịp, chỉnh âm lượng từng lớp) và `AudioStreamInteractive` (chuyển đoạn theo nhịp). Xem lại khi làm S5; nếu rắc rối thì đổi bài khi sang phase 2.
- **Không** đưa nhạc có bản quyền vào bất kỳ bản build nào, kể cả bản thử: video playtest hay devlog đăng lên mạng có thể bị đánh dấu bản quyền.

## 13. Nguồn âm thanh và giấy phép

| Nguồn | Giấy phép | Lưu ý |
|---|---|---|
| Kenney (kenney.nl), các gói Audio | CC0 | Dùng tự do, không cần ghi công; vẫn ghi vào CREDITS cho rõ nguồn |
| Freesound (freesound.org) | Mỗi âm một giấy phép | Lọc CC0. CC BY dùng được nhưng phải ghi công. **Tránh CC BY-NC** nếu có khả năng bán game ([quyet-dinh.md](quyet-dinh.md)) |
| Sonniss GDC Game Audio Bundle | Miễn phí bản quyền, dùng được cho thương mại | Đọc file giấy phép đi kèm; không phân phối lại file gốc |
| OpenGameArt (opengameart.org) | Mỗi file một giấy phép | Kiểm tra từng file |
| Tự thu (foley) | Của mình | Vung cành tre, giũ vải, nước trong chậu, gõ kim loại |
| Tự tổng hợp | Của mình | `tools/audio/build_sfx.gd`: ồn lọc dải và dao động tắt dần. Đủ để thử nhịp, chưa đủ "nặng" cho bản cuối |

- **Dựng lại âm tổng hợp**, từ thư mục gốc dự án, ba lệnh theo thứ tự:

```text
<godot> --headless --path . --script tools/audio/build_sfx.gd -- wav
<godot> --headless --path . --import
<godot> --headless --path . --script tools/audio/build_sfx.gd -- gom
```

  Bước `wav` ghi đè mọi file `.wav` có trong `_write_all()`: đã thay âm nào bằng bản thu thật thì xóa dòng của nó ở đó trước. Bước `gom` tạo các file `AudioStreamRandomizer` và `default_bus_layout.tres`, file nào đã đủ thì giữ nguyên; muốn dựng lại một file thì xóa nó trước.
- Thêm file nào là ghi ngay vào [CREDITS.md](../CREDITS.md): tên file, tác giả, link, giấy phép, ngày thêm.
- Lưu bản sao giấy phép trong `audio/licenses/` (file `.txt`, Godot không nhập).

## 14. Kiểm tra âm thanh

- [ ] Đánh một con quái 20 lần liên tục: không nghe ra lặp.
- [ ] 5 kẻ địch cùng đánh nhau: không rè, không mất âm báo.
- [ ] Lúc nhạc boss to nhất vẫn nghe rõ `sfx_bao_do`.
- [ ] Kéo từng thanh âm lượng về 0: đúng bus đó im.
- [ ] Mở menu tạm dừng: SFX dừng, âm UI vẫn kêu, nhạc nghẹt lại.
- [ ] Không có âm nào trễ so với hình (cắt khoảng lặng đầu file).
- [ ] Nghe thử bằng cả loa laptop và tai nghe.
