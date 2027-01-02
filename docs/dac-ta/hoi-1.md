# Đặc tả: Kịch bản Hồi 1

> **Mục đích:** kịch bản Hồi 1 "Lau sậy mịt mù, Thủy Trại tụ anh hùng": từng cảnh, chủ tuyến, ba huynh đệ, phụ tuyến, tên mới, cờ.
> **Dùng khi:** dựng khu và viết thoại của Hồi 1 (S16, S17, S18); tra một cái tên, một cờ của Hồi 1.
> **Cập nhật:** 02/01/2027
> **Nguồn:** [thiet-ke.md](../thiet-ke.md), "Thế giới & cốt truyện", "Sơn trại, 12 huynh đệ & 108 Tinh Phách"; [sprint-gd3-gd4.md](../sprint-gd3-gd4.md), S13 tới S18. Bản đồ của các khu: [khu-hoi-1.md](khu-hoi-1.md).

**Cả tài liệu này là đề xuất (S13), chờ bạn duyệt.** Phần lấy nguyên từ thiết kế ghi *(thiết kế)*. Lời thoại ở đây chỉ là câu then chốt để thấy giọng; thoại đủ viết ở S16 tới S18.

## 1. Đường đi của Hồi

```text
Phù Quan Trạch ──đò──► Ngoại Trạch ──► Tụ Nghĩa Trại ──► Nội Trạch ──► Hắc Thủy Vực ──► Tàn Kỳ Nguyên
                          │   ▲            ▲                 │              │
                          ▼   └─lối tắt────┼─────────────────┘              │
                       Thảo Thị            └──────────lối tắt───────────────┘
```

| Khu | `area_id` | Là nơi nào | Vật mốc |
|---|---|---|---|
| Ngoại Trạch | `h1_ngoai_trach` | Đầm ngoài: bãi lau, bãi dân chài, làng cháy | Cột lưới của Vạn Lau |
| Thảo Thị | `h1_thao_thi` | Chợ tán tu ở đầu đầm, dựng trên sàn gỗ | Cái cân treo giữa chợ |
| Tụ Nghĩa Trại | `h1_tu_nghia_trai` | Trại hoang trên gò, sau là nhà | Tụ Nghĩa Sảnh và cột cờ |
| Nội Trạch | `h1_noi_trach` | Đầm trong: đê đá gãy, rừng đước, hang nước | Miếu Hà Bá ngập nửa |
| Hắc Thủy Vực | `h1_hac_thuy` | Nước đen quanh chỗ Hà Bá nằm | Hai hàng cọc hiến tế |
| Tàn Kỳ Nguyên | `h1_tan_ky_nguyen` | Chiến trường ba nghìn năm trước *(thiết kế)* | Cây hòe Lão Hòe; đại kích cắm đất |

- Người chơi: cấp khoảng 5 khi vào, khoảng 20 khi ra; Điểm Tinh, qua Thiên Kiếp I thì lên Liên Tú.
- Cả Hồi 1,5–2 giờ. Số phút từng khu đo ở [khu-hoi-1.md](khu-hoi-1.md), mục 5.

## 2. Chuyện đằng sau

Người chơi không được nghe một lượt; nó lộ ra qua từng người.

- **Nước đầm hóa đen từ mười năm trước.** Đan Minh ở thượng nguồn đổ bã đan xuống sông. Bã đan là linh khí ô uế; Hà Bá nuốt để giữ nước trong, nuốt mãi thì điên.
- **Bách Thảo Ông biết.** Ông viết đơn kêu, Đan Minh tước danh ông.
- **Quan Tuần Hà thu "thuế cá"** của dân chài, rồi thu luôn người: mỗi rằm một thuyền người đưa cho Hà Bá ăn, gọi là lễ. Nhờ vậy ngài không lên bờ, thuế vẫn đủ.
- **Vạn Lau**, làng chài lớn nhất, không chịu nộp người. Ba năm trước làng bị đốt. Người sống sót tách làm hai:
  - Theo **Lão Ngư** trốn trong lau, vớt người, chia nhau ăn. Quan gọi họ là thủy tặc.
  - Theo **Sẹo Cả** đội khăn đỏ, chiếm trại hoang, bắt người qua đầm nộp thay cho người nhà mình. Họ là thủy tặc thật, và là quái của Hồi này.
