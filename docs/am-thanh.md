# Âm thanh

> **Mục đích:** cách tổ chức bus, cách phát âm thanh trong code, quy ước file, danh sách SFX và nhạc cần cho tới hết Giai đoạn 2. Mục 10–12 là sản phẩm của việc S2-09 (moodboard nhạc và danh sách SFX).
> **Dùng khi:** S2-09; S3 (âm vung, âm trúng đòn tạm); S5 (`AudioManager`, S5-09); S6 (âm UI); S12 (cài đặt âm lượng).
> **Nguồn:** [thiet-ke.md](thiet-ke.md), mục "Hướng nghệ thuật & cách làm 2.5D" và "Kiến trúc kỹ thuật trên Godot 4"; [sprint-gd0-gd2.md](sprint-gd0-gd2.md).
> **Cập nhật:** 02/01/2027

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
| `play_sting(stream, fade := 0.4)` | Đoạn nhạc ngắn lúc thắng, lúc chết: kêu đủ to ngay, chỉ bài cũ nhỏ dần |
| `play_ambient(stream, fade := 2.0)` | Đổi âm nền khu vực |
| `play_sfx_3d(stream, at, volume_db := 0.0)` | Âm một lần tại một điểm, lấy từ bể 16 player |
| `play_hit(surface, at)` | Âm trúng đòn theo chất liệu của Hurtbox |
| `play_ui(stream)` | Âm giao diện, vẫn kêu khi game tạm dừng |
| `play_alert(stream, at)` | Âm báo gameplay; hạ nhạc 4 dB trong 0,6 giây (mục 9) |
| `duck_music()` | Hạ nhạc như trên, cho âm báo phát từ node của nhân vật |
| `muffle(id, on, seconds := 0.0)` | Làm nghẹt nhạc và âm nền; nhiều yêu cầu chồng nhau không xóa nhau; có `seconds` thì tự thôi sau chừng đó giây thực |
| `current_music()` | Bài đang phát, `null` là không có |

Code: `autoload/audio_manager.gd`.

- Nhạc và âm nền mỗi loại có hai player để đan chéo hai bài. Tween chạy theo thời gian game: lúc đang chậm thì chuyển bài cũng chậm theo, chấp nhận được.
- Bể player của âm 3D quay vòng: cả 16 đang kêu thì âm cũ nhất bị cắt. Bể dừng theo game khi tạm dừng.
- Tiếng của chính nhân vật (vung kiếm, bước chân, tiếng gầm) vẫn phát từ node trong scene của nó. `AudioManager` dành cho thứ phải kêu tiếp khi node phát ra nó đã bị xóa, và cho nhạc.
- Âm lượng năm thanh trượt đang lấy số mặc định 80, 70, 80, 70, 70; từ S6 đọc trong `Settings`.

## 4. Âm 3D nghe từ đâu

Mặc định Godot nghe âm 3D tại camera. Camera đặt xa và cao nên âm của mọi thứ quanh nhân vật đều nhỏ như nhau. Vì vậy Player có một `AudioListener3D` làm con (S3):

`actors/player/player_listener.gd`: đứng ở chỗ nhân vật, cao 1 m, nhưng quay như camera, nên bên trái màn hình là loa trái.

- `AudioStreamPlayer3D`: `max_distance` 25 m; `unit_size` chỉnh bằng tai. Âm báo của boss đặt `unit_size` lớn để ở đâu trong đấu trường 12 m cũng nghe rõ.

## 5. Âm thanh gắn vào gameplay

