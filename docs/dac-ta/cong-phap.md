# Công pháp: sách, chiêu thức, tâm pháp

> **Mục đích:** đặc tả sách công pháp, hai chiêu trên một vũ khí, sáu chiêu và ba phép thêm ở S12B, bốn tâm pháp, và chỗ nhặt ở bản thử.
> **Dùng ở:** S12B (QĐ-052, QĐ-056 trong [quyet-dinh.md](../quyet-dinh.md)); rải sách vào khu thật từ S13.
> **Liên quan:** [chien-dau.md](chien-dau.md) (bảng đòn), [trang-bi-va-che-tao.md](trang-bi-va-che-tao.md) (Bí Kỹ, phép đã có), [du-lieu.md](../du-lieu.md), mục 4.

## 1. Sách công pháp

- Ba loại. Tên sách là tên loại cộng tên thứ nó dạy, ví dụ "Võ Phổ: Liệt Địa Trảm".

| Loại | Dạy | Dùng ở đâu |
|---|---|---|
| Võ Phổ | Bí Kỹ (chiêu vũ khí) | Lắp vào vũ khí ở Linh Đài |
| Pháp Quyển | Phép | Lắp vào Tâm Khiếu |
| Tâm Quyết | Tâm pháp | Chọn ở Linh Đài, mỗi lúc một |

- Sách là vật phẩm trong Túi Càn Khôn. Chọn sách → **Đọc**: mất cuốn sách, học được mãi, ghi vào ô lưu.
- **Đọc xong dùng được ngay** (QĐ-056): Bí Kỹ tự vào ô trống đầu tiên của vũ khí đang cầm nếu hợp loại; phép tự vào Tâm Khiếu nếu còn đủ khiếu; tâm pháp đầu tiên tự bật. Sau đó đổi ở Linh Đài.
- Đã học rồi thì không đọc lại được; cuốn trùng bán lấy một phần tư giá như mọi món.
- Quái chỉ rơi cuốn người chơi **chưa học và chưa có trong túi**, để không cày sách đem bán. Trong một nhóm rơi, Võ Phổ hợp vũ khí đang cầm được xét trước (`GameState.loot_rank`). Rương và nhiệm vụ thì cho đúng cuốn đã đặt, có thể trùng.
- Người bán không bán cuốn đã học: dòng đó ghi "Đã học".
- Giá bán của cửa hàng: Võ Phổ 900, Pháp Quyển 1.200 (đã duyệt); Tâm Quyết 1.500 (đề xuất (S12B)), hiện chưa ai bán, chỉ dùng để tính giá khi bán lại.
- Đọc sách không đòi thuộc tính. Yêu cầu nằm ở vũ khí và phép.

## 2. Hai chiêu trên một vũ khí

- Mỗi vũ khí có hai ô Bí Kỹ. Ô 1 lúc đầu là Bí Kỹ gốc của vũ khí, ô 2 trống. Hai ô không lắp cùng một chiêu; chọn chiêu đang ở ô kia thì hai ô đổi chỗ.
- **Bấm** nút Bí Kỹ ra chiêu 1, **giữ** quá 0,25 giây (`art_hold`) ra chiêu 2.
- Chỉ lắp một chiêu thì bấm là ra ngay chiêu đó, dù nó nằm ở ô nào, giữ cũng vậy. Lắp hai chiêu thì chiêu 1 ra lúc thả nút.
- Người không giữ nút được: Cài đặt → "Chiêu 2 ở nút riêng", mặc định C và LT (`art_2`). Bật thì nút Bí Kỹ luôn ra chiêu 1 ngay khi bấm.
- Ô trống, tay không, thiếu Linh Lực thì báo như Bí Kỹ cũ. Ô lưu trước S12B mở ra có ô 2 trống.
- HUD: ô Bí Kỹ hiện chiêu 1, ô nhỏ cạnh nó hiện chiêu 2 kèm Linh Lực của từng chiêu.

## 3. Sáu chiêu vũ khí

Số đã duyệt 01/01/2027. Khung hình ở 60 FPS, đọc như bảng ở [chien-dau.md](chien-dau.md), mục 4; khung là đề xuất (S12B).

