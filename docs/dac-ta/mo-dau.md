# Đặc tả: Mở đầu

> **Mục đích:** kịch bản và cách chạy của Mở đầu, từ phim đầu game tới lúc lên đò sang Gò Hoang: lời kể, thoại, chỗ dạy từng nút, trận Đao Phủ, Linh Đài đầu tiên.
> **Dùng khi:** làm S12C; sửa một câu thoại của Mở đầu; dựng Mở đầu bản cuối ở S15.
> **Cập nhật:** 02/01/2027
> **Quyết định:** QĐ-053, QĐ-057 trong [quyet-dinh.md](../quyet-dinh.md).

Kịch bản, tên và số ở đây bạn đã duyệt ngày 01/01/2027. Câu nào mình thêm sau đó ghi dấu *(đề xuất)*, liệt kê ở [quyet-dinh.md](../quyet-dinh.md), mục 4.

## 1. Đường đi của người chơi

```text
Chơi mới → chọn ô → phim mở đầu → tạo nhân vật
  → Trảm Tiên Đài: đi, lấy vũ khí, đánh, né, hồ lô
  → Đao Phủ Thiên Lao: thua hoặc thắng
  → cảnh sao rơi, đao gãy
  → Phù Quan Trạch: mở nắp quan tài, Đoạn Kiếm, Đăng Nhi, Linh Đài đầu tiên
  → lên đò → "Hết Mở đầu" → Gò Hoang (bản đồ thử)
```

| | Trảm Tiên Đài | Phù Quan Trạch |
|---|---|---|
| Cảnh | `levels/prologue/tram_tien_dai.tscn` | `levels/prologue/phu_quan_trach.tscn` |
| `area_id` | `h0_tram_tien_dai` | `h0_phu_quan_trach` |
| Cảnh giới | Phàm Thai, chưa lên cấp được | Phàm Thai, thắp Linh Đài thì lên Điểm Tinh |

- Dài 10–20 phút với người mới.
- Đã có một nhân vật qua Mở đầu (cờ `f_h0_xong` trong một ô lưu bất kỳ) thì nhân vật sau được hỏi "Bắt đầu từ đâu" (`StartMenu`): chơi từ Mở đầu, hay đi thẳng tới Gò Hoang. Đi thẳng thì bắt đầu như trước S12C: Điểm Tinh, đủ đồ khởi đầu, không có Nghịch Mệnh Bội, không có Đoạn Kiếm.
- Thí Luyện và "Đánh Hà Bá" ở màn hình chính không đổi.

## 2. Phim mở đầu

Sáu tranh, mười câu; không bấm gì thì tự chạy hết sau 64 giây. Bản tạm dựng bằng script, thay bằng tranh vẽ ở S15.

| Tranh | Lời kể |
|---|---|
| Núi sông dưới màn mây xám | Huyền Châu nằm dưới một tấm màn. Người đời gọi nó là Thiên Mạc, gọi kẻ giữ màn là Thiên Đạo. |
| | Linh khí ở trên màn. Kẻ được trời ban thì thành tiên. Kẻ tự tu thì thành tội. |
| 108 bóng người trên đỉnh núi, mỗi người một vì sao | Ba nghìn năm trước, có một trăm lẻ tám người không chịu. |
| | Mỗi người ứng một vì sao. Họ dựng cờ, đánh thẳng lên trời. |
| Người cầm cờ quỳ nhận chiếu, cờ nằm dưới đất | Trời không thắng được họ. Trời chỉ gửi xuống một tờ chiếu. |
| | Người cầm cờ đã quỳ xuống nhận. |
| Bia đá khổng lồ dưới vực | Đêm ấy, một trăm lẻ bảy huynh đệ bị dìm dưới đáy Tinh Lạc Uyên. |
| | Trấn Tinh Bia khắc đủ tên từng người. Chỉ một cái tên bị đục bỏ. |
| Hàng tử tù đeo còng trên đài | Từ đó, ai tu luyện mà không xin phép trời thì lên Trảm Tiên Đài. |
| Bia nứt, sao rơi | Ba nghìn năm sau, bia nứt. |

- Phim không nói người cầm cờ nay là ai.
- Màn tạo nhân vật có câu dẫn: "Trong hàng tử tù đêm ấy, có một kẻ không khai tên."

**Khung cảnh truyện** (`StoryPlayer`, dùng lại cho các Hồi sau)

