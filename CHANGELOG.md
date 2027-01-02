# Nhật ký thay đổi

Mọi thay đổi đáng kể của dự án ghi ở đây, bản mới nhất ở trên. Phiên bản dạng `0.<giai đoạn>.<n>` ([docs/kiem-thu.md](docs/kiem-thu.md), mục 9); mỗi bản chia các nhóm **Thêm**, **Đổi**, **Sửa**, **Bỏ**.

## [Chưa phát hành]

Sửa nền sau buổi chơi thử 01/01/2027 (S12A), thêm chiêu thức (S12B), Mở đầu (S12C), khối xám Hồi 1 và hiệu ứng trạng thái (S13), sáu loài của Hồi 1 (S14).

### Thêm

- 02/01/2027: bốn loài mới của Hồi 1 (S14-02, S14-03): Lau Lang chồm lên từ xa, Độc Thiềm phun nọc gây độc, Thủy Mãng quất đuôi ra cả hai bên, Thủy quỷ đánh trúng thì hồi máu. Mỗi loài một dáng, một bộ đòn, một bộ âm.
- 02/01/2027: đủ tinh anh cho sáu loài (S14-04), mỗi con một chiêu riêng và thanh Thế: Liên Hoàn Đao, Tam Liên Tiễn, Liên Vồ, Nổ Độc, Phun Hàn Thủy, Tiếng Sáo Gọi Hồn.
- 02/01/2027: khung mô hình thú bốn chân và thân rắn, bàn chân không trượt ở mọi tốc độ (S14-01).
- 02/01/2027: tám trang Vạn Thú Lục, bảng rơi cho loài mới (S14-07).
- 02/01/2027: tiếng vung riêng cho đại đao và côn (S14-08).
- 02/01/2027: ba bài thử `test_beasts`, `test_act1_enemies`, `test_crowd`; công cụ vẽ dáng ra ảnh không cần mở cửa sổ `tools/art/pose_sheet.gd`.
- 02/01/2027: sáu hiệu ứng trạng thái (S13-07): phá giáp, trúng độc, hàn băng, thiêu đốt, chấn động, chảy máu. Vũ khí đã phú linh, phép, Huyết Ảnh và Kim Cang Quyền dồn thanh tích, đầy thì phát tác; thanh hiện trên đầu quái, cạnh thanh máu boss và ở góc HUD.
- 02/01/2027: sáu khu khối xám của Hồi 1 (S13-04): Ngoại Trạch, Thảo Thị, Tụ Nghĩa Trại, Nội Trạch, Hắc Thủy Vực, Tàn Kỳ Nguyên; chỉ vào được ở bản debug.
- 02/01/2027: dấu chỉ đường dẫn tới biển sang khu khác khi mục tiêu không nằm trong khu đang đứng (S13-04).
- 02/01/2027: kịch bản và sơ đồ Hồi 1 (S13-01, S13-02): [hoi-1.md](docs/dac-ta/hoi-1.md), [khu-hoi-1.md](docs/dac-ta/khu-hoi-1.md).
- 02/01/2027: công cụ dựng khu từ sơ đồ chữ (S13-03), lệnh chụp ảnh mọi khu (S13-05), lệnh console `area`, `status`.
- 02/01/2027: các bước phát hành Demo (S13-08) và giá nhạc kèm thư hỏi giá (S13-09): [phat-hanh-demo.md](docs/phat-hanh-demo.md), [nhac-demo.md](docs/nhac-demo.md).
- 02/01/2027: sáu bài thử `test_act1`, `test_act1_walk`, `test_act1_flow`, `test_status`, `test_status_boss`, `test_photos`.
- 02/01/2027: phim mở đầu sáu tranh, bỏ qua được ở mọi lúc (S12C-02, S12C-03).
- 02/01/2027: Trảm Tiên Đài (S12C-04): học đi, đánh, né, uống hồ lô ngay trong lúc thoát lính canh; mỗi lúc một dòng gợi ý, đúng nút của thiết bị đang dùng. Quái mới: Ngục Tốt.
- 02/01/2027: boss Đao Phủ Thiên Lao (S12C-05): thua hay thắng truyện đều đi tiếp; thắng thì được Nghịch Mệnh Bội.
- 02/01/2027: Phù Quan Trạch (S12C-06): tỉnh trong quan tài, nhặt Đoạn Kiếm, gặp Đăng Nhi, thắp ngôi sao đầu tiên.
- 02/01/2027: nhiệm vụ "Thoát Trảm Tiên Đài", thoại của Lão Tù và Đăng Nhi (S12C-07); thẻ tên khi sang chương, nhật ký ghi đang ở bước mấy (S12C-08).
- 02/01/2027: bốn bài thử `test_story`, `test_prologue`, `test_prologue_ends`, `test_duel_headsman`.
- 01/01/2027: mỗi xuất thân một vẻ ngoài riêng, có bản nam và bản nữ (S12A-03).
- 01/01/2027: bản đồ nhỏ ở góc phải trên; dấu chỉ đường tới mục tiêu của nhiệm vụ đang theo dõi, kèm số mét (S12A-04).
- 01/01/2027: bài thử `test_guide`.
- 01/01/2027: sách công pháp (S12B-02): đọc một lần là học mãi, ba loại Võ Phổ, Pháp Quyển, Tâm Quyết; nhặt từ rương, quái, Hà Bá và người bán ở Gò Hoang (S12B-09).
- 01/01/2027: hai chiêu trên một vũ khí (S12B-03): bấm nút Bí Kỹ ra chiêu 1, giữ ra chiêu 2; Cài đặt có lựa chọn nút riêng.
- 01/01/2027: sáu Bí Kỹ (S12B-04): Nghịch Triều Kiếm, Xuất Phong, Liệt Địa Trảm, Quyển Lãng Đao, Lạc Nham Côn, Bát Phương Côn.
- 01/01/2027: ba phép (S12B-05): Ngự Kiếm Thuật, Độn Thổ, Phục Địa Phù.
- 01/01/2027: bốn tâm pháp (S12B-06): Tùy Phong, Bàn Thạch, Tích Vân, Nhiên Huyết; đổi ở Linh Đài.
- 01/01/2027: bộ đòn riêng cho đại đao và côn (S12B-07, S12B-08).
- 01/01/2027: năm bài thử `test_movesets`, `test_books`, `test_new_arts`, `test_new_spells`, `test_inner_arts`.