| Loại | Cách phát |
|---|---|
| Vung đòn | Track Audio Playback trong AnimationPlayer của đòn, phát qua `AudioStreamPlayer3D` con của nhân vật ([kien-truc.md](kien-truc.md), mục 8) |
| Bước chân | `HumanModel` báo bằng signal `foot_planted` mỗi lần chân chạm đất (hai lần mỗi chu kỳ sải chân); Player nghe rồi phát âm. `GroundSound` dò mặt đất dưới chân rồi chọn tiếng: tên khối của GridMap, hoặc `GroundBody.surface_at()` với mặt đất dựng riêng ([kien-truc.md](kien-truc.md), mục 3). Quái cũng vậy; Hà Bá báo một tiếng mỗi 1,3 m trườn |
| Trúng đòn | `AudioManager.play_hit(hurtbox.surface, vị trí trúng)`; Hurtbox có `@export var surface: StringName = &"thit"`. `vfx/hit_impact.tscn` trong scene của mục tiêu gọi hàm này |
| Cầu lửa nổ, nhặt Tàn Niệm | `AudioManager.play_sfx_3d()`, vì node bị giải phóng sẽ cắt âm đang kêu. Địch chết, tên cắm vẫn phát từ chính node đó: xác nằm 2 giây rồi mới xóa, mũi tên dùng lại chứ không xóa, nên kịp kêu hết |
| Âm báo (mục 9) | `AudioManager.play_alert()` |
| Nhạc của cảnh truyện | `StoryReel.music`; hết cảnh hay bỏ qua thì `StoryPlayer` tắt (S12C) |
| Nhạc boss | `BossArena` gọi `play_music()` khi vào trận, `play_sting()` khi thắng; sang phase 2 thì mở dần lớp trống (`AudioStreamSynchronized`, lớp thứ hai). Người chơi chết thì `Level` gọi `play_sting()` với `mus_sting_chet` |
| Âm nền | Level gọi `play_ambient()` trong `_ready()`; khu không có âm nền thì tắt âm nền của chỗ trước (S12C); từ S11 nghe `EventBus.area_entered` |

Giá trị `surface`: `thit`, `kim_loai`, `go`, `da`, `nuoc`. Thủy tặc là `thit`; Lính Chấp Pháp mặc giáp là `kim_loai`; Hà Bá là `nuoc`.

## 6. Thời gian chậm và âm thanh

`Engine.time_scale` không đổi tốc độ phát âm thanh. Vì vậy hitstop và slow-mo không làm méo tiếng, và thanh trượt tốc độ game 70–100% cũng không làm nhạc chậm lại.

| Lúc | Âm thanh |
|---|---|
| Hitstop (0,05–0,10 giây) | Giữ nguyên. Tiếng va chạm kêu đủ trong lúc hình đứng lại chính là cảm giác "nặng" |
| Né Chuẩn (chậm 0,3 trong 0,5 giây thực) | `muffle(&"perfect_dodge", true, 0.5)`; tiếng chuông trên bus SFX vẫn rõ |
| Vòng chọn Pháp mở | `muffle(&"radial", true)`; đóng thì tắt |
| Menu tạm dừng | `muffle(&"pause", true)`; bể SFX tự dừng theo game |

Tham số cuối của `muffle()` đếm giây thực. Không dùng `AudioServer.playback_speed_scale`, vì nó đổi tốc độ toàn bộ âm thanh, kể cả nhạc.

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

`sfx_ne_chuan`, `sfx_phan_kich`, `sfx_pha_the`, `sfx_bao_do` phát từ node của nhân vật, kèm một lần gọi `duck_music()`. Đòn trắng của địch không có âm báo riêng; tiếng vung của chính đòn đó là đủ.

## 10. Danh sách SFX tới hết Giai đoạn 2 (S2-09)

Cột "Biến thể" là số file cần có. Lúc đầu dùng âm tạm: S3 tự tổng hợp (mục 13), sau này thay bằng bản thu thật. Cột trạng thái để trống, điền khi có file.

**Chiến đấu của người chơi (S3–S4)**