- Một cảnh là một `StoryReel` trong `data/story/`: nhiều `StoryFrame`, mỗi cái một tranh, vài câu, hướng lia.
- Câu tự sang sau thời gian đọc: 1,8 giây cộng 0,065 giây mỗi ký tự. Nút Tương tác, nút chọn của menu, chuột trái: hiện hết câu, rồi sang câu sau. Esc, B, Start: bỏ qua cả cảnh. Góc dưới luôn nhắc hai nút này theo thiết bị đang dùng.
- Bỏ qua ở bất kỳ lúc nào, kể cả lúc đang mờ dần giữa hai tranh, cũng tới đúng chỗ tiếp theo.
- Trong lúc chiếu thì game dừng; bảng tạm dừng và menu khác không mở được.

## 3. Trảm Tiên Đài

Đài đá treo giữa đêm, đi từ tây sang đông rồi lên bắc. Mỗi chặng dạy một nút; làm đúng đủ số lần thì gợi ý tắt.

| Chặng | Có gì | Dạy | Tắt khi |
|---|---|---|---|
| 1. Pháp trường | Nghe đọc án, sao rơi, còng đứt | Đi | Đã đi một đoạn |
| 2. Giá tang vật | Lấy lại vũ khí và pháp khí của mình | Tương tác | Đã lấy |
| 3. Sân canh | Cổng vào chỉ mở khi đã lấy vũ khí *(đề xuất)*. Một Ngục Tốt, rồi hai tên cùng lúc; hạ hết thì cổng sang cầu mở | Đánh | Đánh ba lần |
| 4. Cầu đá | Hai Lính Chấp Pháp bắn dọc cầu, một Ngục Tốt ở đầu kia | Né | Né hai lần |
| 5. Bàn rượu tiễn tử tù | Nhặt hồ lô, uống; hai Ngục Tốt canh lối lên | Hồ lô | Uống một lần |
| 6. Đài chém | Đao Phủ Thiên Lao (mục 4) | | |

- Gợi ý là một dòng lớn ở giữa dưới màn hình, ghi đúng nút của thiết bị đang dùng. Bảng gợi ý dài ở mép trái ẩn đi trong khu này. Tắt "Gợi ý nút" trong Cài đặt thì cả hai cùng tắt.
- **Chết ở chặng 1–5:** đứng dậy ở mốc gần nhất, hồi đầy, không rơi Linh Thạch. Quái của các chặng đã qua không đứng dậy lại. Mốc là: đầu đài, giá tang vật, đầu cầu, bàn rượu.
- **Vào khu tay không:** đồ mặc, tín vật, phép vẫn có; vũ khí và pháp khí khởi đầu nằm trên giá tang vật. Chưa có hồ lô nên ô hồ lô trên HUD ẩn. Chạy qua bàn rượu mà không nhặt thì đánh Đao Phủ không có hồ lô, nhưng tới Phù Quan Trạch vẫn được nhận, vì không có đường quay lại.

**Lời nói không dừng game** (hiện ở dưới màn hình như phụ đề, `EventBus.line_spoken`)

| Lúc | Ai | Câu |
|---|---|---|
| Vào khu | Giám Trảm Quan | Tử tù thứ mười bảy. Không tên, không họ, hỏi gì cũng không khai. *(đề xuất)* |
| | Giám Trảm Quan | Tu luyện không phép, tội nghịch thiên. Chém. |
| Sao rơi, còng đứt | Lão Tù | Trời cũng có lúc lỡ tay. Chạy đi, tiểu tử. |
| Lấy vũ khí | Giám Trảm Quan | Tử tù sổng còng! Chặn nó lại! *(đề xuất)* |
| Vào sân canh | Ngục Tốt | Quỳ xuống thì còn được chém cho gọn. *(đề xuất)* |
| Hạ tên đầu | Ngục Tốt | Nó còn đánh được! Hai đứa một lượt! *(đề xuất)* |
| Lên cầu | Lính Chấp Pháp | Nó lên cầu rồi. Bắn! *(đề xuất)* |
| Lên đài chém | Giám Trảm Quan | Gọi Đao Phủ. Đêm nay phải đủ mười bảy cái đầu. *(đề xuất)* |

Nhân vật nữ thì Lão Tù gọi "nha đầu" thay "tiểu tử" *(đề xuất)*.

**Lão Tù**, ngồi cạnh bệ chém, nói chuyện được *(đề xuất)*:

- Chưa lấy vũ khí: "Còng của lão chưa đứt. Đừng đợi."
  - "Lão phạm tội gì?" → "Lão dạy cháu nội cách thở cho khỏi ho. Quan bảo thế là tu luyện."
  - "Ta gỡ còng cho lão." → "Còng này khóa bằng phép. Đợi sao rơi thêm trận nữa thì may ra."
  - Rồi: "Đồ của ngươi chúng bày trên giá tang vật, phía trước kia. Lấy đã, rồi hãy đánh."