- Cả hai bên từng kéo chung một tấm lưới. Lão Ngư là cha vợ của Sẹo Cả.

Chủ đề của Hồi: ai cũng bị bức. Khác nhau ở chỗ bị bức rồi thì làm gì.

## 3. Chủ tuyến: "Tụ nghĩa"

`qst_chinh_h1_tu_nghia`, bảy bước. Nhật ký ghi "Chủ tuyến · Hồi 1 · bước 3/7".

| Bước | Dòng trong nhật ký | Khu | Xong khi |
|---|---|---|---|
| 1 | Tìm người trong lau | Ngoại Trạch | Nói chuyện với Lão Ngư ở bãi Vạn Lau |
| 2 | Tới Làng Cháy, tìm người sống | Ngoại Trạch | Hạ toán khăn đỏ, cứu Dân Chài |
| 3 | Chiếm trại hoang trên gò | Tụ Nghĩa Trại | Hạ Sẹo Cả, dựng cờ |
| 4 | Người trên đê đá | Nội Trạch | Qua được trận Lạc Sương |
| 5 | Lấy Chìa Đá Cổ trong miếu | Nội Trạch | Có `key_chia_da_co` |
| 6 | Hỏi Hà Bá cho ra lẽ | Hắc Thủy Vực | Hạ Hắc Thủy Hà Bá, lấy Tinh Hạch |
| 7 | Vượt Thiên Kiếp | Tụ Nghĩa Trại | Lên Liên Tú ở Linh Đài Tụ Nghĩa |

Xong bước 7 thì mở nhiệm vụ di tích "Cờ không gió" (mục 6) và lối tới Tàn Kỳ Nguyên.

## 4. Từng cảnh

Mỗi cảnh ghi: ở đâu, chuyện gì, câu then chốt, cờ bật khi xong.

### Cảnh 1. Mắc lau

Ngoại Trạch, Bến Lau. Đò mắc vào lau, dây kéo đứt. Một toán khăn đỏ ba người đợi sẵn, thuyền nào trôi qua cũng vớt.

- Thua hay thắng, sương dày lên và có tiếng chèo. **Lão Ngư** tới bằng thuyền nan.
- Lão Ngư: "Áo tử tù mà còn thở. Quan trên đài dạo này lười tay rồi."
- Lão Ngư: "Lên đi. Trên đầm này, người chết trôi thì nhiều. Người sống trôi thì lão vớt."
- Cờ `f_h1_duoc_cuu`.

### Cảnh 2. Bãi Vạn Lau

Chỗ dân chài trốn: lưới phơi trên cột tre, sáu cái bếp, không ai thắp đèn. Linh Đài thứ nhất ở đây. **Đăng Nhi** ngồi bên Linh Đài, không ai khác nhìn thấy cô.

- Lão Ngư kể về khăn đỏ: "Chúng nó bắt người nộp cho Hà Bá, để Hà Bá tha người nhà chúng nó. Thằng đứng đầu, lão gả con gái cho nó."
- Người chơi được hỏi muốn gì: "Một chỗ nằm." / "Một con thuyền." / "Trại của chúng ở đâu?" Câu nào cũng dẫn sang cảnh 3; Lão Ngư nhớ câu đã chọn và nhắc lại ở cảnh 5.
- Cờ `f_h1_gap_lao_ngu`.

### Cảnh 3. Làng Cháy

Nền nhà còn đó, cột than còn đó, cối đá còn đó. Khăn đỏ đang lục đồ. Trong hầm thóc có một Dân Chài trốn ba ngày.

- Dân Chài: "Ba năm rồi tôi mới dám về lấy cái cối. Về đúng hôm chúng nó cũng về."
- Ở cối đá có chữ: "Vạn Lau, năm thứ sáu không nộp người."
- Cờ `f_h1_lang_chay`. Từ đây Dân Chài có mặt ở trại sau khi chiếm.

### Cảnh 4. Trại hoang

Tụ Nghĩa Trại, lúc còn của khăn đỏ. Cổng tây chắn cọc, đường vào là sườn gò; cổng nước ở phía đông cài then. Trong lò rèn có người bị xích vào đe: **Thiết Tý**.