### Đổi

- 02/01/2027: mười hai đợt Thí Luyện viết lại, gặp đủ sáu loài và sáu tinh anh (S14-07).
- 02/01/2027: Thủy quỷ giờ là quái thường có mô hình riêng; con giữ hồn cô gái ở nhiệm vụ "Tiếng sáo trong lau" là Thủy quỷ thổi sáo, rơi Nhiên Huyết (S14-03).
- 02/01/2027: Thủy tặc tinh anh có thêm chiêu hai nhát liền (S14-04).
- 02/01/2027: sáu khu khối xám đặt đúng loài, không còn quái đứng thay, trừ Chiến Hồn (S18).
- 02/01/2027: trong trận boss, người chơi gục trước thì trận đó thua: lửa, độc trên mình boss hay phép còn đang bay không hạ được nó nữa (S13-07).
- 02/01/2027: Chơi mới vào thẳng Mở đầu, nhân vật mới bắt đầu ở Phàm Thai, tay không. Đã qua Mở đầu một lần thì nhân vật sau được chọn đi thẳng tới Gò Hoang (S12C-09). Nhân vật cũ giữ nguyên.
- 02/01/2027: nhật ký ghi ba nhiệm vụ ở Gò Hoang là "Bản đồ thử", không tính vào Hồi 1 (S12C-09).
- 01/01/2027: file lưu lên bản 2; nhân vật cũ tự chuyển, ô Bí Kỹ thứ hai và tâm pháp để trống (S12B-02).
- 01/01/2027: tạo nhân vật trên một trang, mọi thứ chọn sẵn nên bấm Bắt đầu lúc nào cũng được (S12A-02). Hai tín vật chưa có tác dụng không còn trong danh sách.
- 01/01/2027: mọi người thêm 50 Linh Lực; ngừng dùng chiêu 2 giây thì tự hồi 4 mỗi giây (S12A-01).
- 01/01/2027: bảng gợi ý phím sang mép trái; Linh Thạch và nhiệm vụ nằm dưới bản đồ nhỏ. Bộ màu "Vải Thô" đổi tên thành "Màu gốc".
- 01/01/2027: kế hoạch thêm S12B (chiêu thức) và S12C (Mở đầu) trước S13; cổng M3 dời từ 18/04 sang 25/04.

### Sửa

- 02/01/2027: hạ Hà Bá xong không đi bộ ra khỏi đấu trường được, vì mép sàn thấp hơn nền đất.

## [0.2.0] — 01/01/2027

Bản ứng viên của cổng M2, gồm việc của S7 đến S12. Chưa gắn tag.

### Thêm

