# Thiên Mạc — Kế hoạch phát triển game

Nov 2, 2026 · @Noxsanl

Đề xuất: Action RPG 2.5D pixel kiểu HD-2D về tu tiên cổ trang, với cách build nhân vật tự do kiểu Elden Ring. Game có 5 Hồi tuyến tính, nhiệm vụ ngoài của 6 phe và 3 hội, cùng 4 kết cục mở dẫn tới Phần 2.

Chính tuyến khoảng 8 giờ, chơi trọn khoảng 14 giờ; chiến đấu chỉ cần 5 nút. Demo (Mở đầu + Hồi 1) mất khoảng 7–8 tháng, bản đầy đủ khoảng 2 năm nếu làm 15–20 giờ mỗi tuần. Ngoài tên game, mọi tên riêng đều là tên tạm.

## Tóm tắt một trang

**Câu pitch:** Một kẻ vô danh bị chém đầu trên Trảm Tiên Đài, rồi sống lại vì một vì sao rơi trúng tim — mảnh tinh hồn bị xóa tên trong 108 vì sao mà trời đã phong ấn. Bạn chọn tiền kiếp, tự rèn lối đánh, giao du giữa sáu thế lực và dựng sơn trại giữa đầm. Khi trời đưa lời chiêu an, bạn phải tự trả lời: ai mới thật sự "thay trời hành đạo"?

| Hạng mục | Đề xuất |
| --- | --- |
| Tên game | **Thiên Mạc** (天幕, "màn trời"); tên tiếng Anh: **Heavenveil**. Đã chốt 23/12/2026 ([quyet-dinh.md](quyet-dinh.md), QĐ-015). Các tên từng cân nhắc: Thế Thiên Hành Đạo (替天行道), Tinh Vẫn, Thiên Cương Lục, Cô Tinh |
| Thể loại | Action RPG souls-lite dễ tiếp cận, bối cảnh tu tiên cổ trang |
| Xây dựng nhân vật | Kiểu Elden Ring: chọn xuất thân, tự cộng 8 thuộc tính, vũ khí và phép ăn theo chỉ số |
| Góc nhìn | 2.5D kiểu HD-2D: thế giới khối 3D dán texture pixel, nhân vật sprite pixel, camera 3/4 cố định |
| Cấu trúc | 5 Hồi tuyến tính + nhiệm vụ ngoài của 6 phe và 3 hội, 5 di tích cổ; không thế giới mở |
| Thời lượng | Chính tuyến \~8 giờ; chơi trọn \~14 giờ; Demo 1,5–2 giờ |
| Điều khiển | 5 nút chiến đấu, đổi phím tự do, không bắt bấm nhiều nút cùng lúc |
| Nền tảng | PC (Windows, Linux, macOS) qua Steam và itch.io; hỗ trợ tay cầm |
| Engine | Godot 4 bản stable mới nhất, GDScript |

**Năm điểm khác biệt**

1. Build tự do kiểu Elden Ring, gắn với hệ cảnh giới riêng "Tinh Đồ": mỗi cấp là một ngôi sao được thắp trong thân.
2. Sáu phe — Thiên Đạo, Long tộc, Thế gia, Tán tu, Ma Vực, Ngoại Vực — cùng Đan Minh, Khí Minh, Thương Minh; mỗi bên một đạo lộ sức mạnh qua nhiệm vụ ngoài.
3. Lời chiêu an ở Hồi 3 rẽ nhánh Hồi 4; 4 kết cục, kết nào cũng mở đường cho Phần 2 "Ngoại Vực".
4. Đột phá cảnh giới là một trận đấu (Thiên Kiếp, Tâm Ma); Tụ Nghĩa Trại lớn dần với 12 huynh đệ và 108 Tinh Phách.
5. Dễ vào, khó giỏi: 5 nút chiến đấu, Né Chuẩn thay cho đỡ đòn, Tiền Trang giữ Linh Thạch khi chết.

## Tầm nhìn & trụ cột thiết kế

Mọi tính năng phải phục vụ ít nhất một trong bốn trụ cột dưới đây; không phục vụ trụ cột nào thì cắt.

1. **Dễ vào, khó giỏi.** 5 nút là đủ chơi; đòn của địch đọc được, boss có pattern học được; thắng nhờ kỹ năng cộng chuẩn bị.
2. **Nhiều đường mạnh lên.** Như Elden Ring: tự chọn thuộc tính, vũ khí, phép, phe phái — hai người chơi có thể ra hai lối đánh khác hẳn nhau.
3. **Huynh đệ và lựa chọn.** Người chơi xây một "nhà" có người để bảo vệ; lựa chọn nào cũng có giá.
4. **Cổ trang huyền ảo bằng pixel.** Sương mù, ánh sáng, mực tàu; truyện được kể cả qua vật phẩm và cảnh vật.

| Nguồn cảm hứng | Lấy | Không lấy |
| --- | --- | --- |
| Elden Ring | Build tự do: xuất thân, 8 thuộc tính, vũ khí ăn theo chỉ số, đổi chiêu vũ khí; màn chơi có lối tắt; điểm nghỉ làm quái hồi sinh; boss nhiều phase; kể truyện qua vật phẩm; kết mở dẫn sang bản mở rộng | Thế giới mở; độ khó khắc nghiệt bắt buộc; điều khiển nhiều nút |
| Hades / Hades II | Bộ nút gọn (Đánh, Đặc chiêu, Phép, Né); giữ nút để tung bản tụ lực thay vì thêm nút; đánh ngay sau khi né thành đòn phản | Cấu trúc roguelike chơi lại từ đầu |
| Black Myth: Wukong | Boss thần thoại; hồ lô hồi máu; phép khống chế kiểu định thân; thẩm mỹ phương Đông | Đồ họa 3D tả thực; chuỗi boss dày đặc |
| Thủy Hử | Tụ nghĩa ở sơn trại giữa đầm; 108 sao Thiên Cương – Địa Sát; anh hùng "bị bức" phải nổi dậy; bi kịch chiêu an; cờ "Thế thiên hành đạo" | 108 nhân vật chơi được |
| Vạn Cổ Chí Tôn (dòng huyền huyễn) | Phẩm cấp vật phẩm; màn "vả mặt" thiên tài thế gia kiêu ngạo | Hệ cảnh giới đại trà, cây kỹ năng cộng điểm, mô-típ diệt làng báo thù; nhân vật và tên riêng của truyện |
| Tru Tiên | Ranh giới chính – tà mơ hồ; tu nhiều đạo cùng lúc; tinh thần câu "Thiên địa bất nhân" (Đạo Đức Kinh) | Tên tông môn, nhân vật, công pháp của truyện |

Thủy Hử, Tây Du Ký và Đạo Đức Kinh là tác phẩm cổ, mượn mô-típ thoải mái. Tru Tiên, Vạn Cổ Chí Tôn, Elden Ring, Hades và Black Myth: Wukong còn bản quyền: chỉ lấy cảm hứng thể loại, mọi tên riêng phải tự đặt.

## Phạm vi & giả định

Kế hoạch giả định một người làm chính, bán thời gian; nếu khác, lộ trình ở mục Lộ trình sản xuất sẽ co giãn theo.

**Giả định (sửa nếu sai)**

- Một người lo code và thiết kế; pixel art tự vẽ, mua hoặc thuê một phần.
- Khoảng 15–20 giờ mỗi tuần.
- PC trước; điều khiển bằng tay cầm và bàn phím – chuột.
- Tiếng Việt trước, tiếng Anh sau.

**Trong phạm vi bản 1.0:** Mở đầu + 5 Hồi; 6 xuất thân, 8 thuộc tính; 6 phe và 3 hội với 9 đạo lộ nhiệm vụ ngoài; 4 kết cục mở; 12 huynh đệ; 108 Tinh Phách; khoảng 26 loại quái, yêu thú và ma thú, 10 thú vương; 5 di tích, Cổ Thụ Lão Hòe và Vạn Thú Lục; 15 trận boss cốt truyện, 8 boss phụ, 4 thử thách đột phá; 5 bộ chiêu vũ khí, khoảng 40 phép; sơn trại và chế độ Luân Hồi (New Game+).

**Ngoài phạm vi bản 1.0**

- Thế giới mở, multiplayer, lồng tiếng, bản mobile.
- Giáp đổi ngoại hình nhân vật. Vẻ ngoài theo xuất thân và giới tính; chỉ vũ khí đổi hình và phát sáng theo phẩm.
- Màn chơi sinh ngẫu nhiên.
- Nhánh truyện tách thành màn riêng; nhánh chỉ đổi mục tiêu, thoại và cảnh trên cùng bản đồ.
- Nội dung Phần 2 "Ngoại Vực": bản 1.0 chỉ cài manh mối.

## Hướng nghệ thuật & cách làm 2.5D

Khuyến nghị HD-2D: dựng thế giới bằng khối 3D dán texture pixel, nhân vật là sprite pixel luôn quay về camera. Chốt bằng một bài test art ở Giai đoạn 0 trước khi làm nội dung.

| Cách làm | Mô tả | Ưu | Nhược |
| --- | --- | --- | --- |
| **A. HD-2D (khuyến nghị)** | Khối 3D + texture pixel; nhân vật là Sprite3D billboard; camera 3/4 cố định | Chiều sâu, ánh sáng, bóng đổ, sương mù; vách, cầu, độ cao dựng dễ | Phải xử lý sprite trong 3D (thứ tự vẽ, rung pixel); cần cả texture khối lẫn sprite |
| B. Isometric 2D (kiểu Võ Lâm Truyền Kỳ) | TileMap isometric + Y-sort, hoàn toàn 2D | Pipeline 2D thuần, pixel sắc nét | Tile isometric khó vẽ; nhiều tầng độ cao rất cực; ánh sáng hạn chế |
| C. Màn ngang có chiều sâu (kiểu Blasphemous) | Chơi theo trục ngang, nền parallax nhiều lớp | Chỉ cần sprite trái – phải, art rẻ nhất | Mất cảm giác đi lại trong một thế giới 2.5D |

**Thông số pixel đề xuất (chốt sau bài test)**

- Mật độ: 32 px = 1 m; mỗi ô lưới 3D dùng texture 32×32.
- Nhân vật: khung 64×64, cao khoảng 44–48 px. Boss: 128–256 px.
- Hướng sprite: 4 hướng (xuống, lên, ngang; trái – phải lật gương), nên chỉ vẽ 3 bộ. Lên 8 hướng sau nếu dư sức.
- Bảng màu chung khoảng 48 màu; mỗi Hồi một tông chủ đạo: Hồi 1 rêu – sương xám, Hồi 2 đỏ huyết nguyệt – gạch đen, Hồi 3 trắng mây – lam ngọc, Hồi 4 tím than – đỏ tinh thạch, Hồi 5 vàng kim – bạch ngọc.
- Hậu kỳ: sương mù, glow, làm mờ tiền cảnh và hậu cảnh kiểu tilt-shift để ra cảm giác diorama.
- Phẩm cấp vũ khí thể hiện bằng shader viền sáng theo màu phẩm, rẻ hơn vẽ lại sprite.

**UI:** phong cách giấy cuộn, lụa, viền mực tàu, tiêu đề thư pháp Hán – Việt. Font pixel phải đủ dấu tiếng Việt (ă â ê ô ơ ư đ và 5 thanh); kiểm tra ngay từ đầu, thiếu thì tự vẽ glyph.

**Âm thanh:** cổ tranh, sáo trúc, nhị, tỳ bà, trống trận pha ambient; mỗi boss một bài riêng. Tiếng đòn đánh phải "nặng": hitstop, tiếng kim loại, tiếng va chạm theo vật liệu.

## Thế giới & cốt truyện

Chủ đề: bên áp bức và bên nổi dậy cùng giương một lá cờ "Thế thiên hành đạo" — vậy ai mới là trời? Câu đề lấy từ Đạo Đức Kinh: "Thiên địa bất nhân, dĩ vạn vật vi sô cẩu" (trời đất không thiên vị, coi vạn vật như chó rơm).

**Bối cảnh**

- Thế giới **Huyền Châu** được bọc trong **Thiên Mạc** (màn trời). Linh khí bị **Thiên Đạo** khống chế qua **Phong Thiên Trận**, dựng bằng cách chém đứt long mạch — Long tộc gần như bị diệt vì thế.
- Thế gia được Thiên Đạo phong linh mạch. Ai tu luyện không phép bị coi là "nghịch thiên" và bị đưa lên **Trảm Tiên Đài**.
- 3.000 năm trước, 108 tu sĩ ứng với 108 vì sao (36 Thiên Cương, 72 Địa Sát) dựng cờ đánh lên trời. Thủ lĩnh của họ nhận chiêu an, quay giáo phong ấn 107 huynh đệ dưới **Trấn Tinh Bia** ở đáy **Tinh Lạc Uyên**.
- Để thành **Đạo Tôn**, ông chém bỏ Đạo Tâm của chính mình, và tên ông bị đục khỏi bia. Điều ông giấu: Phong Thiên Trận còn che Huyền Châu khỏi **Ngoại Vực**, những thứ sống bên ngoài Thiên Mạc.
- Mở màn game: đêm mưa sao, Trấn Tinh Bia nứt. Tinh hồn rơi xuống nhân gian, nhập vào người có duyên hoặc vỡ thành **Tinh Phách**.

**Sáu phe**

| Phe | Họ là ai | Muốn gì | Đạo lộ cho người chơi |
| --- | --- | --- | --- |
| Thiên Đạo | Kẻ cai trị ở Thiên Khuyết trên mây: Đạo Tôn, Chấp Pháp Đường, 4 Thiên tướng, các tông môn chư hầu như Vấn Kiếm Tông | Giữ Phong Thiên Trận bằng mọi giá | Thiên Mệnh: lôi pháp, giáp thiên binh, đặc quyền đi lại |
| Long tộc | Hậu duệ rồng thượng cổ sống sót sau khi long mạch bị chém, ẩn ở Long Uyên | Nối lại long mạch, đánh thức Long Hoàng | Long Mạch: Long Ngôn, đổi Long Tâm lấy chiêu rồng |
| Thế gia | Bốn họ lâu đời: Tạ (kiếm), Ôn (đan), Lục (khí, trận), Khương (huyết mạch cổ, có bí mật với 108 sao) | Giữ đặc quyền; tranh ngôi trong nhà | Gia Truyền: Bí Kỹ độc quyền, thức tỉnh huyết mạch |
| Tán tu | Tu sĩ không môn phái, sống ở chợ tán tu và hắc thị | Sống sót, kiếm cơ duyên | Bách Gia: nhiều phép nhỏ, đồ "lậu" mạnh, săn kho báu |
| Ma Vực | Hậu duệ những người theo 108 sao cùng yêu ma, bị dồn xuống Tinh Lạc Uyên | Trả thù trời, mở phong ấn bằng máu | Ma Công: đổi máu lấy sức mạnh, hút máu |
| Ngoại Vực | Những thứ bên ngoài Thiên Mạc; chỉ lộ qua vết nứt trời và kẻ bị nhiễm | Bước vào Huyền Châu | Dị Thuật: cực mạnh nhưng tăng Dị Hóa |

