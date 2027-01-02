# Kiểm thử, công cụ debug và xuất bản build

> **Mục đích:** cách kiểm tra game chạy đúng ở từng tầng, phím và lệnh debug, cách báo lỗi, cách xuất bản build và đánh số phiên bản.
> **Dùng khi:** viết hệ thống mới; trước khi gộp vào `main`; trước khi xuất bản build cho người khác chơi; khi gặp hoặc nhận báo lỗi.
> **Cập nhật:** 02/01/2027

## 1. Các tầng kiểm thử

| Tầng | Kiểm cái gì | Công cụ | Khi nào |
|---|---|---|---|
| Test tự động | Công thức và logic không cần scene: cấp, giá, sát thương, rơi đồ, lưu và tải; dữ liệu khớp bảng tính | `tests/scenarios/` (mục 2) | Sau mỗi lần sửa công thức hay số liệu; trước khi gộp |
| Bài thử trong sân | Chiến đấu chạy thật trong cảnh thử: bộ đệm phím, combo, tụ lực, né, Né Chuẩn, nhắm mục tiêu, AI của quái, Thế, hitstop, rung | `tests/scenarios/` (mục 2) | Sau mỗi lần sửa người chơi, kẻ địch, đòn đánh, camera; trước khi gộp |
| Cảnh thử | Cảm giác đánh và cơ chế: đòn, né, AI, boss | Scene trong `levels/test/` cùng phím debug | Hằng ngày |
| Smoke test | Vòng chơi cơ bản vẫn chạy | Mục 5 | Trước mỗi lần gộp vào `main` |
| Hồi quy | Hệ thống đã xong không bị hỏng | Mục 6 | Cuối sprint; trước khi xuất bản build |
| Playtest | Người khác chơi | [playtest.md](playtest.md) | Cổng M1, M2 |

## 2. Test tự động

- Không dùng addon (QĐ-039): test công thức và bài thử trong sân cùng viết theo `tests/scenarios/kit.gd`, chạy cùng một cách. File mẫu cho save đặt trong `tests/fixtures/`.
- Test công thức dùng bộ số ghi ngay trong bài, không đọc `data/balance.tres`: chỉnh cân bằng thì test vẫn xanh, sửa sai công thức thì đỏ.
- Viết phần tính toán thành hàm không cần scene (`StatScaling`, `DamageCalculator`, hàm giá lên cấp…) để test gọi thẳng được.
- Hàm có ngẫu nhiên nhận một `RandomNumberGenerator` từ ngoài vào, để test đặt `seed` cố định.
- So số thực bằng `is_equal_approx` hoặc sai số 0,01, không so bằng `==`.

**Các ca test tối thiểu** (số lấy từ [du-lieu.md](du-lieu.md) và các đặc tả). Từ S7, `test_stats` có các ca từ cấp tới phạt thiếu yêu cầu, modifier, Linh Thạch rơi; `test_rules` có sát thương, `InputBuffer`, `TimeScale`. Các ca còn lại viết ở sprint làm hệ thống đó:

| Hàm | Đầu vào | Kết quả mong đợi |
|---|---|---|
| Cấp từ thuộc tính | Kiếm Khách; Vô Căn | 8; 1 |
| Giá lên cấp C(L) | L = 1, 30, 60 | 302; 2.970; 9.270 |
| Tổng giá lên cấp | 8 → 20 | 12.760 |
| Chỉ số dẫn xuất | Kiếm Khách | Khí Huyết 510, Linh Lực 150, Thể Lực 106, Tải trọng 54 |
| Đường cong ăn theo | 10, 16, 20, 30, 40, 60, 99 điểm | 0,25; 0,40; 0,50; 0,675; 0,85; 0,90; 1,00 |
| Công vũ khí | Thanh Phong Kiếm Phàm +0, Thân Pháp 16, Lực Đạo 11 | 126,875 |
| Công vũ khí | Cùng kiếm, Phàm +5; Linh +5 | 177,625; 261,625 |
| Phạt thiếu yêu cầu | Khai Sơn Đao, Lực Đạo 11 | 78 |
| Sau phòng ngự | Thô 100 với phòng 50, 100, 200; thô 160 với phòng 34 | 66,67; 50; 33,33; 131,96 |
| Giá cường hóa | +1 … +5 | 100; 300; 600; 1.000; 1.500 (tổng 3.500) |
| Giá bán | Giá 300 | 75 |
| Modifier | Gốc 100, +10 phẳng, +20% và +30% | 165 |
| Linh Thạch rơi | Hồi 1: quái thường; boss | 40; 1.600 |
| Kiểu né theo tải trọng | Tỉ lệ 0,29; 0,30; 0,70; 0,71; 1,01 | nhanh; thường; thường; nặng; quá tải |
| Ô vòng chọn | (0, −1); (1, 0); (0, 1); (−1, 0) | 0; 2; 4; 6 |
| Bảng rơi có `group` | 10.000 lần, `seed` cố định | Không lần nào rơi 2 món cùng nhóm |
| `InputBuffer` | push `attack`, tick 0,1 giây, consume; push rồi tick 0,25 giây, consume; như trước nhưng tick với `held = true` | `true`; `false`; `true` |
| `TimeScale` | Yêu cầu 0,05 và 0,3 cùng lúc, tốc độ game 1,0; rồi nhả 0,05 | 0,05; 0,3 |
| Lưu và tải | `GameState` mẫu → JSON → `GameState` | Giống hệt bản đầu |
| Chuyển đổi save | Mọi file `tests/fixtures/save_v<N>.json` | Tải được, đúng `SAVE_VERSION` mới nhất |

**Bài thử trong sân** (từ S3)

Mỗi bài trong `tests/scenarios/` nạp một cảnh thử (mặc định `test_arena`), tự gửi phím, chuột, nút tay cầm rồi đọc trạng thái từng nhịp vật lý; in từng điểm `đạt` hoặc `HỎNG`. Lỗi script trong lúc chạy cũng tính là một điểm hỏng, vì Godot chỉ in ra rồi bỏ dở hàm đang chạy. Mã thoát: 0 là đạt hết, 1 là có điểm hỏng, 2 là quá 100 giây, 3 là gọi sai tên. Chạy từ thư mục gốc dự án:

- Một bài: `<godot> --headless --path . --script tests/scenarios/run_scenario.gd -- test_combo`
- Bài **không** ghi (nhanh) thì đừng thêm `--fixed-fps`: `test_perfect_dodge`, `test_regressions` sẽ báo hỏng giả, vì khựng hình và thời gian chậm tính theo giờ thực.
- Các bài ghi (nhanh) trong bảng thêm `--fixed-fps 60` trước `--script`: giờ game chạy nhanh hơn giờ thực nhiều lần, không thì quá hạn 100 giây.
- `test_shake_pixels` bỏ `--headless`: bài này đo trên ảnh thật nên cần card đồ họa. Nó mở một cửa sổ giành bàn phím khoảng 10 giây, đừng gõ gì lúc đó.
- Chạy nhiều bài cùng lúc được, nhiều nhất 6 bài. Riêng `test_rules`, `test_hitstop`, `test_shake`, `test_shake_pixels` đo giờ thực nên phải chạy một mình: máy bận thì báo hỏng giả.