- 01/01/2027: lưu game (S12-01): ba ô, mỗi ô một nhân vật, tự lưu khi nghỉ, sang khu, chết, nhặt Tàn Niệm, hạ boss, xong nhiệm vụ và khi rời game. Mất điện giữa lúc ghi vẫn còn bản tốt; file hỏng thì lấy bản trước đó và báo cho người chơi.
- 01/01/2027: ba độ khó Phàm Nhân, Tu Sĩ, Nghịch Thiên (S12-02): chọn lúc tạo nhân vật, đổi được giữa trận.
- 01/01/2027: Cài đặt thêm tốc độ game 70–100%, đồng bộ dọc, hiện FPS, rung tay cầm, ẩn gợi ý nút (S12-02).
- 01/01/2027: màn hình chính có Tiếp tục, Chơi mới, Tải, Ghi công (S12-03); ghi đè và xóa nhân vật thì hỏi hai lần.
- 01/01/2027: GitHub Actions xuất bản Windows và Linux khi gắn tag (S12-04); preset xuất Linux.
- 01/01/2027: bốn bài thử mới, trong đó `test_loop` đi trọn một vòng bằng nút bấm (S12-05); F5, F9, lệnh console `save`, `load`; báo lỗi F8 kèm trạng thái đang chơi.
- 28/12/2026: khu Gò Hoang (`levels/test/test_systems.tscn`) và `main.tscn`: "Tạo nhân vật" giờ vào thẳng khu này; biển chỉ đường đi bộ sang trận Hà Bá và về.
- 28/12/2026: nhiệm vụ (S11-01, S11-08): `QuestManager`, bảy loại mục tiêu, rẽ nhánh theo lựa chọn; ba nhiệm vụ mẫu "Gò Hoang", "Tiếng Sáo Trong Lau", "Bàn Tay Sắt".
- 28/12/2026: nhật ký nhiệm vụ trong menu Tạm dừng, nhiệm vụ đang theo dõi hiện dưới số Linh Thạch (S11-02).
- 28/12/2026: hội thoại bằng addon Dialogue Manager 4.3.0 (S11-03, S11-07, S11-09): khung thoại có chân dung, câu trả lời đổi Đạo Tâm; bốn người nói chuyện được.
- 28/12/2026: cờ thế giới, rương, lối tắt, cột cờ giữ nguyên sau khi nghỉ và khi đổi khu (S11-04).
- 28/12/2026: danh vọng 0–4 với sáu phe, ba hội (S11-05); xem và đặt bằng lệnh `rep`.
- 28/12/2026: truyền tống giữa các Linh Đài đã thắp (S11-06), kể cả khác khu.
- 28/12/2026: bốn chân dung, bốn icon, bảy âm tạm; năm bài thử mới; lệnh console `quest`, `rep`, `tp`, `di_hoa`.
- 27/12/2026: Lò Rèn (S10-01): cường hóa mỗi cấp +8% công, thăng phẩm giữ cấp và nâng mọi bậc ăn theo một nấc; xem trước công, bậc và nguyên liệu còn thiếu.
- 27/12/2026: Đan Phòng (S10-02): sáu loại đan, năm loại có ba mức chất lượng, hai dược dẫn. Màn Hồ lô ở Linh Đài: thêm lượt, tăng độ hồi, pha dược dẫn cho ngụm đầu sau mỗi lần nghỉ.
- 27/12/2026: cửa hàng mua bán bằng Linh Thạch (S10-03): hàng có số lượng, bổ sung khi nghỉ; bán đồ đã cường hóa hoặc trên Phàm phẩm thì hỏi lại.
- 27/12/2026: hạ Hà Bá xong, bảng kết quả có thêm "Ở lại" để nhặt đồ, chế tạo tiếp trong cảnh.
- 27/12/2026: sửa gợi ý phím còn treo trên màn hình sau khi nhặt hoặc hái xong.
- 27/12/2026: quái rơi nguyên liệu, đan, giáp theo bảng rơi (S10-04); Cơ Duyên giờ tăng tỉ lệ rơi đồ. Chạm đốm sáng là nhặt, HUD báo món vừa nhặt.
- 27/12/2026: điểm thu thập (S10-05): Linh Chi và mỏ sắt mọc lại khi nghỉ, Huyết Sâm và Tẩy Tủy Thảo chỉ hái một lần.
- 27/12/2026: Vạn Thú Lục trong menu Tạm dừng (S10-06): mốc 1, 10, 30 con; đủ 30 thì đánh loài đó mạnh thêm 5%.
- 27/12/2026: 16 nguyên liệu, 19 công thức, giá mua cho mọi trang bị (S10-08); 17 icon, bảy âm tạm; hai bài thử `test_crafting`, `test_crafting_menus`; lệnh console `flag`, `kills`.
- 27/12/2026: Túi Càn Khôn và bảng Trang bị trong menu Tạm dừng (S9-01, S9-02, S9-07): chín tab theo loại, mặc và cởi vũ khí, giáp, ngọc bội, pháp khí; bảng so sánh chỉ số trước khi mặc.
- 27/12/2026: tải trọng đổi kiểu né nhanh, thường, nặng, quá tải; thiếu yêu cầu thuộc tính thì có cảnh báo, đánh yếu và chậm; đổi vũ khí bằng 1, 2 hoặc D-pad (S9-03, S9-04). Ô vũ khí trống thì đánh tay không, có bộ đòn riêng.
- 27/12/2026: vòng chọn 8 ô (S9-06): giữ nút Pháp thì thời gian chậm lại, chọn bằng cần phải hoặc chuột; có chế độ nhấn trong Cài đặt cho người không giữ nút được.
- 27/12/2026: sáu Bí Kỹ, tám phép, hai pháp bảo, hai loại đan dùng được trong trận; chín Phú Linh (S9-05, S9-08). Lắp Bí Kỹ, Phú Linh, phép ở Linh Đài.
- 27/12/2026: menu Linh Đài có thêm Đột phá, Tẩy tủy khi có vật phẩm trong túi.
- 27/12/2026: ba bộ giáp, sáu ngọc bội, ba pháp khí; 36 icon món đồ, bốn mô hình vũ khí và sáu âm tạm; sáu bài thử mới; lệnh console `give`, `affinity`, `dao_tam`.
- 27/12/2026: tạo nhân vật từ màn hình chính (S8-01, S8-02): sáu xuất thân, năm tín vật, sáu bộ màu xem trước bằng chính mô hình, tên gõ được tiếng Việt.
- 27/12/2026: Tinh Đồ ở Linh Đài (S8-03, S8-07): dùng Linh Thạch thắp sao để lên cấp, xem trước giá và mọi chỉ số trước khi xác nhận.
- 27/12/2026: cảnh giới Điểm Tinh, Liên Tú và mười hai Thiên Phú (S8-04, S8-05, S8-08); sáu cái đầu đã có tác dụng trong trận. Đột phá, tẩy tủy (S8-06) đang mở bằng console, vào menu Linh Đài khi có túi đồ.
- 27/12/2026: hai âm tạm `sfx_thap_sao`, `sfx_dot_pha`; hai bài thử `test_character`, `test_progress`; lệnh console `breakthrough`, `talent`, `respec`.
- 26/12/2026: lớp dữ liệu (S7-01 đến S7-03, S7-08): vũ khí, giáp, ngọc bội, xuất thân, nhiệm vụ, phe là Resource; số liệu gốc nằm ở `data/csv/`, importer trong `tools/data/` ghi ra `.tres` và báo đúng ô sai. Bảng tính `docs/bang-can-bang.xlsx` có sẵn công thức công vũ khí, đường cong chỉ số, kinh tế, thời lượng đòn. Autoload `Database` tra dữ liệu theo ID.
- 26/12/2026: sáu xuất thân, mười vũ khí, Áo Tử Tù, Huyết Ngọc Bội dưới dạng dữ liệu; chưa có màn chọn (S8) và túi đồ (S9).
- 26/12/2026: `StatsComponent`, `StatScaling`: tám thuộc tính, chỉ số dẫn xuất, vũ khí ăn theo thuộc tính, modifier cộng và gỡ theo nguồn (S7-04, S7-05).
- 26/12/2026: khắc hệ và kháng hệ trong trận: đánh đúng hệ khắc thì sát thương và Thế nhân 1,25. Hà Bá sợ hệ Thổ.
- 26/12/2026: hai bài thử `test_stats`, `test_data` (S7-06); lệnh console `spawn`, `attr`, `equip`.

