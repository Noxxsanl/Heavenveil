# Đặc tả: Trang bị, chế tạo và kinh tế

> **Phạm vi:** S9 (túi đồ, ô trang bị, tải trọng, yêu cầu thuộc tính, Bí Kỹ, Phú Linh, vòng chọn 8 ô), S10 (Lò Rèn, Đan Phòng, cửa hàng, rơi đồ, điểm thu thập, Vạn Thú Lục).
> **Nguồn:** [thiet-ke.md](../thiet-ke.md), mục "Vật phẩm & trang bị", "Luyện đan, luyện khí & Thương Minh", "Bí kỹ, pháp thuật & thiên phú"; [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), S9–S10.
> **Số liệu:** công thức ở [du-lieu.md](../du-lieu.md), mục 5; mục 13 dưới đây là dữ liệu thử v0 cho việc S9-08 và S10-08. Tên vật phẩm là tên tạm.
> **Cập nhật:** 02/01/2027

## 1. Túi Càn Khôn (S9-01)

- `GameState.inventory` là danh sách `ItemInstance` ([kien-truc.md](../kien-truc.md), mục 10). Túi không giới hạn trọng lượng; tải trọng chỉ tính đồ đang mặc (thiết kế).
- **Gộp chồng:** nguyên liệu, đồ tiêu hao, vật phẩm truyện gộp theo `data_id` và `grade` (đan khác chất lượng là chồng riêng). Vũ khí, giáp, ngọc bội, pháp khí, pháp bảo không gộp: mỗi món một `uid`, vì cấp cường hóa có thể khác nhau.
- **`uid`:** số nguyên tăng dần, lấy từ `Inventory.next_uid` (được lưu), không dùng thời gian hay số ngẫu nhiên.
- **Tối đa mỗi chồng:** cột `max_stack`. Tới hết Giai đoạn 2 đặt đủ lớn (99) để không chạm; đầy thì mở chồng mới (S9); phần dư vào kho ở Linh Đài làm ở Giai đoạn 3.
- **Phân loại** (tab trong màn túi đồ): Vũ khí, Giáp, Ngọc bội, Pháp khí, Pháp bảo, Công pháp (sách, Bí Kỹ, phép, tâm pháp; S12B), Tiêu hao, Nguyên liệu, Vật phẩm truyện. Sắp xếp mặc định: loại → phẩm → tên.
- **API của `GameState`:** `give_item(id, count, props)`, `remove_item(id_or_uid, count)`, `count_of(id)`, `has_item(id, count)`. Thêm và bớt phát `item_collected`, `item_removed`.
- **Phép, Bí Kỹ, tâm pháp** cũng là vật phẩm trong túi (mỗi loại một bản): có trong túi là đã học.
- **Màn Túi Càn Khôn** (S9-07, đề xuất): mở từ menu Tạm dừng. Chín tab, đổi bằng Q, E hoặc LB, RB; lưới 8 cột; bấm một món thì hiện các việc làm được: mặc, cởi, gán vào vòng chọn, dùng. Túi Linh Thạch mở ngay tại chỗ; đan thì menu đóng lại rồi nhân vật uống, vì uống phải tốn động tác.

## 2. Ô trang bị và đổi vũ khí (S9-02, S9-04)

| Ô | Key trong code | Số ô | Ghi chú |
|---|---|---|---|
| Vũ khí | `weapon_1`, `weapon_2` | 2 | Vũ khí đang cầm lưu ở `active_weapon` |
| Pháp khí | `catalyst` | 1 | Đeo sau lưng, không phải đổi vũ khí khi niệm (thiết kế) |
| Giáp | `head`, `body`, `arms`, `legs` | 4 | Giáp không cường hóa (thiết kế) |
| Ngọc bội | `talisman_1` … `talisman_4` | 1 lúc đầu, tối đa 4 | Mở thêm theo cảnh giới và vật phẩm |
| Hồ lô | — | 2 ô dược dẫn, ghi theo ID trong `GameState.additives`, không phải ô trang bị (S10) | Mục 8 |
| Tâm Khiếu | danh sách phép | 2 khiếu lúc đầu | Tổng số khiếu các phép chiếm không vượt số Tâm Khiếu |

- Mặc đồ → đăng ký modifier với nguồn `equip:<ô>` → `StatsComponent` tính lại. Tháo hoặc thay → gỡ modifier theo nguồn.
- Đồ khởi đầu và tín vật nằm sẵn trong túi, mặc luôn. Nhân vật mặc định của Thí Luyện và trận Hà Bá có thêm Phi Tiêu Phù để có phép mà dùng (đề xuất, S9; QĐ-045).
- Màn chọn đồ có bảng so sánh: chỉ số tăng màu xanh kèm ↑, giảm màu đỏ kèm ↓; hiện yêu cầu và bậc ăn theo.
- **Đổi vũ khí:** nhấn `swap_weapon` là đổi sang vũ khí còn lại; động tác 0,4 giây, vũ khí mới vào tay từ mốc 0,2 giây, né trước mốc đó thì chưa đổi; không đổi được khi đang ra đòn. Ô kia trống thì thành tay không; cả hai ô trống thì không làm gì (đề xuất, S9).
- Mặc món đang ở ô khác thì hai ô đổi chỗ cho nhau. Mặc, cởi được cả giữa trận, vì menu Tạm dừng dừng game (đề xuất, S9).
- **Đánh tay không** (QĐ-042): ô vũ khí đang cầm để trống thì mọi đòn đánh thành tay không. Nút Đánh, tụ lực, Phản kích, Đoạt Mệnh vẫn dùng được, bằng bộ đòn `tay` riêng: chuỗi ba đòn, tầm ngắn hơn kiếm. Phép vẫn niệm được, vì phép đi theo pháp khí. Số v0, đề xuất:
  - Công gốc 50, ăn theo `luc_dao:E;than_phap:E`, hệ `vat_ly`, không yêu cầu thuộc tính, không tính tải trọng, không cường hóa. Thấp hơn vũ khí yếu nhất là Gậy Gỗ (công gốc 70).
  - Bí Kỹ gắn với vũ khí, nên tay không thì nút Bí Kỹ báo không dùng được và không trừ Linh Lực.
  - Tay không không phải một món đồ: không nằm trong túi, bảng trang bị ghi "Tay không" ở ô trống.