| ID | Tên | Loại vũ khí | Linh Lực | Khởi động | Hiệu lực | Hồi | Né hủy từ | Hệ số đòn | Thế | Tầm |
|---|---|---|---|---|---|---|---|---|---|---|
| `art_nghich_trieu_kiem` | Nghịch Triều Kiếm | `kiem` | 15 | 4 | 30 (thế đỡ) | 14 | 36 | 2,2 (chém trả) | 55 | 2,6 m |
| `art_xuat_phong` | Xuất Phong | `kiem;song_doan` | 30 | 12 | — | 16 | 16 | 0,2 mỗi luồng | 0 | 5 m |
| `art_liet_dia_tram` | Liệt Địa Trảm | `dai_dao` | 25 | 20 | — | 30 | 32 | 1,6 | 40 | 7 m |
| `art_quyen_lang_dao` | Quyển Lãng Đao | `dai_dao` | 30 | 10 | 72 (4 vòng) | 22 | 28 | 4 × 0,55 | 4 × 12 | 2,6 m, 360° |
| `art_lac_nham_con` | Lạc Nham Côn | `con` | 24 | 26 (bay 18) | 5 | 26 | 36 | 1,5 | 50 | 2,2 m, 360° |
| `art_bat_phuong_con` | Bát Phương Côn | `con;thuong` | 20 | 8 | 90 (5 nhát) | 16 | 8 | 5 × 0,35 | 5 × 8 | 2,2 m, 140° |

- **Nghịch Triều Kiếm:** trong thế đỡ mà trúng đòn từ phía trước hay sau đều không mất Khí Huyết, không choáng, rồi chém trả về phía kẻ đánh (5 / 6 / 21 khung, 2,6 m, 130°). Đỡ được cả tên. **Không đỡ được đòn chớp đỏ.** Không ai đánh thì hết thế, vẫn mất Linh Lực. Đây là một chiêu tốn Linh Lực, không phải nút đỡ: game vẫn không có nút đỡ riêng (QĐ-056).
- Chém trả không cắt ngang được tới hết khung hiệu lực của nó, và trong lúc đó không trúng đòn; né hủy được từ khung 18 (đề xuất (S12B)).
- **Xuất Phong:** 8 giây, mỗi nhát thường (ba đòn combo, tụ lực, Phản kích) bắn thêm một luồng kiếm khí xa 5 m theo hướng chém. Luồng này không hồi Linh Lực. Đổi vũ khí thì hết.
- **Liệt Địa Trảm:** vết nứt chạy thẳng 7 m trên mặt đất, 14 m/giây, rộng 1,2 m, xuyên mọi kẻ, mỗi kẻ trúng một lần; gặp vách thì dừng.
- **Quyển Lãng Đao:** vừa quay vừa đi bằng nửa tốc độ chạy. Trúng đòn vẫn mất Khí Huyết nhưng không bị choáng.
- **Lạc Nham Côn:** nhảy tối đa 4 m tới mục tiêu tự nhắm rồi nện quanh chỗ rơi; không có mục tiêu thì nhảy đủ 4 m theo hướng ngắm. 18 khung trên không thì không trúng đòn.
- **Bát Phương Côn:** tên, đạn bay vào trước mặt thì bị gạt mất. Mỗi nhát đẩy quái lùi 0,8 m.

## 4. Ba phép

| ID | Tên | Hệ phép | Hệ | Khiếu | Linh Lực | Sức mạnh gốc | Yêu cầu | Tác dụng |
|---|---|---|---|---|---|---|---|---|
| `spl_ngu_kiem_thuat` | Ngự Kiếm Thuật | `dao_thuat` | `kim` | 2 | 35 | 50 mỗi thanh | `ngo_tinh:14` | Ba thanh kiếm sáng bay quanh người 12 giây; có địch trong 8 m thì từng thanh tự lao vào, cách nhau 0,6 giây |
| `spl_don_tho` | Độn Thổ | `bach_gia` | — | 1 | 18 | — | `co_duyen:10` | Chìm xuống đất, 0,4 giây sau hiện ra sau lưng mục tiêu tự nhắm trong 8 m; không có ai thì tới trước 5 m |
| `spl_phuc_dia_phu` | Phục Địa Phù | `bach_gia` | `tho` | 1 | 20 | 110 | `co_duyen:10` | Chôn một lá bùa dưới chân; địch tới trong 1,2 m thì nổ 2 m. Tối đa 3 lá, mỗi lá nằm 30 giây |

- Ngự Kiếm Thuật duyệt ngày 01/01 là 70 mỗi thanh. Đo bằng máy thì hạ Hà Bá trong 70 giây, nhanh hơn gấp đôi các phép khác, vì kiếm không trượt và không cần chờ boss hở. Hạ còn 50 thì 94 giây (đề xuất (S12B); [can-bang.md](../can-bang.md), mục 4.4).
- Dùng lại Ngự Kiếm Thuật lúc còn kiếm thì đủ lại ba thanh. Chết hoặc đổi khu thì kiếm và bùa mất.
- Độn Thổ: dưới đất thì không trúng đòn. Chỗ hiện ra phải đứng được và đi tới được; không có thì hiện ở chỗ gần nhất đứng được.
- Chôn lá thứ tư thì lá cũ nhất tự nổ. Lá bùa chờ 0,5 giây mới có tác dụng.