### Đổi

- 01/01/2027: màn hình chính có ô lưu thay cho "Tạo nhân vật"; Thí Luyện và Đánh Hà Bá không đổi.
- 01/01/2027: màn Cài đặt chia hai cột.
- 28/12/2026: chết ở khu không có Linh Đài đã nghỉ thì về khu có Linh Đài đó; Tàn Niệm nằm lại chỗ chết.
- 28/12/2026: mũi tên và Hỏa Phù bay chếch khi người bắn và kẻ bị nhắm đứng cao thấp khác nhau.
- 27/12/2026: Kiếm Khách mặc định né nhanh vì đồ nhẹ, và mang Phi Tiêu Phù thay Hỏa Phù vì chưa đủ Ngộ Tính.
- 27/12/2026: nút Pháp có tác dụng lúc thả nút, để phân biệt với giữ.
- 27/12/2026: hết trận mà chơi lại thì giữ nhân vật, cấp và Linh Thạch; Kiếm Khách mặc định của Thí Luyện và trận Hà Bá thì về cấp 8.
- 27/12/2026: đang gõ chữ trong menu hay khung F8 thì chuột rê qua nút khác không làm mất ô gõ.
- 26/12/2026: các menu dùng khung giấy cuộn, nút giấy và chú thích mới (S7-07).
- 26/12/2026: chỉ số người chơi tính từ xuất thân và đồ đang mặc, thay cho `data/player_stats.tres`; con số lúc bắt đầu không đổi.

