# Nhật ký sprint S7 — Lớp dữ liệu và chỉ số

> **Thời gian:** 22/03 – 04/04/2027 · GĐ2 · 31,5 giờ dự kiến. Làm sớm: 26 và 27/12/2026, trong lúc S3 đến S6 đang chờ bạn chơi thử.
> **Mục đích:** theo dõi giờ thực tế, trạng thái từng việc, ghi chú các buổi làm và review cuối sprint.
> **Kế hoạch:** [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), mục S7. Chỗ đã được thay: [quyet-dinh.md](../quyet-dinh.md), mục 1.
> **Demo cuối sprint:** sửa một số trong bảng tính → xuất CSV → chạy importer → giá trị đổi trong game.
> **Cập nhật:** 27/12/2026

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S7-01 | Custom Resource: ItemData, WeaponData, ArmorData, TalismanData, SkillData, EnemyData, OriginData | 6 | | Chờ test | `data/classes/`. Sai tên hệ, loại vũ khí, ô trang bị thì Inspector và importer đều chặn |
| S7-02 | Khung QuestData, FactionData | 1,5 | | Chờ test | Kèm `QuestStage`, `QuestObjective`; đúng trường của đặc tả nhiệm vụ. Có người dùng từ S11 |
| S7-03 | EditorScript nhập CSV → tạo hoặc cập nhật `.tres` | 5 | | Chờ test | `tools/data/`. Chạy được trong editor (File → Run) và bằng dòng lệnh. Nhập hai lần: lần sau 0 file đổi |
| S7-04 | StatsComponent: 8 thuộc tính, chỉ số dẫn xuất, modifier | 6 | | Chờ test | Thay `player_stats.tres`; số lúc bắt đầu y như cũ. Khắc hệ và kháng hệ đã vào trận |
| S7-05 | StatScaling: đường cong E–S, mốc 20/40, công vũ khí | 4 | | Chờ test | Khớp bảng tính ở 360 phép so, lệch lớn nhất 3·10⁻¹⁴ % |
| S7-06 | Test tự động cho scaling và giá lên cấp | 3 | | Chờ test | `test_stats`, `test_data`; không dùng GdUnit4 (QĐ-039) |
| S7-07 | UI khung giấy cuộn: panel 9-slice, nút, tooltip | 4 | | Chờ test | `ui/theme/scroll_theme.tres`, đã gắn vào sáu menu. Máy chưa nhìn được trong game thật: cần mắt bạn (mục 3) |
| S7-08 | Bảng tính: 6 xuất thân, 10 vũ khí mẫu, bảng đường cong ăn theo | 2 | | Chờ test | `docs/bang-can-bang.xlsx`, 14 tab. Tách ra CSV y nguyên từng byte. Chưa thử trên Google Sheets |
| | **Tổng** | **31,5** | | | |

## 2. Thứ tự làm

Kế hoạch đã duyệt (26/12): bạn cho làm hết S7 theo đề xuất, báo lại khi xong, kể cả cài hay tải gì.

1. S7-01, S7-02, S7-03, S7-08 (phần CSV): class, importer, chép số cũ sang CSV rồi so lại: không số nào đổi.
2. S7-04, S7-05, S7-06: chỉ số, công thức, test; bỏ `PlayerStats`.
3. S7-07: khung giấy cuộn, gắn vào mọi menu.
4. S7-08 (phần `.xlsx`), thử importer trong editor, thử bản xuất, rà soát độc lập, tài liệu.

## 3. Việc bạn cần thử hoặc quyết

**A. Nhìn khung giấy cuộn.** Mở `levels/test/test_ui.tscn` trong Godot rồi bấm F6. Sau đó chạy game, mở Tạm dừng, Cài đặt, Đổi phím, F8, ngồi ở Linh Đài.

| Làm | Đúng thì thấy |
|---|---|
| Nhìn khung và chữ | Bức trướng có trục gỗ trên dưới, nẹp lụa chàm, giấy ngà. Mọi dòng đọc rõ |
| Đi giữa các nút bằng phím mũi tên hoặc tay cầm | Nút đang chọn nền son; các nút xuất thân đổi chỉ số bên trên |
| Rê chuột vào nút, chờ một chút | Hiện miếng chú thích nền tối |
| Mở Đổi phím ở màn hình nhỏ nhất bạn có | Khung không tràn khỏi màn hình |

**B. Đổi một con số.** Đây là demo của sprint.

1. Mở `data/csv/weapons.csv`, đổi `base_attack` của Thanh Phong Kiếm từ 100 thành 150, lưu.
2. Trong Godot: mở `tools/data/import_csv.gd`, chọn File → Run. Khung Output ghi "cập nhật res://data/weapons/wpn_thanh_phong_kiem.tres".
3. Chạy game, bấm F2: dòng "Công" từ 126,9 thành 190,3.
4. Đổi lại 100 rồi nhập lần nữa.

**C. Bảng tính.** Mở `docs/bang-can-bang.xlsx` bằng Excel, hoặc tải lên Google Sheets (File → Import) và đặt Locale là United States. Google Sheets thì tôi chưa thử được.

**D. Đặt hoặc giao:** mô tả, giá, icon của các món đồ; dòng (`family`) của Hà Bá. Đang để trống vì chưa có trong tài liệu nào.

