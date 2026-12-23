# Sổ quyết định

> **Mục đích:** ghi một chỗ mọi quyết định kỹ thuật và thiết kế đã chốt hoặc đang đề xuất, kèm lý do; danh sách câu hỏi cần chốt và hạn chốt.
> **Dùng khi:** trước khi đổi một cách làm đã có; khi đặc tả có chỗ ghi "(đề xuất)"; đầu mỗi sprint, xem câu hỏi nào sắp tới hạn.
> **Cập nhật:** 23/12/2026

**Trạng thái**

- **Theo thiết kế:** có sẵn trong [thiet-ke.md](thiet-ke.md) hoặc [sprint-gd0-gd2.md](sprint-gd0-gd2.md).
- **Đề xuất (ngày):** viết thêm khi soạn bộ tài liệu này; chờ bạn duyệt. Không phản đối thì coi như chốt ở review cuối S1 (27/12/2026).
- **Đã chốt (ngày)** hoặc **Bỏ (ngày):** sửa trạng thái và ghi ngày khi quyết.

## 1. Quyết định

| ID | Quyết định | Lý do | Trạng thái | Chi tiết |
|---|---|---|---|---|
| QĐ-001 | Godot 4 bản Standard, GDScript có kiểu tĩnh; không dùng bản .NET | Một người làm, GDScript nhanh nhất để thử; kiểu tĩnh bắt lỗi sớm và chạy nhanh hơn | Theo thiết kế | [SETUP.md](SETUP.md), mục 5 |
| QĐ-002 | Cả dự án và CI dùng **một** phiên bản Godot; chỉ nâng cấp giữa hai giai đoạn, trên nhánh riêng | Mở dự án bằng bản khác sẽ chuyển đổi file, khó quay lại | Đề xuất (16/12/2026) | [SETUP.md](SETUP.md), mục 5 |
| QĐ-003 | Git + Git LFS; repo GitHub để private; commit `*.import`, `*.uid`, `export_presets.cfg`, `addons/` | Godot cần các file này để nhập asset đúng và để CI xuất build | Theo thiết kế (Git, LFS); đề xuất (private, danh sách commit) | [SETUP.md](SETUP.md), mục 10.3; [quy-uoc.md](quy-uoc.md), mục 4 |
| QĐ-004 | Forward+; khối bằng GridMap, nhân vật bằng `AnimatedSprite3D` billboard trục Y, alpha cut, filter Nearest, 32 px = 1 m | Cách làm HD-2D của tài liệu thiết kế | Theo thiết kế | [phong-cach-art.md](phong-cach-art.md) |
| QĐ-005 | Tài liệu nằm trong `docs/` có `.gdignore`; tên file không dấu | Godot không nhập tài liệu, không đưa vào bản build; đường dẫn không dấu tránh lỗi công cụ | Đề xuất (16/12/2026) | [README.md](README.md) |
| QĐ-006 | Cơ chế chung đặt tên tiếng Anh; khái niệm riêng của thế giới game dùng tiếng Việt không dấu | Code dễ đọc mà không mất chất riêng | Đề xuất (17/12/2026) | [thuat-ngu.md](thuat-ngu.md), mục 1 |
| QĐ-007 | Dữ liệu: Google Sheets → CSV trong `data/csv/` (có `.gdignore`) → EditorScript nhập → `.tres` và `data/index.tres` | Tài liệu thiết kế chọn bảng tính → CSV → Resource; `.gdignore` để Godot không nhập CSV thành bản dịch; index cần vì bản build đổi tên `.tres` | Theo thiết kế; đề xuất phần chi tiết | [du-lieu.md](du-lieu.md), mục 1; [kien-truc.md](kien-truc.md), mục 10 |
| QĐ-008 | Autoload `TimeScale` là nơi duy nhất đổi `Engine.time_scale`; thay cho `hit_stop.gd` trong ghi chú S3 | Hitstop, Né Chuẩn và vòng chọn chồng nhau sẽ xóa hiệu ứng của nhau | Đề xuất (17/12/2026) | [kien-truc.md](kien-truc.md), mục 9 |
| QĐ-009 | Thời gian gameplay đo bằng thời gian game; thông số đòn tính bằng khung 60 FPS (cột `_f`); AnimationPlayer chỉ khóa `frame`, 3 hướng cùng số frame | Hitstop không "ăn" mất bộ đệm phím, khung bất tử; một AnimationPlayer dùng cho cả 3 hướng | Đề xuất (17/12/2026) | [kien-truc.md](kien-truc.md), mục 8–9; [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 4 |
| QĐ-010 | Thư mục dữ liệu người dùng riêng: Use Custom User Dir, tên `Heavenveil` (Windows: `%APPDATA%\Heavenveil\`) | Đường dẫn ngắn, không dấu. Đổi từ `TheThienHanhDao` khi chốt tên game (QĐ-015), lúc chưa có save của người chơi; từ đây không đổi nữa, kể cả khi đổi tên hiển thị | Đề xuất (17/12/2026); đổi tên thư mục 23/12/2026 | [SETUP.md](SETUP.md), mục 10.5 |
| QĐ-011 | Save JSON có `save_version`; ghi qua file tạm rồi đổi tên, giữ `.bak`; hàm chuyển đổi phiên bản không bao giờ xóa | Thiết kế yêu cầu `save_version`; ghi an toàn để mất điện không hỏng save | Theo thiết kế; đề xuất phần chi tiết | [dac-ta/luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 4–6 |
| QĐ-012 | File thoại đổi trạng thái qua hàm của `GameState` (`do GameState.change_dao_tam(10)`), không gán thẳng biến | Hàm tự kẹp giới hạn và phát signal cho nhiệm vụ, HUD; thay cho ví dụ `dao_tam += 10` trong ghi chú S11 | Đề xuất (17/12/2026) | [dac-ta/nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 6 |
| QĐ-013 | Phím debug F1–F10 và console chỉ có trong bản debug; F8 báo lỗi có trong mọi bản tới hết Demo | Người chơi thử tự báo lỗi được (S6-01) | Đề xuất (17/12/2026) | [kiem-thu.md](kiem-thu.md), mục 4 |
| QĐ-014 | Phiên bản dạng `0.<giai đoạn>.<n>`, mỗi bản một tag `v…` | Nhìn số là biết bản thuộc giai đoạn nào | Đề xuất (17/12/2026) | [kiem-thu.md](kiem-thu.md), mục 9 |
| QĐ-015 | Tên game: **Thiên Mạc** (天幕, "màn trời"), tên tiếng Anh **Heavenveil**. Mã không dấu `Heavenveil` dùng cho thư mục dữ liệu người dùng, tên file build, repo và thư mục dự án; thay tên tạm Thế Thiên Hành Đạo / `TheThienHanhDao` | Bạn chốt. Tên khớp với Thiên Mạc, màn trời bọc Huyền Châu trong cốt truyện ([thiet-ke.md](thiet-ke.md), mục "Thế giới & cốt truyện") | Đã chốt (23/12/2026) | CQ-06; [SETUP.md](SETUP.md), mục 10.5 |

### Chỗ trong kế hoạch sprint đã được thay

| Ở đâu | Ghi chú cũ | Thay bằng |
|---|---|---|
| S3, ghi chú kỹ thuật | `hit_stop.gd` tự gán `Engine.time_scale` | `TimeScale.request(&"hitstop", 0.05, 0.06)` (QĐ-008) |
| S11, ghi chú kỹ thuật | `do GameState.dao_tam += 10` | `do GameState.change_dao_tam(10)` (QĐ-012) |

Kế hoạch sprint giữ nguyên văn để đối chiếu; khi làm, theo cột "Thay bằng".

## 2. Câu hỏi cần chốt

| ID | Câu hỏi | Lựa chọn | Đề xuất | Hạn chốt |
|---|---|---|---|---|
| CQ-01 | Lịch nghỉ Tết 2027 (mục 3) | A, B, C ở mục 3 | A | Trước 25/01/2027 (đầu S4) |
| CQ-02 | Camera: orthographic hay perspective; size hoặc FOV; góc nghiêng | So sánh bằng phím F7 trong cảnh thử | Chọn ở S2 khi đã có ảnh "ra chất" | S2-10, 10/01/2027 |
| CQ-03 | Font pixel tiếng Việt | Thử bằng chuỗi trong ghi chú S2 | Ưu tiên giấy phép SIL OFL; ghi vào [CREDITS.md](../CREDITS.md) | S2-05 |
| CQ-04 | Aseprite hay Pixelorama | Xem bảng ở [SETUP.md](SETUP.md), mục 8 | Aseprite nếu ngân sách cho phép (nhập sprite tự động bằng Aseprite Wizard) | Trước S1-08 (sprite đầu tiên) |
| CQ-05 | Board Kanban: Trello hay GitHub Projects | | GitHub Projects: cùng chỗ với repo, thẻ lỗi là Issue, commit đóng được Issue | S1-10 |
| CQ-06 | Tên chính thức của game | | **Đã chốt (23/12/2026):** Thiên Mạc / Heavenveil (QĐ-015). Vẫn kiểm tra trùng tên trên Steam và nhãn hiệu trước khi làm trang Steam | Đã chốt |
| CQ-07 | Bán thương mại hay làm portfolio, miễn phí | | Cứ giả định **có thể bán**: không dùng asset giấy phép phi thương mại (CC BY-NC) ngay từ đầu, tránh phải thay sau | Trước khi đưa asset ngoài đầu tiên vào dự án (S1–S2) |
| CQ-08 | Giấy phép của repo | Giữ mọi quyền (mặc định khi không ghi giấy phép), hoặc mở mã nguồn một phần | Giữ mọi quyền khi repo còn private | Khi định công khai repo |

## 3. Lịch nghỉ Tết 2027 (CQ-01)

**Vấn đề:** kế hoạch nghỉ 01–07/02/2027, nằm trong S4 (25/01–14/02). Theo lịch âm, mùng 1 Tết Đinh Mùi rơi vào **thứ Bảy 06/02/2027**, nên đợt nghỉ kết thúc vào mùng 2 Tết và tuần 08–14/02 (mùng 3 tới mùng 9) vẫn tính là tuần làm việc. Kiểm tra lại bằng lịch âm trước khi quyết.

| Phương án | Cách làm | Cột mốc mới | Được | Mất |
|---|---|---|---|---|
| **A (đề xuất)** | Nghỉ 01–14/02; S4 kéo tới 21/02; S5–S12 lùi 1 tuần | M1: 21/03/2027; M2: 13/06/2027 | Nghỉ trọn Tết, không phải đuổi giờ | Mọi mốc sau lùi 1 tuần |
| B | Giữ nghỉ 01–07/02, tuần 08–14/02 làm nhẹ (khoảng 5 giờ); bù giờ thiếu bằng cách cắt việc theo bảng "Khi bị trễ" | Giữ nguyên: M1 14/03, M2 06/06 | Giữ lịch | S4 thiếu khoảng 10 giờ; dễ trễ cổng M1 |
| C | Dời đợt nghỉ sang 04–14/02, giữ tổng thời gian S4 | Giữ nguyên | Nghỉ đúng Tết | S4 chỉ còn khoảng 1,5 tuần làm việc, thiếu giờ như B |

Lịch theo phương án A:

| Sprint | Thời gian |
|---|---|
| S4 | 25/01 – 21/02/2027 (nghỉ Tết 01/02 – 14/02) |
| S5 | 22/02 – 07/03/2027 |
| S6 | 08/03 – 21/03/2027 · cổng M1 |
| S7 | 22/03 – 04/04/2027 |
| S8 | 05/04 – 18/04/2027 |
| S9 | 19/04 – 02/05/2027 |
| S10 | 03/05 – 16/05/2027 |
| S11 | 17/05 – 30/05/2027 |
| S12 | 31/05 – 13/06/2027 · cổng M2 |

Chọn A thì sửa ngày trong [sprint-gd0-gd2.md](sprint-gd0-gd2.md) mục 1, ghi lại ở đây, và sửa ngày các đợt chơi thử trong [playtest.md](playtest.md), mục 1.

## 4. Đề xuất trong các đặc tả chờ duyệt

Mỗi dòng là một chỗ đặc tả đã chọn sẵn phương án để làm được ngay. Đổi ý thì sửa đặc tả và ghi ở đây.

| Đặc tả | Đề xuất | Phương án còn lại |
|---|---|---|
| [chien-dau.md](dac-ta/chien-dau.md), mục 5, 16 | Né khi không nghiêng cần: lùi ra sau, quãng ngắn hơn 30% | Né về hướng đang nhìn |
| [chien-dau.md](dac-ta/chien-dau.md), mục 16 | Dùng chuột: đòn đánh theo con trỏ | Theo hướng di chuyển |
| [chien-dau.md](dac-ta/chien-dau.md), mục 16 | Người chơi chưa có thanh Thế riêng ở Giai đoạn 1 | Có ngay |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 9 | Quái hồi đầy máu khi quay về chỗ cũ | Giữ máu đã mất |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 9 | Chết trong trận boss: Tàn Niệm đặt trước cửa sương | Đúng chỗ chết |
| [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 1 | Mọi xuất thân bắt đầu với áo tử tù (Phòng ngự 6) | Mỗi xuất thân một bộ giáp |
| [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 7, 10 | Thiên Phú: 3 cái cố định cho mỗi cảnh giới | Bốc ngẫu nhiên từ nhóm lớn hơn |
| [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 10 | Tẩy Tủy Đan không giới hạn số lần dùng; hồi sinh ở Linh Đài nghỉ gần nhất | Có giới hạn; Linh Đài gần chỗ chết |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 3 | Nhân vật mới đều né "nhanh" (tải dưới 30%): phải đánh thử lại Hà Bá ở S9 khi có giáp nặng | — |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 5, 15 | Bí Kỹ học một lần, lắp được cho mọi vũ khí; Phú Linh đổi toàn bộ sát thương sang một hệ | Mỗi bản một vũ khí; chia đôi sát thương |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 8, 15 | Dược dẫn chỉ tác dụng ở lượt uống đầu sau khi nghỉ | Mọi lượt |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 10, 15 | Đồ rơi chạm là nhặt; bảng rơi có cột `group`, mỗi nhóm rơi tối đa một món | Bấm Tương tác để nhặt |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 9 | Truyền tống chỉ từ Linh Đài, đến nơi tính như đã nghỉ | Không tính là nghỉ |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 13 | Không bỏ được nhiệm vụ chủ tuyến; HUD theo dõi một nhiệm vụ | Theo dõi nhiều nhiệm vụ |
| [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 1, 11 | Mỗi ô lưu một nhân vật, chỉ tự lưu; độ khó theo ô lưu | Lưu tay nhiều bản; độ khó chung |
| [du-lieu.md](du-lieu.md), mục 5 và 7 | Mọi con số không có trong tài liệu thiết kế là bản v0, chỉnh qua playtest | — |

## 5. Thêm một quyết định

Thêm một dòng vào bảng mục 1 (số tiếp theo), hoặc chuyển một câu hỏi từ mục 2 lên mục 1 khi đã chốt. Quyết định cần giải thích dài thì thêm mục con ngay dưới bảng:

```markdown
### QĐ-0xx · Tên ngắn
- **Trạng thái:** Đã chốt (dd/mm/yyyy)
- **Bối cảnh:** vấn đề gì, vì sao phải chọn
- **Các phương án:** …
- **Quyết định:** …
- **Hệ quả:** phải sửa gì, tài liệu nào
```