- Không bán được đồ đang mặc.

## 3. Tải trọng và kiểu né (S9-03)

Tải trọng = tổng trọng lượng đồ đang mặc: 2 vũ khí, pháp khí, 4 giáp, ngọc bội. Tỉ lệ = tải trọng ÷ tải trọng tối đa (theo Nại Lực).

| Tỉ lệ | Kiểu | Ghi chú |
|---|---|---|
| Dưới 30% | Né nhanh | |
| 30% – 70% | Né thường | Mức đã chỉnh ở cổng M1 |
| Trên 70% – 100% | Né nặng | |
| Trên 100% | Quá tải | Không né, chỉ đi bộ 2,5 m/giây |

Thời lượng, quãng né, khung bất tử của từng kiểu: [chien-dau.md](chien-dau.md), mục 5. HUD hiện biểu tượng kiểu né cạnh thanh Thể Lực.

**Lưu ý cân bằng:** đồ khởi đầu rất nhẹ (Kiếm Khách 8/54 = 15%), nên mọi xuất thân bắt đầu ở né nhanh, trong khi cổng M1 chỉnh theo né thường. Người chơi máy đánh Hà Bá ở S9, mỗi kiểu ba trận: cả ba kiểu đều thắng, trung bình trúng 26 nhát (nhanh), 22 (thường), 23 (nặng). Số này chưa cho thấy né nặng khó hơn, vì máy canh giờ theo né thường và không biết dùng quãng né dài; người chơi phải tự thử (mục 14).

## 4. Yêu cầu thuộc tính (S9-04)

- **Vũ khí, pháp khí thiếu yêu cầu:** bỏ phần ăn theo của thuộc tính bị thiếu, công × 0,6, tốc độ đánh hoặc niệm × 0,85 ([du-lieu.md](../du-lieu.md), mục 5.4).
- **Không đeo pháp khí, hoặc pháp khí khác hệ:** phép còn 0,7 công, không có phần ăn theo (đề xuất, S9).
- **Phép thiếu yêu cầu thuộc tính hoặc ngoài ngưỡng Đạo Tâm:** không niệm được; nút không phản hồi, có âm báo và dòng chữ "Chưa đủ Ngộ Tính".
- Cảnh báo: biểu tượng "!" màu đỏ cạnh vũ khí trên HUD và trong màn trang bị, kèm chữ "Thiếu Lực Đạo 16" (không chỉ dựa vào màu).

## 5. Bí Kỹ và Phú Linh (S9-05)

**Bí Kỹ**

- Mỗi vũ khí có hai ô Bí Kỹ (`art_id`, `art_2_id` trên `ItemInstance`) từ S12B: [cong-phap.md](cong-phap.md), mục 2. Ô 1 lúc đầu lấy từ `default_art` của vũ khí, ô 2 trống.
- Đổi ở Linh Đài, mục "Bí Kỹ": chọn vũ khí → chọn ô 1 hoặc ô 2 → chọn trong các Bí Kỹ đã học hợp loại vũ khí (cột `weapon_types`, trống là mọi loại).
- Đề xuất: học một lần thì lắp cho bao nhiêu vũ khí cũng được (câu hỏi mở ở mục 15). Bí Kỹ gốc của vũ khí luôn lắp lại được, kể cả khi chưa học (S9).
- Thần binh (`fixed_art = TRUE`) không đổi được.
- Nút Bí Kỹ dùng Bí Kỹ của vũ khí **đang cầm** ([chien-dau.md](chien-dau.md), mục 10).

**Phú Linh** — Giai đoạn 2 chỉ làm dữ liệu và UI cơ bản, chưa tốn Hồn Thạch; chi phí và Hồn Thạch làm ở Giai đoạn 4a (tài liệu thiết kế, Hồi 2). Đây là thứ cắt thứ hai nếu Giai đoạn 2 trễ.

| Phú Linh | Hệ sát thương | Bậc ăn theo | Thêm |
|---|---|---|---|
| Không (mặc định) | Theo vũ khí | Theo vũ khí | — |
| Cương `cuong` | `vat_ly` | Lực Đạo +1 nấc (ít nhất D); thuộc tính khác −1 nấc | Thế × 1,15 |
| Linh `linh` | `vat_ly` | Thân Pháp +1 nấc (ít nhất D); thuộc tính khác −1 nấc | Tốc độ đánh × 1,05 |
| Kim, Mộc, Thủy, Hỏa, Thổ | Hệ tương ứng | Ngộ Tính C; thuộc tính khác −1 nấc | Tích hiệu ứng của hệ: phá giáp, trúng độc, hàn băng, thiêu đốt, chấn động (S13; [chien-dau.md](chien-dau.md), mục 16) |
| Thánh `thanh` | `thanh` | Tín Niệm C; thuộc tính khác −1 nấc | × 1,2 với ma thú (`family = ma_thu`) |
| Huyết `huyet` | `huyet` | Cơ Duyên C; thuộc tính khác −1 nấc | Tích chảy máu (S13) |

- **Thứ tự tính bậc ăn theo:** bậc trong dữ liệu → +1 nấc cho mỗi lần thăng phẩm (tối đa S) → đổi theo Phú Linh. Giảm dưới E thì bỏ thuộc tính đó.
- Giai đoạn 2: Phú Linh đổi **toàn bộ** sát thương sang một hệ, không chia đôi vật lý và hệ. Chia đôi xem lại ở Giai đoạn 4a.

