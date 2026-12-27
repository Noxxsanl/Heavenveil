# Nhật ký sprint S8 — Tạo nhân vật, lên cấp, cảnh giới

> **Thời gian:** 05/04 – 18/04/2027 · GĐ2 · 31 giờ dự kiến. Làm sớm: 27/12/2026, trong lúc S3 đến S7 đang chờ bạn chơi thử.
> **Mục đích:** theo dõi giờ thực tế, trạng thái từng việc, ghi chú các buổi làm và review cuối sprint.
> **Kế hoạch:** [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), mục S8. Chỗ đã được thay: [quyet-dinh.md](../quyet-dinh.md), mục 1.
> **Demo cuối sprint:** tạo nhân vật → thắp sao lên cấp → đột phá Liên Tú thử → chọn Thiên Phú.
> **Cập nhật:** 27/12/2026

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S8-01 | Màn tạo nhân vật: xuất thân, tín vật, bảng màu, tên | 6 | | Chờ test | `ui/menus/character_menu.tscn`, mở từ màn hình chính. Năm bước, lùi được, dùng trọn bằng tay cầm. Gõ bằng bộ gõ thật thì cần bạn thử |
| S8-02 | Đổi bảng màu nhân vật | 3 | | Chờ test | Sáu bộ màu trong `data/palettes/`. Đổi màu vật liệu của mô hình 3D, không phải sprite như kế hoạch (QĐ-019) |
| S8-03 | Lên cấp ở Linh Đài: màn Tinh Đồ | 6 | | Chờ test | `ui/star_chart/`, mục "Thắp sao" của menu Linh Đài. 8 → 10 trừ đúng 1.340 |
| S8-04 | Cảnh giới, trần thuộc tính, chọn 1 trong 3 Thiên Phú, Tâm Khiếu | 5 | | Chờ test | `ui/menus/breakthrough_menu.tscn`, mở bằng console `breakthrough`; vào menu Linh Đài ở S9 khi có túi đồ |
| S8-05 | Cài 6 Thiên Phú đầu tiên | 4 | | Chờ test | `components/talents_component.gd`. Cả sáu đo được trong trận |
| S8-06 | Khung vật phẩm Tẩy Tủy Đan | 1,5 | | Chờ test | Tinh Đồ ở chế độ tẩy tủy, mở bằng console `respec`; viên đan có dữ liệu, dùng được từ S9 |
| S8-07 | Icon 8 thuộc tính; nền Tinh Đồ | 4 | | Chờ test | Vẽ bằng `tools/art/build_star_chart.gd`. Đã xem ảnh dựng thử, chưa nhìn trong game thật |
| S8-08 | Danh sách Thiên Phú v1 (12 cái) và số liệu | 1,5 | | Chờ test | `data/csv/talents.csv`, đúng bảng ở đặc tả, mục 7 |
| | **Tổng** | **31** | | | |

## 2. Thứ tự làm

Kế hoạch đã duyệt (27/12): bạn cho làm hết S8 theo đề xuất, báo lại khi xong, kể cả cài hay tải gì.

1. S8-08, S8-04 (phần dữ liệu): class và bảng tính của cảnh giới, Thiên Phú, tín vật, Tẩy Tủy Đan, bộ màu.
2. S8-01, S8-02 (phần nền): hồ sơ nhân vật vào `GameState`, `Player` đọc từ đó.
3. S8-04, S8-05: trần, giá, đột phá, 6 Thiên Phú vào trận.
4. S8-07, S8-03, S8-06, S8-01 (phần màn hình): icon, nền Tinh Đồ, bốn màn hình, âm thanh.
5. Bài thử, rà soát độc lập, tài liệu.

## 3. Việc bạn cần thử hoặc quyết

Mở game (F5 trong Godot). Bản 0.1.0 đã gửi người chơi thử chưa có các phần này.

**A. Tạo nhân vật.** Màn hình chính → Tạo nhân vật.

