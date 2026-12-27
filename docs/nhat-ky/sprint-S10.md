# Nhật ký sprint S10 — Rèn, luyện đan, cửa hàng, rơi đồ

> **Thời gian:** 03/05 – 16/05/2027 · GĐ2 · 29,5 giờ dự kiến. Làm sớm: 27/12/2026, trong lúc S3 đến S9 đang chờ bạn chơi thử.
> **Mục đích:** theo dõi giờ thực tế, trạng thái từng việc, ghi chú các buổi làm và review cuối sprint.
> **Kế hoạch:** [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), mục S10. Chỗ đã được thay: [quyet-dinh.md](../quyet-dinh.md), mục 1.
> **Demo cuối sprint:** hạ quái, rơi Linh Thạch và nguyên liệu, rồi cường hóa, thăng phẩm, luyện đan.
> **Cập nhật:** 27/12/2026

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S10-01 | Lò Rèn: cường hóa, thăng phẩm; UI | 6 | | Chờ test | `GameState.enhance()`, `grade_up()`; `ui/crafting/forge_menu.gd`. Thanh Phong Kiếm ra đúng 126,9 → 177,6 → 261,6 như đặc tả |
| S10-02 | Đan Phòng, ba mức chất lượng; dược dẫn cho hồ lô | 5 | | Chờ test | `GameState.craft()`, `ui/crafting/alchemy_menu.gd`; hồ lô chỉnh ở Linh Đài, `flask_menu.gd`. Dược dẫn có hiệu lực ở ngụm đầu sau mỗi lần nghỉ |
| S10-03 | Cửa hàng mua bán bằng Linh Thạch | 3 | | Chờ test | `GameState.buy()`, `sell()`, `shop_menu.gd`; hàng ở tab `vendors` |
| S10-04 | Bảng rơi đồ có trọng số; Linh Thạch theo bậc và vai | 3 | | Chờ test | `loot_table_data.gd`, `objects/loot_drop/`. Linh Thạch theo vai có từ S5, nay thêm bài thử đủ bốn vai |
| S10-05 | Vật phẩm nhặt và điểm thu thập | 3 | | Chờ test | `objects/gather_point/`, `states/gather.gd`; chín điểm trên lối vào trận Hà Bá |
| S10-06 | Vạn Thú Lục, mốc 1, 10, 30 | 4 | | Chờ test | `ui/menus/bestiary_menu.gd`; +5% đi qua `StrikeBonus` |
| S10-07 | Màn rèn, luyện đan, cửa hàng (Art) | 4 | | Chờ test | Khung chung `ui/menus/list_menu.gd`. Máy bấm thử bằng nút tay cầm giả lập; tay cầm thật và đẹp hay chưa thì cần bạn |
| S10-08 | Nguyên liệu theo phẩm; sáu công thức đan đầu | 1,5 | | Chờ test | 16 nguyên liệu, 19 công thức, giá cho mọi trang bị; nhập 0 lỗi |
| | **Tổng** | **29,5** | | | |

## 2. Thứ tự làm

Kế hoạch đã duyệt (27/12): bạn cho làm hết S10 theo đề xuất, báo lại khi xong, kể cả cài hay tải gì.

1. S10-08: class và sáu tab mới của bảng tính, importer, giá, icon.
2. S10-01, S10-02, S10-03: luật trong `GameState`, rồi hồ lô và dược dẫn trong trận.
3. S10-04, S10-05, S10-06: rơi đồ, đốm sáng, điểm hái, Vạn Thú Lục.
4. S10-07: năm màn hình, ba trạm, đặt vào cảnh Hà Bá.
5. Bài thử, rà soát độc lập, tài liệu.

## 3. Việc bạn cần thử hoặc quyết