## 6. Vòng chọn 8 ô (S9-06)

**Mở và đóng**

- Giữ `cast` quá 0,25 giây → mở vòng chọn → `TimeScale.request(&"radial", 0.2)`. Thả `cast` → đóng → `TimeScale.release(&"radial")`.
- Chế độ nhấn (cài đặt trợ năng, cho người không giữ nút được): nhấn `cast` là mở ngay; nhấn lần nữa thì đóng và **dùng luôn** món đang trỏ; bấm Đánh thì chỉ chọn. Vậy nhấn hai cái liền là dùng món đang chọn (đề xuất, S9).
- Chỉ mở khi đang Idle hoặc Move. Người chơi không bất tử khi vòng chọn mở; thời gian chỉ chậm lại.
- Ở chế độ giữ, đóng vòng chọn chỉ **chọn** ô, không dùng. Nhấn `cast` sau đó mới dùng món đang chọn.
- Đang mở mà né thì vòng đóng và giữ ô đang trỏ; trúng đòn thì đóng mà không đổi ô; bấm Đánh là chốt ô, không ra đòn. Ô trống không chọn được. Cần phải và con lăn lúc đó không đổi mục tiêu đang khóa (đề xuất, S9).

**Chọn ô**

- Tay cầm: cần phải (hành động `aim_*`, deadzone 0,5); cần ở giữa thì giữ ô đang chọn.
- Chuột: vị trí con trỏ so với tâm vòng; con trỏ cách tâm dưới 40 px, hoặc chưa nhích quá 12 px từ lúc mở, thì giữ ô đang chọn.
- 8 ô, mỗi ô 45°, ô 0 ở trên cùng, đánh số theo chiều kim đồng hồ.

```gdscript
# v: hướng cần phải hoặc vị trí chuột so với tâm vòng (tọa độ màn hình: y hướng xuống)
func sector_from_vector(v: Vector2) -> int:
	var angle := atan2(v.x, -v.y)   # 0 là hướng lên, tăng theo chiều kim đồng hồ
	if angle < 0.0:
		angle += TAU
	return int(round(angle / (TAU / 8.0))) % 8
```

Kiểm tra: (0, −1) → 0; (1, 0) → 2; (0, 1) → 4; (−1, 0) → 6.

**Gán ô:** trong màn túi đồ chọn món → "Gán vào vòng chọn" → chọn ô 1–8. Ô lưu **ID dữ liệu** (phép, pháp bảo, đồ tiêu hao, lệnh bài), không lưu `uid`, để dùng hết rồi nhặt lại thì ô vẫn còn. Phép bị tháo khỏi Tâm Khiếu thì ô của nó trống.

**Dùng món trong vòng chọn**

| Loại | Dùng thế nào |
|---|---|
| Phép | [chien-dau.md](chien-dau.md), mục 10 |
| Pháp bảo | Có hồi chiêu (`cooldown`), về 0 khi nghỉ ở Linh Đài hoặc hồi sinh (đề xuất, S9); HUD phủ tối ô và đếm số giây. Định Thân Phù không có ai trước mặt thì không dùng, không tốn hồi chiêu |
| Đan, phù ném | Động tác 0,8 giây như hồ lô: hủy bằng né trước mốc 0,3 giây thì không mất đan |
| Lệnh bài triệu hồi | Giai đoạn 3 |

HUD góc dưới trái hiện món đang chọn kèm số lượng hoặc hồi chiêu (thiết kế). Lắp một phép vào Tâm Khiếu thì phép tự vào ô trống đầu tiên của vòng chọn. Buff đang chạy hiện thành hàng icon kèm số giây; chết thì mất hết (đề xuất, S9).

## 7. Lò Rèn (S10-01)

- **Cường hóa:** mỗi cấp +8% công gốc, luôn thành công, giá theo [du-lieu.md](../du-lieu.md), mục 5.7. Tối đa theo phẩm (+5 với Phàm phẩm).
- **Thăng phẩm:** cần đã cường hóa tối đa của phẩm hiện tại; nguyên liệu theo [du-lieu.md](../du-lieu.md), mục 5.8. Kết quả: hệ số phẩm mới, giữ cấp cường hóa, mọi bậc ăn theo +1 nấc.
- Giai đoạn 2 chưa có cấp Lò Rèn (thiết kế: "Lò Rèn đủ cấp"); pháp khí và pháp bảo chưa cường hóa. Cả hai làm ở Giai đoạn 3.
- **Rèn theo công thức** (`station = forge`): mở khi có cờ `f_hd_thiet_ty`, tức sau nhiệm vụ chiêu mộ Thiết Tý ([nhiem-vu-va-hoi-thoai.md](nhiem-vu-va-hoi-thoai.md), mục 11).
- **UI:** chọn vũ khí → công và bậc ăn theo dạng "hiện tại → sau khi nâng" → danh sách nguyên liệu "có / cần", món thiếu ghi còn thiếu bao nhiêu → xác nhận. Con trỏ ở lại nút để cường hóa liền nhiều cấp; hết việc cường hóa mà chuyển sang thăng phẩm thì con trỏ về danh sách, để bấm nhanh không lỡ tay tốn Tinh Thiết. Bấm đúp chuột cũng vậy: khi món đang xem vừa tự đổi, cú bấm đầu tiên vào nút chỉ báo "Bấm lần nữa để làm" (đúng cho mọi màn ở mục 7 đến 9).
- Dữ liệu hiện chỉ có bốn bậc giá thăng phẩm; lên Thiên phẩm nhận Yêu Đan cực phẩm, chưa nhận Tinh Hạch thay (đề xuất, S10).

**Ví dụ để kiểm tra** (Thanh Phong Kiếm, Thân Pháp 16, Lực Đạo 11):