| Làm | Đúng thì thấy |
|---|---|
| Đi qua sáu xuất thân bằng phím mũi tên | Tám thuộc tính, cấp, chỉ số, đồ khởi đầu đổi theo; không dòng nào tràn khung |
| Ở bước Ngoại hình, đi qua sáu bộ màu | Mô hình quay chậm, áo và tóc đổi màu ngay. Bộ nào xấu thì sửa màu trong `data/palettes/` |
| Ở bước Tên, gõ "Nguyễn Ánh" bằng **bộ gõ bạn hay dùng** (Unikey, bàn phím Windows) | Chữ có dấu hiện đúng, không nhân đôi ký tự. Đây là rủi ro của sprint, máy không thử thay được. Lỗi thì đã có dòng tên gợi ý để chọn |
| Làm lại cả màn bằng tay cầm | Đi hết năm bước không cần chuột, bàn phím |
| Bấm Bắt đầu | Vào trận Hà Bá với đúng màu áo; bấm F2 thấy đúng cấp |

**B. Thắp sao.** Trong trận Hà Bá: bấm F6 lấy 10.000 Linh Thạch, ngồi ở Linh Đài, chọn Thắp sao.

| Làm | Đúng thì thấy |
|---|---|
| Lên, xuống để đổi dòng; trái, phải để bớt, thêm điểm | Ngôi sao cùng tên sáng lên; giá và chỉ số tăng màu xanh kèm ↑ |
| Thêm tới khi hết tiền, hoặc tới 30 điểm | Mũi tên ► mờ đi, dòng chữ son nói vì sao |
| Trở lại, chưa xác nhận | Không mất gì |
| Xác nhận | Trừ Linh Thạch, có tiếng ngân và chữ "Cấp N" giữa màn hình |