- Lấy rồi: "Cầm lại được đồ rồi à? Vậy thì đừng quay đầu nữa." / "Qua cầu có bàn rượu tiễn tử tù. Uống hộ lão một ngụm."

**Chữ đọc được** *(đề xuất)*

| Ở đâu | Chữ |
|---|---|
| Cáo thị, pháp trường | Ai tu luyện không phép, tội nghịch thiên. Kẻ chứa chấp, tội ngang. / Tố giác một người, thưởng năm mươi Linh Thạch. Tố giác người nhà, thưởng gấp đôi. |
| Hòm tang vật | Tang vật số chín: một cuốn sách dạy thở, bìa còn dính cơm cháy. |
| Bàn rượu, sau khi đã nhặt hồ lô | Mười bảy chén rượu. Mười sáu chén đã cạn. |
| Sổ trảm, trước đài chém | Trang nào cũng kín tên. Dòng cuối chỉ có hai chữ: vô danh. |

**Ngục Tốt** (`enm_nguc_tot`): lính canh cận chiến của thiên lao, chỉ một đòn.

| Khí Huyết | Phòng thủ | Công | Báo đòn | Linh Thạch | Số lượng ở Mở đầu |
|---|---|---|---|---|---|
| 250 | 25 | 70 | 0,7 giây (42 khung) | 40 | 6 |

Hai Lính Chấp Pháp giữ số cũ ([ke-dich-va-boss.md](ke-dich-va-boss.md), mục 4).

## 4. Đao Phủ Thiên Lao

`boss_dao_phu`, đấu trường tròn bán kính 10 m, không có nước. Một phase, bốn chiêu đại đao.

| Khí Huyết | Phòng thủ | Công | Thế | Linh Thạch |
|---|---|---|---|---|
| 4.000 | 60 | 160 | 300 | 1.600 |

Công duyệt ban đầu là 200. Đo ra người mới gục sau 20–50 giây, sớm hơn mốc đã duyệt, nên hạ xuống 160 và bớt hệ số ba chiêu nặng *(đề xuất)*.

| Chiêu | ID | Cách tránh |
|---|---|---|
| Quét Ngang, nối Quét Ngược | `atk_dao_phu_quet`, `atk_dao_phu_quet_nguoc` | Né vào trong, hoặc lùi hai lần |
| Bổ Đầu | `atk_dao_phu_bo` | Né sang bên; đao cắm xuống đất, hở lâu |
| Xoay Đao | `atk_dao_phu_xoay` | Đòn đỏ, quanh người; chạy ra |
| Nhảy Chém | `atk_dao_phu_nhay` | Đứng xa thì gặp; né lúc hắn đang rơi |

Số khung, hệ số, tầm: `data/csv/attacks.csv`.

**Nhịp trận:** người mới thua trong 60–90 giây, người giỏi vẫn thắng được. Đo bằng người chơi máy (`test_duel_headsman`), số ở [can-bang.md](../can-bang.md), mục 4.

| Lúc | Đao Phủ nói |
|---|---|
| Vào trận | Ba mươi năm, ta chưa để sót một cái đầu. |
| Còn nửa Khí Huyết | Bọn họ đều nhắm mắt. Ngươi thì không. *(đề xuất)* |
| Người chơi gục | Đừng trách ta. Trách trời. |
| Đao Phủ gục | Khá lắm… Nhưng đài này không có đường xuống. |

- **Thua:** lưỡi đao rơi xuống, màn tối, sang cảnh dưới. Không mất gì, không có nhạc chết.
- **Thắng:** nhận Nghịch Mệnh Bội và 1.600 Linh Thạch thẳng vào túi, đài rung, màn tối, sang cảnh dưới. Cờ `boss_dao_phu` bật, nên về sau truyện biết ai đã thắng.
- Cả hai cùng đặt cờ `f_h0_qua_dao_phu` và chỗ thức dậy mới là Phù Quan Trạch. Tắt game ngay lúc gục hay ngay lúc thắng thì lần sau vẫn vào đúng chỗ đó.

**Nghịch Mệnh Bội** (`tsm_nghich_menh`): ngọc bội, Khí Huyết tối đa +5%, sát thương vật lý +5%. "Hạt thứ mười bảy trong chuỗi đếm đầu của Đao Phủ. Đã khắc sẵn số, chưa kịp xâu." *(câu mô tả là đề xuất)*