| ID | Âm | Sprint | Biến thể | Trạng thái |
|---|---|---|---|---|
| `sfx_kiem_vung` | Vung kiếm, đòn 1–2 | S3 | 3 | Tạm (25/12/2026) |
| `sfx_kiem_vung_nang` | Đòn 3, xả tụ lực | S3 | 2 | Tạm (25/12/2026) |
| `sfx_dai_dao_vung` | Vung đại đao, kể cả Bá Đao Trảm, Quyển Lãng Đao | S14 | 3 | Tạm (02/01/2027) |
| `sfx_con_vung` | Vung côn, kể cả Lạc Nham Côn, Bát Phương Côn: hai tiếng vù sát nhau | S14 | 3 | Tạm (02/01/2027) |
| `sfx_tu_luc`, `sfx_tu_luc_day` | Đang tụ lực (lặp); tiếng "ting" khi đầy | S3 | 1 + 1 | Tạm (25/12/2026) |
| `sfx_ne` | Lướt né: gió, vạt áo | S3 | 2 | Tạm (25/12/2026) |
| `sfx_buoc_chan_bun` | Bước chân trên bùn đất | S3 | 4 | Tạm (25/12/2026) |
| `sfx_buoc_chan_co`, `sfx_buoc_chan_go`, `sfx_buoc_chan_da` | Bước chân trên cỏ, cầu ván, đường đá (đề xuất 25/12/2026: góc đầm của S2-08 có ba mặt đường này) | S5 | 4 mỗi loại | Tạm (26/12/2026) |
| `sfx_buoc_chan_nuoc` | Lội nước ở đấu trường Hà Bá (đề xuất 26/12/2026) | S5 | 4 | Tạm (26/12/2026) |
| `sfx_nguoi_choi_trung` | Người chơi trúng đòn: va chạm và tiếng kêu | S3 | 3 | Tạm (25/12/2026) |
| `sfx_hit_thit`, `sfx_hit_kim_loai`, `sfx_hit_go`, `sfx_hit_da`, `sfx_hit_nuoc` | Trúng đòn theo chất liệu | S3 tạm, bản thu thật để sau | 2–3 mỗi loại | Tạm (25/12/2026) |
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
| `sfx_lau_lang_gam_gu`, `sfx_lau_lang_can`, `sfx_lau_lang_vo`, `sfx_lau_lang_chet` | Lau Lang: gầm gừ khi thấy người, cắn, vồ, chết | S14 | 2 + 1 + 1 + 2 | Tạm (02/01/2027) |
| `sfx_doc_thiem_keu`, `_phong`, `_phun`, `_luoi`, `_nhay`, `_no`, `_chet`; `sfx_noc_doc_no` | Độc Thiềm: kêu, phồng họng, phun, quất lưỡi, nhảy, nổ độc, chết; nọc vỡ | S14 | `_keu` 2, `_nhay` 3, còn lại 1 | Tạm (02/01/2027) |
| `sfx_thuy_mang_khe`, `_truon`, `_mo`, `_quat`, `_phun`, `_chet`; `sfx_han_thuy_no` | Thủy Mãng: khè, trườn, mổ, quất đuôi, phun, chết; hàn thủy vỡ | S14 | `_khe` 2, còn lại 1 | Tạm (02/01/2027) |
| `sfx_thuy_quy_ren`, `_thet`, `_cao`, `_nhao`, `_sao`, `_chet` | Thủy quỷ: rên, thét khi thấy người, cào, nhào, tiếng sáo, chết | S14 | `_ren`, `_cao` 2, còn lại 1 | Tạm (02/01/2027) |
| `sfx_dich_chet` | Địch ngã xuống bùn, nước | S4 | 2 | Tạm (26/12/2026) |
| `sfx_ha_ba_gam` | Hà Bá gầm: mở trận và đổi phase (S5-09) | S5 | 2 | Tạm (26/12/2026) |
| `sfx_ha_ba_dap` | Vồ, quật, trồi lên, đập xuống nước | S5 | 2 | Tạm (26/12/2026) |
| `sfx_ha_ba_phun` | Phun nước | S5 | 1 | Tạm (26/12/2026) |
| `sfx_ha_ba_song` | Sóng lan | S5 | 1 | Tạm (26/12/2026) |
| `sfx_ha_ba_xoay` | Xoáy nước (lặp) | S5 | 1 | Tạm (26/12/2026) |
| `sfx_ha_ba_chet` | Hà Bá chết | S5 | 1 | Tạm (26/12/2026) |
| `sfx_cua_suong` | Cửa sương đóng lại sau lưng | S5 | 1 | Tạm (26/12/2026) |