| Trạng thái | Bậc ăn theo | Công |
|---|---|---|
| Phàm +0 | Thân Pháp D, Lực Đạo E | 126,9 |
| Phàm +5 | Thân Pháp D, Lực Đạo E | 177,6 |
| Linh +5 (sau thăng phẩm) | Thân Pháp C, Lực Đạo D | 261,6 |

Từ +0 lên +5 tốn 3.500 Linh Thạch và 11 Cường Hóa Thạch hạ phẩm; thăng Linh phẩm tốn thêm 3 Tinh Thiết, 1 Yêu Đan hạ phẩm, 1.000 Linh Thạch.

## 8. Đan Phòng và hồ lô (S10-02)

**Luyện đan**

- Công thức (`RecipeData`, `station = alchemy`) có sẵn hoặc mở theo cột `unlock`. Công thức chưa mở thì không hiện.
- Ba mức chất lượng là ba dòng công thức: `rcp_<đan>_0`, `_1`, `_2` (hạ, trung, thượng phẩm). Mức trung cần gấp đôi nguyên liệu, mức thượng gấp ba; Linh Thạch cũng vậy (đề xuất, S10). Tẩy Tủy Đan và dược dẫn chỉ có một mức.
- Đan ra có `grade` = chất lượng. Độ mạnh: hạ × 1,0; trung × 1,5; thượng × 2,0 (nhân vào độ lớn của hiệu ứng, không nhân thời gian).
- UI: chọn công thức → chọn chất lượng → chọn số lượng → hiện nguyên liệu "có / cần" → luyện.

**Buff:** mỗi buff đăng ký modifier với nguồn `buff:<id>`. Dùng lại cùng loại thì làm mới thời gian, không cộng dồn.

**Hồ lô**

- Thêm lượt bằng Linh Quả Tử, tăng độ hồi bằng Linh Lộ (mỗi Linh Lộ +5%, tối đa 60%): [du-lieu.md](../du-lieu.md), mục 5.10.
- **Dược dẫn:** 2 ô, gắn hoặc tháo ở Linh Đài; không mất khi dùng. Đề xuất: chỉ **lượt uống đầu tiên sau mỗi lần nghỉ** áp buff của dược dẫn, như bình pha của Elden Ring. Buff áp tại mốc trừ lượt ([chien-dau.md](chien-dau.md), mục 9). Hai ô không pha cùng một loại; `GameState.additives` giữ ID, `additives_ready` cho biết lượt đầu còn hay không, và đang pha thì không bán được (S10).
- **UI:** nút "Hồ lô" trong menu Linh Đài: Linh Quả Tử, Linh Lộ, hai ô dược dẫn. Danh sách chọn của mỗi ô không có món đang pha ở ô kia.
- Dược dẫn cùng danh vọng phe là thứ cắt đầu tiên nếu Giai đoạn 2 trễ (kế hoạch sprint).

## 9. Cửa hàng (S10-03)

- Hàng theo từng người bán (`VendorData`): giá (trống là giá của vật phẩm), số lượng (`stock`, −1 là không giới hạn), bổ sung hàng (`never` hoặc `rest`). Số còn lại của từng món được lưu.
- **Mua:** chọn số lượng (nhiều nhất tới mức đủ tiền, còn hàng), hiện tổng giá; xác nhận. Phép, Bí Kỹ đã học thì không bán lần nữa.
- **Bán:** mọi thứ trừ vật phẩm truyện và đồ đang mặc; giá bán = 1/4 giá, làm tròn xuống ([du-lieu.md](../du-lieu.md), mục 5.12). Vật phẩm giá 0 không bán được; phép đang ở Tâm Khiếu, Bí Kỹ đang gắn vào vũ khí, dược dẫn đang pha cũng vậy. Bán đồ đã cường hóa hoặc trên Phàm phẩm thì hỏi xác nhận lần nữa.
- Đồ đã bán không mua lại được (chưa có mục mua lại).
- **UI:** hai tab Mua, Bán, đổi bằng Q, E hoặc LB, RB; 0,3 giây đầu chưa nhận, vì E và RB cũng là nút tương tác vừa bấm để mở màn. Giữ → hoặc ← thì số lượng tự chạy. Món trên bậc thấp nhất có ghi phẩm hoặc chất lượng ở cuối dòng.

## 10. Rơi đồ (S10-04)

- **Linh Thạch:** khi nhận `enemy_killed`, cộng theo [du-lieu.md](../du-lieu.md), mục 5.9.
- **Bảng rơi đồ:** mỗi dòng không có `group` tung riêng theo `chance`. Các dòng cùng `group` rơi **tối đa 1 món**: tung một số ngẫu nhiên r trong [0, 1), trừ dần `chance` của từng dòng, dòng nào làm r âm thì rơi; tổng `chance` của nhóm dưới 1 thì phần còn lại là không rơi gì.
- Modifier `item_drop_mult` (Cơ Duyên, ngọc bội) nhân vào `chance`, tối đa 1. Điểm thu thập cũng tính.
- Dùng một `RandomNumberGenerator` truyền vào, để test tự động đặt được `seed`.
- **Đồ rơi** hiện thành đốm sáng tại chỗ quái chết, giữ mọi món của lần rơi đó; vật phẩm truyện sáng hơn. Đề xuất: chạm là nhặt (tới gần 1 m, sau khi rơi 0,35 giây). Vật phẩm truyện không nhặt thì 3 giây sau tự bay về người chơi, để không ai lỡ món cần cho đột phá (đề xuất, S10). HUD hiện thông báo nhặt ở bên phải, dưới số Linh Thạch, tối đa 3 dòng, mỗi dòng 2,5 giây.

## 11. Điểm thu thập (S10-05)