| Bài | Kiểm gì |
|---|---|
| `test_rules` | `InputBuffer`, `TimeScale`, công thức sát thương, thông số đòn khớp đặc tả; tên bus âm thanh trong mọi scene |
| `test_stats` (nhanh) | Công thức của `StatScaling`, modifier cộng và gỡ, khắc hệ, kháng; thay đồ, khắc hệ trên người chơi thật trong trận |
| `test_data` (nhanh) | CSV khớp `.tres`, `Database` có đủ, sáu xuất thân đúng cấp; nhập hai lần không đổi gì; sửa CSV rồi nhập thì số trong game đổi; ô, dòng, file sai thì báo đúng chỗ. Danh sách `WAITING` trong bài là ID còn chờ sprint sau: có dữ liệu thì bỏ khỏi đó |
| `test_character` (nhanh) | Tạo nhân vật trên một trang bằng bàn phím, tay cầm, chuột: bấm Bắt đầu ngay, sáu xuất thân đúng cấp và chỉ số, tín vật, bộ màu, tên tiếng Việt; lùi, hủy; mười hai vẻ ngoài đủ mảnh và khác nhau; vào trận đúng nhân vật; tô màu không lẫn sang người khác |
| `test_progress` (nhanh) | Thắp sao, tẩy tủy, đột phá: giá, trần, hủy thì không đổi gì; sáu Thiên Phú đầu đo ngay trong trận; Linh Đài, HUD báo |
| `test_inventory` (nhanh) | Túi đồ, ô trang bị, Bí Kỹ, Phú Linh, Tâm Khiếu, vòng chọn trong `GameState`: thêm, bớt, gộp chồng, tách phẩm, đổi chỗ, không mất và không nhân đôi món nào; ghi ra rồi đọc lại y nguyên; sáu xuất thân có đúng đồ |
| `test_gear` (nhanh) | Đồ trên người thật: thiếu yêu cầu, bốn mức tải trọng, quãng né và khung bất tử từng kiểu, quá tải, Phú Linh, khắc hệ, tay không, đổi vũ khí, HUD |
| `test_arts` (nhanh) | Từng Bí Kỹ, phép, pháp bảo, đan: sát thương, tầm, tiêu hao, hồi chiêu, buff, hủy bằng né, hết đồ, thiếu yêu cầu, ngưỡng Đạo Tâm |
| `test_movesets` (nhanh) | Bộ đòn đại đao, côn: khung hình, tầm, góc quét, Thế, nhịp so với kiếm; nối đòn, tụ lực, Phản kích của từng bộ |
| `test_books` (nhanh) | Đọc sách, lắp tự động, sách trùng; quái chỉ rơi cuốn chưa có, ưu tiên cuốn hợp vũ khí; hai ô Bí Kỹ, bấm và giữ, nút riêng; lưu rồi đọc lại |
| `test_new_arts` (nhanh) | Sáu Bí Kỹ của S12B: Linh Lực, né hủy, việc riêng của từng chiêu |
| `test_new_spells` (nhanh) | Ngự Kiếm Thuật, Độn Thổ, Phục Địa Phù: như trên, cả chỗ hiện ra sát vách, sát nước |
| `test_inner_arts` (nhanh) | Bốn tâm pháp: phần được, phần mất đo trong trận; đổi cái khác thì hết hẳn; màn Tâm Pháp |
| `test_crafting` (nhanh) | Rèn, thăng phẩm, luyện đan, mua bán, hồ lô, rơi đồ, thu thập, Vạn Thú Lục trong `GameState` và trong trận: đúng giá, đúng chỉ số, thiếu gì thì không mất gì; bảng rơi thử 10.000 lần; dược dẫn khi uống thật; hạ 30 con thì +5% |
| `test_crafting_menus` (nhanh) | Các màn Lò Rèn, Đan Phòng, cửa hàng, hồ lô, Vạn Thú Lục bấm bằng tay cầm và chuột; đi bộ tới được từng trạm, từng điểm hái. Dùng cảnh `test_boss_ha_ba` |
| `test_quests` (nhanh) | `QuestManager`, cờ, lựa chọn, danh vọng trong `GameState`, không cần đi lại: bảy loại mục tiêu, rẽ nhánh, thưởng, tự nhận khi vào khu, giao đồ, ghi ra rồi đọc lại |
| `test_dialogue` (nhanh) | Bắt chuyện, chữ hiện dần, chọn câu trả lời bằng phím, tay cầm, chuột; bị đánh lúc đang nói; mọi file thoại: câu vừa khung, font đủ ký tự, tên người nói có trong bảng `npcs`, lối nào cũng tới được chỗ hết lời |
| `test_world` (nhanh) | Khu Gò Hoang trong `main.tscn`: rương, lối tắt, cột cờ giữ nguyên sau khi nghỉ và sau khi đổi khu; truyền tống hai chiều; biển chỉ đường; chết ở khu khác, cả giữa trận boss; quái lên xuống gò, tên bay chếch |
| `test_save` (nhanh) | Ghi ra rồi đọc lại đủ mọi nhóm của đặc tả; từng mốc tự lưu; ngắt giữa lúc ghi, file cụt, sai kiểu, rỗng, từ bản mới hơn; `.bak`, `.corrupt`; file mẫu `save_v1.json`; chết rồi tắt ngay; F5, F9 |
| `test_difficulty` (nhanh) | Ba độ khó: sát thương nhận vào, Khí Huyết địch, cửa sổ Né Chuẩn, lượt hồ lô, Linh Thạch khi chết; đổi giữa trận. Kèm tốc độ game, hiện FPS, ẩn gợi ý nút |
| `test_title` (nhanh) | Màn hình chính chỉ bằng tay cầm: Tiếp tục, Chơi mới (có phim mở đầu), ghi đè, Tải, Xóa, ô hỏng, lưu không được, Ghi công |
| `test_story` (nhanh) | Cảnh truyện: bỏ qua ở mọi lúc, tự chạy hết, game dừng và nhả đúng; phụ đề, thẻ tên; hỏi "Bắt đầu từ đâu" rồi đi thẳng tới Gò Hoang |
| `test_prologue` (nhanh) | Trọn Mở đầu như người chơi, đường thua: Trảm Tiên Đài, từng bài dạy nút, sáu Ngục Tốt, gục trước Đao Phủ, cảnh sao rơi, Phù Quan Trạch, Đăng Nhi, Linh Đài đầu tiên, lên đò tới Gò Hoang |
| `test_prologue_ends` (nhanh) | Các ngả khác của Mở đầu: thắng Đao Phủ, tắt ngang lúc gục và lúc thắng, chết dọc đường, tải lại ở từng mốc, sáu xuất thân |
| `test_act1` (nhanh) | Khối xám Hồi 1: scene khớp sơ đồ chữ, đổi một ký tự thì khu đổi theo, gõ sai thì báo; biển hai đầu khớp nhau; từ đầu khu tới được mọi vật; camera không bị vách che; dấu chỉ đường dẫn sang khu có đích |
| `test_act1_walk` (nhanh) | Đi bộ thật hết sáu khu, không lọt sàn, không kẹt; in số mét, số phút, quãng dài nhất không gặp gì. Kèm tên khu thì chỉ đi khu đó: `-- test_act1_walk ngoai_trach`; muốn nhanh thì chạy mỗi khu một tiến trình |
| `test_act1_flow` (nhanh) | Đường demo của Hồi 1 bằng nút bấm: mở hai lối tắt từ phía có then, đánh Hà Bá ở Hắc Thủy Vực, gục thì sống lại ở trại rồi quay lại nhặt Tàn Niệm, hạ nó thì qua Cổng Cờ |
| `test_status` (nhanh) | Sáu hiệu ứng trạng thái: dồn thanh tích, phát tác, tác dụng lên quái thường, tinh anh, người chơi; kháng, hệ khắc, cạn thanh, chỗ hiện trên màn hình |
| `test_status_boss` (nhanh) | Hiệu ứng trong trận Hà Bá: ngưỡng của boss, mất máu qua mốc đổi phase, chết vì độc, người chơi gục trước thì thua, đánh lại từ đầu; lệnh `status` |
| `test_photos` (nhanh) | Lệnh chụp ảnh (mục 4): mỗi khu đủ góc mà không thừa, vật đáng xem nào cũng nằm trong một ảnh, đi chụp không làm truyện hay trận nào bắt đầu |
| `test_loop` (nhanh) | Trọn một vòng của cổng M2 bằng nút bấm: tạo nhân vật, nhận việc, đánh, dựng cờ, báo tin, lên cấp, mua đá, cường hóa, thoát, Tiếp tục, chết, tắt ngang, mở lại, nhặt Tàn Niệm |
| `test_quest_log` (nhanh) | Nhật ký nhiệm vụ, màn truyền tống bấm bằng tay cầm và chuột; bố cục ở 1600×1080 và 1920×1080, cả khung thoại dài nhất |
| `test_guide` (nhanh) | Dấu chỉ đường và bản đồ nhỏ ở Gò Hoang: đích đúng cho từng loại mục tiêu, dấu đổi thành mũi tên khi ra ngoài khung hình, số mét, ký hiệu của người, Linh Đài, trạm, Tàn Niệm; sang khu khác thì đổi bản đồ |
| `test_sample_quests` (nhanh) | Ba nhiệm vụ mẫu chơi trọn như người chơi: đi bộ bằng phím, nói chuyện, chọn, hái mỏ, dựng cờ; làm theo thứ tự khác cũng xong. Quái thì hạ bằng một đòn cho sẵn |
| `test_radial` (nhanh) | Vòng chọn bằng tay cầm và chuột: chạm, giữ, chế độ nhấn, thời gian chậm, trúng đòn, né, bấm Đánh, đang khóa mục tiêu; ô Pháp trên HUD |
| `test_gear_menus` (nhanh) | Trang bị, Túi Càn Khôn, Tâm Khiếu, Bí Kỹ, Đột phá, Tẩy tủy bấm bằng tay cầm; vài thao tác bằng chuột; nút Y dùng đúng Bí Kỹ vừa lắp. Dùng cảnh `test_boss_ha_ba` |
| `test_gear_layout` (nhanh) | Túi có đủ mọi món, đi qua từng món ở từng màn, ở 1600×1080 và 1920×1080: không gì ra ngoài khung, không chữ nào bị cắt. Thêm món tên dài thì chạy bài này |
| `test_combo` | Khung hitbox, nối đòn, sát thương lên bù nhìn, một nhát trúng hai, né hủy đòn, hướng chém |
| `test_charge` | Phân biệt nhấn với giữ, hệ số tụ lực, thiếu Thể Lực, nút đòn nặng riêng |
| `test_dodge` | Quãng né, khung bất tử, Thể Lực, trúng đòn, choáng, gục và sống lại |
| `test_perfect_dodge` | Đòn chạm ở từng nhịp của cú né: Né Chuẩn, bất tử hay trúng; đòn chớp đỏ; Phản kích; thời gian chậm chồng với khựng hình. Dùng cảnh `test_dodge` |
| `test_targeting` (nhanh) | Hình nón tự nhắm, thứ tự ưu tiên, vách che; khóa, đổi, nhả mục tiêu bằng chuột và tay cầm; chạy và né khi đang khóa |
| `test_enemies` (nhanh) | Tầm nhìn, nghe, báo tin; tắt AI khi ở xa; mốc chớp báo, hitbox và sát thương của Thủy tặc; khựng; vé tấn công với ba con; mất dấu, quay về, chết, dựng lại |
| `test_archer` (nhanh) | Mũi tên: tốc độ, sát thương, né chuẩn, vách; lính Chấp Pháp giữ khoảng cách, lùi, đá, tìm đường bắn |
| `test_act1_enemies` (nhanh) | Sáu loài và sáu tinh anh của Hồi 1 (S14): từng đòn chớp báo, trúng đúng khung, đủ sát thương; đạn độc, chuỗi hai nhát, ba mũi xòe quạt, vòng báo trên đất; đòn lao tới nơi ở cả hai đầu quãng dùng đòn; ma thú hồi máu; tinh anh choáng và Đoạt Mệnh được |
| `test_beasts` (nhanh) | Mô hình thú: bàn chân không trượt ở mọi tốc độ, lúc rẽ, lùi, bị đẩy; thân rắn không trượt ngang; các loài không trùng dáng |
| `test_crowd` (nhanh) | Chỉ để đo, chạy một mình: bộ xử lý tốn bao nhiêu mili giây mỗi khung khi 12 quái cùng đánh; số lưới, số tam giác mỗi loài. FPS thật xem bằng F10 |
| `test_poise` (nhanh) | Thế tăng giảm, choáng, Đoạt Mệnh từ mọi phía, chết vì Đoạt Mệnh; hạ tinh anh từ đầy máu; chớp đỏ |
| `test_navigation` (nhanh) | Hơn 100 đường đi trên navmesh của `test_arena`, `test_marsh` và từng khu Hồi 1 không quẹt vách; quái chạy qua, đánh tới người chơi ở các góc khó; có người đứng chắn đường về, đường tuần; người chơi ở bên kia nước |
| `test_flask` (nhanh) | Hồ lô: mốc trừ lượt, hồi máu, hủy bằng né, bị đánh giữa chừng, hết lượt, nạp đầy |
| `test_skills` (nhanh) | Linh Lực, Nhất Thiểm, Hỏa Phù: tiêu, hồi khi đánh trúng, tự hồi, thiếu; quãng lướt, xuyên qua địch, vướng vách thì tự lách ra, đạn, niệm sát vách; vách 1 m và trụ 2 m (QĐ-031) |
| `test_linh_dai` (nhanh) | Thắp, nghỉ, menu, quái hồi sinh; chết, hồi sinh, Tàn Niệm cả ba trường hợp. Dùng cảnh `test_boss_ha_ba` |
| `test_boss_attacks` (nhanh) | Từng chiêu của Hà Bá: khớp bảng số, mốc chớp, sát thương, cách né, chạy vòng quanh thì vẫn trúng vồ cắn, bị cắt ngang thì dọn sạch |
| `test_boss_flow` (nhanh) | Trận Hà Bá từ lúc vào tới lúc thắng hoặc thua: cửa sương, chọn chiêu, khoảng thở cả khi bị áp sát, đổi phase, nước sâu, choáng, Đoạt Mệnh, "Ở lại" trên bảng kết quả |
| `test_debug` (nhanh) | F6, console và từng lệnh, F2 |
| `test_duel` (nhanh) | Không phải bài đạt hay hỏng: người chơi máy đánh trọn trận Hà Bá rồi in thời lượng, số lần gục, máu mất theo chiêu. Bốn số sau tên bài: tay nghề né 0–1, số nhát mỗi lần boss hở, số ngẫu nhiên, phần tải trọng (0,1 né nhanh, 0,5 né thường, 0,9 né nặng). Ví dụ `-- test_duel 0.4 1.5 1 0.9`. Số thứ năm là ID một chiêu thì máy chỉ dùng chiêu đó, để so các chiêu: `-- test_duel 0.6 2.5 1 0.5 art_xuat_phong` |
| `test_duel_headsman` (nhanh) | Cũng chỉ để đo: người chơi máy đánh Đao Phủ Thiên Lao, in gục lần đầu sau mấy giây, hạ trong bao lâu. Số sau tên bài như `test_duel`, số thứ năm là ID xuất thân. Ví dụ `-- test_duel_headsman 0.4 1.5 1 0.1 org_vo_phu` |
| `test_waves` (nhanh) | Cũng chỉ để đo: người chơi máy đánh Thí Luyện, in từng đợt mất bao lâu, trúng mấy nhát, chết mấy lần. Bốn số sau tên bài: tay nghề né 0–1, số nhát liền nhau, số ngẫu nhiên, đánh tới đợt mấy; thứ năm là ID xuất thân để đổi vũ khí (`org_kiem_khach` kiếm, `org_vo_phu` đại đao, `org_tang_nhan` côn). `--wave=10` thì đánh ngay từ đợt đó. Ví dụ `-- test_waves 0.4 3 5 12 org_vo_phu` |
| `test_settings` (nhanh) | Ghi, đọc lại, file hỏng; đổi phím có hiệu lực ngay, đổi chỗ, khôi phục; đòn nặng ở nút riêng; cò tay cầm bóp một lần chỉ ra một nhát |
| `test_menus` (nhanh) | Tạm dừng, Cài đặt, Đổi phím, màn hình chính bằng bàn phím và tay cầm; độ tương phản của chữ trên khung giấy và Tinh Đồ; gạt cần đổi đúng một nấc; đứng dậy khỏi Linh Đài bằng nút tay cầm |
| `test_bug_report` (nhanh) | F8: nội dung báo cáo, không lộ tên người dùng Windows; mở đè lên Tạm dừng, console rồi đóng theo mọi thứ tự thì game vẫn chạy lại |
| `test_thi_luyen` (nhanh) | Nhịp các đợt, chỗ quái ra, chết và nghỉ giữa đợt, hết giờ ở cả ba lúc (đang đánh, đang nghỉ, chết), bảng kết quả, gợi ý phím, sổ ghi |
| `test_hitstop` | Phím bấm lúc khựng hình không mất, mức rung khi gọi thẳng, tắt rung |
| `test_shake` | Rung camera khi đòn trúng thật |
| `test_regressions` | Các lỗi rà soát S3 tìm ra, để không quay lại; năm đòn của người chơi bước tới đúng quãng trong bảng |
| `test_stress` (nhanh) | Bấm ngẫu nhiên 6 phút giờ game, không kẹt trạng thái; bù nhìn hồi máu, đổ, dựng lại |
| `test_sound` | Vẽ độ to của bus SFX ra chữ để đọc bằng mắt; chỉ tự kiểm là có thu được âm |
| `test_shake_pixels` | Ảnh trên màn hình dời bao nhiêu điểm ảnh khi rung |