**E. Duyệt đề xuất:** QĐ-038 đến QĐ-041 và các dòng "(S7)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 26/12/2026 | | Mở S7; S7-01 đến S7-08: dữ liệu, importer, chỉ số, công thức, test, khung giấy cuộn, bảng tính; rà soát độc lập rồi sửa (mục 6); tài liệu | Máy màn hình xanh (0x133, DPC_WATCHDOG_VIOLATION) đúng lúc mở Godot có cửa sổ để chụp menu. Không file nào hỏng. Từ đó chỉ chạy `--headless`. Không cài hay tải thêm gì |
| 27/12/2026 | | Sửa 11 điểm rà soát (mục 6), thêm ca thử, chạy lại toàn bộ, xuất thử lại bản release | |
| | | | |

## 5. Số đo và kiểm tra

- **Số cũ không đổi:** chép `.tres` tạo tay sang CSV rồi nhập lại, so từng biến với bản trước: 0 khác.
- **Importer trong editor:** thử trên bản chép dự án đã xóa hết giá trị: tạo và điền lại đủ 49 file; chạy lần hai 0 file đổi.
- **Bản xuất:** `Database` đọc đủ 47 mục từ gói của file `.exe` bản release; công cụ nhập và CSV không nằm trong gói.
- **Bảng tính:** 1.918 công thức, Excel tính không lỗi ô nào.
- **Bài thử và `check-project`:** 29 bài, 1.138 mục đều đạt; `check-project` 190 script, 169 scene và resource, 0 lỗi, 0 cảnh báo (27/12, sau khi sửa điểm rà soát). `test_shake_pixels` chưa chạy vì cần mở cửa sổ game.

## 6. Lỗi

Rà soát độc lập (26/12): không có lỗi P0, P1. Hai điểm P2 và chín điểm P3, đã sửa hết và có ca thử.

| Mức | Lỗi | Cách sửa |
|---|---|---|
| Nặng, tự tìm ra lúc thử bản xuất | `data/index.tres` rỗng trong bản xuất ra, và khi nhập từ editor: game không thấy món đồ nào | Class dữ liệu phải có `@tool`, không dùng mảng Packed; `test_data` canh hai điều này |
| P2 | Tách CSV từ một bảng tính cũ thì xóa mất dòng, cột mới hơn mà không báo | `sheet.py` liệt kê rồi dừng; muốn xóa thật thì thêm `--cho-xoa` |
| P2 | Dòng thừa hoặc thiếu một dấu phẩy vẫn nhập, số bị lệch cột | Số ô khác dòng tên cột thì báo lỗi, giữ file cũ |
| P3 | ID khác loại, giáp kháng hệ không có chỉ số, đồ sai ô: 0 lỗi | Importer kiểm loại, hệ và ô |
| P3 | Giá trị vô lý lọt qua: `damage_mult:+10`, Khí Huyết âm, ngưỡng phase 50, `#REF!` | Khai báo khoảng ở biến; `_mult` phải viết phần trăm; ô lỗi công thức thì báo |
| P3 | File CSV hoặc tab sai tên bị bỏ qua im lặng | Cảnh báo |
| P3 | Ghi file hỏng rồi nhập lại thì báo "giữ nguyên" | Trả bản trong bộ nhớ về như trên đĩa |
| P3 | `Database` nhớ luôn kết quả rỗng khi file nạp hỏng | Chỉ nhớ khi nạp được |
| P3 | Năm chỗ trong bài thử ghi cứng số của `data/`: đổi cân bằng là bài thử hỏng | Tính từ người chơi và công thức |
| P3 | `__pycache__/` chưa có trong `.gitignore` | Đã thêm |

Chưa phải lỗi, để ý khi làm tiếp: không cầm vũ khí thì đòn đánh gây 0 sát thương, vì đặc tả chưa nói. Bạn đã chốt (27/12): đánh tay không (QĐ-042), làm ở S9 cùng ô trang bị.

## 7. Checklist cuối sprint

- [x] Sửa số trong bảng tính → CSV → importer → game nhận ngay: `test_data` làm trọn chuỗi từ CSV; từ `.xlsx` ra CSV đã thử bằng Excel.
- [x] Công vũ khí khớp bảng tính, sai lệch dưới 1%.
- [x] Thay đồ cộng và gỡ modifier đúng (có test tự động): `test_stats`.

## 8. Review S7 (bản nháp)

- **Đã xong:** cả tám việc, đều "Chờ test".
- **Giờ dự kiến / thực tế:** 31,5 / chưa ghi.
- **Bằng chứng demo:** mục 5, và phần B của mục 3 để bạn tự làm.
- **Điều học được:** dữ liệu đúng khi chạy từ dự án vẫn có thể mất trong bản xuất. Hệ thống nào đọc Resource mới thì phải thử trong bản xuất, không đợi tới lúc phát hành.
- **Rủi ro còn lại:** dữ liệu chưa có người dùng thật (túi đồ ở S9, chế tạo ở S10) nên cột có thể phải thêm; importer đã báo khi cột và biến lệch nhau.
- **Tiếp theo:** S8, tạo nhân vật và lên cấp. Bối cảnh: [context.md](../context.md), mục 6. Có kết quả chơi thử của S6 thì làm S6-03 trước.

## 9. Bàn giao

- Ngày 27/12/2026: S7-01 đến S7-08 code xong, "Chờ test". Bối cảnh cho S8: [context.md](../context.md).
- Việc kế tiếp của bạn: mục 3 ở trên, và mục 3 của [sprint-S06.md](sprint-S06.md) nếu chưa làm.
- Muốn sang S8 thì gõ `/next-sprint`.