**C. Đột phá, Thiên Phú, tẩy tủy.** Mở console bằng phím `` ` `` (chỉ bản debug), gõ `breakthrough`, chọn Ngộ Đạo Né: né chuẩn dễ hơn thấy rõ. Gõ `respec`: chia lại điểm, chia hết mới xác nhận được.

**D. Nghe hai âm mới:** thắp sao và đột phá. Đều là âm tạm.

**E. Duyệt đề xuất:** QĐ-043, QĐ-044 và các dòng "(S8)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4: tên gợi ý, tên và màu sáu bộ màu, câu mô tả của Thiên Phú và vật phẩm.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 27/12/2026 | | Mở S8; S8-01 đến S8-08: dữ liệu, nhân vật trong `GameState`, Thiên Phú, bốn màn hình, icon, âm, hai bài thử mới; rà soát độc lập rồi sửa (mục 6); tài liệu | Chỉ chạy `--headless`, không mở cửa sổ game lần nào. Không cài hay tải thêm gì |
| | | | |

## 5. Số đo và kiểm tra

- **Bài thử:** 31 bài, 1.327 mục đều đạt (27/12, sau khi sửa điểm rà soát). `test_shake_pixels` chưa chạy vì cần mở cửa sổ game.
- **`check-project`:** 204 script, 199 scene và resource, 0 lỗi, 0 cảnh báo.
- **Importer:** 70 file khớp CSV, 0 lỗi. 19 cảnh báo là ID chờ sprint sau: mười của xuất thân và vũ khí (Bí Kỹ, phép, pháp khí làm ở S9), chín của ba cảnh giới Giai đoạn 3.
- **Bản xuất release** (`build/s8/`, không commit): đọc đủ 74 mục dữ liệu từ gói của file `.exe`, mở được các màn hình mới, tạo Đạo Sĩ rồi đột phá thì vào trận đúng 5 lượt hồ lô. Kiểm bằng `--headless`, chưa ai chơi bản này.
- **Bảng tính:** dựng lại đủ 18 tab, tách ngược ra CSV y nguyên từng byte.
- **Bố cục:** dựng thử mười màn hình ra ảnh ở 1920×1080, và Tinh Đồ ở 1600×1200, 1680×1050: không gì tràn khung, font đủ mọi ký tự. Đây là ảnh mô phỏng, không phải ảnh chụp game.

## 6. Lỗi

Rà soát độc lập (27/12): không có lỗi P0, P1. Bốn điểm P2 và năm điểm P3, đã sửa hết; tám điểm có ca thử.

| Mức | Lỗi | Cách sửa |
|---|---|---|
| P2 | Đang gõ tên mà chuột nhích qua một nút là mất ô gõ, dấu cách bấm luôn nút đó và đổi mất tên | `UiSound`: đang gõ thì chuột rê không cướp focus; ô chữ thì bấm vào mới gõ. Khung ghi chú F8 dùng chung nên cũng hết |
| P2 | Tinh Đồ rộng 1.866 px, tràn hai bên ở màn hình 16:10 thấp và 4:3 | Vòng sao co theo chỗ còn trống; vừa tới vùng nhìn hẹp nhất 1.600 px |
| P2 | Từ bảng kết quả đánh tiếp thì Kiếm Khách mặc định mang theo cấp và tiền, kết quả chơi thử của cổng M1 hết so được | Nhân vật mặc định thì trận mới về cấp 8, 0 Linh Thạch; sổ ghi buổi chơi có cấp lúc vào và mỗi lần lên cấp |
| P2 | Đóng console, hoặc màn mở từ console, lúc ngồi ở Linh Đài thì tay cầm và phím mũi tên hết chỗ bám | Console nhớ nút cũ rồi trả focus về |
| P3 | Tinh Đồ đang mở mà Linh Thạch hay thuộc tính đổi từ ngoài (F6, console) thì vẫn hiện số cũ | Nghe `linh_thach_changed`, `stats_changed` rồi dựng lại |
| P3 | Đã nhận một Thiên Phú bằng console rồi đột phá chọn lại nó thì ghi hai lần | Đã có thì không ghi nữa |
| P3 | Đồng ý, lùi, đồng ý lại thật nhanh thì các Thiên Phú mở khóa sớm | Mỗi lượt một bộ đếm riêng |
| P3 | Lỡ bấm tên gợi ý là mất tên đã gõ; mũi tên xuống không rời được ô tên | Tên vừa gõ đứng đầu danh sách gợi ý, bấm ← là lấy lại; mũi tên xuống đi tiếp |
| P3 | Chữ "một trong ba" viết cứng trong màn đột phá | Lấy từ `talent_choices` |

Tự tìm ra khi kiểm:

- Chữ gợi ý trong ô nhập quá nhạt (tương phản 3,8). Sửa thành 5,7; `test_menus` đo cả các màu mới của S8.
- Chạy thêm `--fixed-fps` cho bài đo giờ thực thì `test_perfect_dodge`, `test_regressions` báo hỏng giả. Đã ghi vào [kiem-thu.md](../kiem-thu.md), mục 2.

## 7. Checklist cuối sprint

- [x] 6 xuất thân có chỉ số khớp CSV: `test_character` tạo đủ sáu người qua màn hình thật, `test_data` so với CSV.
- [x] Lên cấp trừ đúng Linh Thạch, không vượt trần của cảnh giới: `test_progress`.
- [x] Thiên Phú áp dụng ngay khi chọn: `test_progress` đo sáu cái đầu trong trận.
- [ ] Rủi ro gõ tiếng Việt: máy gửi được chữ có dấu vào ô tên, nhưng bộ gõ thật thì bạn phải thử (mục 3, A).

## 8. Review S8 (bản nháp)

- **Đã xong:** cả tám việc, đều "Chờ test".
- **Giờ dự kiến / thực tế:** 31 / chưa ghi.
- **Bằng chứng demo:** `test_character` và `test_progress` đi trọn chuỗi tạo nhân vật → thắp sao → đột phá → chọn Thiên Phú; bạn tự làm theo mục 3.
- **Điều học được:** dựng bố cục màn hình ra ảnh ngoài game thì bắt được chữ tràn khung mà không cần mở cửa sổ; đo tương phản bằng máy bắt được chữ quá nhạt.
- **Rủi ro còn lại:** chưa ai nhìn các màn hình mới trong game thật. Đột phá và tẩy tủy chưa có đường vào ngoài console, tới S9 mới nối.
- **Tiếp theo:** S9, túi đồ và trang bị. Bối cảnh: [context.md](../context.md), mục 6. Có kết quả chơi thử của S6 thì làm S6-03 trước.

## 9. Bàn giao

- Ngày 27/12/2026: S8-01 đến S8-08 code xong, "Chờ test". Bối cảnh cho S9: [context.md](../context.md).
- Việc kế tiếp của bạn: mục 3 ở trên, mục 3 của [sprint-S07.md](sprint-S07.md) và [sprint-S06.md](sprint-S06.md) nếu chưa làm.
- Muốn sang S9 thì gõ `/next-sprint`.