- **Sẹo Cả**, thủy tặc tinh anh: "Cha vợ ta sai ngươi tới? Ông ấy còn sống à." Câu này làm hắn chậm nửa nhịp: đòn đầu hụt.
- Hạ xong, Sẹo Cả không chết ngay: "Rằm này tới lượt con ta. Ta cần một người lạ. Ngươi vừa hay đi ngang." Lựa chọn nhỏ: cho hắn rượu (+3 Đạo Tâm), hoặc không nói gì.
- Cờ `f_h1_ha_seo_ca`.

### Cảnh 5. Đặt tên

Dựng cờ thì cả bãi Vạn Lau chèo thuyền tới. Lão Ngư hỏi người vừa dựng cờ tên trại là gì, rồi tự trả lời.

- Lão Ngư: "Ba nghìn năm trước, có trăm lẻ tám người ngồi với nhau, chỗ ấy gọi là Tụ Nghĩa. Sách cấm nhắc. Lão thì không biết chữ."
- Nhắc lại câu ở cảnh 2: "Ngươi bảo chỉ cần một chỗ nằm. Giờ thì hơi rộng."
- Linh Đài Tụ Nghĩa sáng. Trại thành nhà: sạp, lò, đan phòng mở dần theo huynh đệ.
- Cờ `f_h1_tu_nghia_trai`.

### Cảnh 6. Người trên đê đá

Nội Trạch, giữa Đê Gãy. Mặt nước hai bên đê đóng băng dần. **Lạc Sương** đứng một mình, không mang quân.

- Lạc Sương: "Tử tù thứ mười bảy. Ngươi còn nợ một nhát chém."
- Trận đánh: **sống sót 60 giây, hoặc ép cô xuống nửa máu** *(thiết kế)*.
  - Sống sót: chuông trên Trạm Tuần Hà đổ, cô hạ kiếm. "Hết giờ. Hôm nay ta đuổi theo một người đã chết, và không tìm thấy."
  - Nửa máu: kiếm của cô nứt. Cô nhìn vết nứt, không nhìn người chơi. "Kiếm Chấp Pháp chỉ nứt khi người cầm đang ngờ." Rơi một mảnh băng, `key_manh_bang_kiem`, dùng lại ở Hồi 2.
- Cô không biết chuyện nộp người. Người chơi nói ra hay không đều được: nói thì cô đáp "Chấp Pháp Đường không có lễ ấy", và ở Hồi 2 cô đã đi tra.
- Cờ `f_h1_gap_lac_suong`; thêm `f_h1_lac_suong_nua_mau` hoặc `f_h1_noi_chuyen_le`.

### Cảnh 7. Miếu chìm

Miếu Hà Bá ngập tới bậc thứ ba. Tượng bị cào mất mặt: dân cào, không phải nước. Dưới tay tượng là Chìa Đá Cổ.

- Bia miếu: "Ngài ăn cái dơ của nước để người được uống." Dòng dưới, chữ khác tay, mới hơn: "Giờ ngài ăn người."
- Cờ `f_h1_chia_da`.

### Cảnh 8. Hàng cọc

Hắc Thủy Vực. Hai hàng cọc dẫn tới chỗ nước xoáy, cọc nào cũng buộc một mẩu vải áo. Mẩu cuối cùng là vải trẻ con, còn mới.

- Không ai nói gì ở cảnh này. Chỉ có tiếng nước và một chữ đọc được trên cọc cuối: "Con ta tên Mận."
- Mận là con Sẹo Cả. Nếu người chơi hạ Hà Bá thì em sống: ở trại sau cảnh 10 có một đứa bé ngồi cạnh Lão Ngư.

### Cảnh 9. Hắc Thủy Hà Bá

Trận boss ở [ke-dich-va-boss.md](ke-dich-va-boss.md), mục 7; bản cuối làm ở S17. Lời của Hà Bá, mỗi lúc một câu:

| Lúc | Câu |
|---|---|
| Vào trận | Đói… Nước đắng quá… |
| Sang phase 2 | Ai đổ vào sông ta? Ai đổ vào sông ta! |
| Chết | Trong rồi. |