- Node `GatherPoint` trong `objects/`: `uid` dạng `gather_<khu>_<số>`, bảng rơi đồ, cờ `rare`.
- Tương tác → động tác 0,6 giây → nhận đồ theo bảng rơi. Tới 0,4 giây mới có đồ: né hoặc trúng đòn trước đó thì chưa được gì và điểm còn nguyên (đề xuất, S10).
- **Điểm thường:** ghi vào `GameState.gathered_temp`; danh sách này xóa khi nghỉ Linh Đài, nên điểm hồi lại.
- **Điểm hiếm:** ghi vào cờ `GameState.flags[uid]`, không bao giờ hồi (thiết kế).

## 12. Vạn Thú Lục (S10-06)

- `GameState.bestiary[enemy_id]` đếm số con đã hạ, cập nhật khi nhận `enemy_killed`.

| Mốc | Mở ra |
|---|---|
| 1 | Trang của loài: tên, hình, lời kể (`bestiary_text`) |
| 10 | Điểm yếu, kháng, các món có thể rơi |
| 30 | Sát thương lên loài đó × 1,05 |

- Mốc 30 không phải modifier chung: `DamageCalculator` kiểm tra số con đã hạ của đúng loài mục tiêu.
- Loài chưa gặp hiện "???"; danh sách xếp theo Hồi, trong một Hồi thì theo thứ tự trong tab `enemies`, boss sau cùng.
- **UI:** nút "Vạn Thú Lục" trong menu tạm dừng. Tới mốc nào thì HUD báo tên loài; mốc chưa tới ghi còn phải hạ bao nhiêu con.

## 13. Dữ liệu thử (S9-08, S10-08)

Nhập vào bảng tính theo cột ở [du-lieu.md](../du-lieu.md), mục 4. Tất cả là v0.

**10 vũ khí** (từ S12B đại đao dùng bộ đòn `dai_dao`, côn dùng `con`; kiếm, song đoản, thương dùng `kiem`):

| ID | Tên | Loại | Phẩm | Công gốc | Nặng | Yêu cầu | Ăn theo | Hệ | Bí Kỹ mặc định | Dùng để thử |
|---|---|---|---|---|---|---|---|---|---|---|
| `wpn_thanh_phong_kiem` | Thanh Phong Kiếm | `kiem` | 0 | 100 | 4 | `than_phap:12` | `than_phap:D;luc_dao:E` | `vat_ly` | `art_nhat_thiem` | Kiếm Khách |
| `wpn_khai_son_dao` | Khai Sơn Đao | `dai_dao` | 0 | 130 | 10 | `luc_dao:16` | `luc_dao:D` | `vat_ly` | `art_ba_dao_tram` | Võ Phu; phạt thiếu yêu cầu |
| `wpn_kiem_ngan` | Đoản Kiếm | `kiem` | 0 | 80 | 2 | `than_phap:9` | `than_phap:D` | `vat_ly` | `art_phong_bo` | Đạo Sĩ |
| `wpn_thien_truong` | Thiền Trượng | `con` | 0 | 110 | 7 | `luc_dao:12;tin_niem:10` | `luc_dao:E;tin_niem:D` | `vat_ly` | `art_kim_cang_quyen` | Tăng Nhân |
| `wpn_song_doan_dao` | Song Đoản Đao | `song_doan` | 0 | 85 | 4.5 | `than_phap:12;co_duyen:12` | `than_phap:E;co_duyen:D` | `vat_ly` | `art_huyet_anh` | Thợ Săn Yêu |
| `wpn_gay_go` | Gậy Gỗ | `con` | 0 | 70 | 3 | — | `luc_dao:E;than_phap:E` | `vat_ly` | — | Vô Căn |
| `wpn_doan_kiem` | Đoạn Kiếm | `kiem` | 0 | 90 | 3.5 | — | `cao_nhat:D` | `vat_ly` | — | Khóa `cao_nhat` |
| `wpn_lam_thuy_kiem` | Lam Thủy Kiếm | `kiem` | 1 | 100 | 4 | `than_phap:14` | `than_phap:D;ngo_tinh:E` | `thuy` | `art_luu_van_kiem_y` | Phẩm Linh, hệ Thủy |
| `wpn_hoang_tho_con` | Hoàng Thổ Côn | `con` | 0 | 115 | 8 | `luc_dao:14` | `luc_dao:D` | `tho` | `art_kim_cang_quyen` | Khắc hệ với Hà Bá |
| `wpn_truy_hon_thuong` | Truy Hồn Thương | `thuong` | 0 | 105 | 6 | `luc_dao:11;than_phap:11` | `luc_dao:E;than_phap:E` | `vat_ly` | `art_phong_bo` | Loại thương |

**6 Bí Kỹ** (`SkillData`, `kind = art`); sáu cái thêm ở S12B nằm trong [cong-phap.md](cong-phap.md), mục 3:

| ID | Tên | Loại vũ khí | Linh Lực | Đòn | Tác dụng |
|---|---|---|---|---|---|
| `art_nhat_thiem` | Nhất Thiểm | `kiem;song_doan` | 20 | `atk_nhat_thiem` | Lướt 4 m chém xuyên ([chien-dau.md](chien-dau.md), mục 4) |
| `art_ba_dao_tram` | Bá Đao Trảm | `dai_dao;con` | 25 | `atk_ba_dao_tram` | Bổ dọc: hệ số đòn 2,0, Thế 60 |
| `art_huyet_anh` | Huyết Ảnh | `song_doan;kiem` | 18 | `atk_huyet_anh` | 4 nhát nhanh, mỗi nhát hệ số 0,5; mỗi nhát tích chảy máu gấp đôi (S13) |
| `art_kim_cang_quyen` | Kim Cang Quyền | `con;thuong` | 22 | `atk_kim_cang_quyen` | Đấm chấn vùng 2 m, Thế 70; tích chấn động gấp 2,5, một đòn đủ làm quái thường choáng (S13) |
| `art_phong_bo` | Phong Bộ | (mọi loại) | 10 | `atk_phong_bo` | Lùi nhanh 3 m, bất tử 0,25 giây |
| `art_luu_van_kiem_y` | Lưu Vân Kiếm Ý | `kiem` | 30 | `atk_luu_van_kiem_y` | 3 luồng kiếm khí bay 8 m, mỗi luồng hệ số 0,8 |