**Cảnh sao rơi** (`rel_roi_dai`), chung cho thua và thắng. Lời kể là *(đề xuất)*:

| Tranh | Lời kể |
|---|---|
| Sao lao xuống, đao gãy đôi | Rồi một vì sao lao xuống. |
| | Thanh đao trảm thủ gãy đôi. Cả đài sập theo. |
| Rơi khỏi đài | Ngươi rơi rất lâu. Trong ngực có thứ gì nóng như than. |
| Quan tài trôi giữa đầm lau | Người chết trên đài đều được thả xuống đầm này, mỗi người một chiếc quan tài. |

Tranh tự chạy hết sau 24 giây, bỏ qua được như phim mở đầu.

## 5. Phù Quan Trạch

Đầm quan tài nổi, ván gỗ nối các gò lau, sương thấp, ánh đèn lồng ở xa. Không có quái.

1. **Trong quan tài.** Tối. "Mùi gỗ ướt. Tiếng nước vỗ ngay sau lưng." *(đề xuất)* Gợi ý: bấm Tương tác để đẩy nắp. Nắp bật ra, người chơi đứng dậy trên bờ.
2. **Đoạn Kiếm** nằm trong quan tài: nhặt bằng Tương tác. "Nửa lưỡi đao nằm cạnh. Nó gãy trước khi chạm tới cổ ngươi." *(đề xuất)* Vũ khí khởi đầu vẫn còn, Đoạn Kiếm vào túi và vào ô vũ khí thứ hai.
3. **Gặp Đăng Nhi** ở giữa đường. Chưa nói chuyện thì Linh Đài chưa tương tác được.
4. **Linh Đài đầu tiên** (`ld_h0_01`, "Linh Đài Phù Quan"). Lúc tới gần, Đăng Nhi nói: "Tên ngươi không có trên bia, nên trời không giết nổi ngươi." Thắp thì lên Điểm Tinh, và được bù Linh Thạch vừa đủ một cấp (C(L) ở [du-lieu.md](../du-lieu.md), mục 5); đang có nhiều hơn thì không bù. Lên một cấp là xong: cờ `f_h0_ngoi_sao_dau`.
5. **Chia tay** Đăng Nhi, rồi lên đò. Lên đò chỉ cần đã thắp sao, không bắt nói chuyện thêm.

**Đăng Nhi, lần đầu gặp**

- "Ngươi là chiếc quan tài thứ mười bảy đêm nay." / "Mười sáu chiếc trước không ai mở nắp."
  - "Ta chưa chết?" → "Chết rồi. Chỉ là chưa xong."
  - "Ngươi là ai?" → "Người cầm đèn. Gọi ta là Đăng Nhi."
- "Trong ngực ngươi có thứ đang cháy. Nó trúng ngươi trước cả lưỡi đao." *(đề xuất)*
  - "Là vì sao lúc nãy?" → "Một mảnh thôi. Rơi trúng ai là do nó chọn." *(đề xuất)*
  - "Lấy nó ra được không?" → "Được. Nhưng khi ấy thì ngươi chết cho xong." *(đề xuất)*
- "Phía trước có Linh Đài. Ta soi đường, còn sao thì ngươi tự thắp." *(đề xuất)*

**Nói lại khi chưa thắp:** "Linh Đài ở ngay kia. Sao của ngươi, ta không thắp thay được." *(đề xuất)*

**Chia tay** (trừ câu cuối, đều là *(đề xuất)*)

- "Ngôi sao đầu tiên. Nhỏ thôi, mà từ trên kia nhìn xuống đã thấy."
  - "Ai nhìn xuống?" → "Kẻ giữ màn. Nó ít khi chớp mắt."
  - "Ngươi muốn gì ở ta?" → "Muốn ngươi đừng tắt. Chuyện khác, để lúc khác."
- "Mệt thì tìm Linh Đài mà nghỉ. Ngã xuống thì cũng đứng dậy ở đó."
- "Linh Thạch rơi lại chỗ ngã. Quay lại mà nhặt, đừng ngã thêm lần nữa trên đường."
- "Đi về phía có tiếng mái chèo."

Nói lại sau đó: "Ta còn đợi chiếc thứ mười tám. Ngươi đi trước đi." *(đề xuất)*

**Chữ đọc được** *(đề xuất)*: chiếc quan tài của mình "Trên nắp khắc số mười bảy. Không có tên."; một chiếc khác "Nắp đóng bốn đinh. Có người đặt lên trên một nhành lau."; chiếc thứ ba "Gỗ đã mục. Bên trong, chuỗi hạt trẻ con còn nguyên."