- Nước đen rút thành nước trong quanh chỗ ngài nằm. Còn lại Tinh Hạch.
- Cờ `boss_ha_ba` *(đã có)*.

### Cảnh 10. Thiên Kiếp I

Về Linh Đài Tụ Nghĩa. Đăng Nhi: "Trời chưa giết được ngươi một lần. Giờ trời muốn thử lại cho đàng hoàng."

- Trận vượt sét làm ở S17-03. Cả trại đứng ngoài hiên nhìn; không ai chạy.
- Lên **Liên Tú**, chọn Thiên Phú.
- Cờ `f_h1_lien_tu`.

### Cảnh 11. Chén rượu, lá cờ

Đêm, sân trại. Bàn rượu đủ chén cho mọi người đang có mặt, và thừa đúng một chén. Lão Ngư: "Chén ấy để phần người chưa tới."

- Đăng Nhi đứng ngoài ánh lửa: "Phía bắc có một lá cờ vẫn bay. Ở đó ba nghìn năm nay không có gió."
- Lối sau Hắc Thủy Vực mở: Cổng Cờ, sang Tàn Kỳ Nguyên.
- Thẻ tên: "Hết Hồi 1". Người chơi vẫn đi tiếp được trong vùng.
- Cờ `f_h1_xong`.

### Cảnh 12. Dưới gốc hòe

Tàn Kỳ Nguyên, sau khi hết Hồi. **Lão Hòe** nói chậm, câu nào cũng có chỗ nghỉ.

- Lão Hòe: "Ngươi… bước nhẹ hơn lần trước." / "Lần trước nào?" / "À… Lão nhầm. Người đó… cầm cờ."
- Câu này là chỗ hé đầu tiên về tiền kiếp của tinh hồn. Không ai giải thích.
- Cờ `f_h1_gap_lao_hoe`.

## 5. Ba huynh đệ

Mời theo thứ tự nào cũng được. Mỗi người hai nhiệm vụ: mời lên trại, rồi chuyện riêng vì sao bị bức *(thiết kế)*. Chuyện riêng mở sau khi người đó đã lên trại và người chơi nghỉ ở Linh Đài một lần.

### Thiết Tý, thợ rèn tay sắt

| | Mời: "Bàn tay sắt" `qst_hd_thiet_ty` *(đã có)* | Chuyện riêng: "Khuôn còng" `qst_hd_thiet_ty_2` |
|---|---|---|
| Ở đâu | Lò rèn của trại | Trạm Tuần Hà, Nội Trạch |
| Chuyện gì | Khăn đỏ bắt ông rèn đao. Gỡ xích rồi ông không đi: lò này tốt | Mẫu còng khóa phép ở Trảm Tiên Đài là của ông. Khí Minh ép đúc thêm vạn bộ; ông chặt tay phải rồi bị đuổi vì tội trộm khuôn |
| Làm gì | Đem 3 Hắc Thiết | Lấy lại khuôn đúc trong kho trạm, đem về cho ông nấu chảy |
| Được gì | Lò Rèn của trại | 300 Linh Thạch, 2 Cường Hóa Thạch trung phẩm |
| Câu then chốt | "Xích này ta rèn. Ta biết nó gãy ở đâu. Ta chỉ chưa biết gãy rồi thì đi đâu." | "Ngươi đeo nó rồi. Nó chắc không?" |

Chuyện ông bị vu trộm khuôn để ngỏ tới Hồi 3, "minh oan cho Thiết Tý" *(thiết kế)*.

### Bách Thảo Ông, lão đan sư