**8 phép** (`SkillData`, `kind = spell`); ba phép thêm ở S12B nằm trong [cong-phap.md](cong-phap.md), mục 4:

| ID | Tên | Hệ | Khiếu | Linh Lực | Sức mạnh gốc | Yêu cầu | Tác dụng |
|---|---|---|---|---|---|---|---|
| `spl_hoa_phu` | Hỏa Phù | `dao_thuat` | 1 | 15 | 90 | `ngo_tinh:12` | Phù bay thẳng, hệ Hỏa ([chien-dau.md](chien-dau.md), mục 10) |
| `spl_chuong_tam_loi` | Chưởng Tâm Lôi | `dao_thuat` | 2 | 28 | 140 | `ngo_tinh:18` | Sét đánh xuống mục tiêu tự nhắm, hệ Kim |
| `spl_kim_quang_ho_the` | Kim Quang Hộ Thể | `phat_an` | 1 | 25 | — | `tin_niem:13` | `damage_taken_mult:-20%` trong 20 giây |
| `spl_hoi_xuan_an` | Hồi Xuân Ấn | `phat_an` | 2 | 40 | — | `tin_niem:15` | Hồi 30% Khí Huyết tối đa trong 3 giây |
| `spl_su_tu_hong` | Sư Tử Hống | `phat_an` | 1 | 30 | 80 | `tin_niem:18`; Đạo Tâm ≥ +30 | Sóng âm bán kính 3 m, Thế cao; thử ngưỡng Đạo Tâm |
| `spl_phe_huyet_trao` | Phệ Huyết Trảo | `ma_cong` | 1 | 0, đốt 5% Khí Huyết | 100 | `co_duyen:12` | Vuốt tầm 2,5 m, hồi Khí Huyết bằng 20% sát thương gây ra |
| `spl_phi_tieu_phu` | Phi Tiêu Phù | `bach_gia` | 1 | 8 | 35 | `co_duyen:8` | 3 phi tiêu xòe 15° |
| `spl_an_than_phu` | Ẩn Thân Phù | `bach_gia` | 1 | 20 | — | `co_duyen:10` | 10 giây: quái cách hơn 4 m mất dấu |

**6 ngọc bội** (mỗi món nặng 0,5):

| ID | Tên | Modifier |
|---|---|---|
| `tsm_huyet_ngoc` | Huyết Ngọc Bội | `max_health:+5%` |
| `tsm_kim_thiem` | Kim Thiềm Bội | `linh_thach_drop_mult:+10%` |
| `tsm_phong_linh` | Phong Linh Bội | `max_equip_load:+15%` |
| `tsm_long_lan` | Long Lân Bội | `resist_hoa:+0.15` (kháng có gốc 0 nên dùng cộng phẳng, không dùng %) |
| `tsm_tinh_tam` | Tĩnh Tâm Bội | `stamina_regen_mult:+15%` |
| `tsm_kiem_y` | Kiếm Ý Bội | `physical_damage_mult:+8%` |

**3 pháp khí, 2 pháp bảo**

| ID | Tên | Hệ hoặc hồi chiêu | Ăn theo | Yêu cầu | Nặng | Tác dụng |
|---|---|---|---|---|---|---|
| `cat_phat_tran` | Phất Trần | `dao_thuat` | `ngo_tinh:C` | `ngo_tinh:10` | 1.5 | `power` 1.0 |
| `cat_trang_hat` | Tràng Hạt | `phat_an` | `tin_niem:C` | `tin_niem:10` | 1 | `power` 1.0 |
| `cat_huyet_tram` | Huyết Trâm | `ma_cong` | `co_duyen:C` | `co_duyen:12` | 1 | `power` 1.0 |
| `tool_dinh_than_phu` | Định Thân Phù | 30 giây | — | — | — | Giữ quái thường đứng yên 3 giây; kẻ chưa thấy người chơi thì lúc cử động lại mới đuổi theo (đề xuất, S9); boss 1,5 giây, mỗi lần dùng trong cùng trận giảm 0,5 giây |
| `tool_ho_tam_kinh` | Hộ Tâm Kính | 120 giây | — | — | — | Trong 20 giây, đòn chí mạng đầu tiên để lại 1 Khí Huyết |

**Giáp: đồ khởi đầu và 3 bộ**

| Bộ | Mũ | Thân | Hộ uyển | Hài | Tổng phòng ngự | Tổng nặng |
|---|---|---|---|---|---|---|
| Tử Tù | — | `arm_tu_tu_than` 6 / 4 | — | — | 6 | 4 |
| Ngư Phủ `ngu_phu` | `arm_ngu_phu_dau` 2 / 1 | `arm_ngu_phu_than` 5 / 3 | `arm_ngu_phu_tay` 2 / 1 | `arm_ngu_phu_chan` 3 / 2 | 12 | 7 |
| Chấp Pháp `chap_phap` | `arm_chap_phap_dau` 5 / 3 | `arm_chap_phap_than` 12 / 8 | `arm_chap_phap_tay` 4 / 2.5 | `arm_chap_phap_chan` 6 / 4 | 27 | 17.5 |
| Thiết Giáp `thiet_giap` | `arm_thiet_giap_dau` 8 / 6 | `arm_thiet_giap_than` 18 / 15 | `arm_thiet_giap_tay` 6 / 5 | `arm_thiet_giap_chan` 9 / 7 | 41 | 33 |

Mỗi ô ghi "phòng ngự / nặng". Kháng: Áo Ngư Phủ `thuy:0.05`, Giáp Chấp Pháp `kim:0.05`.