**Ba hội trung lập** phục vụ mọi phe (chi tiết ở mục Luyện đan, luyện khí & Thương Minh):

| Hội | Nắm giữ | Quan hệ |
| --- | --- | --- |
| Đan Minh | Luyện đan, đan phương, khảo hạch Đan Sư | Ôn gia nắm quyền; từng tước danh Bách Thảo Ông |
| Khí Minh | Luyện khí: rèn, cường hóa, thăng phẩm, pháp bảo | Lục gia chi phối; từng trục xuất Thiết Tý |
| Thương Minh | Buôn bán, Tiền Trang, Đấu Giá Hội, thương lộ | Buôn với cả Ma Vực; biết nhiều bí mật nhất |

Phe thứ bảy là **Tụ Nghĩa Trại** của người chơi, nơi huynh đệ từ mọi phe tụ về.

**Nhân vật chính**

- **Vô Danh** (người chơi đặt tên, chọn xuất thân): tử tù bị chém vì tu luyện không phép, sống lại nhờ một vì sao rơi. Xuất thân là tiền kiếp mà thân xác còn nhớ. Tinh hồn trong tim chính là mảnh Đạo Tâm bị đục tên của Đạo Tôn — lộ ra ở Hồi 4.
- **Đăng Nhi**: cô gái cầm đèn lồng, người dẫn đường bí ẩn, giúp Vô Danh thắp sao (lên cấp) ở Linh Đài. Thực ra là tàn hồn Thiên Cơ Tinh, quân sư năm xưa của 108 sao; mục đích thật lộ dần.
- **Lạc Sương**: thiên tài Chấp Pháp Đường, được giao bắt Vô Danh; đối thủ xuyên suốt, số phận tùy lựa chọn.
- **Đạo Tôn** (phản diện): thủ lĩnh 108 sao năm xưa. Ông tin trật tự tàn nhẫn của trời là bức tường duy nhất trước Ngoại Vực, và muốn hủy mảnh Đạo Tâm để hoàn tất Vô Tình Đạo.
- **Huyết Ảnh Ma Tôn**: thủ lĩnh Ma Vực; đồng minh nguy hiểm hoặc mục tiêu phải diệt, tùy nhánh chiêu an.
- **Khách Ngoài Trời**: kẻ lạ mặt đứng cạnh mỗi vết nứt trời, nói thứ tiếng không ai hiểu; sợi dây nối sang Phần 2.

## Các Hồi (màn truyện) & 4 kết cục mở

Truyện gồm Mở đầu + 5 Hồi; mỗi Hồi là một vùng mới, một cảnh giới và 2–3 huynh đệ, kết thúc bằng một trận đột phá. Mỗi Hồi còn có nhiệm vụ ngoài của các phe (xem mục Nhiệm vụ ngoài & đạo lộ sức mạnh).

| Hồi | Vùng | Cảnh giới khi chơi | Boss chính | Phe nổi bật | Huynh đệ chiêu mộ | Mở khóa |
| --- | --- | --- | --- | --- | --- | --- |
| Mở đầu | Trảm Tiên Đài → bãi tha ma trên đầm | Phàm Thai → Điểm Tinh | Đao Phủ Thiên Lao | Thiên Đạo | — | Tạo nhân vật, Linh Đài, hồ lô |
| 1 | Lạc Thủy Đại Trạch (đầm lầy) | Điểm Tinh | Hắc Thủy Hà Bá | Tán tu, Long tộc | Thiết Tý, Bách Thảo Ông, Phi Ngư | Sơn trại, cường hóa, thăng phẩm, luyện đan, Đạp Thủy |
| 2 | Thương Lan Thành | Liên Tú | Tri Phủ Huyết Nguyệt | Thế gia, Thương Minh | Thần Toán, Quỷ Thủ, Thiết Bổ Đầu | Tiền Trang, Đấu Giá Hội, truy nã, phú linh, Câu Trảo |
| 3 | Vấn Kiếm Tông, núi Thiên Trụ | Ngưng Hà | Tông Chủ & Kiếm Linh | Thiên Đạo, Đan Minh, Khí Minh | Phù Lục Đạo Sĩ, Kiếm Si, Trận Pháp Sư | Phù Đường, truyền tống, Ngự Kiếm |
| 4 | Tinh Lạc Uyên (Ma Vực) | Khai Cực | Bia Linh Trấn Tinh | Ma Vực, Long tộc | Huyết Lang, Thanh Lân, Lạc Sương (có điều kiện) | Thần Thức Quét |
| 5 | Thiên Khuyết | Tự Thiên | Đạo Tôn | Thiên Đạo, Ngoại Vực | — | 4 kết cục, Luân Hồi |

**Mở đầu — "Trảm Tiên Đài đầu rơi, đầm lau quan tài nổi"**

1. Phim mở đầu 1–2 phút bằng tranh pixel và lời kể: cuộc chiến 108 sao, lời chiêu an, Trấn Tinh Bia. Câu cuối: "Ba nghìn năm sau, bia nứt."
2. Tạo nhân vật: chọn xuất thân (tiền kiếp), nam hay nữ, màu áo, tín vật và tên. Mỗi xuất thân một vẻ ngoài riêng, đều rách rưới và còn đeo còng.
3. Trảm Tiên Đài: Vô Danh là một trong các tử tù "nghịch thiên". Mưa sao làm đài rung chuyển; người chơi học đi, đánh, né trong lúc thoát khỏi lính canh.
4. Boss **Đao Phủ Thiên Lao** rất mạnh. Thua là kịch bản bình thường: lưỡi đao rơi xuống. Thắng thì nhận một phần thưởng hiếm, nhưng vẫn bị đánh rơi khỏi đài. Một vì sao lao xuống, thanh đao gãy đôi.
5. Vô Danh tỉnh dậy trong một quan tài trôi giữa đầm lau, nơi Thiên Đạo vứt xác tử tù; nửa lưỡi đao gãy nằm bên cạnh. **Đăng Nhi** cầm đèn lồng hiện ra: "Tên ngươi không có trên bia, nên trời không giết nổi ngươi." Linh Đài đầu tiên dạy cách thắp sao lên cấp.

**Hồi 1 — "Lau sậy mịt mù, Thủy Trại tụ anh hùng"**

- Lạc giữa đầm, Vô Danh được nhóm "thủy tặc" cứu — thực ra là dân chài bị quan bức. Cùng họ chiếm lại trại hoang trên gò, đặt tên **Tụ Nghĩa Trại**.
- Lạc Sương truy tới: trận sống sót 60 giây, hoặc ép cô xuống nửa máu để mở cảnh truyện.
- Nhiệm vụ ngoài: quả trứng rồng nứt trong một hang nước (mở đạo lộ Long Mạch) và chợ tán tu ở đầu đầm. Cuối Hồi mở lối tới chiến trường xưa Tàn Kỳ Nguyên, nơi Cổ Thụ Lão Hòe đứng.
- Boss **Hắc Thủy Hà Bá**: thủy thần hóa điên vì linh khí ô uế. Tinh Hạch của nó + Thiên Kiếp I → **Liên Tú**.

**Hồi 2 — "Huyết nguyệt treo thành, đại náo pháp trường"**

- Thương Lan Thành do Tạ gia cai quản. Một bộ đầu bị vu oan sẽ bị xử trảm đêm huyết nguyệt.
- Thâm nhập thành: chợ đen, ngục tối, phủ Tạ gia, trụ sở Thương Minh với Tiền Trang và Đấu Giá Hội. Đây là Hồi nhiều nhiệm vụ ngoài nhất: tranh ngôi gia chủ Tạ gia, thương lộ, Thiên Mệnh Lệnh.
- Mid-boss Ngục Chủ Thiết Diện; đấu Lạc Sương lần 2, lần này là boss thật.
- Cao trào **cướp pháp trường**: đánh theo đợt, rồi boss **Tri Phủ Huyết Nguyệt** — quan tham luyện huyết thuật hóa yêu. Kết Hồi: Thiên Kiếp II → **Ngưng Hà**.

**Hồi 3 — "Vấn kiếm đỉnh mây, chiêu an một chữ"**

- Vấn Kiếm Tông, chư hầu của Thiên Đạo, mở Đại hội Vấn Kiếm; Đan Minh và Khí Minh cùng mở kỳ khảo hạch. Vô Danh trà trộn để lấy bí pháp khai cực, thắng chuỗi đấu loại trước các thiên tài thế gia kiêu ngạo.
- Phát hiện ngục giam yêu tộc dưới núi. Hạ Lạc Sương lần 3, rồi chọn **tha hay giết**.
- Sứ giả Thiên Đạo mang tới **lời chiêu an**: nhận thì được xá tội, huynh đệ được phong chức; từ chối thì cả tông môn vây đánh.
- Boss **Vấn Kiếm Tông Chủ & Kiếm Linh** (2 phase). Kết Hồi: Thiên Kiếp III → **Khai Cực**.

**Hồi 4 — "Tinh lạc vực sâu, chân tướng ba nghìn năm"**

- Nhánh từ chối chiêu an: xuống vực liên minh với Ma Vực; Ma Tôn thử sức đến khi chịu thua.
- Nhánh nhận chiêu an: bị phái xuống "dẹp loạn" và phải diệt Ma Tôn; 2–3 huynh đệ tử trận vĩnh viễn, như số phận Lương Sơn sau chiêu an.
- Hai nhánh dùng chung bản đồ, quái và phần lớn boss; chỉ khác mục tiêu, thoại và vài cảnh.
- Đáy vực: Trấn Tinh Bia khắc 107 cái tên, chỗ thứ 108 bị đục mất. Boss **Bia Linh Trấn Tinh**. Vô Danh biết mình mang Đạo Tâm của Đạo Tôn, và biết Phong Thiên Trận còn che trời khỏi Ngoại Vực.
- Kết Hồi: trận **Tâm Ma**, đánh bản sao của chính mình → **Tự Thiên**.

**Hồi 5 — "Thế thiên hành đạo, ai mới là trời?"**

- Nhánh từ chối: đánh lên trời; 4 Thiên tướng giữ 4 cổng, người chơi tự chọn thứ tự.
- Nhánh nhận chiêu an: Vô Danh được triệu lên làm Thiên tướng; 4 Thiên tướng thử tài trước khi cho gặp Đạo Tôn.
- Vết nứt trời lớn nhất mở ngay trên Thiên Khuyết. Boss cuối **Đạo Tôn**, 3 phase; lựa chọn cuối quyết định kết cục.

**Bốn kết cục mở**

*Diagram: Chỉ nhánh từ chối chiêu an tới được kết thật; kết nào cũng mở Phần 2 (đường rẽ cốt truyện · 1 lựa chọn ở Hồi 3, 4 kết cục)*

Nhận chiêu an khóa kết cục C ngay từ Hồi 3; từ chối thì C còn tùy số huynh đệ và Tinh Phách. Kết D mở ở cả hai nhánh khi Dị Hóa đủ cao.

- **A — Chiêu An:** Vô Danh tự chém Đạo Tâm để kế vị. Từ ngai vàng, Vô Danh thấy bóng Ngoại Vực đè lên Thiên Mạc và hiểu vì sao Đạo Tôn năm xưa chọn như vậy.
- **B — Nghịch Thiên:** Vô Danh hạ Đạo Tôn và phá Phong Thiên Trận. Linh khí tràn khắp Huyền Châu, ai cũng tu luyện được — nhưng Thiên Mạc mỏng dần.
- **C — Quy Tinh (kết thật):** Vô Danh trả Đạo Tâm cho Đạo Tôn; ông dùng chút sức cuối mở phong ấn, 107 tinh hồn đầu thai làm người. Vô Danh mất hết tu vi, về đầm Lạc Thủy cùng huynh đệ.
- **D — Dị Hóa (kết ẩn):** Vô Danh tự xé Thiên Mạc và bước ra ngoài. Huyền Châu lần đầu thấy bầu trời thật — và thứ đang nhìn lại.

**Móc nối Phần 2:** cảnh sau phần chữ chạy của cả bốn kết cục chung một chi tiết — một con mắt mở ra phía sau các vì sao. Phần 2 "Ngoại Vực" có thể đi tiếp từ bất kỳ kết nào: 107 tinh hồn vừa đầu thai (C), loạn thế tu tiên (B), một Đạo Tôn mới (A) hay kẻ đã bước ra ngoài (D) — giống cách Elden Ring mở sang bản mở rộng.

Sau khi phá đảo: mở **Luân Hồi** (New Game+, giữ đồ và cấp, quái mạnh hơn, thêm cảnh giới **Vô Ngân**) để thử đạo lộ và kết cục khác, cùng **Tháp Thí Luyện** nhiều tầng.

## Thời lượng chơi

Mục tiêu: chính tuyến khoảng 8 giờ; làm thêm khoảng một nửa nhiệm vụ ngoài mất khoảng 11 giờ; chơi trọn khoảng 14 giờ — ngang Death's Door và chỉ bằng khoảng một phần tư tuyến chính Elden Ring.

*Chart: Chính tuyến khoảng 8 giờ; nội dung ngoài dồn vào Hồi 2–4 (ước tính thiết kế · phút chơi theo từng Hồi, chia chính tuyến và nội dung ngoài)*