| | Mời: "Thuốc không lấy tiền" `qst_hd_bach_thao` | Chuyện riêng: "Lá đơn thứ mười" `qst_hd_bach_thao_2` |
|---|---|---|
| Ở đâu | Cuối dãy sạp, Thảo Thị | Rừng Đước, Nội Trạch |
| Chuyện gì | Ông chữa không lấy tiền cho người uống phải nước đầm, hết thuốc trước khi hết người | Ông gửi Đan Minh chín lá đơn về bã đan. Người mang lá thứ mười là học trò ông, chưa về |
| Làm gì | Đem 2 Linh Chi, 1 Huyết Sâm | Tìm học trò trong Rừng Đước: chỉ còn túi vải và lá đơn chưa bóc |
| Lựa chọn | — | Đưa đơn và nói thật, hoặc giấu chuyện học trò đã chết. Nói thật: +5 Đạo Tâm, ông im ba ngày rồi lại nhóm bếp. Giấu: ông vẫn đợi |
| Được gì | Đan Phòng của trại | Đan phương, 3 Hồi Xuân Đan |
| Câu then chốt | "Đan Minh cấm lão xưng đan sư. Lão có xưng đâu, lão xưng là lang băm." | "Nó viết chữ xấu. Lão mắng hoài. Chữ này nắn nót quá, chắc nó biết đường xa." |

### Phi Ngư, lái đò

| | Mời: "Thuyền bị giữ" `qst_hd_phi_ngu` | Chuyện riêng: "Chuyến đò rằm" `qst_hd_phi_ngu_2` |
|---|---|---|
| Ở đâu | Bến sau Thảo Thị | Bãi Sáo, Ngoại Trạch |
| Chuyện gì | Thuyền của Phi Ngư bị khăn đỏ kéo vào Bãi Bè. Không thuyền thì là người đi bộ, mà người đi bộ thì không ai thuê | Ba năm trước Phi Ngư lái thuyền lễ, không biết trong khoang có ai. Em gái Phi Ngư ở trong khoang. Tiếng sáo trong lau là của cô |
| Làm gì | Lấy lại thuyền ở Bãi Bè | Kể cho Phi Ngư nghe kết cục của "Tiếng sáo trong lau" |
| Lựa chọn | — | Theo việc đã làm với hồn cô gái: giải thoát thì Phi Ngư thả cây sáo xuống nước; hấp thụ thì Phi Ngư vẫn ở lại trại, nhưng không hát nữa |
| Được gì | Bến Thuyền: đi nhanh giữa các bến trong đầm; dạy **Đạp Thủy** | 1 Tinh Phách, 200 Linh Thạch |
| Câu then chốt | "Ta chở mọi thứ, trừ quan với quan tài." | "Nhẹ hơn mọi chuyến. Ta cứ tưởng mình chèo giỏi lên." |

- "Chuyến đò rằm" chỉ mở khi đã xong "Tiếng sáo trong lau".
- Phi Ngư chưa nói giới tính ở đâu trong tài liệu; thoại tránh xưng "chàng", "nàng". Bạn chốt khi làm chân dung (S19).

## 6. Phụ tuyến, đạo lộ, truy nã, di tích