**6 đan, 2 dược dẫn, túi Linh Thạch** (`ConsumableData`; độ lớn ghi ở mức hạ phẩm). S9 đã nhập Hồi Xuân Đan, Tụ Linh Đan, Tẩy Tủy Đan, Túi Linh Thạch để vòng chọn có đồ mà thử; còn lại nhập ở S10:

| ID | Tên | `kind` | Tác dụng | Giá |
|---|---|---|---|---|
| `con_hoi_xuan_dan` | Hồi Xuân Đan | `pill` | Hồi 20% Khí Huyết tối đa trong 10 giây | 300 |
| `con_tu_linh_dan` | Tụ Linh Đan | `pill` | Hồi 40 Linh Lực | 250 |
| `con_kim_cuong_dan` | Kim Cương Đan | `pill` | `damage_taken_mult:-10%` trong 60 giây | 400 |
| `con_khinh_than_dan` | Khinh Thân Đan | `pill` | `dodge_stamina_mult:-25%` trong 60 giây | 400 |
| `con_khang_hoa_dan` | Kháng Hỏa Đan | `pill` | `resist_hoa:+0.2` trong 60 giây | 300 |
| `con_tay_tuy_dan` | Tẩy Tủy Đan | `pill` | Đặt lại điểm ([nhan-vat-va-tien-trien.md](nhan-vat-va-tien-trien.md), mục 8) | 0 |
| `add_cuong_luc` | Cường Lực Dẫn | `additive` | `damage_mult:+10%` trong 30 giây | 1.200 |
| `add_ho_the` | Hộ Thể Dẫn | `additive` | `damage_taken_mult:-10%` trong 30 giây | 1.200 |
| `con_tui_linh_thach` | Túi Linh Thạch | `bag` | +2.000 Linh Thạch | 0 |

**Nguyên liệu và vật phẩm truyện**

| ID | Tên | Phẩm | Nguồn ở bản thử | Giá |
|---|---|---|---|---|
| `mat_hac_thiet` | Hắc Thiết | 0 | Mỏ, Thủy tặc, cửa hàng | 150 |
| `mat_tinh_thiet` | Tinh Thiết | 1 | Hà Bá | 800 |
| `mat_cuong_hoa_thach_ha` | Cường Hóa Thạch hạ phẩm | 0 | Quái, mỏ, cửa hàng, rèn từ Hắc Thiết | 400 |
| `mat_cuong_hoa_thach_trung`, `mat_cuong_hoa_thach_thuong` | Cường Hóa Thạch trung, thượng phẩm | 1, 2 | Chưa có ở bản thử | — |
| `mat_yeu_dan_ha` | Yêu Đan hạ phẩm | 0 | Hà Bá, thủy quỷ | 600 |
| `mat_linh_chi` | Linh Chi | 0 | Điểm hái, cửa hàng | 80 |
| `mat_huyet_sam` | Huyết Sâm | 1 | Điểm hái hiếm | 300 |
| `mat_tay_tuy_thao` | Tẩy Tủy Thảo | 2 | 1 điểm hái hiếm | 0 |
| `mat_hon_thach_thuy` | Hồn Thạch Thủy | 1 | Nhiệm vụ "Tiếng sáo trong lau" | 0 |
| `key_tinh_hach_ha_ba` | Tinh Hạch Hà Bá | — | Hà Bá | 0 |
| `key_linh_qua_tu` | Linh Quả Tử | — | Tín vật, rương | 0 |
| `key_linh_lo` | Linh Lộ | — | Rương | 0 |

**Công thức**

| ID | Lò | Ra | Nguyên liệu | Linh Thạch | Mở khi |
|---|---|---|---|---|---|
| `rcp_hoi_xuan_dan_0` | `alchemy` | `con_hoi_xuan_dan` ×1 | `mat_linh_chi:2` | 0 | Có sẵn |
| `rcp_tu_linh_dan_0` | `alchemy` | `con_tu_linh_dan` ×1 | `mat_linh_chi:3` | 0 | Có sẵn |
| `rcp_kim_cuong_dan_0` | `alchemy` | `con_kim_cuong_dan` ×1 | `mat_huyet_sam:1;mat_hac_thiet:1` | 50 | Có sẵn |
| `rcp_khinh_than_dan_0` | `alchemy` | `con_khinh_than_dan` ×1 | `mat_linh_chi:2;mat_huyet_sam:1` | 50 | Có sẵn |
| `rcp_khang_hoa_dan_0` | `alchemy` | `con_khang_hoa_dan` ×1 | `mat_linh_chi:2;mat_yeu_dan_ha:1` | 50 | Có sẵn |
| `rcp_tay_tuy_dan_0` | `alchemy` | `con_tay_tuy_dan` ×1 | `mat_tay_tuy_thao:1;mat_huyet_sam:2` | 500 | Có sẵn ở bản thử |
| `rcp_add_cuong_luc` | `alchemy` | `add_cuong_luc` ×1 | `mat_yeu_dan_ha:1;mat_huyet_sam:1` | 300 | Có sẵn |
| `rcp_add_ho_the` | `alchemy` | `add_ho_the` ×1 | `mat_yeu_dan_ha:1;mat_hac_thiet:2` | 300 | Có sẵn |
| `rcp_cuong_hoa_thach_ha` | `forge` | `mat_cuong_hoa_thach_ha` ×1 | `mat_hac_thiet:2` | 50 | `f_hd_thiet_ty` |

Năm đan đầu có thêm dòng `_1` và `_2` (nguyên liệu và Linh Thạch × 2 và × 3).

**Bảng rơi đồ**