### Sửa

- 01/01/2027: về màn hình chính đúng lúc màn hình đang tối dần sau khi chết không còn gây lỗi.
- 01/01/2027: nhiệm vụ làm lại từ đầu sau khi đổi dữ liệu không còn kẹt ở bước đã thỏa sẵn.
- 28/12/2026: buff hết giờ trong lúc mở Tinh Đồ không còn làm mất các điểm đang dồn, cả khi thắp sao lẫn khi tẩy tủy.
- 28/12/2026: màn tạo nhân vật không còn ghi Túi Linh Thạch là chưa dùng được.
- 28/12/2026: các dòng báo giữa màn hình luôn hiện đủ 3 giây, kể cả khi vừa đứng dậy ở Linh Đài hay vừa nói chuyện xong.
- 28/12/2026: món đang mặc không còn bị tính là nguyên liệu chế tạo.
- 28/12/2026: lính đứng trên gò bắn qua đầu người đứng dưới.
- 27/12/2026: vật tương tác biến mất khi đang đứng cạnh thì chữ nhắc phím không còn kẹt lại trên màn hình.

## [0.1.0] — 26/12/2026

Bản cho người chơi thử của cổng M1, gồm việc của S3 đến S6.

### Thêm

- 26/12/2026: màn hình chính, menu Tạm dừng, Cài đặt và Đổi phím, dùng được trọn bằng tay cầm (S6-01, S6-05). Cài đặt lưu trong `user://settings.cfg`: năm âm lượng, mức đồ họa, toàn màn hình, rung màn hình, đòn nặng ở nút riêng, phím của từng hành động.
- 26/12/2026: Thí Luyện, đấu trường 10 phút đánh theo đợt (`levels/test/test_thi_luyen.tscn`): 12 đợt khó dần, bảng kết quả khi hết giờ và sau khi hạ Hà Bá, bảng gợi ý phím mờ dần khi đã quen (S6-02).
- 26/12/2026: F8 báo lỗi trong mọi bản build: chụp màn hình, ghi chú, thông tin máy và trận đang đánh, lưu ra `user://bug_reports/` (S6-01). Mỗi buổi chơi có một sổ ghi ở `user://playtest/`.
- 26/12/2026: sáu âm giao diện tạm, tổng hợp bằng script; giao diện tự phóng theo cỡ cửa sổ.
- 26/12/2026: năm bài thử tự động mới, trong đó có người chơi máy đánh Thí Luyện.
- 26/12/2026: boss mẫu Hà Bá, chơi thử trong `levels/test/test_boss_ha_ba.tscn` (S5-01, S5-02, S5-03, S5-08, S5-10):
  - `BossBase`: hai phase, bốc chiêu theo khoảng cách, hồi chiêu và trọng số, có khoảng thở giữa hai chiêu; gầm lúc vào trận và lúc đổi phase.
  - Bảy chiêu: quật đuôi, vồ cắn, phun tia nước, lặn rồi trồi; phase 2 thêm sóng, combo và xoáy nước. Phase 2 nước dâng, chỉ đảo giữa còn khô.
  - Đấu trường tròn `levels/arenas/arena_ha_ba.tscn`: qua cửa sương thì cửa đóng, boss chết thì mở; trong trận khung hình lệch về phía boss.
  - Thanh Khí Huyết lớn và thanh Thế của boss ở đáy màn hình.