| Loại | Tên, ID | Ở đâu | Chuyện gì | Lựa chọn và thưởng |
|---|---|---|---|---|
| Phụ | **Tiếng sáo trong lau** `qst_phu_h1_tieng_sao` *(đã có)* | Bãi Sáo, Ngoại Trạch | Thủy quỷ giữ hồn cô gái thổi sáo *(thiết kế)* | Giải thoát: +10 Đạo Tâm, Hồn Thạch Thủy. Hấp thụ: −10, Linh Thạch và Phệ Huyết Trảo |
| Phụ | **Thuế cá** `qst_phu_h1_thue_ca` | Làng Cháy | Sổ thuế của Quan Tuần Hà ghi tên từng người đã nộp, kể cả người của Vạn Lau đi báo | Đốt sổ: +5, 200 Linh Thạch góp lại. Bán cho Thảo Thị: −5, 600 Linh Thạch. Đưa Lão Ngư đọc: 0, mở thêm một câu chuyện |
| Phụ | **Đèn gọi thuyền** `qst_phu_h1_den` | Nội Trạch | Bốn cọc đèn dẫn đường tắt từ ngày làng cháy. Thuyền vớt người không dám vào sâu | Thắp bốn đèn: 300 Linh Thạch, Áo Ngư Phủ; từ đó có thuyền qua lại trong Nội Trạch |
| Phụ | **Nước thánh** `qst_phu_h1_nuoc_thanh` | Thảo Thị | Có người bán nước đầm đóng lọ, bảo là nước miếu Hà Bá, uống khỏi bệnh | Vạch mặt giữa chợ: +5, danh vọng Tán tu. Ăn chia: −5, 400 Linh Thạch, Bách Thảo Ông biết |
| Phụ | **Áo giáp dưới bùn** `qst_phu_h1_dao_ngu` | Ngoại Trạch, gần Bãi Xương Sói | Một Lính Chấp Pháp bỏ ngũ, giấu giáp dưới bùn, xin dân chài cho ở | Nhận hộ: +5, bộ Giáp Chấp Pháp thiếu mũ. Giao cho dân chài: 0. Lấy giáp rồi đuổi: −5, đủ bộ |
| Đạo lộ | **Hơi thở trong đá** `qst_dao_lo_long_mach_1` | Long Tức Động, Nội Trạch | Quả trứng rồng nứt, còn ấm *(thiết kế)* | Giấu đi, hoặc để yên. Nộp hay giữ thì quyết ở Hồi 2 *(thiết kế)* |
| Đạo lộ | **Chợ không tên** `qst_dao_lo_bach_gia_1` | Thảo Thị | **Mụ Cân** giữ cái cân của chợ; ai muốn mua đồ "lậu" phải đặt lên cân một thứ mình tiếc | Mở hàng Bách Gia; đồ lậu mạnh, không thăng quá Địa phẩm *(thiết kế)* |
| Truy nã | **Chúa bãi lau** `qst_truy_na_lau_lang` | Ngoại Trạch, Bãi Xương Sói | Thú vương Lau Lang Vương | 600 Linh Thạch, Yêu Đan trung phẩm |
| Truy nã | **Vảy đen dưới cầu** `qst_truy_na_hac_lan` | Nội Trạch, Đầm Vảy Đen | Thú vương Hắc Lân Ngạc Vương | 600 Linh Thạch, Yêu Đan trung phẩm |
| Di tích | **Cờ không gió** `qst_di_tich_h1_tan_ky` | Tàn Kỳ Nguyên | Ban đêm chiến hồn đánh lại trận cũ; cắm cờ rách để gọi họ; hạ Tàn Kỳ Tướng Quân *(thiết kế)* | Cổ khí gãy, Tinh Phách; Lão Hòe nhận giám định |

Tổng của Demo: Mở đầu 1, chủ tuyến 1, huynh đệ 6, phụ tuyến 5, đạo lộ 2, truy nã 2, di tích 1: **18 nhiệm vụ**, đúng mốc của S18.

- **Vết nứt trời đầu tiên** (S18-08): ở hố tây bắc Tàn Kỳ Nguyên, không có nhiệm vụ nào chỉ tới.
- "Tiếng sáo trong lau" và "Bàn tay sắt" đang chạy ở Gò Hoang bằng đúng hai ID này. S16 chuyển chúng sang khu thật; cờ và ID giữ nguyên, nên ô lưu đã làm rồi thì coi như đã làm.

## 7. Giọng của từng người

| Ai | Xưng | Gọi người chơi | Giọng |
|---|---|---|---|
| Lão Ngư | lão | ngươi, rồi "đầu lĩnh" sau cảnh 5 | Ngắn, cộc, buồn cười mà không cười |
| Dân Chài | tôi | đầu lĩnh | Kể chuyện mình như kể chuyện nhà người khác |
| Thiết Tý | ta | ngươi | Nói về đồ vật thay vì nói về mình |
| Bách Thảo Ông | lão | tiểu hữu | Hay tự giễu, không bao giờ nói to |
| Phi Ngư | ta | khách | Nhanh, khoe, tới chuyện em gái thì nói ngược |
| Mụ Cân | mụ | khách quan | Trả giá cả khi chào |
| Sẹo Cả | ta | ngươi | Mệt |
| Lạc Sương | ta | ngươi, tử tù | Lạnh, đúng phép tắc, câu ngắn |
| Hà Bá | ta | — | Câu cụt |
| Lão Hòe | lão | ngươi | Chậm, cổ, có "…" |
| Đăng Nhi | ta | ngươi | Nhẹ, úp mở |

Mỗi khung thoại tối đa hai dòng, khoảng 100 ký tự. Chưa ai được nói: thân phận Đăng Nhi, Đạo Tâm của Đạo Tôn.

## 8. Tên mới