- Con số cân bằng đổi thì sửa số mong đợi trong bài thử ở cùng commit.
- Bài thử dùng file cài đặt và thư mục sổ ghi riêng, xóa khi xong, nên không đụng tới cài đặt thật và `user://playtest/` trên máy.
- Điều hướng menu của Godot chỉ nhận phím tới ngoài nhịp vật lý: `await process_frame` trước khi gửi phím cho menu.
- Dòng `resources still in use at exit` ở cuối là do thoát lúc tiếng còn đang ngân, không phải bài thử hỏng.
- Bài mới: kế thừa `kit.gd`, viết lại `run()`, đặt tên `test_<hệ thống>.gd`. `kit.gd` có sẵn hàm gửi phím, đặt quái (`spawn_enemy()`), giữ quái đứng yên (`freeze()`), nhấn phím và nút tay cầm cho menu (`press_key()`, `press_pad()`), chờ có hạn (`wait_until()`). Chờ tới khi thấy điều cần thấy, đừng chờ đúng một số nhịp; đo thời gian bằng `game_time()`, vì khựng hình tính theo giờ thực nên dưới `--fixed-fps` kéo dài nhiều nhịp.
- Từ S12 mỗi bài dùng một thư mục lưu riêng (`user://save_thu_<số tiến trình>`, tự dọn khi thoát), không đụng tới ô lưu thật. `kit.gd` có thêm `wait_scene()` và `wait_main()` để chờ đổi cảnh.
- Từ S11 `kit.gd` có thêm `walk_to()` (đi bộ bằng phím theo navmesh, né người chắn đường), `hold_move()`, `kill()`. Bài chạy trong `main.tscn` thì sửa `scene_path()`, xem `test_world.gd`.
- Sửa file `.dialogue` thì nhập lại asset (`<godot> --headless --path . --import`) trước khi chạy bài thử.
- Từ S9, `kit.gd` giữ người chơi ở mức né thường (`load_part()` trả về 0,5), để số đo của các bài cũ còn so được. Bài cần tải trọng thật thì viết lại hàm đó, trả về −1. Mặc đồ, dạy phép trong bài thử: `wear(ô, id)`, `teach(id)`.
- Thử chuột trên menu thì đặt `root.size = Vector2i(1920, 1080)` trước: cửa sổ lúc `--headless` nhỏ xíu, chuột không chạm tới nút nào mà bài thử vẫn đạt suông. Kiểm thêm `is_hovered()`.