Mở game (F5 trong Godot) → Tạo nhân vật → vào trận Hà Bá. Bản 0.1.0 đã gửi người chơi thử chưa có các phần này. Muốn có đủ đồ ngay: mở console bằng phím `` ` ``, gõ `give all`, `linh_thach 50000`.

**A. Vòng chơi: đánh → rèn.** Bên phải chỗ vào cảnh có sạp hàng, Lò Rèn, Đan Phòng.

| Làm | Đúng thì thấy |
|---|---|
| Hạ Thủy tặc trên lối đi, đi qua đốm sáng | Tên món vừa nhặt hiện dưới số Linh Thạch, 2,5 giây thì tan |
| Tới Lò Rèn, chọn vũ khí | Công "hiện tại → sau khi nâng", nguyên liệu "có / cần", món thiếu có dấu "!" |
| Cường hóa tới +5 | Con trỏ về danh sách, việc kế là "Thăng Linh phẩm" |
| Thăng Linh phẩm | Vẫn +5, bậc ăn theo lên một nấc; đánh thấy mạnh hơn |
| Hạ Hà Bá, chọn "Ở lại" trên bảng kết quả | Đủ Tinh Thiết và Yêu Đan để thăng một vũ khí; không nhặt Tinh Hạch thì 3 giây sau nó tự bay về |

**B. Luyện đan và hồ lô.**

| Làm | Đúng thì thấy |
|---|---|
| Hái Linh Chi, Huyết Sâm; đập mỏ sắt dọc đường | Cúi xuống, đồ vào túi, cây hoặc quặng biến mất |
| Ở Đan Phòng, luyện Hồi Xuân Đan hạ, trung, thượng phẩm | Ba chồng riêng trong túi; thượng phẩm hồi gấp đôi |
| Luyện một dược dẫn, ngồi Linh Đài → Hồ lô → pha vào ô | Uống ngụm đầu có thêm buff cạnh thanh Thể Lực, ngụm sau thì không; nghỉ lại thì có lại |
| Nghỉ rồi quay lại chỗ hái | Linh Chi, mỏ sắt mọc lại; Huyết Sâm, Tẩy Tủy Thảo thì không |

**C. Cửa hàng.** Mua vài món, sang tab Bán (Q, E hoặc LB, RB). Bán vũ khí đã cường hóa thì phải bấm lần thứ hai.

**D. Vạn Thú Lục.** Esc → Vạn Thú Lục. Thử nhanh: `kills enm_thuy_tac 29` rồi tự hạ một con: báo tới mốc, và đánh Thủy tặc mạnh hơn 5%.

**E. Tay cầm thật.** Đi hết A tới D chỉ bằng tay cầm: S10-07 đòi điều này và máy mới chỉ giả lập được nút bấm.

**F. Nhìn và nghe:** ba trạm, bốn loại điểm hái, đốm sáng đồ rơi, 17 icon, bảy âm mới. Đều là bản tạm.

**G. Duyệt đề xuất:** các dòng "(S10)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4. Quan trọng nhất là giá trang bị, bảng rơi của Thủy tặc tinh anh, và dược dẫn chỉ có tác dụng ở ngụm đầu.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 27/12/2026 | | Mở S10; S10-01 đến S10-08: dữ liệu, luật, đồ rơi, điểm hái, Vạn Thú Lục, năm màn hình, ba trạm, icon, âm, hai bài thử mới; rà soát độc lập rồi sửa (mục 6); tài liệu | Chỉ chạy `--headless`, không mở cửa sổ game lần nào. Không cài hay tải thêm gì |
| | | | |

## 5. Số đo và kiểm tra

- **Bài thử:** 39 bài, 2.021 mục đều đạt (27/12, sau khi sửa điểm rà soát). Mới: `test_crafting`, `test_crafting_menus`; `test_data` thử thêm sáu bảng mới. `test_shake_pixels` chưa chạy vì cần mở cửa sổ game.
- **`check-project`:** 260 script, 342 scene và resource, 0 lỗi, 0 cảnh báo.
- **Importer:** 182 file khớp CSV, 0 lỗi. 9 cảnh báo cũ: ba cảnh giới Giai đoạn 3 mà các Thiên Phú sau trỏ tới.
- **Bản xuất release** (`build/s10/`, 107 MB, không commit): từ gói của file `.exe` đọc đủ 186 mục dữ liệu, 82 mục có hình; cường hóa, luyện đan, mua được; mở được ba trạm. Kiểm bằng `--headless`, chưa ai chơi bản này.
- **Bảng tính:** dựng lại đủ 27 tab, tách ngược ra CSV y nguyên.
- **Bố cục:** `test_gear_layout` đi qua từng dòng của năm màn mới ở 1600×1080 và 1920×1080, túi có đủ mọi món: không gì tràn khung, không cắt chữ.
- **Rơi đồ:** tung 10.000 lần với seed cố định, tỉ lệ rơi giáp và rơi đá lệch khoảng 1 điểm phần trăm trở lại so với bảng.
- **Đường đi:** từ chỗ vào cảnh Hà Bá đi bộ tới được cả ba trạm và chín điểm hái, đo trên navmesh.

## 6. Lỗi

Rà soát độc lập (27/12) hai lượt, phần luật và phần giao diện: một điểm P1, tám điểm P2, 21 điểm P3. Đã sửa hết, trừ một điểm P2 chỉ sửa một nửa (dòng cuối bảng). Đáng nhớ:

| Mức | Lỗi | Cách sửa |
|---|---|---|
| P1 | Bấm đúp chuột vào nút Bán thì bán luôn món kế; ở Lò Rèn thì cường hóa +5 xong thăng phẩm luôn | Món đang xem vừa tự đổi thì cú bấm đầu chỉ báo, bấm lần nữa mới làm |
| P2 | Bán xong một món trong danh sách dài thì khung nhìn nhảy về đầu; các dòng mất tiếng và không theo chuột | Cuộn lại về dòng đang chọn; gắn âm trước khi khóa dòng |
| P2 | Ô dược dẫn 2 lấy mất món đang pha ở ô 1 khi chỉ đi ngang qua | Danh sách của mỗi ô bỏ món ở ô kia |
| P2 | Bấm chuột vào món đã hết trong lúc đang ở cột phải thì mất con trỏ; phép đã học ghi "Hết" | Trả con trỏ về danh sách; ghi "Đã học" |
| P2 | Bảng rơi, hàng bán trong CSV thiếu cột hoặc trống ID thì importer nhập ra bảng thiếu mà không báo | Giữ nguyên cả tab, báo đúng dòng. Thêm lỗi `min_count` lớn hơn `max_count` và bán trùng món |
| P2 | Hạ Hà Bá xong, bảng kết quả bắt rời cảnh: không nhặt được đồ boss, không dùng được trạm | Thêm "Ở lại", đứng đầu. "Đánh lại Hà Bá" vẫn làm điểm hái hiếm mọc lại; hết hẳn khi có lưu game (S12) |

Mỗi lỗi về hành vi có ca thử. Với điểm P1 và ba điểm P2 về danh sách và dược dẫn, bỏ bản sửa đi thì bài thử báo hỏng đúng chỗ.

Tự tìm ra khi kiểm:

- `components/interactor.gd` (có từ S5): vật đang đứng cạnh bị xóa (nhặt, hái xong) thì không báo đổi mục tiêu, nên gợi ý phím còn treo. Đã sửa: nhớ số của node thay vì so node.
- Chạy importer bằng dòng lệnh in ra loạt lỗi script dù kết quả đúng: class dữ liệu dính gián tiếp tới autoload. Đã tách, `test_data` canh.
- Sạp hàng dựng cao che mất người đứng ở Đan Phòng. Đã xếp lại ba trạm, nướng lại navmesh.
- Ở dòng cuối danh sách, nút hướng → rơi vào nút "Trở lại" thay vì cột bên phải. Đã chỉ rõ hướng đi.
- Bán đồ lúc game dừng thì tiếng nhận Linh Thạch dồn tới lúc đóng màn mới kêu. Đã bỏ, vì cửa hàng có tiếng riêng.

## 7. Checklist cuối sprint

- [x] Cường hóa và thăng phẩm tốn đúng nguyên liệu, giữ cấp cường hóa, bậc ăn theo +1 nấc: `test_crafting`.
- [x] Luyện đan ra đúng chất lượng; dược dẫn gắn vào hồ lô có hiệu lực: `test_crafting`.
- [x] Hạ quái rơi Linh Thạch đúng bảng; Vạn Thú Lục mở đúng mốc: `test_crafting`, `test_crafting_menus`.

## 8. Review S10 (bản nháp)

- **Đã xong:** cả tám việc, đều "Chờ test".
- **Giờ dự kiến / thực tế:** 29,5 / chưa ghi.
- **Bằng chứng demo:** `test_crafting` hạ quái, nhặt đồ, cường hóa, thăng phẩm, luyện đan; `test_crafting_menus` làm lại bằng nút tay cầm giả lập trong cảnh Hà Bá. Bạn tự làm theo mục 3.
- **Điều học được:** nút mà việc của nó đổi ngay dưới con trỏ (bán xong thì sang món kế) phải thử cả bấm đúp chuột, không chỉ tay cầm.
- **Rủi ro còn lại:** giá và tỉ lệ rơi mới tính trên giấy, chưa ai chơi đủ lâu để biết thừa hay thiếu tiền; chưa ai nhìn ba trạm và năm màn mới trong game thật.
- **Tiếp theo:** S11, nhiệm vụ và hội thoại. S11-03 cần tải addon Dialogue Manager, nên sẽ báo dung lượng trước. Có kết quả chơi thử của S6 thì làm S6-03 trước.

## 9. Bàn giao

- Ngày 27/12/2026: S10-01 đến S10-08 code xong, "Chờ test". Bối cảnh cho S11: [context.md](../context.md).
- Việc kế tiếp của bạn: mục 3 ở trên; mục 3 của [sprint-S09.md](sprint-S09.md), [sprint-S08.md](sprint-S08.md), [sprint-S07.md](sprint-S07.md) và [sprint-S06.md](sprint-S06.md) nếu chưa làm.
- Muốn sang S11 thì gõ `/next-sprint`.