| `table_id` | `item` | `chance` | `min_count`–`max_count` | `group` |
|---|---|---|---|---|
| `loot_thuy_tac` | `mat_hac_thiet` | 0.30 | 1–1 | |
| `loot_thuy_tac` | `mat_cuong_hoa_thach_ha` | 0.15 | 1–1 | |
| `loot_thuy_tac` | `con_hoi_xuan_dan` | 0.05 | 1–1 | |
| `loot_thuy_tac_tinh_anh` (đề xuất, S10) | `mat_cuong_hoa_thach_ha` | 1.00 | 1–2 | |
| `loot_thuy_tac_tinh_anh` | `mat_hac_thiet` | 0.60 | 1–2 | |
| `loot_thuy_tac_tinh_anh` | `con_hoi_xuan_dan` | 0.25 | 1–1 | |
| `loot_linh_chap_phap` | `mat_cuong_hoa_thach_ha` | 0.20 | 1–1 | |
| `loot_linh_chap_phap` | 4 món bộ Chấp Pháp | 0.03 mỗi món (giáp thân 0.02) | 1–1 | `giap` |
| `loot_thuy_quy` | `mat_yeu_dan_ha` | 0.50 | 1–1 | |
| `loot_thuy_quy` | `mat_cuong_hoa_thach_ha` | 1.00 | 1–2 | |
| `loot_ha_ba` | `key_tinh_hach_ha_ba` | 1.00 | 1–1 | |
| `loot_ha_ba` | `mat_tinh_thiet` | 1.00 | 3–3 | |
| `loot_ha_ba` | `mat_yeu_dan_ha` | 1.00 | 1–1 | |
| `loot_gather_mo_sat` | `mat_hac_thiet` | 1.00 | 1–2 | |
| `loot_gather_mo_sat` | `mat_cuong_hoa_thach_ha` | 0.25 | 1–1 | |
| `loot_gather_linh_chi` | `mat_linh_chi` | 1.00 | 1–2 | |
| `loot_gather_huyet_sam` | `mat_huyet_sam` | 1.00 | 1–1 | (điểm hiếm) |
| `loot_gather_tay_tuy` | `mat_tay_tuy_thao` | 1.00 | 1–1 | (điểm hiếm) |

Hạ Hà Bá cho vừa đủ nguyên liệu thăng Linh phẩm, để vòng chơi của cổng M2 (đánh → rèn) đi trọn.

**Người bán `vnd_cho_trai`** (chợ trại)

| `item` | Giá | `stock` | `restock` |
|---|---|---|---|
| `con_hoi_xuan_dan` | 300 | 5 | `rest` |
| `con_tu_linh_dan` | 250 | 5 | `rest` |
| `mat_cuong_hoa_thach_ha` | 400 | 10 | `rest` |
| `mat_linh_chi` | 80 | −1 | `never` |
| `mat_hac_thiet` | 150 | −1 | `never` |
| `spl_phi_tieu_phu` | 1.500 | 1 | `never` |
| `tsm_kim_thiem` | 2.500 | 1 | `never` |
| 4 món bộ Ngư Phủ | 600–900 | 1 | `never` |

**Giá trang bị** (đề xuất, S10; quyết định giá bán lại = 1/4): vũ khí Phàm 200–1.800, Lam Thủy Kiếm 3.000; bộ Ngư Phủ 2.800, Chấp Pháp 4.500, Thiết Giáp 7.700 cả bộ; ngọc bội 2.000–3.200; pháp khí 1.500; pháp bảo 3.000–4.000. Đồ khởi đầu của Tử Tù và Đoạn Kiếm không có giá nên không bán được. Số từng món ở `data/csv/`.

## 14. Chỉ tiêu chấp nhận

Ngoài checklist cuối S9 và S10 trong [kế hoạch sprint](../sprint-gd0-gd2.md):

- [x] Công của Thanh Phong Kiếm khớp bảng ở mục 7 (sai số dưới 0,1) (`test_crafting`).
- [x] Kiếm Khách cầm Khai Sơn Đao (thiếu Lực Đạo 16): có cảnh báo; công 130 × 0,6 = 78; tốc độ đánh × 0,85 (`test_gear`).
- [x] Kiểu né theo tải trọng của Kiếm Khách (tối đa 54): Thanh Phong Kiếm + Áo Tử Tù = 8 → nhanh; + bộ Chấp Pháp thay áo = 21,5 → thường; + bộ Thiết Giáp = 37 → thường; thêm Khai Sơn Đao làm vũ khí 2 = 47 → nặng (`test_gear`).
- [x] Đạo Sĩ (tối đa 48) mặc bộ Thiết Giáp, cầm Khai Sơn Đao và Hoàng Thổ Côn, đeo Phất Trần = 52,5 → quá tải: không né, đi bộ (`test_gear`).
- [ ] Đánh lại Hà Bá với né nhanh, thường và nặng: thắng được cả ba (máy đã thắng cả ba, `test_duel`); né nặng khó hơn rõ (chờ người chơi thử).
- [x] Hoàng Thổ Côn đánh Hà Bá: sát thương × 1,25 so với vũ khí vật lý cùng sức công (`test_gear`).
- [x] Bán Hồi Xuân Đan (giá 300) được 75 Linh Thạch (`test_crafting`).
- [x] Bảng rơi có `group`: thử 10.000 lần với `seed` cố định, không lần nào rơi 2 món giáp Chấp Pháp (`test_crafting`).
- [x] Hạ 30 Thủy tặc: sát thương lên Thủy tặc × 1,05, lên lính Chấp Pháp không đổi (`test_crafting`).
- [x] Điểm thu thập thường hồi lại sau khi nghỉ; điểm hiếm không (`test_crafting`).

## 15. Câu hỏi mở

- Bí Kỹ: học một lần dùng cho mọi vũ khí (đề xuất) hay mỗi bản chỉ lắp được một vũ khí?
- Dược dẫn: chỉ lượt uống đầu sau khi nghỉ (đề xuất) hay mọi lượt?
- Đồ rơi: chạm là nhặt (đề xuất) hay phải bấm Tương tác?
- Phú Linh chia đôi sát thương (vật lý và hệ) như Elden Ring, hay giữ cách đổi toàn bộ?
