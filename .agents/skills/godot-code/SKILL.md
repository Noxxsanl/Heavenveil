---
name: godot-code
description: "Quy ước viết code và scene Godot 4.8 của dự án này, và cách tra API đúng phiên bản. Dùng mỗi khi tạo hoặc sửa file .gd, .tscn, .tres, .gdshader hay project.godot, kể cả sửa nhỏ."
---

# Viết code và scene Godot

`<godot>` là đường dẫn ghi trong `.agents/AGENTS.md`, phần Lệnh.

## Đọc trước khi viết

Lấy đúng mục bằng lệnh `doc` của `context.gd` (`.agents/AGENTS.md`, phần Đọc ít mà đủ), ví dụ `doc kien-truc 6-8`; không mở cả file. Đã đọc trong cuộc trò chuyện này thì không đọc lại.

Cần biết một lớp có hàm, signal nào: `code <đường dẫn>`, ví dụ `code components`. Chỉ mở file khi sẽ sửa nó, hoặc phải biết bên trong nó làm gì.

| Đụng tới | Đọc |
|---|---|
| Mọi file `.gd` | `docs/quy-uoc.md`, mục 1–2 (có mẫu một component đúng quy ước) |
| Scene, tạo hoặc chuyển file | `docs/quy-uoc.md`, mục 3; `docs/kien-truc.md`, mục 2–3 |
| Autoload, signal `EventBus` | `docs/kien-truc.md`, mục 4–5 |
| Component | `docs/kien-truc.md`, mục 6 |
| Trạng thái của người chơi, quái, boss | `docs/kien-truc.md`, mục 7 |
| Đòn đánh, hitbox, animation 3 hướng | `docs/kien-truc.md`, mục 8; `docs/dac-ta/chien-dau.md` |
| Chậm hoặc dừng thời gian | `docs/kien-truc.md`, mục 9 |
| Resource dữ liệu, chỉ số, modifier | `docs/kien-truc.md`, mục 10–11; `docs/du-lieu.md`, mục 3–7 |
| Physics layer, Input Map | `docs/kien-truc.md`, mục 12–13 |
| Lưu game | `docs/dac-ta/luu-game-va-cai-dat.md`, mục 2–6 |
| UI | `docs/kien-truc.md`, mục 15; `docs/phong-cach-art.md`, mục 7 |
| Sprite, khối, nhập ảnh | `docs/phong-cach-art.md`, mục 1, 3–5, 9; `docs/SETUP.md`, mục 10.5 |
| Âm thanh | `docs/am-thanh.md`, mục 2–7 |

## Tra API của bản 4.8

Chưa có thư mục `.godot/api` thì tạo bản tra cứu một lần (khoảng 4 MB, vài giây). Nó nằm trong `.godot/` nên git và Godot đều bỏ qua. Phải tạo thư mục trước, nếu không Godot báo lỗi:

```text
mkdir .godot/api
<godot> --headless --doctool .godot/api
```

- Lớp lõi: `.godot/api/doc/classes/<Lớp>.xml`. Lớp của module: `.godot/api/modules/<module>/doc_classes/`, ví dụ `GridMap`, `@GDScript`.
- File có tên hàm, tham số, kiểu, giá trị mặc định và enum, không có lời mô tả. Không thấy ở lớp này thì xem lớp cha, ghi ở `inherits` trên dòng 2.
- Cần mô tả hoặc ví dụ: `https://docs.godotengine.org/en/4.8/classes/class_<tên lớp viết thường>.html`.

## Sửa `.tscn`, `.tres`, `project.godot` ngoài editor

- Scene nhỏ viết tay được. Dòng đầu là `[gd_scene format=3]`; bản 4.8 không ghi `load_steps` nữa. `uid` và `unique_id` do Godot sinh: giữ nguyên cái đang có, không tự đặt cái mới.
- Thứ nhiều dữ liệu (GridMap, MeshLibrary, SpriteFrames, AnimationPlayer): viết script tạm `extends SceneTree` dựng bằng API, lưu bằng `ResourceSaver.save()`, chạy bằng `<godot> --headless --path . --script <file>`. Node con phải có `owner` là node gốc thì mới được lưu. Đặt script tạm ngoài dự án và xóa khi xong.
- `collision_layer`, `collision_mask` là bitmask: `world` 1, `player` 2, `enemy` 4, `player_hitbox` 8, `enemy_hitbox` 16, `player_hurtbox` 32, `enemy_hurtbox` 64, `interactable` 128. Cặp layer và mask nào đi với nhau: `docs/kien-truc.md`, mục 12.
- Chuyển hoặc đổi tên file: nhờ người dùng làm trong FileSystem dock của Godot để các tham chiếu được sửa theo. Buộc phải làm ngoài thì chuyển cả `.uid`, `.import` và sửa mọi đường dẫn `res://` trỏ tới.

## Viết xong

1. Chạy skill `check-project`, kèm scene vừa đụng tới.
2. Code khác đặc tả thì báo người dùng và đề xuất sửa đặc tả cùng lúc.