Mọi tên lần đầu xuất hiện ở tài liệu này. Duyệt một lượt; bỏ tên nào thì sửa ở [thuat-ngu.md](../thuat-ngu.md), mục 8 và 10.

| Tên | Là gì | Vì sao gọi thế | Cách khác |
|---|---|---|---|
| Ngoại Trạch, Nội Trạch | Đầm ngoài, đầm trong | Theo vần của Phù Quan Trạch, Lạc Thủy Đại Trạch | Lau Ngoài, Lau Trong |
| Thảo Thị | Chợ tán tu | "Chợ cỏ": tên cũ của chợ tự phát ngoài thành, quan không quản | Chợ Đầu Đầm |
| Hắc Thủy Vực | Chỗ của Hà Bá | Từ tên Hắc Thủy Hà Bá | Vực Đen |
| Vạn Lau | Làng chài đã cháy, và những người còn lại | "Vạn" là làng của dân chài | Vạn Chài |
| Làng Cháy, Bãi Sáo, Bãi Xương Sói, Đê Gãy, Rừng Đước, Bãi Bè, Đầm Vảy Đen | Chỗ trong hai khu đầm | Dân chài đặt theo thứ nhìn thấy | |
| Trạm Tuần Hà, Quan Tuần Hà | Trạm và viên quan thu thuế cá | Chức quan coi sông | |
| Long Tức Động | Hang nước có trứng rồng | "Hơi thở rồng": vách hang phập phồng theo nhịp | Hang Thở |
| Sẹo Cả | Đầu lĩnh khăn đỏ, con rể Lão Ngư | Tên gọi ngoài chợ, không ai nhớ tên thật | Mã Cường |
| Mận | Con Sẹo Cả | | |
| Mụ Cân | Người giữ cân ở Thảo Thị | | Cân Bà |
| Cổng Cờ | Lối sang Tàn Kỳ Nguyên | | |
| Linh Đài Vạn Lau, Linh Đài Tụ Nghĩa, Linh Đài Gốc Hòe | Ba Linh Đài của Hồi 1 | | |

## 9. Cờ và ID

| ID | Bật khi |
|---|---|
| `f_h1_duoc_cuu`, `f_h1_gap_lao_ngu`, `f_h1_lang_chay` | Xong cảnh 1, 2, 3 |
| `f_h1_ha_seo_ca`, `f_h1_tu_nghia_trai` | Hạ Sẹo Cả; dựng cờ ở trại thật |
| `f_h1_gap_lac_suong`, `f_h1_lac_suong_nua_mau`, `f_h1_noi_chuyen_le` | Cảnh 6 và hai ngả của nó |
| `f_h1_chia_da`, `boss_ha_ba`, `f_h1_lien_tu`, `f_h1_xong`, `f_h1_gap_lao_hoe` | Cảnh 7, 9, 10, 11, 12 |
| `f_hd_thiet_ty`, `f_hd_bach_thao`, `f_hd_phi_ngu` | Người đó đã lên trại; đổi diện mạo trại (S16-03) |

- `f_h1_trai_da_chiem` là cờ của gò ở Gò Hoang (bản đồ thử). Trại thật dùng `f_h1_tu_nghia_trai`, để ai đã chơi Gò Hoang không thấy trại tự có chủ.
- ID NPC mới: `npc_bach_thao_ong`, `npc_phi_ngu`, `npc_mu_can`, `npc_seo_ca`, `npc_lac_suong`, `npc_lao_hoe`. Thêm vào `data/csv/npcs.csv` khi có scene.

## 10. Kiểm lại số

- Kinh tế Hồi 1 theo [can-bang.md](../can-bang.md): khoảng 250 con thường, mỗi con 40 Linh Thạch, là 10.000. Thưởng nhiệm vụ ở trên khoảng 3.500, tính cả lựa chọn cao nhất. Thiết kế cho rương và nhiệm vụ 25%, tức 2.500. **Hơi cao, chỉnh ở S16** khi biết số quái thật của từng khu.
- Đạo Tâm của cả Hồi: từ −25 tới +33. Chưa ai chạm mốc ±30 chỉ bằng phụ tuyến, trừ khi chọn nghiêng hẳn một phía; đúng ý "Hồi 1 chưa phải chọn phe".