- 26/12/2026: Linh Đài để nghỉ và hồi sinh, `EnemySpawner` cho quái thường sống lại mỗi lần nghỉ (S5-05). Chết thì rơi hết Linh Thạch thành Tàn Niệm, quay lại nhặt được; chết lần nữa trước khi nhặt thì mất (S5-06).
- 26/12/2026: hồ lô hồi 35% Khí Huyết, ba lượt, nghỉ thì đầy lại (S5-04).
- 26/12/2026: Linh Lực, Bí Kỹ Nhất Thiểm và phép Hỏa Phù (S5-07). Đánh trúng thì hồi Linh Lực, thiếu thì thanh nháy và có tiếng báo.
- 26/12/2026: ba autoload mới `EventBus`, `GameState`, `AudioManager`; component `ManaComponent`, `Interactable`, `Interactor`; gốc khu `Level` lo âm nền, màn tối và chỗ hồi sinh.
- 26/12/2026: âm thanh tạm cho S5, tổng hợp bằng script (S5-09): tiếng trúng đòn theo chất liệu, tiếng bước chân theo mặt đất, tiếng của Hà Bá, nhạc trận boss có thêm lớp trống ở phase 2, ba âm nền.
- 26/12/2026: phím F6 cộng 10.000 Linh Thạch và console mở bằng phím `` ` `` trong bản debug ([docs/kiem-thu.md](docs/kiem-thu.md), mục 4); bảy bài thử tự động mới, trong đó có người chơi máy đánh trọn trận Hà Bá.
- 26/12/2026: Né Chuẩn và Phản kích (S4-01): né sát lúc trúng đòn thì thời gian chậm lại, đòn Đánh kế tiếp mạnh hơn và tự quay về kẻ vừa đánh. Cảnh tập `levels/test/test_dodge.tscn` có đòn chớp trắng xen đòn chớp đỏ.
- 26/12/2026: hai kẻ địch đầu tiên, Thủy tặc và lính Chấp Pháp bắn tên (S4-04, S4-05, S4-08):
  - `EnemyBase` và các trạng thái dùng chung: đứng gác, đi tuần, đuổi, ra đòn, hồi, khựng, choáng, quay về chỗ, chết. Tìm đường bằng navmesh (S4-07).
  - `EnemyDirector` chia vé tấn công: cùng lúc nhiều nhất hai con cận chiến và một con đánh xa ra đòn.
  - Báo đòn bằng tia sáng (S4-06): trắng là né chuẩn được, đỏ kèm âm trầm là không.
- 26/12/2026: thanh Thế, Phá Thế và Đoạt Mệnh (S4-02); Thủy tặc tinh anh để thử; thanh Khí Huyết và Thế nổi trên đầu địch.
- 26/12/2026: tự nhắm mềm khi đánh; khóa mục tiêu bằng chuột giữa hoặc R3, đổi mục tiêu bằng lăn chuột hoặc cần phải (S4-03).
- 26/12/2026: 15 file âm thanh tạm cho S4, tổng hợp bằng script; phím debug F3 xem AI của quái; sáu bài thử tự động mới trong `tests/scenarios/`.
- 25/12/2026: chiến đấu cơ bản, thử trong sân `levels/test/test_arena.tscn` (S3-01 đến S3-08):
  - Combo ba đòn kiếm có bộ đệm phím 0,2 giây, giữ nút để tụ lực, né có khung bất tử, trúng đòn, gục rồi sống lại tại chỗ.
  - Khí Huyết, Thể Lực; đánh bằng chuột thì chém theo con trỏ, né không bấm hướng thì lùi ra sau ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-027).
  - Hitstop, rung màn hình, chớp trắng, vệt chém, sao va chạm. Autoload mới `TimeScale`.
  - Bù nhìn rơm và bù nhìn mặc giáp: hiện số sát thương, tự hồi máu; một vùng gây sát thương theo nhịp để thử né.
- 25/12/2026: thanh Khí Huyết và Thể Lực tạm `ui/hud/hud.tscn`, nháy và kêu khi thiếu Thể Lực (S3-06).
- 25/12/2026: Thanh Phong Kiếm tạm và bộ động tác tạm cho người chơi, khóa góc khớp bằng AnimationPlayer (S3-09, QĐ-026).
- 25/12/2026: 30 hiệu ứng âm thanh tạm, tổng hợp bằng script trong `tools/audio/`; các bus Music, Ambient, SFX, UI (S3-07, S3-09).
- 25/12/2026: phím debug F1 (vùng đánh), F2 (trạng thái và khung bất tử của người chơi), F4 (bất tử); tham số `--scene=` để bản build debug vào thẳng một cảnh thử (S3-06, S3-08).
- 25/12/2026: thông số đòn, người chơi, kẻ địch là Resource trong `data/attacks/`, `data/player_stats.tres`, `data/enemies/` (S3-10).
- 25/12/2026: mười bài thử tự động cho chiến đấu trong `tests/scenarios/`, cách chạy ở [docs/kiem-thu.md](docs/kiem-thu.md), mục 2; không vào bản build.
- 25/12/2026: nhật ký sprint S3; chốt lịch nghỉ Tết, cách làm animation, hướng né và hướng chém (QĐ-025 đến QĐ-027).

### Đổi

- 26/12/2026: mở game thì vào màn hình chính, không vào thẳng cảnh đầm lầy. Bản build tự mở toàn màn hình; máy chỉ có GPU tích hợp tự dùng mức đồ họa Thấp.
- 26/12/2026: đòn nặng ở nút riêng mặc định là F và RT; phím Space hiện là "Space".
- 26/12/2026: HUD mới: ba thanh Khí Huyết, Linh Lực, Thể Lực; ô hồ lô, phép, Bí Kỹ có tên phím; số Linh Thạch; chữ nhắc tương tác.
- 26/12/2026: vách cao từ 2 m chặn đòn cận chiến của cả hai bên; vách 1 m thì không ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-031).
- 26/12/2026: chết trong khu có Linh Đài thì hồi sinh ở đó; cảnh thử nhỏ vẫn sống lại tại chỗ.
- 26/12/2026: `test_arena` có năm kẻ địch, vách đá chữ L và trụ đá.
- 26/12/2026: đặc tả sửa theo bản đã làm: né chuẩn xong được đánh ngay, quái thường không khựng từ lúc chớp báo, tinh anh của S4 chỉ là bản thử ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-028 đến QĐ-030).
- 25/12/2026: `test_marsh` có thêm thanh Khí Huyết và Thể Lực; người chơi chém, né được ở mọi cảnh.
- 25/12/2026: phần chạy của người chơi chuyển từ `player.gd` sang các trạng thái trong `actors/player/states/` (S3-02).
- 25/12/2026: đặc tả chiến đấu, bảng dữ liệu và kiến trúc sửa theo bản đã làm: né và tụ lực cần đủ Thể Lực, rung màn hình tính tuyến tính, con trỏ chuột chiếu ngang tầm thân.

### Sửa

- 26/12/2026: ngồi xuống Linh Đài bằng tay cầm thì không đứng dậy được, vì Godot 4.8 không gán sẵn nút A, B cho menu.
- 26/12/2026: bóp cò hoặc đẩy cần tay cầm một lần bị tính thành nhiều lần nhấn.
- 26/12/2026: rời trận Hà Bá giữa chừng thì nhạc trận tắt theo; màn tối gọi chồng nhau không còn làm kẹt cảnh.
- 26/12/2026: đứng sát vách mà bắn thì mũi tên cắm vào vách, không bay xuyên qua nữa.
- 26/12/2026: đòn đánh bước tới đúng quãng trong bảng thông số. Trước đó bốn đòn kiếm của S3 trượt thêm 0,1–0,5 m theo đà.

## [0.0.2] — 25/12/2026

Bản qua cổng M0: góc đầm hoàn chỉnh, chốt phong cách hình ảnh. Gồm mọi thay đổi từ đầu dự án.

### Thêm

- 16/12/2026: hướng dẫn cài môi trường [docs/SETUP.md](docs/SETUP.md).
- 17/12/2026: bộ tài liệu dự án tới hết Giai đoạn 2 ([docs/README.md](docs/README.md)):
  - Nền tảng: quy ước, thuật ngữ, sổ quyết định.
  - Kỹ thuật: kiến trúc, dữ liệu và công thức, kiểm thử.
  - Đặc tả: chiến đấu, kẻ địch và boss, nhân vật và tiến triển, trang bị và chế tạo, nhiệm vụ và hội thoại, lưu game và cài đặt.
  - Phong cách art, âm thanh, chơi thử, nhật ký sprint S1.
- 17/12/2026: README, CHANGELOG, CREDITS ở thư mục gốc.
- 24/12/2026: camera 3/4 bám nhân vật có làm mượt, nhìn chéo 45°; phím F7 (bản debug) đổi orthographic ↔ perspective; cảnh thử `levels/test/test_camera.tscn` (S1-05).
- 24/12/2026: cảnh đầm thử `levels/test/test_marsh.tscn` 40×40 ô, dựng bằng GridMap với 8 khối tạm trong `art/environment/marsh/marsh_blocks.tres` (S1-06).
- 24/12/2026: nhân vật tạm `actors/player/player.tscn`: chạy 8 hướng theo hướng camera; tốc độ chạy lấy từ `data/balance.tres` (S1-07). Sprite tạm 3 hướng ban đầu đã thay bằng mô hình 3D (dòng dưới).
- 24/12/2026: cảnh thử Input Map `levels/test/test_input.tscn`, hiện tên hành động khi bấm phím, chuột hoặc tay cầm (S1-03).
- 24/12/2026: preset xuất bản Windows trong `export_presets.cfg` (nhúng PCK vào file `.exe`); main scene tạm là `test_marsh.tscn` (S1-01).
- 24/12/2026: khung bảng cân bằng [docs/can-bang.md](docs/can-bang.md): thuộc tính, giá lên cấp C(L), Linh Thạch theo Hồi (S1-11).
- 24/12/2026: đồ họa theo hướng nhân vật 3D toon ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-019):
  - Dựng hình pixel `camera/pixel_view.tscn`: cảnh 3D dựng ở ảnh cao 540 px rồi phóng lên, camera bám lưới pixel, viền 1 px, dither, vignette, hạt nhiễu; phím F12 (bản debug) bật tắt.
  - Mô hình nhân vật 3D toon `actors/human_model/` (Vô Danh mặc Áo Tử Tù, đốm sao ở ngực): thở khi đứng, dáng chạy khớp 5 m/giây, tóc và vạt áo có quán tính, xoay mượt.
  - Shader `toon`, `foliage`, `star_glow`, `pixel_edges`, `pixel_screen` trong `shaders/`.
  - Cảnh `test_marsh` trời sáng: nắng, bầu trời, bóng đổ, sương mỏng sát đất; bụi lau `art/environment/marsh/bui_lau_01.tscn` lay theo gió, bông lau bay `vfx/bong_lau.tscn`.
- 25/12/2026: góc đầm hoàn chỉnh trong `test_marsh` (S1-08, S1-09, S2-01 đến S2-08):
  - Bảng 48 màu `art/palette/main.gpl` và ba bảng màu thử; ảnh khối, mesh dựng bằng script trong `tools/art/` ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-020, QĐ-023).
  - 13 khối mới (bờ góc, đường đá, bậc đá, hàng rào, cỏ, sen, viền cỏ), bụi lau loại hai, đèn lồng, thuyền có mui, cây liễu.
  - Mặt nước có độ sâu, bọt, vệt gợn, bóng in; sương mỏng trên mặt nước; bóng mây trôi; tilt-shift trong `CameraRig`.
- 25/12/2026: hai mức đồ họa Thấp và Chuẩn (`GraphicsPreset`, `LevelLook`); phím F10 mở bảng FPS, F11 đổi mức đồ họa; tham số `--do-fps` tự đo FPS (S2-04, QĐ-024).
- 25/12/2026: font Galmuri11 và Theme chung `ui/theme/main_theme.tres`, cảnh thử `levels/test/test_font.tscn` (S2-05, QĐ-022).
- 25/12/2026: nhật ký sprint S2, nháp devlog số 0, ảnh tài liệu trong `docs/anh/`.

### Đổi

- 17/12/2026: chuyển 2 file kế hoạch vào `docs/`, đặt tên không dấu: [docs/thiet-ke.md](docs/thiet-ke.md) (tài liệu thiết kế) và [docs/sprint-gd0-gd2.md](docs/sprint-gd0-gd2.md) (kế hoạch sprint). Nội dung giữ nguyên.
- 23/12/2026: đổi tên game từ tên tạm Thế Thiên Hành Đạo thành **Thiên Mạc** (天幕), tên tiếng Anh **Heavenveil** ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-015). Mã không dấu `TheThienHanhDao` đổi thành `Heavenveil`: thư mục dữ liệu người dùng, tên file build, repo, thư mục dự án.
- 24/12/2026: bật Physics Interpolation để hình không giật trên màn hình trên 60 Hz ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-016).
- 24/12/2026: 7 ảnh khối đầm vẽ lại ở 48×96 (48 px = 1 m), khối dùng shader toon; viền đá cạnh đông và cạnh nam của `test_marsh` hạ từ 2 m xuống 1 m (QĐ-019).
- 24/12/2026: không dùng board Kanban, bỏ việc S1-10; trạng thái việc và lỗi ghi trong nhật ký sprint ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-017). Khung bảng cân bằng của S1-11 viết bằng markdown thay cho Google Sheets (QĐ-018).
- 25/12/2026: `test_marsh` dựng lại toàn bộ bố cục; nước giờ chặn người chơi, đi ra nước chỉ qua cầu. Ảnh khối của S1-06 vẽ lại theo bảng màu, giữ nguyên tên file và ID khối.
- 25/12/2026: dáng chạy của `HumanModel`: bàn chân chạm đất đứng yên một chỗ ở mọi tốc độ, có dáng đi chậm; tóc mái ngắn lại, mắt cao lên (S2-06).
- 25/12/2026: chốt bảng màu, camera, font, cách vẽ khối bằng script và hai mức đồ họa ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-020 đến QĐ-024).

### Sửa

- 25/12/2026: đốm đen trên áo, thuyền, đèn lồng ở vài khung hình đầu, lúc shader đang biên dịch.

### Bỏ

- 24/12/2026: sprite tạm của S1-07 (`art/characters/player/player_placeholder.png`, `player_frames.tres`), thay bằng mô hình 3D (QĐ-019).
- 25/12/2026: ảnh ô nước `art/environment/marsh/nuoc_01.png` của S1-06; mặt nước giờ vẽ bằng shader.

<!--
Mẫu cho mỗi bản:

## [0.1.0] — dd/mm/yyyy

### Thêm
- …

### Đổi
- …

### Sửa
- …

### Bỏ
- …
-->
