# Thiên Mạc (天幕) — Heavenveil

Action RPG 2.5D pixel kiểu HD-2D về tu tiên cổ trang, với cách build nhân vật tự do kiểu Elden Ring. Làm bằng Godot 4 và GDScript.

![Góc đầm lau sậy ở cổng M0](docs/anh/ra-chat-m0.png)

**Trạng thái:** Đã qua cổng M0 (25/12/2026), phiên bản `0.2.0`. S3 đến S14 đã code xong, đang chờ bạn và người ngoài chơi thử cho cổng M1, M2 (bằng bản sau S12C). Mở game là tới màn hình chính, chọn:

- **Chơi mới:** chọn một trong ba ô lưu, xem phim mở đầu, tạo nhân vật (xuất thân, tín vật, bộ màu, tên, độ khó), thoát Trảm Tiên Đài, gặp Đao Phủ, thắp ngôi sao đầu tiên ở Phù Quan Trạch, rồi lên đò sang khu Gò Hoang (bản đồ thử). Ở đó có:
  - ba nhiệm vụ mẫu, hội thoại có lựa chọn đổi Đạo Tâm, rương, lối tắt, truyền tống giữa các Linh Đài;
  - Linh Đài để thắp sao lên cấp; túi đồ, giáp, hai vũ khí, kiểu né theo tải trọng, vòng chọn 8 ô;
  - Lò Rèn, Đan Phòng, sạp hàng; quái rơi nguyên liệu, hái thuốc, đào mỏ;
  - biển chỉ đường sang trận Hà Bá.
- **Khối xám Hồi 1:** sáu khu của Demo, đúng cỡ nhưng chưa có hình và lời thoại; vào từ biển cạnh bến đò ở Phù Quan Trạch, chỉ có trong bản debug ([docs/dac-ta/khu-hoi-1.md](docs/dac-ta/khu-hoi-1.md)).
- **Tiếp tục, Tải:** game tự lưu khi nghỉ, sang khu, chết, xong nhiệm vụ và khi rời game; không có nút lưu tay.
- **Thí Luyện, Đánh Hà Bá:** hai bài của cổng M1, dùng nhân vật mặc định, không lưu. Từ S14, Thí Luyện gặp đủ sáu loài và sáu tinh anh của Hồi 1.

Tiếp theo: 3–5 người chơi thử theo [docs/playtest.md](docs/playtest.md), chỉnh số theo kết quả, quyết định cổng M1 và M2, rồi mới làm S15.

## Bắt đầu

1. Cài công cụ theo [docs/SETUP.md](docs/SETUP.md): Git, Git LFS, Godot 4 bản Standard đúng phiên bản ghi ở mục 15.
2. Clone repo, rồi chạy `git lfs pull` để tải ảnh và âm thanh.
3. Mở Godot → Import → chọn `project.godot`.

## Tài liệu

- Mục lục và thứ tự đọc: [docs/README.md](docs/README.md)
- Tài liệu thiết kế: [docs/thiet-ke.md](docs/thiet-ke.md)
- Kế hoạch sprint: [S1–S12](docs/sprint-gd0-gd2.md), [S12A–S49](docs/sprint-gd3-gd4.md)
- Quy ước code, Git, nhịp sprint: [docs/quy-uoc.md](docs/quy-uoc.md)

## Cấu trúc thư mục

```text
addons/  autoload/  data/  dialogue/  actors/  camera/  components/  combat/  objects/
levels/  ui/  vfx/  shaders/  audio/  art/  tools/  tests/  docs/
```

Ý nghĩa từng thư mục: [docs/kien-truc.md](docs/kien-truc.md), mục 2.

## Physics layer (S1-04)

1 `world` · 2 `player` · 3 `enemy` · 4 `player_hitbox` · 5 `enemy_hitbox` · 6 `player_hurtbox` · 7 `enemy_hurtbox` · 8 `interactable`

Ma trận va chạm (layer nào phát hiện layer nào): [docs/kien-truc.md](docs/kien-truc.md), mục 12. Sửa ở đó trước, rồi sửa dòng trên.

## Làm việc với repo

- `main` luôn chạy được. Làm trên nhánh `feat/s3-04-combo`, `fix/…`; commit dạng `S3-04 Cửa sổ combo`.
- Không commit `.godot/`, bản build, mật khẩu hay token, thiết lập cá nhân.
- Chi tiết: [docs/quy-uoc.md](docs/quy-uoc.md), mục 4.

## Thay đổi, ghi công, giấy phép

- Lịch sử phiên bản: [CHANGELOG.md](CHANGELOG.md)
- Asset và phần mềm của bên thứ ba: [CREDITS.md](CREDITS.md)
- Giấy phép của dự án chưa chọn: mọi quyền được bảo lưu. Asset của bên thứ ba theo giấy phép riêng ghi trong CREDITS.