**Tiến trình và vật thể (S5–S11)**

| ID | Âm | Sprint | Biến thể | Trạng thái |
|---|---|---|---|---|
| `sfx_ho_lo_uong`, `sfx_ho_lo_can` | Uống hồ lô; hồ lô đã hết | S5 | 1 mỗi loại | Tạm (26/12/2026) |
| `sfx_linh_dai` | Thắp, nghỉ ở Linh Đài | S5 | 1 | Tạm (26/12/2026) |
| `sfx_tan_niem_nhat` | Nhặt lại Tàn Niệm | S5 | 1 | Tạm (26/12/2026) |
| `sfx_linh_thach` | Nhận Linh Thạch | S5 | 1 | Tạm (26/12/2026) |
| `sfx_thap_sao`, `sfx_dot_pha` | Thắp sao trên Tinh Đồ; đột phá cảnh giới | S8 | 1 mỗi loại | Tạm (27/12/2026) |
| `sfx_doi_vu_khi`, `sfx_dung_mon` | Đổi vũ khí; dùng đan, pháp bảo | S9 | 1 mỗi loại | Tạm (27/12/2026) |
| `sfx_niem_chu`, `sfx_set` | Niệm chú không bắn gì (Kim Quang Hộ Thể, Hồi Xuân Ấn, Ẩn Thân Phù); sét của Chưởng Tâm Lôi | S9 | 1 mỗi loại | Tạm (27/12/2026) |
| `sfx_nhat_thiem` | Bí Kỹ Nhất Thiểm (Bí Kỹ khác dùng tạm âm này) | S5, làm sớm từ S9 | 1 | Tạm (26/12/2026) |
| `sfx_hoa_phu_ban`, `sfx_hoa_phu_no` | Thi triển Hỏa Phù; cầu lửa nổ (Pháp khác dùng tạm) | S5, làm sớm từ S9 | 1 mỗi loại | Tạm (26/12/2026) |
| `sfx_ren`, `sfx_cuong_hoa` | Búa rèn; cường hóa thành công | S10 | 2 + 1 | Tạm (27/12/2026) |
| `sfx_luyen_dan` | Luyện đan | S10 | 1 | Tạm (27/12/2026) |
| `sfx_nhat_do`, `sfx_thu_thap` | Nhặt vật phẩm; hái ở điểm thu thập | S10 | 1 mỗi loại | Tạm (27/12/2026) |
| `sfx_truyen_tong` | Truyền tống giữa hai Linh Đài | S11 | 1 | Tạm (28/12/2026) |
| `sfx_mo_ruong`, `sfx_mo_cua`, `sfx_keo_co` | Mở rương; mở cửa lối tắt; dựng cờ | S11 | 1 mỗi loại | Tạm (28/12/2026) |
| `sfx_do_don`, `sfx_kiem_khi` | Nghịch Triều Kiếm đỡ được đòn; luồng kiếm khí của Xuất Phong | S12B | 1 mỗi loại | Tạm (01/01/2027) |
| `sfx_dat_nut` | Liệt Địa Trảm, Lạc Nham Côn | S12B | 1 | Tạm (01/01/2027) |
| `sfx_ngu_kiem`, `sfx_don_tho` | Gọi kiếm và từng thanh kiếm lao đi; Độn Thổ, chôn Phục Địa Phù | S12B | 1 mỗi loại | Tạm (01/01/2027) |
| `sfx_pha_giap`, `sfx_trung_doc`, `sfx_han_bang`, `sfx_thieu_dot`, `sfx_chan_dong`, `sfx_chay_mau` | Sáu hiệu ứng trạng thái phát tác: sắt nứt, bọt sủi, băng răng rắc, lửa bùng, đất rung, nhát rạch. Cột `sound` của tab `statuses` | S13 | 1 mỗi loại | Tạm (02/01/2027) |