## 5. Bốn tâm pháp

Mỗi lúc dùng một, đổi ở Linh Đài, mục "Tâm Pháp". Cái nào cũng có cái giá, để không có cái "đúng nhất".

| ID | Tên | Được | Mất |
|---|---|---|---|
| `inn_tuy_phong` | Tùy Phong | Mỗi lần Né Chuẩn trả lại 20 Thể Lực và 10 Linh Lực; `counter_damage_mult:+25%` | `max_health:-10%` |
| `inn_ban_thach` | Bàn Thạch | Đang ra đòn (combo, tụ lực, Bí Kỹ) trúng đòn không bị choáng, trừ đòn chớp đỏ; `damage_taken_mult:-8%` | `dodge_stamina_mult:+25%` |
| `inn_tich_van` | Tích Vân | `mana_on_hit_mult:+100%`; `skill_damage_mult:+10%` (Bí Kỹ, phép) | `basic_damage_mult:-15%` (combo, tụ lực, Phản kích) |
| `inn_nhien_huyet` | Nhiên Huyết | Càng mất Khí Huyết càng đau: +0% lúc đầy tới +30% khi còn 30% Khí Huyết trở xuống | `flask_heal_mult:-25%` |

- Modifier đăng ký với nguồn `inner:<id>`. Phần không phải modifier (trả lại khi Né Chuẩn, không choáng, càng mất máu càng đau) là các cột riêng của bảng `inner_arts`.
- Đoạt Mệnh không tính là đòn thường hay chiêu, nên Tích Vân không đổi nó.

## 6. Chỗ nhặt ở bản thử (Gò Hoang, Bến Lau)

| Chỗ | Sách |
|---|---|
| Rương ở gò (`chest_test_01`) | Tích Vân |
| Rương trong trại cướp (`chest_test_02`) | Bàn Thạch |
| Rương ven nước (`chest_test_03`) | Độn Thổ |
| Thủy tặc tinh anh | Xuất Phong, Quyển Lãng Đao hoặc Bát Phương Côn: mỗi lần một cuốn, ưu tiên cuốn hợp vũ khí đang cầm |
| Người bán ở chợ trại | Nghịch Triều Kiếm, Liệt Địa Trảm, Lạc Nham Côn (900 mỗi cuốn); Phục Địa Phù (1.200) |
| Thủy quỷ thổi sáo (tinh anh, S14) | Nhiên Huyết |
| Hà Bá | Tùy Phong, Ngự Kiếm Thuật |

Chiêu và phép có từ S9 cũng có sách, đặt vào khu thật của Hồi 1 từ S13. Khi đó bảng này chia lại theo từng khu.

## 7. Chỉ tiêu chấp nhận

- [x] Đọc sách rồi lưu, tải lại vẫn biết; cuốn trùng bán được, không đọc lại được (`test_books`).
- [x] Ô lưu bản 1 mở được, ô Bí Kỹ 2 trống, chưa có tâm pháp (`test_save`).
- [x] Bấm nhanh không bao giờ ra chiêu 2, giữ không bao giờ ra chiêu 1; một chiêu thì ra ngay lúc bấm (`test_books`).
- [x] Mỗi chiêu mới: tốn đúng Linh Lực, thiếu thì báo, né hủy được, làm đúng việc riêng của nó (`test_new_arts`).
- [x] Mỗi phép mới: như trên (`test_new_spells`).
- [x] Mỗi tâm pháp: đủ phần được và phần mất; đổi sang cái khác thì cái cũ hết hẳn (`test_inner_arts`).
- [ ] Nửa giờ ở Gò Hoang nhặt được ít nhất ba cuốn (bạn chơi thử).
- [x] Trong một loại vũ khí, và trong các phép, không chiêu nào hạ Hà Bá nhanh gấp đôi chiêu khác (`test_duel`). Ngoại lệ đã biết: Bát Phương Côn quá chậm khi đánh một con boss ([can-bang.md](../can-bang.md), mục 4.4).

## 8. Câu hỏi mở

- Tâm pháp có lên bậc khi dùng nhiều không? Đề xuất: chưa, xem lại khi đủ nội dung Hồi 2.
- Sách của thế gia, Kiếm Si truyền dạy (thiết kế): làm ở S24 và S32, vẫn dùng ba loại này.