| Game | Chính tuyến | Chính + phụ | Chơi trọn |
| --- | --- | --- | --- |
| Game này (mục tiêu) | \~8 giờ | \~11 giờ | \~14 giờ |
| [Death's Door](https://www.dekudeals.com/items/deaths-door) | 9 giờ | 12 giờ | 16 giờ |
| [Blasphemous](https://www.dekudeals.com/items/blasphemous) | 14 giờ | 20 giờ | 31,5 giờ |
| [Elden Ring](https://www.trueachievements.com/n48470/how-long-to-beat-elden-ring) | \~30 giờ (ước tính của FromSoftware) | — | thêm nhiều chục giờ |

Số liệu Death's Door và Blasphemous lấy từ HowLongToBeat. So với bản trước, mỗi Hồi chính rút từ 2–2,5 giờ xuống 1,25–1,75 giờ; phần dư chuyển sang nhiệm vụ ngoài không bắt buộc.

## Vòng lặp gameplay

Một buổi chơi 15–30 phút là một vòng quanh Linh Đài; mỗi Hồi 1,5–3 giờ (tính cả nhiệm vụ ngoài) là một vòng lớn khép lại bằng boss và đột phá.

*Diagram: Vòng nhỏ quanh Linh Đài nuôi vòng lớn: boss, đột phá, Hồi mới (vòng lặp gameplay · 2 vòng lồng nhau)*

Lối tắt rút ngắn đường về Linh Đài nên vòng sau nhanh hơn vòng trước; tiến độ dài hạn nằm ở dải dưới cùng.

## Chiến đấu

Chiến đấu gói trong 5 nút: Đánh, Né, Bí Kỹ, Pháp, Hồ lô. Cách gói học theo Hades: bộ nút chính chỉ có Đánh, Đặc chiêu, Phép, Né, còn đòn tụ lực nằm ngay trên nút có sẵn bằng cách giữ nút ([Maxroll](https://maxroll.gg/hades-2/guides/hades-2-beginners-guide)). Không có nút đỡ đòn, nhảy hay chạy nhanh.

**Điều khiển mặc định**

| Hành động | Tay cầm | Bàn phím – chuột | Ghi chú |
| --- | --- | --- | --- |
| Di chuyển | Cần trái | W A S D |  |
| Đánh | X | Chuột trái | Nhấn liên tiếp ra combo; giữ để tụ lực đòn nặng |
| Né | A | Space | Né sát lúc trúng đòn là Né Chuẩn: chậm thời gian 0,5 giây, đòn kế tiếp thành phản kích |
| Bí Kỹ | Y | Chuột phải | Chiêu riêng của vũ khí, tốn Linh Lực |
| Pháp | B | Q | Nhấn: dùng phép, pháp bảo, đan hoặc lệnh bài đang chọn. Giữ: mở vòng chọn 8 ô, thời gian chậm lại |
| Hồ lô | LB | R | Hồi máu |
| Tương tác | RB | E | Nhặt đồ, nói chuyện, nghỉ ở Linh Đài |
| Khóa mục tiêu (tùy chọn) | R3 | Chuột giữa | Mặc định đã có tự nhắm mềm |
| Đổi vũ khí (tùy chọn) | D-pad trái / phải | 1 / 2 |  |

**Đã bỏ so với bản trước:** nút đỡ đòn (thay bằng Né Chuẩn), nút đánh mạnh riêng (thành giữ nút Đánh), 4 ô thần thông và 2 ô pháp bảo (gom vào vòng chọn của nút Pháp), 2 nút hợp kích (thành Lệnh Bài triệu hồi trong vòng chọn).

**Tài nguyên trong trận**

- **Khí Huyết:** máu.
- **Linh Lực:** dùng cho Bí Kỹ và Pháp; hồi một ít mỗi khi đánh trúng, và tự hồi chậm khi ngừng dùng chiêu.
- **Thể Lực:** chỉ tốn khi né và khi tụ lực; đánh thường không tốn, để người mới không bị "hết hơi".
- **Hồ Lô Linh Tửu:** 3 lượt lúc đầu, tối đa 10 lượt; đầy lại ở Linh Đài.
- **Thế** (chỉ boss và quái tinh anh có, hiện dưới thanh máu): tăng khi trúng đòn nặng, Bí Kỹ, phản kích sau Né Chuẩn hoặc hệ khắc. Đầy thì địch choáng; nhấn Đánh lúc đó để tung **Đoạt Mệnh**.

**Ngũ hành chỉ ở khâu chuẩn bị, không thêm nút**

- Kim khắc Mộc, Mộc khắc Thổ, Thổ khắc Thủy, Thủy khắc Hỏa, Hỏa khắc Kim. Đánh đúng hệ khắc: ×1,25 sát thương.
- Hệ đến từ phú linh của vũ khí, phép và pháp bảo; mỗi boss có một hệ chính.
- Hiệu ứng tích thanh tới ngưỡng mới kích hoạt: Kim phá giáp, Mộc trúng độc, Thủy hàn băng, Hỏa thiêu đốt, Thổ chấn động; riêng Huyết gây chảy máu, mất một khoảng máu tức thì.

**Quy tắc thiết kế quái và boss**

- Mỗi khu vực 4–6 loại quái thường + 1–2 quái tinh anh (đổi màu bằng shader, thêm một chiêu).
- Mọi đòn của địch đều báo trước bằng tư thế và chớp sáng; đòn chớp đỏ không phản kích được, phải né ra xa.
- Boss 2 phase (boss cuối 3 phase), mỗi phase 5–8 đòn, có khoảng thở để uống hồ lô; đấu trường có cơ chế riêng như nước dâng, cột đổ.
- Quái thường dùng máy trạng thái; boss chọn chiêu theo khoảng cách và trọng số để không lặp đơn điệu.

**Độ khó và trợ năng**

| Mức | Thay đổi |
| --- | --- |
| Phàm Nhân | Không rơi Linh Thạch khi chết; địch giảm 30% sát thương; cửa sổ Né Chuẩn rộng gấp đôi |
| Tu Sĩ | Mức chuẩn |
| Nghịch Thiên | Địch tăng 40% máu và sát thương; hồ lô tối đa 6 lượt |

Theo [Xbox Accessibility Guideline 107](https://devdocs.xbox.com/gaming/accessibility/xbox-accessibility-guidelines/107) và [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/?p=21):

- Đổi phím cho mọi hành động, cả tay cầm lẫn bàn phím; gợi ý nút trên màn hình đổi theo.
- Không bắt bấm nhiều nút cùng lúc, không QTE, không bắt bấm liên tục.
- Mọi thao tác giữ nút có tùy chọn thay bằng nhấn: đòn nặng gán sang nút riêng, vòng chọn Pháp mở và đóng bằng nhấn.
- Đổi độ khó bất cứ lúc nào; thanh trượt tốc độ game 70–100%; tắt được rung màn hình và rung tay cầm.
- Né Chuẩn là phần thưởng thêm, không bắt buộc: né thường luôn có khung bất tử.

**Cảm giác đánh** là ưu tiên số một của prototype: hitstop 40–80 ms khi trúng, rung màn hình nhẹ, sprite chớp trắng, hạt văng, tiếng theo vật liệu.

## Quái, yêu thú & ma thú

Kẻ địch chia ba dòng — quái, yêu thú, ma thú — và mỗi dòng rơi một nhánh nguyên liệu riêng, nên chọn săn loài nào cũng là chọn nâng cấp thứ gì. Loài nào cũng rơi Linh Thạch để lên cấp.

**Ba dòng kẻ địch** (thêm dị thú hiếm)

| Dòng | Là gì | Ví dụ | Rơi riêng | Dùng để nâng |
| --- | --- | --- | --- | --- |
| Quái | Người và vật thường: thủy tặc, gia binh thế gia, thiên binh, khôi lỗi | Thủy Tặc, Gia Binh Tạ gia, Thiên Binh | Khoáng, Cường Hóa Thạch, vũ khí và giáp | Cường hóa, thăng phẩm vũ khí; đổi giáp |
| Yêu thú | Thú và cây hấp thụ linh khí lâu năm mà thành yêu; hệ khắc rõ ràng | Lau Lang, Độc Thiềm, Bạch Viên, Băng Hạc | Yêu Đan, da, xương, nanh, Linh Lộ | Luyện đan, ngọc bội, hồ lô |
| Ma thú | Sinh vật nhiễm ma khí Ma Vực hoặc huyết thuật; hồi máu khi đánh trúng | Huyết Bức, Hành Thi, Ma Lang, Cổ Chiến Hồn | Ma Hạch, Huyết Tinh, Hồn Thạch Huyết | Ma Công, phú linh Huyết, ngọc bội hút máu |
| Dị thú (hiếm) | Thứ chui qua vết nứt trời từ Ngoại Vực; hình thù sai lệch, không theo ngũ hành | Hư Nhãn, Tinh Tảo | Dị Tinh | Dị Thuật, vũ khí ngoài trời (tăng Dị Hóa) |

**Kẻ địch mỗi Hồi** (4–6 loại thường mỗi vùng, khoảng 26 loại cả game)

| Hồi | Quái | Yêu thú | Ma thú, dị thú |
| --- | --- | --- | --- |
| 1 | Thủy tặc, lính Chấp Pháp | Lau Lang, Độc Thiềm, Thủy Mãng | Thủy Quỷ |
| 2 | Gia binh Tạ gia, sát thủ hắc thị | Ngục Khuyển | Huyết Bức, Hành Thi |
| 3 | Đệ tử Vấn Kiếm, khôi lỗi kiếm | Bạch Viên, Băng Hạc | Kiếm hồn lạc |
| 4 | Tu sĩ Huyết Ảnh | Thạch Tích (thằn lằn đá) | Ma Lang, Thạch Ma, Cổ Chiến Hồn |
| 5 | Thiên binh, cận vệ Thiên tướng | Lôi Thú | Hư Nhãn, Tinh Tảo |

**Bậc kẻ địch và Linh Thạch rơi** — kẻ địch mang phẩm của Hồi, để nguyên liệu rơi ra khớp đúng phẩm trang bị cần nâng.

| Hồi | Phẩm kẻ địch | Linh Thạch mỗi con thường | Nguyên liệu nâng cấp rơi ra | Cấp người chơi cuối Hồi |
| --- | --- | --- | --- | --- |
| 1 | Phàm | 40 | Hắc Thiết, Tinh Thiết; Yêu Đan hạ phẩm | \~20 |
| 2 | Linh | 90 | Huyền Thiết; Yêu Đan trung phẩm; Huyết Tinh | \~32 |
| 3 | Huyền | 170 | Địa Mạch Tinh; Yêu Đan thượng phẩm | \~44 |
| 4 | Địa | 210 | Thiên Ngoại Vẫn Thiết (hiếm); Ma Hạch; Yêu Đan cực phẩm | \~54 |
| 5 | Thiên | 230 | Thiên Ngoại Vẫn Thiết; Dị Tinh | \~62 |

Hệ số theo vai: quái thường ×1, tinh anh ×5, thú vương ×15, boss chính ×40; rương và nhiệm vụ cộng thêm khoảng 25%. Với khoảng 250 con thường mỗi Hồi, tổng Linh Thạch vừa đủ đạt cấp ở cột cuối theo công thức giá lên cấp ở mục Xây dựng nhân vật, còn khoảng 40% để mua đồ và chế tạo.

**Thú vương** — mỗi Hồi 2 con canh nơi có nguyên liệu hiếm. 8 con là bản phóng to của quái thường thêm 2–3 chiêu; Tất Phương và Cửu Anh là thiết kế riêng, lấy cảm hứng Sơn Hải Kinh và thần thoại cổ.

| Hồi | Thú vương | Dòng, hệ | Rơi |
| --- | --- | --- | --- |
| 1 | Hắc Lân Ngạc Vương — cá sấu đầm sâu | Yêu thú, Thủy | Yêu Đan cực phẩm, giáp vảy cá sấu |
| 1 | Lau Lang Vương | Yêu thú, Mộc | Linh Quả Tử, Bí Kỹ Lang Nha |
| 2 | Huyết Bức Mẫu — dơi mẹ dưới ngục | Ma thú | Huyết Tinh, ngọc bội hút máu |
| 2 | Ngục Khuyển Song Đầu | Yêu thú, Hỏa | Hồn Thạch Hỏa |
| 3 | Tất Phương — chim lửa một chân | Yêu thú, Hỏa | Lông Tất Phương (phú linh Hỏa hiếm) |
| 3 | Bạch Viên Lão Tổ | Yêu thú, Kim | Bí Kỹ Viên Hầu Bổng |
| 4 | Cửu Anh — rắn chín đầu | Ma thú, Thủy và Hỏa | Ma Hạch cực phẩm |
| 4 | Thạch Ma Cự Nhân | Ma thú, Thổ | Thiên Ngoại Vẫn Thiết |
| 5 | Lôi Thú Đầu Đàn | Yêu thú bị thuần hóa, Kim | Lôi phù hiếm |
| 5 | Hư Nhãn Mẫu Thể | Dị thú | Dị Tinh lớn |

**Vạn Thú Lục** — sổ ghi chép từng loài, thưởng cho việc săn có chủ đích:

- Hạ 1 con: hiện tên, hình, dòng.
- Hạ 10 con: hiện hệ yếu và hiệu ứng nên dùng.
- Hạ 30 con: hiện bảng rơi đồ; +5% sát thương lên loài đó.
- Đủ trang cả một dòng (ví dụ mọi yêu thú): thưởng một ngọc bội.
- Cổ Thụ Lão Hòe kể được điểm yếu và chuyện cũ của loài mới gặp một lần (xem mục Di tích, cổ vật & Cổ Thụ Lão Hòe).

## Xây dựng nhân vật kiểu Elden Ring

Không có lớp nhân vật cố định: xuất thân chỉ là điểm khởi đầu, mỗi cấp là một điểm cộng vào thuộc tính bạn chọn, và vũ khí, phép mạnh lên theo đúng thuộc tính đó.

**Xuất thân (tiền kiếp)** — chọn 1 trong 6 khi tạo nhân vật; cấp bằng tổng thuộc tính trừ 79, giống Elden Ring.

| Xuất thân | Cấp | Thuộc tính nổi bật | Khởi đầu với | Hợp lối chơi |
| --- | --- | --- | --- | --- |
| Kiếm Khách | 8 | Thân Pháp 16, Căn Cốt 12 | Thanh Phong Kiếm; Bí Kỹ Nhất Thiểm (lướt chém) | Kiếm nhanh, né nhiều |
| Võ Phu | 9 | Lực Đạo 16, Căn Cốt 15 | Khai Sơn Đao; Bí Kỹ Bá Đao Trảm (phá Thế) | Đòn nặng, lì đòn |
| Đạo Sĩ | 6 | Ngộ Tính 16, Thần Thức 15 | Đoản kiếm, Phất Trần; phép Hỏa Phù | Đạo Thuật tầm xa |
| Tăng Nhân | 7 | Tín Niệm 15, Căn Cốt 13 | Thiền Trượng, Tràng Hạt; Phật Ấn Kim Quang Hộ Thể | Côn, hồi máu, buff |
| Thợ Săn Yêu | 5 | Cơ Duyên 15, Thân Pháp 13 | Song Đoản Đao; Bí Kỹ Huyết Ảnh (chảy máu) | Chảy máu, nhặt nhiều đồ |
| Vô Căn | 1 | Tất cả 10 | Gậy gỗ | Thử thách, tự do nhất |

Bảng chỉ số đầy đủ để dán vào bảng tính cân bằng:

```csv
Xuất thân,Cấp,Căn Cốt,Thần Thức,Nại Lực,Lực Đạo,Thân Pháp,Ngộ Tính,Tín Niệm,Cơ Duyên
Kiếm Khách,8,12,10,12,11,16,9,8,9
Võ Phu,9,15,8,13,16,11,7,8,10
Đạo Sĩ,6,9,15,9,8,11,16,7,10
Tăng Nhân,7,13,13,11,12,9,7,15,6
Thợ Săn Yêu,5,10,10,10,9,13,9,8,15
Vô Căn,1,10,10,10,10,10,10,10,10
```

**Tín vật khởi đầu** (chọn 1): Linh Quả Tử (+1 lượt hồ lô) · Huyết Ngọc Bội (+5% Khí Huyết) · Túi 2.000 Linh Thạch · Lệnh Bài Tán Tu (gọi một tán tu giúp đánh 3 lần) · Chìa Đá Cổ (mở sớm một cửa bí cảnh).

**Tám thuộc tính**

| Thuộc tính | Tác dụng | Giống trong Elden Ring |
| --- | --- | --- |
| Căn Cốt | Khí Huyết; kháng độc và bỏng | Vigor |
| Thần Thức | Linh Lực cho Bí Kỹ và Pháp | Mind |
| Nại Lực | Thể Lực và Tải trọng | Endurance |
| Lực Đạo | Yêu cầu và sát thương của đại đao, côn, thương | Strength |
| Thân Pháp | Yêu cầu và sát thương của kiếm, song đoản; niệm phép nhanh hơn | Dexterity |
| Ngộ Tính | Đạo Thuật, Dị Thuật; kháng phép | Intelligence |
| Tín Niệm | Phật Ấn, Long Ngôn; kháng ma khí | Faith |
| Cơ Duyên | Tỉ lệ rơi đồ; chảy máu, độc; Ma Công, Long Ngôn | Arcane |

**Lên cấp ở Linh Đài.** Linh Thạch vừa là tiền vừa dùng để lên cấp, như rune trong Elden Ring. Mỗi cấp thắp một ngôi sao trong **Tinh Đồ** — bản đồ sao trong thân — và cộng 1 điểm vào thuộc tính bạn chọn; màn hình cho xem trước chỉ số đổi thế nào. Giá để lên từ cấp L:

```latex
C(L) = 2L^{2} + 30L + 270
```

Lên cấp 2 tốn 302 Linh Thạch, từ cấp 30 tốn 2.970, từ cấp 60 tốn 9.270. Hết chính tuyến, người chơi thường ở cấp 55–70.

**Vũ khí ăn theo chỉ số**

- Mỗi vũ khí có yêu cầu tối thiểu, ví dụ Khai Sơn Đao cần Lực Đạo 16; thiếu thì đánh yếu và chậm.
- Bậc ăn theo thuộc tính từ E đến S hiện ngay trên vũ khí; thăng phẩm nâng bậc này (xem mục Vật phẩm & trang bị).
- Mốc giảm hiệu quả: sau 20 và sau 40 điểm, mỗi điểm cộng thêm cho ít sức mạnh hơn (Căn Cốt: sau 25 và 45). Nhờ vậy dồn hết vào một thuộc tính không phải lựa chọn duy nhất.
- **Tải trọng:** dưới 30% né nhanh, 30–70% né thường, trên 70% né nặng; quá 100% chỉ đi bộ được.

**Cảnh giới Tinh Đồ** — tên đặt theo hành trình thắp sáng bầu trời trong thân, thay cho chuỗi Luyện Khí – Trúc Cơ quen thuộc.

| Cảnh giới | Ý nghĩa | Đạt được khi | Thưởng |
| --- | --- | --- | --- |
| Phàm Thai | Thân xác phàm, chưa có sao | Mở đầu | — |
| Điểm Tinh | Thắp ngôi sao đầu tiên | Sao rơi vào tim, cuối Mở đầu | Mở Linh Đài và lên cấp; trần thuộc tính 30 |
| Liên Tú | Nối sao thành chòm | Tinh Hạch của Hà Bá + Thiên Kiếp I, cuối Hồi 1 | Chọn 1 Thiên Phú, +1 Tâm Khiếu; trần 40 |
| Ngưng Hà | Các chòm kết thành dải ngân hà | Tinh Hạch của Tri Phủ + Thiên Kiếp II, cuối Hồi 2 | Thiên Phú, +1 Tâm Khiếu, +1 ô ngọc bội; trần 50 |
| Khai Cực | Thành sao Bắc Cực của chính mình | Tinh Hạch của Kiếm Linh + bí pháp khai cực + Thiên Kiếp III, cuối Hồi 3 | Thiên Phú, +1 Tâm Khiếu; trần 70 |
| Tự Thiên | "Ta là trời của ta" | Thắng Tâm Ma, cuối Hồi 4 | Thiên Phú, +1 Tâm Khiếu; trần 99 |
| Vô Ngân | Vượt khỏi Thiên Mạc | Luân Hồi (New Game+) | Dành cho Phần 2 |

- Cảnh giới không cộng thẳng chỉ số như cấp; nó nâng trần thuộc tính, thêm ô phép và cho chọn 1 trong 3 Thiên Phú — vai trò giống Đại Rune của Elden Ring.
- Thua thử thách đột phá thì đánh lại ngay; Tinh Hạch không mất.

**Linh Thạch và cái chết**

- Chết: toàn bộ Linh Thạch đang mang rơi thành **Tàn Niệm** tại chỗ. Quay lại nhặt được; chết lần nữa trước khi nhặt thì mất.
- Gửi Linh Thạch ở **Tiền Trang** của Thương Minh để không bị mất, phí 5%. Mức Phàm Nhân không rơi Linh Thạch.
- Nghỉ ở Linh Đài: hồi đầy, nạp lại hồ lô, lên cấp, đổi phép; quái thường hồi sinh.

## Bí kỹ, pháp thuật & thiên phú

Thay cây kỹ năng cộng điểm bằng cách của Elden Ring: chiêu thức là đồ vật tìm được, lắp vào vũ khí hoặc ô phép, và mạnh lên theo thuộc tính.

**Bí Kỹ — chiêu của vũ khí (nút Y)**

- Mỗi vũ khí thường lắp 1 Bí Kỹ, tháo lắp tự do ở Linh Đài, giống Ash of War trong Elden Ring. Thần binh có Bí Kỹ cố định.
- Lấy Bí Kỹ từ boss, rương, Kiếm Si truyền dạy hoặc gia truyền thế gia.
- Ví dụ: Nhất Thiểm (lướt chém), Bá Đao Trảm (phá Thế), Huyết Ảnh (chảy máu), Lưu Vân Kiếm Ý (gia truyền Tạ gia), Kim Cang Quyền (gây choáng).

**Phú Linh — đổi cách vũ khí ăn theo chỉ số**

| Phú Linh | Ăn theo | Thêm |
| --- | --- | --- |
| Cương | Lực Đạo mạnh hơn | Phá Thế tốt |
| Linh | Thân Pháp mạnh hơn | Đánh nhanh |
| Kim, Mộc, Thủy, Hỏa, Thổ | Ngộ Tính | Sát thương và hiệu ứng ngũ hành |
| Thánh | Tín Niệm | Mạnh với ma vật |
| Huyết | Cơ Duyên | Gây chảy máu |

Phú linh làm ở Lò Rèn bằng Hồn Thạch tương ứng, đổi lại được bất cứ lúc nào.

**Sáu hệ pháp thuật (nút B)**

| Hệ | Ăn theo | Học ở | Ví dụ |
| --- | --- | --- | --- |
| Đạo Thuật | Ngộ Tính | Đạo sĩ tán tu, Phù Đường, Thiên Đạo | Hỏa Phù, Chưởng Tâm Lôi, Ngự Kiếm Thuật |
| Phật Ấn | Tín Niệm | Chùa hoang, Tăng Nhân | Kim Quang Hộ Thể, Sư Tử Hống, Hồi Xuân Ấn |
| Long Ngôn | Tín Niệm + Cơ Duyên | Long Đàn, đổi bằng Long Tâm | Long Tức, Long Trảo, Long Uy |
| Ma Công | Cơ Duyên, đốt Khí Huyết | Ma Vực | Huyết Ảnh Bộ, Phệ Huyết Trảo, Thiên Ma Giải Thể |
| Dị Thuật | Ngộ Tính + Cơ Duyên | Vết nứt trời | Hư Không Nhãn, Tinh Ngoại Chi Thủ |
| Bách Gia | Cơ Duyên, yêu cầu thấp | Chợ tán tu, Thương Minh | Phi Tiêu Phù, Ẩn Thân Phù, Độn Thổ |

- **Tâm Khiếu** (ô phép): bắt đầu 2, +1 mỗi lần đột phá, +2 từ Khai Khiếu Thạch, tối đa 8. Mỗi phép chiếm 1–2 khiếu.
- **Pháp khí** (1 ô, đeo sau lưng nên không phải đổi vũ khí khi niệm): Phất Trần tăng Đạo Thuật, Tràng Hạt tăng Phật Ấn, Long Lân tăng Long Ngôn. Phép khác hệ vẫn dùng được nhưng yếu hơn 30%.
- Ngưỡng: Phật Ấn bậc cao cần Đạo Tâm ≥ +30, Ma Công bậc cao cần ≤ −30; mỗi lần dùng Dị Thuật tăng Dị Hóa.
- Vòng chọn của nút Pháp chứa cả phép, pháp bảo, đan dược và Lệnh Bài triệu hồi huynh đệ — một chỗ cho mọi thứ "dùng được".

**Thiên Phú** — mỗi lần đột phá chọn 1 trong 3, ví dụ: +1 lượt hồ lô · cửa sổ Né Chuẩn rộng hơn 30% · Bí Kỹ tốn ít Linh Lực hơn 20% · hồi 5% máu mỗi lần Phá Thế · Linh Thạch rơi nhiều hơn 15%.

**Đặt lại điểm:** Tẩy Tủy Đan do Đan Minh luyện từ Hồi 2, cần Tẩy Tủy Thảo hiếm — mỗi Hồi tìm được 1–2 cây, hoặc mua qua đấu giá.

## Vật phẩm & trang bị

Vũ khí có hai lớp nâng cấp: cường hóa (+0 đến +15) và thăng phẩm (Phàm → Thiên); thăng phẩm còn nâng bậc ăn theo thuộc tính. Cấp cường hóa giữ nguyên khi thăng phẩm, nên đồ không bao giờ yếu đi.

**Ô trang bị:** 2 vũ khí, 1 pháp khí, 4 món giáp (mũ, giáp thân, hộ uyển, hài), ngọc bội 1–4 ô, hồ lô. Giáp không cường hóa; giáp cho phòng ngự, kháng hệ và trọng lượng, giống Elden Ring.

**Phẩm cấp vũ khí**

| Phẩm | Màu | Hệ số công gốc | Cường hóa tối đa | Bậc ăn theo thuộc tính | Xuất hiện từ |
| --- | --- | --- | --- | --- | --- |
| Phàm | Xám | ×1,0 | +5 | E | Mở đầu |
| Linh | Xanh lá | ×1,3 | +7 | D | Hồi 1 |
| Huyền | Xanh lam | ×1,7 | +9 | C | Hồi 2 |
| Địa | Tím | ×2,2 | +12 | B | Hồi 3 |
| Thiên | Vàng kim | ×2,9 | +15 | A | Hồi 4 |
| Tiên | Đỏ, có hào quang | ×3,8 | +15 | S | Hồi 5; chỉ Đoạn Kiếm và thần binh |

*Chart: Vũ khí mạnh lên 8,4 lần và không bao giờ tụt khi thăng phẩm (tính từ bảng Phẩm cấp ở trên · 11 mốc nâng cấp vũ khí)*

Mỗi lần thăng phẩm là một bước nhảy rõ rệt, còn cường hóa lấp khoảng giữa, nên người chơi luôn có mục tiêu nâng cấp kế tiếp.

**Cường hóa (+0 → +15)**

- Mỗi cấp +8% công gốc; nguyên liệu là Cường Hóa Thạch (hạ, trung, thượng phẩm) + Linh Thạch.
- Luôn thành công, chi phí tăng theo cấp — không có rủi ro vỡ đồ hay tụt cấp.

**Thăng phẩm**

- Điều kiện: đồ đã cường hóa tối đa của phẩm hiện tại; Lò Rèn đủ cấp; khoáng của phẩm mới (Tinh Thiết → Huyền Thiết → Địa Mạch Tinh → Thiên Ngoại Vẫn Thiết) + Tinh Hạch hoặc Yêu Đan của Hồi tương ứng.
- Kết quả: lên hệ số của phẩm mới, giữ nguyên cấp cường hóa, bậc ăn theo thuộc tính tăng 1 nấc (E → D → … → S).
- Tiên phẩm có hai nguồn: Đoạn Kiếm thăng theo truyện, và vài thần binh rơi từ boss phụ.

**Phú Linh và Bí Kỹ** thay cho khảm ngọc và tẩy luyện ngẫu nhiên của bản trước; xem mục Bí kỹ, pháp thuật & thiên phú.

**Đoạn Kiếm (vũ khí bản mệnh):** nửa lưỡi đao đã chém Vô Danh, gãy khi sao rơi, nằm cạnh trong quan tài. Đoạn Kiếm ăn theo thuộc tính cao nhất của người chơi nên hợp mọi lối build. Mỗi lần thăng phẩm gắn với một mốc truyện và mở một kiếm ý; đây là cách duy nhất đưa một món từ Phàm lên Tiên.

**Pháp bảo** (nằm trong vòng chọn của nút Pháp, có hồi chiêu; cũng có phẩm cấp và cường hóa)

- Định Thân Phù: giữ địch đứng yên 3 giây; boss kháng tăng dần sau mỗi lần dùng.
- Càn Khôn Võng: lưới trói, làm chậm.
- Phi Đao Hồ Lô: tự bắn phi đao trong 8 giây.
- Hộ Tâm Kính: chặn một đòn chí mạng.
- Bát Quái Kính: phản lại đạn phép.

**Ngọc bội** (1 ô lúc đầu; +1 ở Ngưng Hà, +2 từ Cẩm Nang Ngọc Bội; tối đa 4): hiệu ứng bị động như Talisman của Elden Ring — ví dụ Huyết Ngọc (+Khí Huyết), Kim Thiềm (+Linh Thạch rơi), Phong Linh (né nhẹ hơn), Long Lân Bội (giảm sát thương lửa).

**Hồ Lô Linh Tửu:** thêm lượt bằng Linh Quả Tử, tăng độ hồi bằng Linh Lộ; 2 ô Dược Dẫn pha vào để có buff riêng, giống bình thuốc pha của Elden Ring.

**Tiêu hao và vật phẩm truyện:** đan dược (hồi phục, buff hệ, tăng kháng), phù chú ném (hỏa, băng, nổ), dầu bôi vũ khí (thêm hệ tạm thời). Mỗi vật phẩm có đoạn mô tả kể một mảnh truyện, kiểu Elden Ring. Túi Càn Khôn không giới hạn trọng lượng; tải trọng chỉ tính đồ đang mặc.

## Luyện đan, luyện khí & Thương Minh

Ba hội trung lập lo mọi dịch vụ chế tạo và buôn bán; danh vọng với từng hội mở ra hàng hiếm, công thức cao cấp và tiện ích như Tiền Trang.

| Hội | Dịch vụ | Bậc danh vọng | Mở khóa nổi bật |
| --- | --- | --- | --- |
| Đan Minh (luyện đan) | Học Đan Phương, luyện đan, thi khảo hạch Đan Sư | Học Đồ → Đan Sư → Đại Đan Sư → Đan Tông | Tẩy Tủy Đan (đặt lại điểm), dược dẫn hiếm, Ngưng Thần Đan (+1 thuộc tính, mỗi Hồi tối đa 1 viên) |
| Khí Minh (luyện khí) | Rèn đồ từ Đồ Phổ, cường hóa, thăng phẩm, phú linh, chế pháp bảo | Học Đồ → Khí Sư → Đại Khí Sư → Khí Tông | Thăng Thiên phẩm, phú linh hiếm, rèn thần binh từ Long Tâm và Tinh Hạch |
| Thương Minh | Mua bán, Tiền Trang, Đấu Giá Hội, Thương Lộ (hộ tống đoàn buôn) | Đồng Bài → Bạc Bài → Kim Bài → Ngọc Bài | Giảm giá, hàng hiếm; Khai Khiếu Thạch và Cẩm Nang Ngọc Bội qua đấu giá |

- **Ở sơn trại:** Thiết Tý (bị Khí Minh trục xuất) và Bách Thảo Ông (bị Đan Minh tước danh) làm dịch vụ cơ bản. Nhiệm vụ ngoài giúp họ lấy lại danh phận sẽ mở các bậc cao ngay tại trại.
- **Tiền Trang:** gửi Linh Thạch ở bất kỳ chi nhánh nào để không mất khi chết, phí 5%; mỗi Hồi có 1–2 chi nhánh.
- **Đấu Giá Hội:** mỗi Hồi một phiên, đấu giá với đại diện các thế gia do AI điều khiển; món hiếm xoay vòng.
- **Thương Lộ:** hộ tống đoàn buôn qua vùng nguy hiểm, thưởng Linh Thạch và danh vọng; lặp lại được.

**Tài nguyên**

| Loại | Ví dụ, từ thấp lên cao | Nguồn |
| --- | --- | --- |
| Linh Thạch | Tiền duy nhất: lên cấp, mua bán, chế tạo | Quái, rương, bán đồ, nhiệm vụ, thu nhập sơn trại |
| Khoáng | Hắc Thiết (Phàm), Tinh Thiết (Linh), Huyền Thiết (Huyền), Địa Mạch Tinh (Địa), Thiên Ngoại Vẫn Thiết (Thiên) | Mạch khoáng trong màn, quái đá |
| Thảo dược | Linh Chi, Huyết Sâm, Băng Liên, Hỏa Long Quả, Tẩy Tủy Thảo | Hái trong màn; Linh Điền ở trại |
| Yêu tài, ma tài | Da, xương, nanh, Yêu Đan (yêu thú); Ma Hạch, Huyết Tinh (ma thú) | Yêu thú, ma thú |
| Tinh Hạch, Long Tâm | Lõi của boss chính; tim rồng | Boss chính; boss rồng |
| Đặc biệt | Cường Hóa Thạch, Hồn Thạch (phú linh), Khai Khiếu Thạch, Linh Quả Tử, Linh Lộ, Tinh Phách, Dị Tinh (Ngoại Vực) | Rương, boss phụ, bí cảnh, đấu giá |
| Cổ vật | Tàn bản ký ức, cổ khí gãy, cổ đan phương, cổ tiền | Di tích, thú vương |

Điểm thu thập thường hồi lại sau khi nghỉ ở Linh Đài; điểm hiếm chỉ lấy được một lần.

**Kinh tế:** lên cấp là khoản chi lớn nhất, như Elden Ring — mỗi đồng Linh Thạch là lựa chọn giữa mạnh lên ngay hay mua đồ, đan, đấu giá. Mục tiêu cân bằng: đi hết chính tuyến và khoảng một nửa nhiệm vụ ngoài thì đạt cấp 55–70 và nâng được 1 vũ khí theo kịp phẩm của Hồi.

## Nhiệm vụ ngoài & đạo lộ sức mạnh

Ngoài 5 Hồi chính, mỗi phe và mỗi hội có một chuỗi nhiệm vụ ngoài (đạo lộ) dẫn tới một nguồn sức mạnh riêng. Nhiều đạo lộ loại trừ nhau, nên một lần chơi không đi hết được — lý do để chơi Luân Hồi.

| Đạo lộ | Phe | Bắt đầu | Sức mạnh nhận được | Cái giá |
| --- | --- | --- | --- | --- |
| Long Mạch | Long tộc | Hồi 1: quả trứng rồng nứt trong hang nước | Long Ngôn; đổi Long Tâm lấy chiêu rồng; Thanh Lân gia nhập | Đối đầu Thiên Mệnh |
| Thiên Mệnh | Thiên Đạo | Hồi 2: nhận Thiên Mệnh Lệnh của Chấp Pháp Đường | Lôi pháp, giáp thiên binh, đi lại tự do trong thành | Phải giết một con rồng; khóa Long Mạch |
| Gia Truyền | Thế gia | Hồi 2: tranh ngôi gia chủ Tạ gia | Bí Kỹ gia truyền, thức tỉnh huyết mạch (+2 thuộc tính) | Ủng hộ người này thì người kia thành kẻ thù |
| Bách Gia | Tán tu | Hồi 1: chợ tán tu ở đầu đầm | Phép Bách Gia, đồ "lậu" mạnh, bản đồ kho báu | Đồ lậu không thăng phẩm quá Địa |
| Ma Công | Ma Vực | Hồi 2: Huyết Ấn ẩn trong ngục tối | Ma Công, ngọc bội hút máu | Đạo Tâm nghiêng Ma; NPC chính đạo xa lánh |
| Dị Thuật | Ngoại Vực | Mỗi Hồi một vết nứt trời ẩn | Dị Thuật, vũ khí ngoài trời | Tăng Dị Hóa; mở kết cục D |
| Đan Đạo | Đan Minh | Hồi 3: kỳ khảo hạch Đan Sư | Đan cao cấp, Ngưng Thần Đan | Tốn nhiều thảo dược hiếm |
| Khí Đạo | Khí Minh | Hồi 3: minh oan cho Thiết Tý | Thăng Thiên phẩm, rèn thần binh | Tốn nhiều Linh Thạch |
| Thương Lộ | Thương Minh | Hồi 2: hộ tống đoàn buôn đầu tiên | Bậc Ngọc Bài, đấu giá món hiếm | Một chuyến buôn đi qua Ma Vực, buộc phải chọn phe |

**Mười con đường mạnh lên**

1. Lên cấp: Linh Thạch thắp sao, +1 thuộc tính.
2. Cảnh giới: Tinh Hạch + Thiên Kiếp, mở Thiên Phú, Tâm Khiếu, trần thuộc tính.
3. Vũ khí: cường hóa, thăng phẩm, phú linh.
4. Bí Kỹ: tìm và lắp chiêu mới cho vũ khí.
5. Pháp thuật: 6 hệ, lắp vào Tâm Khiếu.
6. Ngọc bội: hiệu ứng bị động, tối đa 4 ô.
7. Hồ lô: thêm lượt, tăng độ hồi, pha dược dẫn.
8. Huynh đệ: triệu hồi giúp đánh, mở dịch vụ ở trại.
9. Tinh Phách: 108 mảnh, thưởng theo mốc.
10. Đạo lộ phe phái: sức mạnh độc quyền ở bảng trên.

**Các loại nhiệm vụ**

| Loại | Mô tả | Số lượng dự kiến |
| --- | --- | --- |
| Chủ tuyến | Mạch truyện mỗi Hồi | 5–7 bước mỗi Hồi |
| Đạo lộ | Chuỗi nhiệm vụ phe phái ở bảng trên | 9 chuỗi × 3–5 bước |
| Huynh đệ | Chiêu mộ + nhiệm vụ riêng kể vì sao người đó "bị bức" phải lên trại | 12 × 2 |
| Phụ tuyến | Chuyện của dân trong vùng, có lựa chọn ảnh hưởng Đạo Tâm | 3–5 mỗi Hồi |
| Truy nã, Thương Lộ | Lặp lại được, để kiếm Linh Thạch và nguyên liệu | Sinh từ bảng mẫu |
| Di tích (bí cảnh) | Địa điểm cổ tùy chọn: câu đố, cổ vật, boss phụ | 1 mỗi Hồi |

**Cấu trúc dữ liệu**

- `QuestData`: id, tên, loại, phe, người giao, điều kiện mở, mục tiêu, phần thưởng, cờ thế giới khi xong, các đạo lộ bị khóa khi xong.
- `FactionData` + danh vọng 0–4 cho mỗi phe và hội; nhiệm vụ cộng hoặc trừ danh vọng.
- Tiến độ cập nhật qua EventBus, ví dụ `enemy_killed(id)`, `item_collected(id, n)`, `dialogue_choice(id)`.

**Ví dụ nhiệm vụ phụ Hồi 1 — "Tiếng sáo trong lau"**

1. Dân chài kể đêm nào cũng nghe tiếng sáo trong đám lau, sợ là thủy quỷ.
2. Điều tra ban đêm: một thủy quỷ đang giữ hồn cô gái chết đuối.
3. Đánh bại thủy quỷ, rồi chọn:
   - Giải thoát hồn cô gái → Đạo Tâm +10, nhận Hồn Thạch Thủy (phú linh Thủy).
   - Hấp thụ hồn quỷ → Đạo Tâm −10, nhận nhiều Linh Thạch và phép Ma Công đầu tiên.

## Di tích, cổ vật & Cổ Thụ Lão Hòe

Năm di tích tùy chọn — mỗi Hồi một nơi, thay cho bí cảnh — kể lại 3.000 năm lịch sử bằng cảnh vật và cổ vật. Cổ vật đem về cho cây hòe ngàn năm Lão Hòe giám định sẽ mở ra ký ức, chỉ đường tới bí mật và cho sức mạnh cổ.

**Năm di tích**

| Di tích | Hồi | Chuyện cũ | Chơi gì ở đó | Phần thưởng |
| --- | --- | --- | --- | --- |
| Tàn Kỳ Nguyên — chiến trường xưa | Cuối Hồi 1 | Nơi quân 108 sao đánh trận cuối với thiên binh: chiến xa gãy, đại kích cắm đất, binh lính hóa đá | Ban đêm chiến hồn diễn lại trận đánh; cắm lại cờ rách để gọi chiến hồn phe 108 sao giúp đánh; boss phụ Tàn Kỳ Tướng Quân | Cổ khí gãy của 108 sao, Tinh Phách; gặp Lão Hòe |
| Trầm Thành — thành cổ chìm | Hồi 2 | Kinh đô phàm nhân trước thời Thiên Đạo, bị chôn dưới Thương Lan Thành; Tàng Thư Lâu còn giữ chiếu chiêu an đầu tiên | Vào từ ngục tối; phố cổ đóng băng thời gian, dân hóa đá; câu đố đèn đường và cống ngầm; boss phụ Cổ Thành Chủ — hồn vua vẫn chờ một chiếu chỉ không bao giờ đến | Cổ đan phương, chiếu chiêu an (manh mối truyện), thần binh Vấn Thiên Ấn |
| Kiếm Trủng — mộ kiếm Tạ gia | Hồi 3 | Nghĩa địa kiếm; mỗi thanh cắm đất là một đời gia chủ | Kiếm hồn các đời gia chủ thách đấu; lời giải của đạo lộ Gia Truyền nằm ở đây | Bí Kỹ gia truyền, kiếm cổ phục chế được |
| Long Cốt Nhai — vách xương rồng | Hồi 4 | Nơi Thiên Đạo chém long mạch; xương rồng khổng lồ thành vách núi | Đi dọc cột sống rồng như một cây cầu xương; hồn rồng tàn hỏi chuyện; boss phụ Long Hồn | Long Tâm, Long Ngôn cổ, manh mối đánh thức Long Hoàng |
| Tinh Vẫn Khanh — hố sao rơi | Hồi 5 | Hố của vì sao đầu tiên rơi trong đêm bia nứt; vết nứt trời rộng nhất | Đất nứt phát sáng, giẫm lên tăng Dị Hóa; dị thú; gặp Khách Ngoài Trời | Dị Tinh lớn, vũ khí ngoài trời, manh mối Phần 2 |

**Cổ vật** — mỗi món dùng được một lần, nên giám định, phục chế hay bán là một lựa chọn.

| Loại cổ vật | Tìm ở | Mang tới | Nhận được |
| --- | --- | --- | --- |
| Tàn bản ký ức (thẻ tre, bia vỡ, thư cũ) | Di tích, rương ẩn | Lão Hòe | Mở một Hồi Ức: đoạn lịch sử và đường tới một bí mật |
| Cổ khí gãy | Di tích, thú vương | Thiết Tý hoặc Khí Minh | Phục chế thành thần binh hoặc ngọc bội cổ |
| Cổ đan phương, bí tịch tàn quyển | Di tích, Tàng Thư Lâu | Bách Thảo Ông, Đan Minh, Phù Đường | Đan cổ, phép cổ |
| Cổ tiền, đồ trang sức cổ | Khắp nơi | Thương Minh hoặc Cổ Vật Các ở trại | Bán đấu giá được nhiều Linh Thạch, hoặc trưng bày |

**Cổ Vật Các** ở Tụ Nghĩa Trại trưng bày cổ vật; đủ một bộ (ví dụ 5 món của cùng một vì sao) thì nhận một buff nhỏ vĩnh viễn.

**Cổ Thụ Lão Hòe**

- Cây hòe ba nghìn năm tuổi giữa Tàn Kỳ Nguyên, rễ uống máu trận chiến 108 sao mà sinh linh trí. Nói chậm, nhớ rất lâu, không thể rời chỗ; có một Linh Đài ngay dưới gốc.
- **Giám định cổ vật:** đọc tàn bản ký ức và mở Hồi Ức — tranh pixel kèm lời kể, 30–60 giây. Hai Hồi Ức chơi được, dùng lại bộ chiêu sẵn có.
- **Kể về muông thú:** điểm yếu và chuyện cũ của loài mới gặp một lần trong Vạn Thú Lục.
- **Chỉ đường:** đánh dấu Tinh Phách, di tích và vết nứt trời lên bản đồ, đổi bằng cổ vật.
- **Lớn lên theo số cổ vật mang tới** (4 mức): mỗi mức kể sâu hơn. Mức cuối cho thần binh Hòe Mộc Trượng (hệ Mộc) và tiết lộ tên thật của Đạo Tôn.
- **Tên thật của Đạo Tôn:** biết tên thì ở phase 3 trận cuối có thêm lựa chọn gọi tên — Đạo Tôn khựng lại, trận đánh dễ hơn, và kết C có thêm một cảnh.

**Chi phí làm thêm:** khoảng 1 tháng, chủ yếu cho 15–20 tranh Hồi Ức, Vạn Thú Lục và sprite Lão Hòe. Năm di tích thay chỗ bí cảnh đã có trong kế hoạch nên không thêm bản đồ mới.

## Sơn trại, 12 huynh đệ & 108 Tinh Phách

Tụ Nghĩa Trại là trung tâm của game: huynh đệ đến từ cả sáu phe và ba hội, mỗi người mở một dịch vụ ở trại và có thể được triệu hồi giúp đánh.

**Tụ Nghĩa Trại**

- Tụ Nghĩa Sảnh: bảng Thiên Cương (108 vì sao, huynh đệ, Tinh Phách); chọn huynh đệ cho Lệnh Bài triệu hồi.
- Các khu: Lò Rèn, Đan Phòng, Phù Đường, Chợ trại, Bảng Truy Nã, Linh Điền, Long Đàn, Truyền Tống Trận, Bến Thuyền.
- Trại đổi diện mạo theo số huynh đệ: thêm nhà, cờ, đèn lồng — phần thưởng nhìn thấy được.

**12 huynh đệ** (ngoại hiệu tạm)

| # | Ngoại hiệu | Xuất thân | Hồi | Dịch vụ ở trại | Khi được triệu hồi |
| --- | --- | --- | --- | --- | --- |
| 1 | Thiết Tý — thợ rèn tay sắt | Khí Minh (bị trục xuất) | 1 | Lò Rèn | Búa giáng, choáng diện rộng |
| 2 | Bách Thảo Ông — lão đan sư | Đan Minh (bị tước danh) | 1 | Đan Phòng, Linh Điền | Ném đan độc (Mộc) |
| 3 | Phi Ngư — lái đò | Tán tu | 1 | Bến Thuyền: đi nhanh trong đầm | Sóng cuốn (Thủy) |
| 4 | Thần Toán — thư sinh quân sư | Thương Minh (kế toán bỏ trốn) | 2 | Chợ trại, giám định đồ, nối với Tiền Trang | Bày trận, giảm phòng ngự địch |
| 5 | Quỷ Thủ — đạo chích | Tán tu | 2 | Mở rương khóa, chỉ đường ẩn; dạy Câu Trảo | Trộm đồ của địch, gây choáng |
| 6 | Thiết Bổ Đầu — bộ đầu bị vu oan | Thế gia (gia tướng cũ của Tạ gia) | 2 | Bảng Truy Nã | Xích sắt trói chân |
| 7 | Phù Lục Đạo Sĩ | Thiên Đạo (bỏ đạo quan) | 3 | Phù Đường | Hỏa phù (Hỏa) |
| 8 | Kiếm Si — kiếm khách si mê | Thế gia (con thứ Tạ gia) | 3 | Truyền dạy Bí Kỹ | Kiếm trận (Kim) |
| 9 | Trận Pháp Sư | Ngoại Vực (kẻ đọc được tinh tượng ngoài trời) | 3 | Truyền Tống Trận giữa mọi Linh Đài | Khốn trận, làm chậm |
| 10 | Huyết Lang — bán yêu | Ma Vực | 4 | Đấu trường luyện tập | Cuồng vồ (Thổ) |
| 11 | Thanh Lân — rồng non mất sừng | Long tộc (gặp từ Hồi 1) | 4 | Long Đàn: đổi Long Tâm lấy Long Ngôn | Long tức băng (Thủy) |
| 12 | Lạc Sương — cựu Chấp Pháp | Thiên Đạo | 4, có điều kiện | Đấu tay đôi thử thách | Băng kiếm (Thủy) |

**Triệu hồi huynh đệ:** dùng Lệnh Bài Tụ Nghĩa trong vòng chọn của nút Pháp; huynh đệ vào sân tung một chiêu rồi rời đi. Mỗi lần nghỉ ở Linh Đài dùng được 1 lần, nâng lên 3 lần qua mốc Tinh Phách. Cách này tránh phải viết AI đồng đội phức tạp.

**108 Tinh Phách** (vật sưu tầm)

- Rải khắp các Hồi, 18–24 mảnh mỗi Hồi, đặt ở chỗ khó: sau câu đố, lối tắt, bí cảnh, boss phụ, nhiệm vụ ngoài.
- Mỗi mảnh là một đoạn lore ngắn về một trong 108 vì sao — kể truyện kiểu Elden Ring.
- Mốc thưởng ở 9, 18, 36, 54, 72 và 108 mảnh: thêm lượt hồ lô, Khai Khiếu Thạch, lượt triệu hồi, ngọc bội hiếm, vũ khí Thiên phẩm. Kết cục C cần ít nhất 72 mảnh.

**Năng lực di chuyển** (dùng ở điểm định sẵn; mở dần để khuyến khích quay lại vùng cũ)

| Năng lực | Mở ở | Tác dụng |
| --- | --- | --- |
| Đạp Thủy | Hồi 1 | Chạy trên mặt nước nông, qua lạch |
| Câu Trảo | Hồi 2 | Móc lên gờ cao, đu qua khe |
| Ngự Kiếm | Hồi 3 | Bay qua vực giữa các Kiếm Đài |
| Thần Thức Quét | Hồi 4 | Lộ đường ẩn, phá ảo trận |

## Đạo Tâm, Dị Hóa & các lựa chọn lớn

Hai thanh ghi lại con đường của người chơi: Đạo Tâm từ −100 (Ma) đến +100 (Chính), và Dị Hóa từ 0 đến 100 — mức nhiễm Ngoại Vực.

- **Đạo Tâm thay đổi qua:** tha hay giết, cứu hay bỏ mặc, dùng Ma Công, nhận chiêu an.
- **Dị Hóa tăng khi:** dùng Dị Thuật, chạm vết nứt trời, dùng Dị Tinh. Dị Hóa không giảm, chỉ đứng yên.
- **Ảnh hưởng:** mở phép bậc cao theo ngưỡng (Phật Ấn cần Đạo Tâm ≥ +30, Ma Công cần ≤ −30); thoại và thái độ NPC; lòng trung thành của huynh đệ.
- **Giới hạn trung thành:** Thiết Bổ Đầu rời trại nếu Đạo Tâm ≤ −60; Huyết Lang không gia nhập nếu ≥ +60; Bách Thảo Ông bỏ đi nếu Dị Hóa ≥ 70. Muốn đủ 12 người phải giữ trung đạo — đúng tinh thần kết cục thật.

**Các lựa chọn lớn**

| Hồi | Lựa chọn | Hệ quả |
| --- | --- | --- |
| 1 | Giải thoát hay hấp thụ hồn thủy quỷ | Đạo Tâm ±10, phần thưởng khác nhau |
| 1–2 | Bảo vệ trứng rồng hay nộp cho Thiên Đạo | Mở Long Mạch hoặc Thiên Mệnh; khóa đạo lộ còn lại |
| 2 | Ủng hộ ai lên làm gia chủ Tạ gia | Bí Kỹ gia truyền khác nhau; Tạ gia thành đồng minh hoặc kẻ thù |
| 2 | Cứu tù nhân hay đuổi theo Tri Phủ | Ai sống sót; mở nhiệm vụ ở Hồi 3 |
| 3 | Tha hay giết Lạc Sương | Điều kiện để cô gia nhập ở Hồi 4 |
| 3 | **Nhận hay từ chối chiêu an** | Rẽ nhánh Hồi 4; nhận thì mất 2–3 huynh đệ và khóa kết cục C |
| 4 | Cứu Lạc Sương khỏi hình phạt (nếu đã tha) | Cô gia nhập, thành huynh đệ thứ 12 |
| 5 | Lựa chọn cuối trước Đạo Tôn | Từ chối chiêu an: phá trận (B) hoặc trả Đạo Tâm (C, khi đủ điều kiện). Nhận chiêu an: kế vị (A) hoặc phản (B). Dị Hóa ≥ 70: thêm lựa chọn xé Thiên Mạc (D) |

## UI / UX

Mọi màn hình dùng được hoàn toàn bằng tay cầm hoặc bàn phím. Khi so đồ, chỉ số tăng hiện màu xanh kèm mũi tên lên, giảm hiện màu đỏ kèm mũi tên xuống, để không chỉ dựa vào màu.

**HUD**

- Trên trái: Khí Huyết, Linh Lực, Thể Lực.
- Dưới trái: hồ lô và món đang chọn của nút Pháp. Dưới phải: Bí Kỹ của vũ khí đang cầm.
- Trên phải: bản đồ nhỏ có chỗ cần tới; dưới đó là Linh Thạch đang mang — số sẽ rơi nếu chết — và nhiệm vụ đang theo dõi.
- Dấu chỉ đường trên đích của nhiệm vụ; đích ở ngoài khung hình thì mũi tên kèm số mét.
- Khi khóa mục tiêu: máu và thanh Thế của địch. Boss: thanh lớn ở đáy màn hình.
- Gợi ý nút hiện trong trận cho người mới, tắt được.

**Màn hình cần làm**

- Tạo nhân vật, tất cả trên một trang: xuất thân, nam hay nữ, màu, tín vật, độ khó, tên. Mọi thứ chọn sẵn, bấm Bắt đầu lúc nào cũng được.
- Tinh Đồ: lên cấp bằng cách thắp sao; xem trước chỉ số thay đổi trước khi xác nhận.
- Menu chính; Cài đặt (đồ họa, âm thanh, phím, độ khó, trợ năng, ngôn ngữ); Lưu / Tải (3 ô lưu, game tự lưu ở Linh Đài và các mốc quan trọng, không có nút lưu tay; độ khó theo từng ô lưu).
- Túi Càn Khôn; Trang bị (hiện yêu cầu và bậc ăn theo thuộc tính); vòng chọn 8 ô của nút Pháp.
- Chế tạo (rèn, đan, phù); Thương Minh (mua bán, Tiền Trang, Đấu Giá Hội); Danh vọng các phe.
- Nhật ký nhiệm vụ (chủ tuyến, đạo lộ); Bản đồ từng Hồi; Bảng Thiên Cương (huynh đệ + Tinh Phách); Vạn Thú Lục; Cổ Vật Các.
- Hội thoại có chân dung nhân vật; thẻ mở đầu mỗi Hồi với tiêu đề chương hồi viết thư pháp.

**Thuật ngữ:** tooltip giải thích từ Hán – Việt (Liên Tú, Thế, Đạo Tâm, Phú Linh…) cho người chơi trẻ và người chơi nước ngoài.

## Kiến trúc kỹ thuật trên Godot 4

Ba quyết định giữ dự án lớn mà vẫn sửa được: dữ liệu tách khỏi code bằng custom Resource, nhân vật ghép từ component, và AnimationPlayer điều khiển mọi đòn đánh.

**Công cụ**

| Việc | Công cụ đề xuất |
| --- | --- |
| Engine | Godot 4 bản stable mới nhất, GDScript có kiểu tĩnh |
| Vẽ pixel, animation | Aseprite (hoặc Pixelorama, miễn phí) |
| Dựng cảnh HD-2D | GridMap + MeshLibrary trong Godot; khối phức tạp dùng Blender hoặc Crocotile 3D |
| Nhập sprite | Xuất sprite sheet + JSON từ Aseprite, nhập bằng addon (ví dụ Aseprite Wizard) |
| Hội thoại | Addon Dialogue Manager: viết thoại như script, có điều kiện và lựa chọn |
| AI boss | Tự viết state machine; boss phức tạp cân nhắc LimboAI (behavior tree) |
| Cân bằng số liệu | Google Sheets → CSV → EditorScript nhập thành file .tres |
| Quản lý mã | Git + Git LFS cho ảnh, âm thanh, file .aseprite; bỏ thư mục .godot/ khỏi repo |
| Quản lý việc | Board Kanban (Trello hoặc GitHub Projects) |

**Cấu trúc thư mục**

```text
res://
├─ autoload/     # GameState, EventBus, SaveManager, AudioManager, QuestManager
├─ data/         # .tres: items/, enemies/, skills/, quests/, factions/, origins/
├─ dialogue/     # file .dialogue theo từng Hồi
├─ actors/       # player/, enemies/, npcs/
├─ components/   # Health, Stamina, Stats, Hitbox, Hurtbox, Poise (Thế), StatusEffect
├─ levels/       # prologue/, ch1_lac_thuy/, …, hub_tu_nghia/
├─ ui/           # hud/, menus/, inventory/, forge/, star_chart/
├─ vfx/  shaders/  audio/  art/
└─ tools/        # EditorScript nhập CSV, console debug
```

**Mẫu thiết kế chính**

- **Data và instance:** `ItemData` là mẫu gốc (tên, loại, yêu cầu thuộc tính, bậc ăn theo). Món đồ trong túi là `ItemInstance` gồm data\_id, phẩm, cấp cường hóa, phú linh, Bí Kỹ — đây là thứ được lưu.
- **Sát thương ăn theo chỉ số:** công vũ khí = công gốc × hệ số phẩm × (1 + 8% mỗi cấp cường hóa) + phần ăn theo từng thuộc tính; phần này đi qua đường cong có mốc giảm hiệu quả ở 20 và 40, tính trong một `StatScaling` duy nhất.
- **Stat modifier:** chỉ số cuối = (gốc + cộng phẳng) × (1 + tổng %). Trang bị, ngọc bội, Thiên Phú, buff đăng ký modifier; có gì thay đổi thì tính lại.
- **Component + state machine:** Player và Enemy là CharacterBody3D ghép component; hành vi theo trạng thái Idle, Move, Attack, Dodge, Hurt, Stagger, Dead.
- **AnimationPlayer làm nhạc trưởng:** mỗi đòn là một animation điều khiển cùng lúc frame sprite, bật tắt hitbox, VFX, âm thanh, khung hủy chiêu và khung Né Chuẩn.
- **InputMap theo hành động:** mọi nút đi qua InputMap của Godot theo tên hành động (attack, dodge, art, cast, flask), nên đổi phím trong game và gợi ý nút trên màn hình dùng chung một nguồn.
- **EventBus:** autoload chỉ chứa signal; QuestManager, danh vọng phe, thành tựu đều lắng nghe ở đây.
- **Lưu game:** JSON có trường `save_version`; lưu thuộc tính, cấp, Linh Thạch đang mang và trong Tiền Trang, túi đồ, nhiệm vụ, danh vọng, cờ thế giới (rương, lối tắt, boss, Tinh Phách), huynh đệ, Đạo Tâm, Dị Hóa và các lựa chọn.

**Kỹ thuật 2.5D cần test sớm**

- Camera3D cố định, nghiêng khoảng 35–45°; thử cả orthographic lẫn perspective FOV hẹp.
- Sprite3D / AnimatedSprite3D: billboard trục Y, texture filter Nearest, alpha cut để sprite đổ bóng và không lỗi thứ tự vẽ.
- Chọn hướng sprite theo vector di chuyển so với hướng camera.
- Renderer Forward+ cho sương mù và glow; có tùy chọn tắt hiệu ứng nặng cho máy yếu.

## Khối lượng nội dung cần làm

Demo chỉ chiếm khoảng 1/5 nội dung bản đầy đủ nhưng phải có đủ mọi hệ thống, vì Demo là nơi kiểm chứng toàn bộ thiết kế.

| Hạng mục | Demo (Mở đầu + Hồi 1) | Bản đầy đủ |
| --- | --- | --- |
| Khu vực (scene) | 6–8 | \~35 + \~8 khu của đạo lộ |
| Linh Đài | 4 | \~20 |
| Xuất thân | 5 (trừ Thợ Săn Yêu) | 6 |
| Loại kẻ địch thường (quái, yêu thú, ma thú) | 6 | \~26 + biến thể đổi màu |
| Thú vương | 2 | 10 (8 con phóng to từ kẻ địch thường) |
| Boss thiết kế riêng | 3: Đao Phủ Thiên Lao, Lạc Sương, Hà Bá | 10 thiết kế cho 15 trận, + 8 boss phụ |
| Thử thách đột phá | 1 | 4 |
| Di tích | 1 (Tàn Kỳ Nguyên) | 5 |
| Bộ chiêu vũ khí | 3: kiếm, đại đao, côn | 5: thêm thương, song đoản |
| Mẫu vũ khí | \~10 | \~45 |
| Bí Kỹ | \~6 | \~25 |
| Phép (6 hệ) | \~8 | \~40 |
| Ngọc bội | \~6 | \~30 |
| Bộ giáp | \~8 | \~25 |
| Cổ vật | \~8 | \~40 |
| Tranh Hồi Ức | \~3 | 15–20 |
| Nhiệm vụ | \~18 | \~110 |
| Huynh đệ | 3 | 12 |
| Tinh Phách | \~20 | 108 |
| Nhạc | 4–5 bài | \~22 bài |
| Chân dung hội thoại | \~9 (có Lão Hòe) | \~31, mỗi người 2–3 biểu cảm |
| Thoại | \~12.000 chữ | \~110.000 chữ |

## Lộ trình sản xuất

Mốc quan trọng nhất là bản Demo sau khoảng 7–8 tháng; bản đầy đủ mất khoảng 23–28 tháng nếu làm 15–20 giờ mỗi tuần — lâu hơn bản đầu khoảng 2 tháng vì thêm hệ build, nhiệm vụ phe phái, Vạn Thú Lục và di tích.

Kế hoạch chi tiết theo từng tuần, tới hết Hồi 2, nằm ở tab Kế hoạch tới hết Hồi 2.

*Diagram: Demo là cổng quan trọng nhất, đến sau khoảng 7–8 tháng (lộ trình · 6 giai đoạn, 6 cổng chuyển)*

Chưa qua cổng thì chưa sang giai đoạn sau; cổng Demo cũng là lúc nên mở trang Steam để gom wishlist.

**12 tuần đầu**

| Tuần | Việc | Xong khi |
| --- | --- | --- |
| 1–2 | Repo và cấu trúc thư mục; camera 3/4; nhân vật tạm đi lại trong cảnh GridMap; thử orthographic và perspective | Đi lại mượt, đã chọn kiểu camera |
| 3–4 | Test art: nhân vật 4 hướng (đứng, chạy), một bộ khối đầm lầy 32 px, ánh sáng, sương, tilt-shift; thử font tiếng Việt | Có một ảnh chụp màn hình "ra chất" game |
| 5–6 | Combo 3 đòn, giữ nút để tụ lực, né có khung bất tử, Thể Lực, hitbox và hurtbox qua AnimationPlayer, hitstop, rung màn hình | Đánh bù nhìn thấy "đã tay" |
| 7–8 | Né Chuẩn và phản kích, thanh Thế của boss, đòn Đoạt Mệnh, tự nhắm mềm; một quái cận chiến và một quái đánh xa | Đánh 2 loại quái thấy có chiến thuật |
| 9–10 | Boss mẫu 2 phase và đấu trường; hồ lô, vòng chọn Pháp; chết, rơi Linh Thạch và hồi sinh ở Linh Đài | Thắng boss sau vài lần chết và thấy công bằng |
| 11–12 | Playtest với 3–5 người; chỉnh cảm giác đánh; quyết giữ hay bỏ từng cơ chế | Có danh sách sửa đổi cho Giai đoạn 2 |

**Phương án cắt giảm** (cắt lần lượt theo thứ tự nếu trễ quá 3 tháng)

1. Giảm đạo lộ từ 9 xuống 6: Đan Đạo, Khí Đạo, Thương Lộ thành nhiệm vụ lặp.
2. Bỏ nhánh Hồi 4: chiêu an chỉ đổi thoại và kết cục.
3. Giảm còn 4 xuất thân và 3 bộ chiêu vũ khí.
4. Giảm còn 8 huynh đệ.
5. Phương án cuối: gộp còn 3 Hồi (Đầm lầy → Thành → Thiên Khuyết).

## Rủi ro & cách giảm thiểu

Ba rủi ro lớn nhất là phạm vi, khối lượng pixel art và cảm giác chiến đấu; cả ba đều được kiểm chứng trước khi làm nội dung hàng loạt.

| Rủi ro | Mức | Cách giảm |
| --- | --- | --- |
| Phạm vi quá lớn cho một người | Cao | Làm Demo trước; có sẵn danh sách cắt giảm; dùng 4 trụ cột để lọc tính năng |
| Animation pixel là nút thắt | Cao | 4 hướng + lật gương; 5 bộ chiêu dùng chung cho nhiều vũ khí; quái tinh anh đổi màu bằng shader; asset mua sẵn để prototype |
| Chiến đấu không "đã tay" | Cao | Làm prototype chiến đấu trước mọi hệ thống; playtest từ tuần 11 |
| Build kiểu Elden Ring khó cân bằng, dễ có lối build phá game | Trung bình | Mốc giảm hiệu quả 20/40, trần thuộc tính theo cảnh giới, playtest riêng các build dồn điểm cực đoan |
| Nhiều phe làm loãng truyện chính | Trung bình | Mỗi Hồi chỉ 1–2 phe nổi bật; đạo lộ đặt trên bản đồ có sẵn |
| Lỗi 2.5D: sprite rung, sai thứ tự vẽ, bóng | Trung bình | Test art và camera ở Giai đoạn 0 |
| Font pixel thiếu dấu tiếng Việt | Trung bình | Kiểm tra ở tuần 3–4; thiếu thì tự vẽ glyph |
| Trùng tên hoặc nội dung có bản quyền | Trung bình | Tự đặt mọi tên riêng; chỉ mượn mô-típ từ tác phẩm cổ |
| Mất động lực giữa chừng | Trung bình | Mốc ngắn 2 tuần; devlog công khai; Demo sớm để có phản hồi |

## Câu hỏi để bạn góp ý

Trả lời các câu dưới đây (comment thẳng vào tài liệu cũng được) là đủ để chỉnh thành bản v0.3.

1. Bạn làm một mình hay có nhóm? Ai vẽ pixel? Mỗi tuần dành được bao nhiêu giờ?
2. "2.5D" bạn hình dung giống game nào nhất: HD-2D (Octopath Traveler), isometric (Võ Lâm Truyền Kỳ) hay màn ngang?
3. 6 xuất thân và 8 thuộc tính có vừa không, hay muốn gọn hơn (ví dụ 6 thuộc tính)?
4. Nhân vật chính là Vô Danh do người chơi tạo như Elden Ring — hay vẫn muốn một nhân vật có tên, tính cách cố định?
5. Có muốn tuyến tình cảm với Lạc Sương rõ ràng không?
6. Độ khó mặc định nên gần Hades (dễ vào) hay gần Elden Ring (khắc nghiệt)?
7. Phần 2 bạn muốn là game mới hay bản mở rộng, giống Shadow of the Erdtree của Elden Ring?
8. Mục tiêu là học và làm portfolio, hay bán thương mại trên Steam?
9. Chọn tên game: Thế Thiên Hành Đạo, Tinh Vẫn, Thiên Cương Lục, Cô Tinh, hay tên khác? **Đã chọn: Thiên Mạc (Heavenveil), 23/12/2026.**

## Nguồn tham khảo

- [Game Accessibility Guidelines — danh sách đầy đủ](https://gameaccessibilityguidelines.com/?p=21)
- [Xbox Accessibility Guideline 107: Input](https://devdocs.xbox.com/gaming/accessibility/xbox-accessibility-guidelines/107)
- [Hades II Beginner's Guide — điều khiển mặc định (Maxroll)](https://maxroll.gg/hades-2/guides/hades-2-beginners-guide)
- [Death's Door — thời gian chơi theo HowLongToBeat (Deku Deals)](https://www.dekudeals.com/items/deaths-door)
- [Blasphemous — thời gian chơi theo HowLongToBeat (Deku Deals)](https://www.dekudeals.com/items/blasphemous)
- [Elden Ring: tuyến chính khoảng 30 giờ theo FromSoftware (TrueAchievements)](https://www.trueachievements.com/n48470/how-long-to-beat-elden-ring)

# Kế hoạch phát triển tới hết Hồi 2

Nov 22, 2026 · @Noxsanl

## Tổng quan

Tới hết Hồi 2 mất khoảng 54 tuần (12,5 tháng) nếu làm 15–20 giờ mỗi tuần, chia 6 chặng; Demo phát hành ở tuần 36. Nếu bắt đầu thứ Hai 30/11/2026, Demo ra khoảng đầu tháng 8/2027 và Hồi 2 xong khoảng giữa tháng 12/2027.

*Chart: Hết Hồi 2 ở tuần 54; Demo phát hành ở tuần 36 (lịch dự kiến · 6 chặng theo tuần, tới hết Hồi 2)*

Mỗi chặng kết thúc bằng một cổng ra: chưa đạt cổng thì chưa sang chặng sau, mà dùng bảng cắt giảm ở cuối tab. Lịch lấy mức dài nhất của mỗi giai đoạn trong tài liệu thiết kế để có sẵn dư địa.

## Nhịp làm việc

Làm theo sprint 2 tuần; sprint nào cũng kết thúc bằng một bản build chạy được và vài dòng ghi chú về điều học được.

**Một tuần mẫu (15–20 giờ)**

| Buổi | Thời lượng | Việc |
| --- | --- | --- |
| 3 tối trong tuần | 2,5–3 giờ mỗi tối | Code hoặc art theo kế hoạch sprint |
| Thứ Bảy | 5–8 giờ | Khối việc lớn: dựng cảnh, vẽ animation, làm boss |
| Chủ Nhật | 2–3 giờ | Chơi thử bản build, ghi lỗi, cập nhật board; viết devlog 2 tuần một lần |

**Công cụ quản lý**

- Board Kanban (Trello hoặc GitHub Projects): Backlog → Sprint này → Đang làm → Chờ test → Xong. Mỗi thẻ ghi rõ "xong khi".
- Git + Git LFS; nhánh `main` luôn chạy được, mỗi tính năng một nhánh ngắn.
- Bảng tính cân bằng (Google Sheets) là nguồn duy nhất cho số liệu; EditorScript nhập CSV vào Godot.
- Build tự động bằng GitHub Actions với export template của Godot — tùy chọn, nên có từ Giai đoạn 2.

**Thế nào là "xong"** — một việc chỉ tính là xong khi:

1. Chạy được trong bản build đã xuất, không chỉ trong editor.
2. Không làm hỏng save cũ, hoặc đã tăng `save_version` và viết phần chuyển đổi.
3. Điều khiển được bằng cả tay cầm lẫn bàn phím.
4. Đã chơi thử ít nhất một lần, đi từ Linh Đài gần nhất.

## Giai đoạn 0 · Tiền kỳ — tuần 1–4

30/11 – 27/12/2026. Mục tiêu: chốt cách làm 2.5D, phong cách art và camera bằng một cảnh test, trước khi viết bất kỳ hệ thống nào.

| Sprint | Code | Art & âm thanh | Thiết kế |
| --- | --- | --- | --- |
| Tuần 1–2 | Tạo repo, Git LFS, cấu trúc thư mục; Godot 4 Forward+; InputMap theo hành động (attack, dodge, art, cast, flask, interact); camera rig thử orthographic và perspective; nhân vật tạm đi lại trong cảnh GridMap | 2–3 bảng màu thử; nhân vật 64×64 tư thế đứng 3 hướng; 8–12 khối đầm lầy 32 px | Board Kanban; bảng tính cân bằng dạng khung (8 thuộc tính, giá lên cấp, Linh Thạch theo Hồi); tài liệu phong cách 1 trang |
| Tuần 3–4 | Ánh sáng, sương, tilt-shift, bóng của sprite (alpha cut); đo FPS trên máy mục tiêu; thử font pixel tiếng Việt trong UI | Nhân vật chạy 3 hướng; một góc đầm hoàn chỉnh để chụp ảnh "ra chất"; moodboard nhạc (cổ tranh, sáo trúc, nhị) | Chốt camera và thông số pixel; ghi các quyết định vào tài liệu thiết kế |

**Cổng ra — tuần 4**

1. Có một ảnh chụp màn hình đủ đẹp để đăng devlog đầu tiên.
2. Đã chốt orthographic hay perspective, góc nghiêng và mật độ pixel.
3. Font hiển thị đủ dấu tiếng Việt.
4. Cảnh test giữ 60 FPS trên laptop mục tiêu.

## Giai đoạn 1 · Prototype chiến đấu — tuần 5–12

28/12/2026 – 21/02/2027. Mục tiêu: một đấu trường 10 phút đánh thấy "đã tay", đủ 5 nút, 2 loại quái và 1 boss mẫu — chưa cần đồ họa đẹp.

| Sprint | Code | Art & âm thanh | Thiết kế |
| --- | --- | --- | --- |
| Tuần 5–6 | State machine của nhân vật (Idle, Move, Attack, Dodge, Hurt, Dead); combo 3 đòn do AnimationPlayer điều khiển frame sprite, hitbox, âm thanh; giữ nút để tụ lực; né có khung bất tử; Thể Lực chỉ cho né và tụ lực; hitstop, rung màn hình, chớp trắng | Animation tạm cho kiếm: đứng, chạy, 3 đòn, tụ lực, né, trúng đòn | Bảng thông số đòn: sát thương, khung bất tử, thời gian hồi |
| Tuần 7–8 | Né Chuẩn (chậm thời gian 0,5 giây, phản kích); thanh Thế và Đoạt Mệnh; tự nhắm mềm, khóa mục tiêu tùy chọn; quái cận chiến (Thủy tặc) và quái đánh xa (lính Chấp Pháp) bằng máy trạng thái; hệ báo đòn (tư thế, chớp sáng, chớp đỏ) | Sprite tạm 2 quái; VFX báo đòn | Quy ước báo đòn và màu; độ dài cửa sổ Né Chuẩn |
| Tuần 9–10 | Boss mẫu Hà Bá dạng khối xám, 2 phase, nước dâng; chọn chiêu theo khoảng cách và trọng số; hồ lô 3 lượt; Linh Đài thử (nghỉ, hồi sinh quái); chết rơi Linh Thạch, quay lại nhặt; Bí Kỹ Nhất Thiểm và phép Hỏa Phù dùng Linh Lực | Sprite tạm boss; tiếng đòn trúng theo vật liệu | Bảng chiêu boss; "khoảng thở" giữa các chuỗi đòn |
| Tuần 11–12 | Chỉnh cảm giác đánh theo kết quả playtest; trợ năng cơ bản (đổi phím, giữ → nhấn); sửa lỗi | — | Playtest 3–5 người, quay video, phiếu hỏi; danh sách giữ / sửa / bỏ; devlog #1 |

**Cổng ra — tuần 12**

1. Ít nhất 3/5 người chơi thử muốn đánh tiếp sau 10 phút.
2. Thắng boss mẫu sau 3–6 lần thử ở mức Tu Sĩ.
3. Không ai phải hỏi "nút nào làm gì" quá một lần.
4. Giữ 60 FPS khi đánh đông quái.

## Giai đoạn 2 · Hệ thống lõi — tuần 13–24

22/02 – 16/05/2027. Mục tiêu: mọi hệ thống trong tài liệu thiết kế chạy được với dữ liệu tạm, trên một bản đồ thử nhỏ. Art gần như tạm dừng, trừ UI cơ bản.

| Sprint | Code | Art & UI | Thiết kế & dữ liệu |
| --- | --- | --- | --- |
| Tuần 13–14 | Custom Resource: ItemData, WeaponData, EnemyData, SkillData, QuestData, FactionData, OriginData; EditorScript nhập CSV; StatsComponent 8 thuộc tính + modifier; StatScaling (bậc E–S, mốc giảm hiệu quả 20/40) | Khung UI giấy cuộn: hộp thoại, tooltip | Bảng tính: chỉ số 6 xuất thân, vũ khí mẫu, đường cong ăn theo thuộc tính |
| Tuần 15–16 | Tạo nhân vật (xuất thân, tín vật, đổi bảng màu, tên); lên cấp ở Linh Đài theo giá C(L); khung cảnh giới (Điểm Tinh → Liên Tú, chọn 1 trong 3 Thiên Phú, Tâm Khiếu, trần thuộc tính) | Màn tạo nhân vật; Tinh Đồ bản đơn giản | Thiên Phú đợt 1; Linh Thạch rơi theo bậc kẻ địch |
| Tuần 17–18 | Túi Càn Khôn; ô trang bị (2 vũ khí, pháp khí, 4 giáp, ngọc bội, hồ lô); tải trọng và 3 kiểu né; yêu cầu thuộc tính của vũ khí; lắp Bí Kỹ, đổi Phú Linh; vòng chọn 8 ô của nút Pháp (chậm thời gian, có chế độ nhấn) | Màn túi đồ, trang bị, vòng chọn | Dữ liệu thử: 10 vũ khí, 6 Bí Kỹ, 8 phép, 6 ngọc bội |
| Tuần 19–20 | Lò Rèn (cường hóa, thăng phẩm giữ cấp, nâng bậc ăn theo); Đan Phòng (đan, dược dẫn cho hồ lô); cửa hàng mua bán; bảng rơi đồ theo bậc kẻ địch; Vạn Thú Lục đếm số con đã hạ | Màn rèn, luyện đan, cửa hàng | Nguyên liệu theo phẩm; công thức đan đợt 1 |
| Tuần 21–22 | Nhiệm vụ (QuestData, mục tiêu, EventBus, nhật ký); hội thoại bằng Dialogue Manager, lựa chọn đổi Đạo Tâm; cờ thế giới; danh vọng phe 0–4; truyền tống giữa các Linh Đài | Màn nhật ký; hộp thoại có chân dung tạm | 3 nhiệm vụ mẫu: chủ tuyến, phụ tuyến, huynh đệ |
| Tuần 23–24 | Lưu / tải JSON (`save_version`, 3 ô, tự lưu ở Linh Đài); Cài đặt (âm thanh, đồ họa, đổi phím, độ khó, tốc độ game, tắt rung); menu chính, tạm dừng; GitHub Actions xuất build | Menu chính và cài đặt | Bản đồ thử dùng đủ mọi hệ thống; 2 ngày săn lỗi; devlog #2 |

**Cổng ra — tuần 24**

1. Người mới đi trọn một vòng mà không cần hướng dẫn: tạo nhân vật → đánh → lên cấp → rèn đồ → nhận nhiệm vụ → lưu, thoát, tải lại.
2. Tải lại giữ đúng chỉ số, túi đồ, nhiệm vụ, cờ thế giới và Linh Thạch đang rơi.
3. Đổi một con số trong bảng tính rồi nhập lại thì game nhận ngay, không phải sửa code.
4. Không còn lỗi treo game hoặc mất save.

## Giai đoạn 3 · Demo: Mở đầu + Hồi 1 — tuần 25–36

17/05 – 08/08/2027. Mục tiêu: 1,5–2 giờ chơi từ Trảm Tiên Đài tới hết Thiên Kiếp I, đồ họa gần bản cuối, phát hành trên itch.io và mở trang Steam.

| Sprint | Code | Art & âm thanh | Nội dung |
| --- | --- | --- | --- |
| Tuần 25–26 | Hệ thống cảnh mở đầu (tranh pixel + lời kể); đánh bóng màn tạo nhân vật; hiệu ứng trạng thái (độc, hàn băng, chảy máu) | Bộ chiêu kiếm bản cuối, 3 hướng | Dựng khối Trảm Tiên Đài, bãi tha ma, 2 khu đầm đầu; đặt Linh Đài; đi thử bằng khối xám để đo thời gian |
| Tuần 27–28 | AI 6 kẻ địch Hồi 1 (Thủy tặc, lính Chấp Pháp, Lau Lang, Độc Thiềm, Thủy Mãng, Thủy Quỷ) + biến thể tinh anh | Sprite 6 kẻ địch; shader đổi màu tinh anh; bộ khối đầm bản cuối | Dựng khối các khu đầm còn lại, Tụ Nghĩa Trại, Tàn Kỳ Nguyên; lối tắt về Linh Đài |
| Tuần 29–30 | Boss Đao Phủ Thiên Lao; Lạc Sương lần 1 (sống sót 60 giây); thử thách Thiên Kiếp I và đột phá Liên Tú | Bộ chiêu đại đao và côn (cho Võ Phu, Tăng Nhân, Vô Căn); animation niệm phép cho Đạo Sĩ | Chủ tuyến Hồi 1 (5–7 bước); chiêu mộ Thiết Tý, Bách Thảo Ông, Phi Ngư; bản nháp thoại |
| Tuần 31–32 | Boss Hà Bá bản cuối; 2 thú vương; Tàn Kỳ Nguyên: chiến hồn ban đêm, cắm cờ gọi chiến hồn, boss phụ Tàn Kỳ Tướng Quân; Lão Hòe giám định cổ vật | Sprite Hà Bá và Lão Hòe; 3 tranh Hồi Ức; đấu trường | "Tiếng sáo trong lau"; bước đầu đạo lộ Long Mạch và Bách Gia; đặt \~20 Tinh Phách và \~8 cổ vật |
| Tuần 33–34 | Hướng dẫn trong trận; soát trợ năng; tối ưu hiệu năng | UI bản cuối; \~9 chân dung; VFX; đưa 4–5 bài nhạc và SFX vào game | Cân bằng: cấp \~20 khi hết Hồi 1; soát chính tả và văn phong |
| Tuần 35–36 | Sửa lỗi; xuất build Windows, Linux, macOS | Ảnh bìa Steam, 5 ảnh chụp, trailer 60–90 giây | Playtest 8–10 người ngoài; trang itch.io và Steam; phát hành Demo cuối tuần 36; devlog ra mắt |

**Cổng ra — tuần 36**

1. Chơi liền mạch 1,5–2 giờ, không lỗi treo trên cả 3 hệ điều hành.
2. Ít nhất 7/10 người chơi thử đi hết Hồi 1.
3. Có đủ 5 xuất thân (trừ Thợ Săn Yêu), 3 huynh đệ, Tàn Kỳ Nguyên và Lão Hòe.
4. Trang Steam đã mở và nhận wishlist.

## Chặng đệm · Phản hồi Demo — tuần 37–38

09/08 – 22/08/2027. Hai tuần để nghe người chơi và lấy lại sức — không thêm tính năng mới.

- Gom phản hồi từ itch.io, trang Steam và Discord; xem video người khác chơi nếu có.
- Xếp lỗi và góp ý theo 3 mức: phải sửa, nên sửa, để sau.
- Phát bản vá 1 cho Demo.
- Chỉnh phạm vi Hồi 2 theo phản hồi, ví dụ boss nào bị chê khó, hệ thống nào bị bỏ qua.
- Nghỉ hẳn ít nhất 3–4 ngày, vì chặng sau dài nhất.

## Giai đoạn 4a · Hồi 2: Thương Lan Thành — tuần 39–54

23/08 – 12/12/2027. Mục tiêu: Thương Lan Thành chơi được trọn vẹn, cùng Trầm Thành, các đạo lộ mở ở Hồi 2 và Thiên Kiếp II. Hồi 2 nhiều nội dung phụ nhất nên được 16 tuần thay vì 12.

| Sprint | Code | Art & âm thanh | Nội dung |
| --- | --- | --- | --- |
| Tuần 39–40 | Tiền Trang (gửi, rút, phí 5%); NPC đứng tại chỗ có hội thoại và animation chờ; điểm Câu Trảo | Bộ khối thành, bản đầu | Dựng khối các quận: chợ đen, phủ Tạ gia, ngục tối, pháp trường, trụ sở Thương Minh; lối xuống Trầm Thành; 4–5 Linh Đài |
| Tuần 41–42 | AI 5 kẻ địch Hồi 2 (Gia binh Tạ gia, sát thủ hắc thị, Ngục Khuyển, Huyết Bức, Hành Thi) + tinh anh | Sprite 5 kẻ địch; bộ khối thành bản cuối | Chủ tuyến bước 1–3: tin báo về bộ đầu, thâm nhập thành, chợ đen |
| Tuần 43–44 | Đấu Giá Hội (đấu giá với AI thế gia); Bảng Truy Nã sinh từ bảng mẫu; mẫu nhiệm vụ Thương Lộ; màn danh vọng phe | Chân dung NPC mới; quầy Thương Minh | Chiêu mộ Thần Toán, Quỷ Thủ, Thiết Bổ Đầu |
| Tuần 45–46 | Mid-boss Ngục Chủ Thiết Diện; Lạc Sương lần 2 (dùng lại bộ chiêu, thêm đòn mới); phú linh bằng Hồn Thạch | Sprite Ngục Chủ; chiêu mới của Lạc Sương | Mở đầu 4 đạo lộ: Gia Truyền, Thiên Mệnh, Ma Công, Thương Lộ; khóa chéo Long Mạch – Thiên Mệnh |
| Tuần 47–48 | Trầm Thành: phố đóng băng, dân hóa đá, câu đố đèn đường và cống ngầm; boss phụ Cổ Thành Chủ; 2 thú vương (Huyết Bức Mẫu, Ngục Khuyển Song Đầu) | Bộ khối thành cổ; sprite Cổ Thành Chủ | Tàng Thư Lâu và chiếu chiêu an; cổ vật Hồi 2 |
| Tuần 49–50 | Cảnh cướp pháp trường (đánh theo đợt, sự kiện kịch bản); boss Tri Phủ Huyết Nguyệt 2 phase; Thiên Kiếp II → Ngưng Hà (Thiên Phú, +1 Tâm Khiếu, +1 ô ngọc bội, trần 50) | Pháp trường; sprite Tri Phủ; ánh sáng huyết nguyệt | Thoại các cảnh cao trào |
| Tuần 51–52 | Lão Hòe mức 2; các mục Vạn Thú Lục của Hồi 2 | 3–4 tranh Hồi Ức; 4 bài nhạc (thành ngày, thành đêm, Trầm Thành, boss); SFX | 3–5 nhiệm vụ phụ; \~20 Tinh Phách; cân bằng: cấp \~32 khi hết Hồi 2 |
| Tuần 53–54 | Sửa lỗi; tối ưu khu đông NPC; chuyển đổi save từ bản Demo | — | Chơi trọn Mở đầu → hết Hồi 2; playtest 5–8 người; devlog; quyết định khởi động Hồi 3 |

**Cổng ra — tuần 54**

1. Chơi liền mạch từ Mở đầu tới hết Hồi 2: khoảng 3,5 giờ chính tuyến, khoảng 6 giờ nếu làm hết nội dung ngoài.
2. Cả 4 đạo lộ mở ở Hồi 2 đi được ít nhất bước đầu; khóa chéo Long Mạch – Thiên Mệnh hoạt động đúng.
3. Save từ bản Demo chuyển sang được.
4. Giữ 60 FPS ở khu đông NPC nhất.

## Khi bị trễ: thứ tự cắt giảm

Tới một cổng mà trễ quá 2 tuần thì cắt theo thứ tự dưới đây, thay vì kéo dài cả kế hoạch. Phần bị cắt chuyển sang backlog, không mất hẳn.

| Giai đoạn | Cắt trước | Cắt sau |
| --- | --- | --- |
| GĐ1 · Prototype chiến đấu | Khóa mục tiêu tùy chọn; quái đánh xa | Né Chuẩn (giữ né thường) |
| GĐ2 · Hệ thống lõi | Danh vọng phe và dược dẫn hồ lô (dời sang GĐ4a) | Phú Linh (giữ Bí Kỹ) |
| GĐ3 · Demo | Bản macOS; thú vương thứ hai; 2 tranh Hồi Ức | Xuất thân Tăng Nhân và Vô Căn (còn 3 xuất thân, 2 bộ chiêu) |
| GĐ4a · Hồi 2 | Thương Lộ thành nhiệm vụ lặp; Đấu Giá Hội | Trầm Thành thu nhỏ còn 1 khu và boss phụ |

## Việc cần chuẩn bị trước

Những việc phải chờ người khác hoặc chờ duyệt nên bắt đầu sớm, để không chặn lịch.

| Việc | Bắt đầu | Cần có trước | Ghi chú |
| --- | --- | --- | --- |
| Aseprite (hoặc Pixelorama), tay cầm để test | Tuần 1 | Tuần 1 |  |
| Font pixel đủ dấu tiếng Việt (mua hoặc tự vẽ glyph thiếu) | Tuần 3 | Tuần 4 | Thiếu thì chặn mọi việc UI |
| Asset tạm cho prototype (quái, VFX) | Tuần 5 | Tuần 5 | Chọn gói có giấy phép thương mại |
| Tài khoản Steamworks và phí đăng game | Tuần 26 | Tuần 33 | Steam cần thời gian xác minh và duyệt trang trước khi mở |
| Nhạc Demo 4–5 bài (thuê hoặc mua giấy phép) | Tuần 27 | Tuần 33 | Gửi moodboard từ Giai đoạn 0 |
| \~9 chân dung hội thoại (nếu thuê vẽ) | Tuần 27 | Tuần 33 |  |
| Trailer Demo | Tuần 33 | Tuần 35 | Tự dựng từ cảnh quay trong game |
| 4 bài nhạc Hồi 2 | Tuần 45 | Tuần 51 |  |