**Giao diện (S6–S12)**

| ID | Âm | Sprint | Trạng thái |
|---|---|---|---|
| `ui_di_chuyen`, `ui_chon`, `ui_tro_lai`, `ui_khong_duoc` | Di chuyển con trỏ; xác nhận; quay lại; thao tác không hợp lệ | S6 | Tạm (26/12/2026) |
| `ui_mo_menu`, `ui_dong_menu` | Mở, đóng menu | S6 | Tạm (26/12/2026) |
| `ui_trang_bi`, `ui_vong_chon` | Đổi trang bị; mở vòng chọn (trỏ sang ô khác dùng `ui_di_chuyen`) | S9 | Tạm (27/12/2026) |
| `ui_mua_ban` | Mua, bán | S10 | Tạm (27/12/2026) |
| `ui_nhiem_vu_moi`, `ui_nhiem_vu_xong` | Nhiệm vụ mới, cập nhật; hoàn thành | S11 | Tạm (28/12/2026) |
| `ui_doc_sach` | Đọc sách công pháp | S12B | Tạm (01/01/2027) |
| `ui_chu_thoai` | Chữ hội thoại hiện ra, cứ vài chữ một tiếng | S11 | Tạm (28/12/2026) |

## 11. Âm nền và nhạc tới hết Giai đoạn 2

Nhạc trong Giai đoạn 2 là **nhạc tạm** (miễn phí, giấy phép CC0 hoặc CC BY, hoặc tự làm). Các dòng của S5 đã có bản tạm (26/12/2026), tổng hợp bằng `tools/audio/build_music.gd` (mục 13). Nhạc thật cho Demo, gồm năm bài cần có, giá thuê và mua, thư hỏi giá: [nhac-demo.md](nhac-demo.md) (S13-09); moodboard ở mục 12.

| ID | Dùng ở | Sprint | Ghi chú |
|---|---|---|---|
| `amb_dam_sang` | Bản đồ thử đầm lầy; Phù Quan Trạch (S12C). Trảm Tiên Đài chưa có âm nền (S15-08) | S5 | Nước vỗ, gió qua lau, chim; lặp liền mạch |
| `amb_linh_dai` | Quanh Linh Đài (âm 3D) | S5 | Ngân nhẹ, chuông gió |
| `amb_dau_truong_nuoc` | Đấu trường Hà Bá trước khi vào trận | S5 | Nước sâu, tiếng ục ục |
| `mus_boss_ha_ba` | Trận Hà Bá; dùng tạm cho Đao Phủ Thiên Lao (S12C), bài riêng ở S15 | S5 | Hai lớp cùng nhịp 108, dài 16 ô nhịp: dây gảy (`mus_boss_ha_ba.ogg`) và trống (`mus_boss_ha_ba_trong.ogg`), gộp trong `mus_boss_ha_ba.tres`. Phase 1 lớp trống tắt, phase 2 vào dần trong 2,5 giây |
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
- Nhạc boss nhiều phase: Godot 4.3+ có `AudioStreamSynchronized` (phát nhiều lớp cùng nhịp, chỉnh âm lượng từng lớp) và `AudioStreamInteractive` (chuyển đoạn theo nhịp). S5 dùng `AudioStreamSynchronized`, chạy ổn; `BossArena` giữ một bản riêng (`duplicate()`) để đổi âm lượng lớp không ghi vào file nhạc.
- **Không** đưa nhạc có bản quyền vào bất kỳ bản build nào, kể cả bản thử: video playtest hay devlog đăng lên mạng có thể bị đánh dấu bản quyền.

## 13. Nguồn âm thanh và giấy phép