## 6. Nhiệm vụ, thẻ tên, nhật ký

**`qst_chinh_h0_thoat_dai` — Thoát Trảm Tiên Đài** (chủ tuyến, Hồi 0), tự nhận khi vào khu:

| Bước | Mục tiêu | Loại |
|---|---|---|
| `s1` | Lấy lại đồ trên giá tang vật | `flag` `f_h0_lay_vu_khi` |
| `s2` | Vượt sân canh và cầu đá | `reach` `area_h0_dai_tren` |
| `s3` | Đối mặt Đao Phủ Thiên Lao | `flag` `f_h0_qua_dao_phu` |
| `s4` | Tới chỗ người cầm đèn | `talk` `npc_dang_nhi` |
| `s5` | Thắp ngôi sao đầu tiên | `flag` `f_h0_ngoi_sao_dau` |
| `s6` | Lên đò rời đầm | `flag` `f_h0_xong` |

**Thẻ tên** (`EventBus.title_shown`, `TitleCard`): chữ lớn giữa màn hình khoảng 4 giây, không dừng game, không chặn phím.

| Lúc | Dòng lớn | Dòng nhỏ |
|---|---|---|
| Vào Trảm Tiên Đài lần đầu | Mở đầu | Trảm Tiên Đài đầu rơi, đầm lau quan tài nổi |
| Tỉnh dậy | Phù Quan Trạch | Đầm quan tài nổi |
| Lên đò | Hết Mở đầu | Hồi 1 đang được viết. Từ đây là Gò Hoang, bản đồ thử. |

**Nhật ký** ghi "Chủ tuyến · Mở đầu · bước 2/6"; sang Hồi 1 thì là "Hồi 1 · bước 2/5". Ba nhiệm vụ ở Gò Hoang có `is_trial`, nên xếp sau việc của truyện và ghi "Bản đồ thử" thay cho số Hồi: không ai tưởng đó là Hồi 1.

## 7. Cờ

| Cờ | Bật khi |
|---|---|
| `f_h0_dut_cong` | Sao rơi, còng đứt |
| `f_h0_lay_vu_khi` | Lấy đồ trên giá; mốc hồi sinh thứ hai |
| `f_h0_ha_mot` | Hạ Ngục Tốt đầu tiên |
| `f_h0_san_trong` | Hạ hết lính ở sân canh: cổng mở; mốc thứ ba |
| `f_h0_qua_cau` | Tới đài trên |
| `f_h0_ho_lo` | Nhặt hồ lô; mốc thứ tư |
| `f_h0_toi_dai_chem` | Lên lối vào đài chém: hai tên canh không đứng dậy lại |
| `f_h0_qua_dao_phu` | Trận Đao Phủ xong, thua hay thắng |
| `boss_dao_phu` | Thắng Đao Phủ |
| `f_h0_mo_nap` | Đẩy nắp quan tài |
| `f_h0_doan_kiem` | Nhặt Đoạn Kiếm |
| `f_h0_gap_dang_nhi` | Nói chuyện xong lần đầu |
| `f_h0_ngoi_sao_dau` | Lên cấp đầu tiên |
| `f_h0_chia_tay` | Nói chuyện sau khi thắp sao |
| `f_h0_xong` | Lên đò. Ô lưu có cờ này thì nhân vật sau được đi thẳng |

## 8. Chỉ tiêu chấp nhận

- [ ] Bỏ qua phim ở mọi lúc đều tới màn tạo nhân vật, không kẹt.
- [ ] Người chưa đọc hướng dẫn đi hết Trảm Tiên Đài.
- [ ] Thua và thắng Đao Phủ đều tới Phù Quan Trạch; không lúc nào thấy "đã chết", không mất Linh Thạch.
- [ ] Tắt game ở mỗi chặng rồi tải lại: đúng khu, đúng mốc, đúng đồ.
- [ ] Thua trận vẫn lên được một cấp ở Linh Đài đầu tiên.
- [ ] Ô lưu cũ giữ nguyên cảnh giới, hồ lô và chỗ đứng.
- [ ] Đi hết bằng tay cầm.
- [ ] Dài 10–20 phút.

## 9. Còn để S15

Tranh vẽ tay thay tranh dựng bằng script; nhạc riêng cho Đao Phủ (đang dùng bài của Hà Bá); Trảm Tiên Đài bản mỹ thuật; lồng tiếng nếu có; cảnh quay trong game thay cho tranh ở đoạn sao rơi.