## 3. Cảnh thử

| Scene | Có gì | Từ sprint |
|---|---|---|
| `levels/test/test_camera.tscn` | Nền ô cờ 1 m, 25 cột cao thấp, khối đỏ chạy vòng 12 giây (dừng 1 giây ở mỗi góc) thay cho nhân vật; CameraRig và F7 (S1-05). Dùng khi chỉnh camera mà chưa cần nhân vật | S1 |
| `levels/test/test_marsh.tscn` | Góc đầm 40×40 ô dựng bằng GridMap với 21 khối (S1-06, S2-08): hồ có cầu ván và thuyền, ao sen, đường đá lát, gò cao 1 m có bậc đá và dốc đất, hàng rào cọc gỗ, viền đá quanh cảnh: cao 2 m ở cạnh bắc và cạnh tây, 1 m ở cạnh đông và cạnh nam để không che nhân vật khi camera nhìn từ góc đông nam. Nước chặn người chơi; đi ra nước chỉ qua cầu. Có 146 bụi lau, 3 đèn lồng, 1 cây liễu, sương trên mặt nước, bóng mây, bông lau bay. Đã nướng navmesh nhưng chưa đặt quái (S4-07). Nhân vật 3D đánh và né được, HUD tạm, CameraRig, LevelLook, đủ phím F1 đến F4, F7, F10, F11, F12. Ảnh nền của màn hình chính chụp ở đây | S1 |
| `levels/test/test_input.tscn` | Bấm phím, nút chuột hay nút tay cầm thì hiện tên hành động; hiện cả hành động đang giữ, vector `move` và `aim`, tên tay cầm đang cắm (S1-03) | S1 |
| `levels/test/test_font.tscn` | Theme chung và font: chuỗi thử của S2-05, mọi chữ có dấu, ký hiệu, một đoạn văn, nút bấm đi được bằng bàn phím và tay cầm. Dòng dưới cùng báo glyph còn thiếu (S2-05) | S2 |
| `levels/test/test_ui.tscn` | Khung giấy cuộn: tiêu đề, các kiểu chữ, nút ở mọi trạng thái, thanh trượt, ô nhập, chú thích khi rê chuột; chỉ số sáu xuất thân đọc từ `Database` (S7-07) | S7 |
| `levels/test/test_arena.tscn` | Sân đá lát 22×22 m có tường bao, để thử đòn (S3). Ba bù nhìn 450 Khí Huyết, phòng ngự 40, luôn hiện số sát thương, ngừng bị đánh 3 giây thì hồi đầy, hết máu thì đổ rồi 2 giây sau dựng lại: một con đứng riêng, hai con đứng sát nhau để thử một nhát trúng hai, trong đó một con mặc giáp để nghe tiếng kim loại. Một vùng thử né (`pulse_zone.tscn`): vòng trên đất đầy dần, chớp trắng 0,25 giây rồi gây đòn, 2 giây một lượt. Từ S4 có quái, chỗ đứng là `EnemyPost`: chết 3 giây và người chơi đi xa hơn 9 m thì dựng lại. Nhìn trên màn hình: hai Thủy tặc ở góc dưới (một con đi tuần), một Thủy tặc với một lính Chấp Pháp ở góc trái, Thủy tặc tinh anh ở góc phải. Vách đá chữ L cao 1 m và trụ đá 2 m để thử vòng tránh, che tầm bắn. Có HUD tạm, đủ phím F1 đến F4, F7, F10, F11, F12. Đấu trường 10 phút của cổng M1 là cảnh riêng, `test_thi_luyen` | S3 |
| `levels/test/test_dodge.tscn` | Một vùng đòn quanh bù nhìn, 2 giây một lượt: lượt chớp trắng xen lượt chớp đỏ có âm trầm. Để tập Né Chuẩn và Phản kích mà không vướng quái. Chỉ tiêu né: [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 15 | S4 |
| `levels/test/test_boss_ha_ba.tscn` | Lối đi qua đầm có Linh Đài "Bến Lau" và hai Thủy tặc (hồi sinh khi nghỉ), rồi cửa sương và đấu trường Hà Bá. Từ S10, bên phải chỗ vào có sạp hàng, Lò Rèn, Đan Phòng; dọc lối đi có chín điểm hái và mỏ (`GatherPoints`). Gốc cảnh là `Level`: chết thì rơi Tàn Niệm, hồi sinh ở Linh Đài. Boss đã hạ thì không hiện lại tới khi tắt game. Hạ được boss thì 6 giây sau hiện bảng kết quả (S6); chọn "Ở lại" để nhặt đồ và chế tạo tiếp (S10). Đủ phím F1 đến F4, F6, F7, F10, F11, F12, console | S5 |
| `levels/test/test_thi_luyen.tscn` | **Thí Luyện**, đấu trường 10 phút của cổng M1 (S6-02): sân 22×22 m, quái ra theo đợt từ 8 chỗ quanh sân, 12 đợt rồi quay vòng từ đợt 7; bảng đợt ở `data/waves/thi_luyen.tres`. Có Linh Đài "Sân Luyện": nghỉ hoặc chết giữa đợt thì đánh lại đợt đó. Hết giờ thì đánh nốt đợt đang dở rồi hiện bảng kết quả. Bản debug vào thẳng một đợt bằng `--wave=12` sau dấu `--`. Vào từ màn hình chính | S6 |
| `levels/test/test_systems.tscn` | Khu **Gò Hoang**, bản đồ thử của S12-05, dựng từ S11. Hai Linh Đài (Bến Nước, Gò Hoang), sạp hàng, Lò Rèn, Đan Phòng, tám điểm hái, bốn người nói chuyện được, ba nhiệm vụ mẫu, bảy chỗ quái (ba lính Chấp Pháp trên gò, hai Thủy tặc, một tinh anh, thủy quỷ theo nhiệm vụ), rương, lối tắt, cột cờ, biển chỉ đường sang Bến Lau. Bấm F6 trên cảnh này thì nó tự chuyển vào `main.tscn` | S11 |

Sáu khu khối xám của Hồi 1 (S13) là khu thật, không phải cảnh thử: có gì, vào bằng cách nào xem [khu-hoi-1.md](dac-ta/khu-hoi-1.md), mục 1. Đừng mở thẳng từng cảnh; vào game rồi gõ `area ngoai_trach` trong console.

## 4. Công cụ debug

Phím debug chỉ chạy khi `OS.is_debug_build()` là `true` (chạy trong editor hoặc bản xuất có "Export With Debug"). Riêng F8 có trong mọi bản build tới hết Demo, để người chơi thử tự báo lỗi (S6-01).

| Phím | Việc | Từ sprint |
|---|---|---|
| F1 | Hiện hitbox (đỏ, chỉ trong khung hiệu lực), hurtbox (xanh lam, đang bất tử thì mờ đi) và số sát thương nổi trên đầu địch. `HitboxView` tạo các khối này khi bật, trong nhóm `debug_shape`, và xóa khi tắt. Bù nhìn luôn hiện số | S3 |
| F2 | Trạng thái người chơi ở góc phải: tên state, số khung của đòn, khung bất tử (nhân vật ánh xanh lam), phím trong bộ đệm, thời gian giữ Đánh, Khí Huyết, Thể Lực, tốc độ thời gian. Từ S4 thêm cửa sổ Né Chuẩn (nhân vật ánh vàng), thời gian còn được Phản kích, mục tiêu đang khóa; từ S5 thêm Linh Lực; từ S7 thêm cấp, công, phòng ngự; từ S9 thêm tải trọng và kiểu né | S3 |
| F3 | AI (`EnemyView`): trên đầu mỗi quái là trạng thái, khung của đòn, vé tấn công, Thế, chiêu định ra và hồi chiêu; trên đất là vùng phát hiện (xanh lam), tầm của chiêu định ra (cam), đường nối tới chỗ nó tin là có người chơi (trắng) ([dac-ta/ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 7) | S4 |
| F4 | Bất tử cho người chơi; đang bật thì góc trái dưới ghi "Bất tử (F4)" | S3 |
| F5 | Lưu nhanh vào `user://save_debug.json` | S12 |
| F6 | +10.000 Linh Thạch | S5 |
| F7 | Đổi camera orthographic ↔ perspective (S1-05) | S1 |
| F8 | Báo lỗi: chụp màn hình kèm ghi chú (xem dưới) | S6 |
| F9 | Tải nhanh từ `user://save_debug.json` | S12 |
| F10 | Bảng FPS (`PerformanceOverlay`), làm mới mỗi giây: FPS, thời gian khung hình trung bình và chậm nhất, thời gian CPU và GPU để dựng hình, số lệnh vẽ, mức đồ họa, số quái đang hoạt động (đếm nhóm `active_enemies`), tên GPU (S2-04) | S2 |
| F11 | Đổi mức đồ họa Thấp ↔ Chuẩn (`LevelLook`, S2-04); cảnh không có `LevelLook` thì phím không làm gì | S2 |
| F12 | Bật tắt dựng hình pixel (`PixelView`): tắt thì cửa sổ dựng 3D ở độ phân giải gốc, để so (QĐ-019) | S1 |
| `` ` `` | Mở console | S5 |

- Phím F do một node `DebugKeys` (`tools/debug_keys.gd`) trong `main.tscn` xử lý; node tự xóa khi không phải bản debug (trừ phần F8). Khi chưa có `main.tscn`, đặt `DebugKeys` trong từng cảnh thử và gán `camera_rig`, `level_look`, `player` cho nó.
- Nếu chạy game nhúng trong editor mà phím F không tới được game, chạy game ở cửa sổ riêng.

**Console** — `tools/debug_console.tscn`, `DebugKeys` tạo ở lần mở đầu; gõ `help` để xem lệnh. Mở ra thì game dừng, để chữ gõ vào không thành phím điều khiển; `` ` `` hoặc Esc để đóng, phím lên để gọi lại lệnh trước. Thêm lệnh thì ghi vào `HELP` và thêm một nhánh trong `_run()` của `tools/debug_console.gd`. Mỗi lệnh thêm khi sprint tương ứng cần; tổng khoảng 3–4 giờ, lấy từ giờ dự phòng của sprint.

| Lệnh | Ví dụ | Việc | Từ sprint |
|---|---|---|---|
| `help` | | Liệt kê lệnh | S5 |
| `god` | | Bật tắt bất tử, như F4 | S5 |
| `heal` | | Hồi đầy, nạp hồ lô | S5 |
| `linh_thach <n>` | `linh_thach -500` | Cộng hoặc trừ Linh Thạch | S5 |
| `kill_all` | | Hạ mọi quái trong khu (có phát `enemy_killed`); boss chưa vào trận thì chừa lại | S5 |
| `speed <x>` | `speed 0.5` | Tốc độ thời gian 0,1–2, qua `TimeScale` | S5 |
| `spawn <enemy_id>` | `spawn enm_thuy_tac` | Tạo quái trước mặt | S7 |
| `attr [<thuộc tính> <n>]` | `attr than_phap 30` | Đặt thuộc tính, bỏ qua giá và trần; không kèm gì thì liệt kê | S7 |
| `equip [<ô> <id>]` | `equip weapon_1 wpn_khai_son_dao` | Mặc đồ vào ô, chưa có thì cho luôn; `none` thì cởi; không kèm gì thì liệt kê | S7 |
| `breakthrough [<id Thiên Phú>]` | `breakthrough tln_ngo_dao_ne` | Mở màn đột phá, bỏ qua điều kiện vật phẩm; kèm ID thì đột phá luôn, không hỏi | S8 |
| `talent [<id>]` | `talent tln_bo_phap_nhe` | Thêm Thiên Phú, không xét cảnh giới; không kèm gì thì liệt kê | S8 |
| `respec` | | Mở màn tẩy tủy | S8 |
| `give <id> [n]` | `give con_hoi_xuan_dan 5` | Thêm vật phẩm vào túi; `give all` là mỗi thứ một ít, nguyên liệu mỗi loại 20 | S9 |
| `kills <enemy_id> <n>` | `kills enm_thuy_tac 29` | Cộng số con đã hạ trong Vạn Thú Lục | S10 |
| `affinity <id>` | `affinity aff_cuong` | Phú linh vũ khí đang cầm; `none` thì gỡ | S9 |
| `flag <id> [true/false]` | `flag f_h1_trai_da_chiem true` | Bật tắt cờ; ví dụ này là gò đã dựng cờ. Không kèm gì thì liệt kê | S10 |
| `quest [<id> start/complete/reset]` | `quest qst_hd_thiet_ty start` | Nhận, làm xong hoặc làm lại nhiệm vụ; không kèm gì thì liệt kê | S11 |
| `dao_tam <n>` | `dao_tam 30` | Đặt Đạo Tâm, −100 tới 100 | S9 |
| `di_hoa <n>` | `di_hoa 10` | Tăng Dị Hóa | S11 |
| `rep [<faction_id> <bậc>]` | `rep fac_tan_tu 2` | Đặt danh vọng 0–4; không kèm gì thì liệt kê đủ chín phe, hội | S11 |
| `tp [<linh_dai_id>]` | `tp ld_test_03` | Truyền tống tới Linh Đài đã thắp; không kèm gì thì liệt kê | S11 |
| `area [<khu>]` | `area thao_thi` | Tới đầu một khu. Không kèm gì thì in mỗi khu đã chơi bao lâu, chạy bao xa, hạ mấy con từ lúc mở game; `area reset` đếm lại từ đầu | S13 |
| `status [<hiệu ứng>]` | `status trung_doc` | Gây hiệu ứng trạng thái cho kẻ đang khóa, kể cả bù nhìn; không khóa ai thì cho mình. Không kèm gì thì liệt kê sáu hiệu ứng. Đang bật bất tử (F4) thì hiệu ứng lên mình đứng yên | S13 |
| `save`, `load` | | Như F5, F9 | S12 |

**Báo lỗi bằng F8**

Autoload `BugReport` (`tools/bug_report.tscn`), dùng được ở mọi màn hình, kể cả khi menu khác đang mở.

1. Tạm dừng game, chụp màn hình trước khi hiện khung ghi chú.
2. Hiện khung để người chơi gõ vài dòng mô tả. Ctrl+Enter để lưu nhanh; Esc hoặc B để thôi.
3. Ghi vào `user://bug_reports/<năm-tháng-ngày_giờ-phút-giây>/`:
   - `screenshot.png`
   - `note.txt`: lời người chơi
   - `info.txt`: phiên bản game, hệ điều hành, CPU, GPU, cỡ cửa sổ, mức đồ họa, FPS, thiết bị đang dùng, scene; vị trí, trạng thái, Khí Huyết của người chơi và từng con quái
   - `godot.log`: bản sao của `user://logs/godot.log`. Bản release chỉ ghi file này xuống đĩa khi có lỗi, nên báo cáo không có nó tức là chưa có lỗi nào
   - `buoi_choi.txt`: sổ ghi buổi chơi (`Trial`), có trong Thí Luyện và trận Hà Bá
   - `save_snapshot.json`: trạng thái hiện tại (từ S12)
4. Báo đã ghi ở đâu, có nút "Mở thư mục" và "Chơi tiếp". Không tự mở Explorer, vì cửa sổ đó che mất game giữa trận.

Đường dẫn thư mục cá nhân trong hai file cuối thay bằng `~`, vì trong đó có tên người dùng Windows.

**Chụp ảnh mọi khu** (S13-05)

Một lệnh mở lần lượt từng khu, tới từng góc đáng xem, cho quái đứng yên rồi lưu PNG. Dùng để soát hình cả Demo mà không phải chạy bộ, và để trợ lý mở ảnh ra xem.

```text
<godot> --path . res://tools/level/photo_tour.tscn                            mọi khu, chừng 1,5 phút
<godot> --path . res://tools/level/photo_tour.tscn -- ngoai_trach thao_thi    vài khu
```

- **Lệnh này mở cửa sổ game** 960 × 540. Lưu hết việc khác trước khi chạy, đừng thu nhỏ cửa sổ. Cửa sổ không nhận phím, không có tiếng, tự đóng khi xong.
- Ảnh nằm ở `build/photos/` (git bỏ qua), khoảng 160 ảnh, 100 MB: `<khu>_tat_ca.png` gom mọi góc của khu vào một tờ, xem tờ này trước; `<khu>_00_toan_canh.png` nhìn cả khu từ trên; `<khu>_NN_<tên góc>.png` là từng góc. Chụp lại khu nào thì ảnh cũ của khu đó bị thay.
- Góc chụp tự tìm: đầu khu, Linh Đài, sân boss, biển chỉ đường, trạm, người, rồi vật mốc, rương, chỗ quái. Muốn thêm góc thì đặt một `Marker3D` trong nhóm `photo`; tên node thành tên ảnh.
- Thêm `--headless` thì không mở cửa sổ và không có ảnh, chỉ in danh sách góc.

## 5. Smoke test (tối đa 10 phút)

Chạy trước mỗi lần gộp vào `main`. Bỏ qua dòng của hệ thống chưa làm tới.

- [ ] Chạy từ màn hình chính, không có lỗi đỏ mới trong Debugger → Errors.
- [ ] Đi lại bằng bàn phím – chuột và bằng tay cầm.
- [ ] Combo 3 đòn, tụ lực, né vào bù nhìn.
- [ ] Hạ 1 quái; nghỉ Linh Đài; quái hồi sinh.
- [ ] Tạm dừng, đổi một phím, F8 lưu một báo cáo, chơi tiếp được.
- [ ] Chết một lần, quay lại nhặt Tàn Niệm.
- [ ] (S8) Lên 1 cấp. (S9) Đổi vũ khí, mở vòng chọn. (S10) Cường hóa 1 lần. (S11) Nhận một nhiệm vụ. (S12) Lưu, thoát, tải lại.

## 6. Kiểm thử hồi quy

Mỗi đặc tả có mục "Chỉ tiêu chấp nhận". Cuối sprint, chạy lại chỉ tiêu của mọi hệ thống đã xong, ưu tiên những chỗ hay hỏng ngầm:

| Hệ thống | Chỉ tiêu ở | Hay hỏng khi |
|---|---|---|
| Đòn, né, bộ đệm phím | [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 15 | Sửa animation, đổi thông số đòn, sửa `TimeScale` |
| Kẻ địch, boss | [dac-ta/ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 8 | Đổi level mà quên nướng lại navmesh; sửa `enemy_base.tscn` |
| Nhân vật, Linh Đài | [dac-ta/nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 9 | Sửa `StatsComponent`, modifier |
| Trang bị, chế tạo | [dac-ta/trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 14 | Nhập lại CSV, đổi công thức |
| Nhiệm vụ, hội thoại | [dac-ta/nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 13 | Đổi tên ID, sửa file thoại |
| Lưu game, cài đặt | [dac-ta/luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 10 | Thêm hoặc đổi trường trong `GameState` |
| Animation đòn đánh | [kien-truc.md](kien-truc.md), mục 8 | Đổi số khung trong `AttackData` mà quên sửa animation; sửa một bên của cặp `execution`, `executed` |

## 7. Xuất bản build

- [ ] Tăng phiên bản (mục 9) và ghi [CHANGELOG.md](../CHANGELOG.md).
- [ ] Test tự động chạy hết, không có test đỏ.
- [ ] Project → Export → preset Windows Desktop. Bản cho người chơi thử: bỏ chọn "Export With Debug" (chỉ còn F8). Bản tự thử: chọn "Export With Debug" để có đủ phím debug.
- [ ] Bật Embed PCK để bản build chỉ là một file `.exe`.
- [ ] Hoặc xuất bằng dòng lệnh từ thư mục dự án, không cần mở editor: `<godot> --headless --path . --export-debug "Windows Desktop" build/windows/Heavenveil.exe` (`--export-release` cho bản người chơi thử). `<godot>` là file `Godot_v4.8-stable_win64_console.exe` đã cài; tạo thư mục `build/windows/` trước nếu chưa có. Preset `Windows Desktop` nằm trong `export_presets.cfg` (đã bật Embed PCK); máy cần export templates đúng phiên bản Godot ([SETUP.md](SETUP.md), mục 5).
- [ ] Tab Resources của preset, ô lọc file kèm thêm: `art/licenses/*, addons/*/LICENSE` (đã đặt), để giấy phép của font và addon đi cùng bản build như [CREDITS.md](../CREDITS.md) yêu cầu; Godot không tự xuất file `.txt`. Có `audio/licenses/` thì thêm vào đây.
- [ ] Cũng ở tab đó, ô lọc file loại trừ: `tools/art/*, tools/audio/*, tools/data/*, tools/level/*, tests/*` (đã đặt), để công cụ và test không nằm trong bản build.
- [ ] Dữ liệu vào đủ bản build: đổi class trong `data/classes/` thì mở bản vừa xuất, đánh thử một trận. Lỗi đã gặp: [kien-truc.md](kien-truc.md), mục 10.
- [ ] Chạy bài thử của sprint ngay trên dữ liệu đã đóng gói, không cần mở cửa sổ: `<godot> --headless --main-pack Heavenveil.exe --fixed-fps 60 --script <thư mục dự án>/tests/scenarios/run_scenario.gd -- test_act1_flow`. **Đứng ở thư mục chứa bản build mà gọi**: đứng ở thư mục dự án thì Godot đọc lẫn file của dự án, che mất thứ bị thiếu trong gói. Bài nào đọc `tests/fixtures/` hay công cụ thì không chạy kiểu này được.
- [ ] Chạy file `.exe` vừa xuất (không phải trong editor) và làm smoke test lại — một việc chỉ tính là xong khi chạy được trong bản build.
- [ ] Save và log nằm trong `%APPDATA%\Heavenveil\`.
- [ ] Nén thành `Heavenveil_v<phiên bản>_windows.zip`, kèm [huong-dan-choi-thu.txt](huong-dan-choi-thu.txt) và văn bản giấy phép của Godot (`Engine.get_license_text()`) tới khi có màn Ghi công (S12). Không commit bản build (`build/` và `export/` đã nằm trong `.gitignore`).
- [ ] Từ S12: gắn tag `v<phiên bản>` để GitHub Actions xuất ([dac-ta/luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 9).

## 8. Báo lỗi

| Mức | Nghĩa | Ví dụ | Xử lý |
|---|---|---|---|
| P0 | Chặn | Treo, văng game, mất hoặc hỏng save, kẹt không đi tiếp được | Sửa ngay; không xuất bản build khi còn lỗi P0 |
| P1 | Nặng | Cơ chế chính sai (Né Chuẩn không kích hoạt), số sai làm hỏng cân bằng, kẹt nhưng có cách thoát | Sửa trong sprint |
| P2 | Vừa | Lỗi có cách tránh, UI lệch, âm thanh sai | Sprint sau hoặc khi rảnh |
| P3 | Nhẹ | Chính tả, lệch một pixel | Gom lại sửa một lượt |

Mỗi lỗi là một mục trong phần "Lỗi" của nhật ký sprint đang làm ([quy-uoc.md](quy-uoc.md), mục 5), theo mẫu:

```markdown
### Lỗi 1 · <mô tả ngắn> · <Chưa sửa / Đã sửa (dd/mm)>
**Mức:** P1 · **Phiên bản:** 0.1.3 · **Tần suất:** luôn / thỉnh thoảng / một lần
**Các bước:** 1. … 2. … 3. …
**Mong đợi:** …
**Thực tế:** …
**Đính kèm:** thư mục báo lỗi F8, đoạn video nếu có
```

## 9. Đánh số phiên bản

- Dạng `0.<giai đoạn>.<n>`: Giai đoạn 0 là `0.0.n`, Giai đoạn 1 là `0.1.n`, Giai đoạn 2 là `0.2.n`, Demo là `0.3.n`. `n` tăng mỗi lần xuất bản build cho người khác chơi hoặc cuối sprint. `1.0.0` là bản đầy đủ.
- Bản qua cổng M0, M1, M2 là bản `0.0.x`, `0.1.x`, `0.2.x` cuối cùng.
- Ghi ở Project Settings → Application → Config → Version; hiện ở góc menu chính và trong báo lỗi F8.
- Mỗi phiên bản một tag git `v<phiên bản>` và một mục trong [CHANGELOG.md](../CHANGELOG.md).

## 10. Hiệu năng

- Mục tiêu: [kien-truc.md](kien-truc.md), mục 16.
- **Xem nhanh khi chơi:** F10. Tìm chỗ nặng: Debugger → Monitors, Profiler, Visual Profiler; hoặc chạy với `--gpu-profile` để in thời gian GPU của từng lượt vẽ.
- **Số để ghi vào nhật ký:** đo tự động bằng bản build debug, chờ máy ổn định 12 giây, chạy lần lượt mức Thấp và mức Chuẩn, mỗi mức 8 giây, rồi tự thoát (khoảng 35 giây). Kết quả in ra màn hình lệnh và ghi nối vào `%APPDATA%\Heavenveil\benchmark.txt`. Từ thư mục `build/windows/`:
  - GPU mặc định: `Heavenveil.console.exe --position 0,0 --disable-vsync -- --do-fps`
  - GPU tích hợp: thêm `--gpu-index 1` ngay sau tên file.
  - Cảnh chính giờ là màn hình chính, nên luôn thêm `--scene=res://levels/test/test_arena.tscn` (hoặc cảnh khác) sau dấu `--`. Bỏ `--do-fps` đi thì vào chơi luôn cảnh đó; chỉ có trong bản debug.
  - 12 quái cho cổng M1: `-- --windowed --scene=res://levels/test/test_thi_luyen.tscn --wave=12 --do-fps`. Người chơi đứng yên và bất tử trong lúc đo.
- Để cửa sổ hiện trên màn hình và không đụng vào máy khi đang đo: đẩy cửa sổ ra ngoài màn hình làm GPU tích hợp chậm đi rõ rệt. Đo từng GPU một.
- Đo 2–3 lượt. Muốn biết một thay đổi làm hình nặng lên hay nhẹ đi thì so cột thời gian GPU, vì cột này gần như không đổi giữa các lượt; FPS trên GTX 1650 dao động nhiều theo lúc CPU bận hay rảnh.
- **Khi nào:** S2-04 (2 preset trên cả GTX 1650 và GPU tích hợp); cổng M1 (đánh đông quái: 12 quái); cổng M2 (bản đồ thử).
- Đo trên bản build đã xuất, vì editor tốn thêm tài nguyên. Ghi vào nhật ký sprint: GPU, mức đồ họa, cảnh, FPS trung bình, FPS ở 1% khung chậm nhất.