| Nguồn | Giấy phép | Lưu ý |
|---|---|---|
| Kenney (kenney.nl), các gói Audio | CC0 | Dùng tự do, không cần ghi công; vẫn ghi vào CREDITS cho rõ nguồn |
| Freesound (freesound.org) | Mỗi âm một giấy phép | Lọc CC0. CC BY dùng được nhưng phải ghi công. **Tránh CC BY-NC** nếu có khả năng bán game ([quyet-dinh.md](quyet-dinh.md)) |
| Sonniss GDC Game Audio Bundle | Miễn phí bản quyền, dùng được cho thương mại | Đọc file giấy phép đi kèm; không phân phối lại file gốc |
| OpenGameArt (opengameart.org) | Mỗi file một giấy phép | Kiểm tra từng file |
| Tự thu (foley) | Của mình | Vung cành tre, giũ vải, nước trong chậu, gõ kim loại |
| Tự tổng hợp | Của mình | `tools/audio/build_sfx.gd` (SFX), `build_music.gd` (nhạc, âm nền): ồn lọc dải, dao động tắt dần, dây gảy, trống. Đủ để thử nhịp, chưa đủ "nặng" cho bản cuối |

- **Dựng lại âm tổng hợp**, từ thư mục gốc dự án, ba lệnh theo thứ tự:

```text
<godot> --headless --path . --script tools/audio/build_sfx.gd -- wav
<godot> --headless --path . --import
<godot> --headless --path . --script tools/audio/build_sfx.gd -- gom
```

  Bước `wav` ghi đè mọi file `.wav` có trong `_write_all()`: đã thay âm nào bằng bản thu thật thì xóa dòng của nó ở đó trước. Bước `gom` tạo các file `AudioStreamRandomizer` và `default_bus_layout.tres`, file nào đã đủ thì giữ nguyên; muốn dựng lại một file thì xóa nó trước.
- **Dựng lại nhạc, âm nền** (cần `ffmpeg` trong PATH để nén OGG): `<godot> --headless --path . --script tools/audio/build_music.gd -- mus_boss_ha_ba`, bỏ tên thì dựng hết, rồi `--import`. Bản mới thêm phải đặt `loop=true` trong file `.import` của nó rồi nhập lại, trừ hai đoạn `mus_sting_*`.
- Thêm file nào là ghi ngay vào [CREDITS.md](../CREDITS.md): tên file, tác giả, link, giấy phép, ngày thêm.
- Lưu bản sao giấy phép trong `audio/licenses/` (file `.txt`, Godot không nhập).

**Ba tiếng vung phải phân biệt được khi nhắm mắt** (S14-08). Đo trên file `.wav`, chưa thay cho tai nghe:

| | Kiếm | Kiếm, đòn nặng | Côn | Đại đao |
|---|---|---|---|---|
| Trọng tâm phổ (kHz) | 5,0 | 2,8 | 2,0 | 1,5 |
| Dài (giây) | 0,13 | 0,22 | 0,24 | 0,30 |
| Nhịp | Một tiếng gọn | Một tiếng | Hai tiếng vù | Một tiếng trầm, kéo dài |

Ngục Tốt và Đao Phủ vẫn dùng tiếng vung cũ.

## 14. Kiểm tra âm thanh

- [ ] Đánh một con quái 20 lần liên tục: không nghe ra lặp.
- [ ] 5 kẻ địch cùng đánh nhau: không rè, không mất âm báo.
- [ ] Lúc nhạc boss to nhất vẫn nghe rõ `sfx_bao_do`.
- [ ] Kéo từng thanh âm lượng về 0: đúng bus đó im.
- [ ] Mở menu tạm dừng: SFX dừng, âm UI vẫn kêu, nhạc nghẹt lại.
- [ ] Không có âm nào trễ so với hình (cắt khoảng lặng đầu file).
- [ ] Nghe thử bằng cả loa laptop và tai nghe.
