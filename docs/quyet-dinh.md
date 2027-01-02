# Sổ quyết định

> **Mục đích:** ghi một chỗ mọi quyết định kỹ thuật và thiết kế đã chốt hoặc đang đề xuất, kèm lý do; danh sách câu hỏi cần chốt và hạn chốt.
> **Dùng khi:** trước khi đổi một cách làm đã có; khi đặc tả có chỗ ghi "(đề xuất)"; đầu mỗi sprint, xem câu hỏi nào sắp tới hạn.
> **Cập nhật:** 02/01/2027

**Trạng thái**

- **Theo thiết kế:** có sẵn trong [thiet-ke.md](thiet-ke.md) hoặc [sprint-gd0-gd2.md](sprint-gd0-gd2.md).
- **Đề xuất (ngày):** viết thêm khi soạn bộ tài liệu này; chờ bạn duyệt. Không phản đối thì coi như chốt ở review cuối S1 (27/12/2026).
- **Đã chốt (ngày)** hoặc **Bỏ (ngày):** sửa trạng thái và ghi ngày khi quyết.

## 1. Quyết định

| ID | Quyết định | Lý do | Trạng thái | Chi tiết |
|---|---|---|---|---|
| QĐ-001 | Godot 4 bản Standard, GDScript có kiểu tĩnh; không dùng bản .NET | Một người làm, GDScript nhanh nhất để thử; kiểu tĩnh bắt lỗi sớm và chạy nhanh hơn | Theo thiết kế | [SETUP.md](SETUP.md), mục 5 |
| QĐ-002 | Cả dự án và CI dùng **một** phiên bản Godot; chỉ nâng cấp giữa hai giai đoạn, trên nhánh riêng | Mở dự án bằng bản khác sẽ chuyển đổi file, khó quay lại | Đề xuất (16/12/2026) | [SETUP.md](SETUP.md), mục 5 |
| QĐ-003 | Git + Git LFS; repo GitHub để private; commit `*.import`, `*.uid`, `export_presets.cfg`, `addons/` | Godot cần các file này để nhập asset đúng và để CI xuất build | Theo thiết kế (Git, LFS); đề xuất (private, danh sách commit) | [SETUP.md](SETUP.md), mục 10.3; [quy-uoc.md](quy-uoc.md), mục 4 |
| QĐ-004 | Forward+; khối bằng GridMap, nhân vật bằng `AnimatedSprite3D` billboard trục Y, alpha cut, filter Nearest, 32 px = 1 m | Cách làm HD-2D của tài liệu thiết kế | Theo thiết kế; phần nhân vật sprite và mật độ 32 px = 1 m thay bằng QĐ-019 (24/12/2026) | [phong-cach-art.md](phong-cach-art.md) |
| QĐ-005 | Tài liệu nằm trong `docs/` có `.gdignore`; tên file không dấu | Godot không nhập tài liệu, không đưa vào bản build; đường dẫn không dấu tránh lỗi công cụ | Đề xuất (16/12/2026) | [README.md](README.md) |
| QĐ-006 | Cơ chế chung đặt tên tiếng Anh; khái niệm riêng của thế giới game dùng tiếng Việt không dấu | Code dễ đọc mà không mất chất riêng | Đề xuất (17/12/2026) | [thuat-ngu.md](thuat-ngu.md), mục 1 |
| QĐ-007 | Dữ liệu (nguồn: xem QĐ-038): Google Sheets → CSV trong `data/csv/` (có `.gdignore`) → EditorScript nhập → `.tres` và `data/index.tres` | Tài liệu thiết kế chọn bảng tính → CSV → Resource; `.gdignore` để Godot không nhập CSV thành bản dịch; index cần vì bản build đổi tên `.tres` | Theo thiết kế; đề xuất phần chi tiết | [du-lieu.md](du-lieu.md), mục 1; [kien-truc.md](kien-truc.md), mục 10 |
| QĐ-008 | Autoload `TimeScale` là nơi duy nhất đổi `Engine.time_scale`; thay cho `hit_stop.gd` trong ghi chú S3 | Hitstop, Né Chuẩn và vòng chọn chồng nhau sẽ xóa hiệu ứng của nhau | Đề xuất (17/12/2026) | [kien-truc.md](kien-truc.md), mục 9 |
| QĐ-009 | Thời gian gameplay đo bằng thời gian game; thông số đòn tính bằng khung 60 FPS (cột `_f`); AnimationPlayer chỉ khóa `frame`, 3 hướng cùng số frame | Hitstop không "ăn" mất bộ đệm phím, khung bất tử; một AnimationPlayer dùng cho cả 3 hướng | Đề xuất (17/12/2026); phần khóa `frame` cho 3 hướng hết dùng từ QĐ-019, animation đòn làm theo QĐ-026 | [kien-truc.md](kien-truc.md), mục 8–9; [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 4 |
| QĐ-010 | Thư mục dữ liệu người dùng riêng: Use Custom User Dir, tên `Heavenveil` (Windows: `%APPDATA%\Heavenveil\`) | Đường dẫn ngắn, không dấu. Đổi từ `TheThienHanhDao` khi chốt tên game (QĐ-015), lúc chưa có save của người chơi; từ đây không đổi nữa, kể cả khi đổi tên hiển thị | Đề xuất (17/12/2026); đổi tên thư mục 23/12/2026 | [SETUP.md](SETUP.md), mục 10.5 |
| QĐ-011 | Save JSON có `save_version`; ghi qua file tạm rồi đổi tên, giữ `.bak`; hàm chuyển đổi phiên bản không bao giờ xóa | Thiết kế yêu cầu `save_version`; ghi an toàn để mất điện không hỏng save | Theo thiết kế; đề xuất phần chi tiết | [dac-ta/luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 4–6 |
| QĐ-012 | File thoại đổi trạng thái qua hàm của `GameState` (`do GameState.change_dao_tam(10)`), không gán thẳng biến | Hàm tự kẹp giới hạn và phát signal cho nhiệm vụ, HUD; thay cho ví dụ `dao_tam += 10` trong ghi chú S11 | Đề xuất (17/12/2026) | [dac-ta/nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 6 |
| QĐ-013 | Phím debug F1–F12 và console chỉ có trong bản debug; F8 báo lỗi có trong mọi bản tới hết Demo | Người chơi thử tự báo lỗi được (S6-01) | Đề xuất (17/12/2026) | [kiem-thu.md](kiem-thu.md), mục 4 |
| QĐ-014 | Phiên bản dạng `0.<giai đoạn>.<n>`, mỗi bản một tag `v…` | Nhìn số là biết bản thuộc giai đoạn nào | Đề xuất (17/12/2026) | [kiem-thu.md](kiem-thu.md), mục 9 |
| QĐ-015 | Tên game: **Thiên Mạc** (天幕, "màn trời"), tên tiếng Anh **Heavenveil**. Mã không dấu `Heavenveil` dùng cho thư mục dữ liệu người dùng, tên file build, repo và thư mục dự án; thay tên tạm Thế Thiên Hành Đạo / `TheThienHanhDao` | Bạn chốt. Tên khớp với Thiên Mạc, màn trời bọc Huyền Châu trong cốt truyện ([thiet-ke.md](thiet-ke.md), mục "Thế giới & cốt truyện") | Đã chốt (23/12/2026) | CQ-06; [SETUP.md](SETUP.md), mục 10.5 |
| QĐ-016 | Bật Physics Interpolation (Project Settings → Physics → Common); mọi thứ di chuyển trong `_physics_process`, kể cả camera | Vật lý chạy 60 nhịp mỗi giây, còn màn hình máy làm game quét 144 Hz: không nội suy thì hình giật không đều, dễ nhầm với lỗi sprite rung khi so hai kiểu camera (CQ-02) | Đề xuất (24/12/2026) | [quy-uoc.md](quy-uoc.md), mục 2; [SETUP.md](SETUP.md), mục 10.5 |
| QĐ-017 | Không dùng board Kanban, bỏ việc S1-10. Trạng thái việc, giờ làm và lỗi ghi trong nhật ký sprint (`docs/nhat-ky/sprint-SNN.md`) | Bạn chốt. Nhật ký sprint đã có trạng thái và giờ của từng việc | Đã chốt (24/12/2026) | CQ-05; [quy-uoc.md](quy-uoc.md), mục 5; [kiem-thu.md](kiem-thu.md), mục 8 |
| QĐ-018 | Khung bảng cân bằng của S1-11 viết bằng markdown ([can-bang.md](can-bang.md)); Google Sheets lập khi bắt đầu nhập CSV (S7, QĐ-007) | Bạn chốt. Trước S7 chưa nhập dữ liệu từ bảng tính, nên chỉ cần bảng để tra | Đã chốt (24/12/2026) | [can-bang.md](can-bang.md); [du-lieu.md](du-lieu.md), mục 1 |
| QĐ-019 | Nhân vật, NPC, kẻ địch là mô hình 3D tô toon (3 bậc sáng, viền sáng ở mép), xoay mượt theo hướng, dáng đứng và chạy dựng bằng code; thay phần sprite của QĐ-004. Khối vẫn là GridMap dán texture pixel. Cảnh 3D dựng ở ảnh cao 540 px rồi phóng lên (`PixelView`), có viền 1 px, dither, vignette, hạt nhiễu; 48 px = 1 m | Bạn chọn sau khi xem game tham khảo: sprite to, thô, khó có hồn; mô hình 3D có dáng chạy, quán tính tóc áo, xoay đủ 360° mà không phải vẽ từng hướng, và đổ bóng thật | Đã chốt (24/12/2026) hướng đi; con số 540 px và 48 px = 1 m chốt cùng QĐ-021 (25/12/2026) | Mục con dưới bảng; [phong-cach-art.md](phong-cach-art.md), mục 1, 3–6 |
| QĐ-020 | Bảng màu A · Rêu nắng, 48 màu, là bảng dùng chung (`art/palette/main.gpl`). Hai bảng thử còn lại giữ cạnh đó để đổi: B · Sương xám, C · Lau chín | Hợp với trời sáng bạn đã chọn ở QĐ-019: cỏ xanh ấm, nước mát, áo trắng ngà và đèn lồng nổi hẳn lên. B gần tông "rêu – sương xám" của Hồi 1 trong thiết kế nhất nhưng cảnh nắng trông xỉn; C đẹp nhưng đọc ra mùa khác | Đã chốt (25/12/2026) | Ảnh so sánh: [phong-cach-art.md](phong-cach-art.md), mục 2 |
| QĐ-021 | Camera orthographic, khung nhìn cao 11,25 m, nghiêng 40°, xoay ngang 45°; dựng hình cao 540 px, 48 px = 1 m. Trả lời CQ-02 và chốt con số của QĐ-019 | `PixelView` chỉ khóa được pixel vào lưới khi orthographic, nên cảnh ít lấm tấm khi camera chạy; vật xa gần to như nhau, dễ ước lượng tầm đánh. Xoay 45° thấy hai mặt bên của khối nên đọc được độ cao | Đã chốt (25/12/2026) | Mục con dưới bảng; [phong-cach-art.md](phong-cach-art.md), mục 1 |
| QĐ-022 | Font Galmuri11 cho mọi chữ trong game, cỡ 24, 36, 48 px. Trả lời CQ-03 | Đủ glyph tiếng Việt kể cả chữ hoa hai dấu, nét rõ ở cỡ nhỏ, giấy phép SIL OFL 1.1 cho phép bán kèm game. Tiêu đề thư pháp Hán – Việt của thiết kế để tới lúc làm UI thật | Đã chốt (25/12/2026) | [phong-cach-art.md](phong-cach-art.md), mục 7; [CREDITS.md](../CREDITS.md) |
| QĐ-023 | Ảnh khối và mesh của đầm vẽ bằng script trong `tools/art/`, lấy màu từ `main.gpl` | Đổi bảng màu là cả bộ đổi theo trong khoảng một phút, nên mới so được ba bảng màu trên cùng một cảnh; ảnh ra giống hệt nhau mỗi lần dựng. Vẫn vẽ tay đè lên từng ảnh được | Đã chốt (25/12/2026) | [phong-cach-art.md](phong-cach-art.md), mục 5 |
| QĐ-024 | Hai mức đồ họa Thấp, Chuẩn. Mục tiêu: Chuẩn 60 FPS trên GTX 1650; Thấp trung bình từ 45 FPS và 1% khung chậm nhất từ 30 FPS trên GPU tích hợp, đều ở 1080p | Đo ở `test_marsh` ngày 25/12: Chuẩn khoảng 140 FPS trên GTX 1650, Thấp 52 FPS (1% chậm nhất 39) trên AMD Radeon. Còn chỗ dự trữ cho quái và hiệu ứng ở S3–S6 | Đã chốt (25/12/2026) | [kien-truc.md](kien-truc.md), mục 16; [nhat-ky/sprint-S02.md](nhat-ky/sprint-S02.md), mục 4 |
| QĐ-025 | Nghỉ Tết 2027 từ 01/02 tới 14/02; S4 kéo tới 21/02; S5–S12 lùi 1 tuần. M1: 21/03/2027, M2: 13/06/2027. Trả lời CQ-01, phương án A | Mùng 1 Tết là thứ Bảy 06/02/2027, nên đợt nghỉ cũ (01–07/02) hết đúng mùng 2. Nghỉ trọn Tết, không phải đuổi giờ | Đã chốt (25/12/2026) | Mục 3; ngày mới trong [sprint-gd0-gd2.md](sprint-gd0-gd2.md) và [playtest.md](playtest.md), mục 1 |
| QĐ-026 | Animation đòn đánh làm bằng AnimationPlayer khóa góc các khớp của `HumanModel` ngay trong Godot. Trả lời CQ-09, phương án (a) | Mô hình có sẵn khớp đặt tên (`%ShoulderR`, `%ElbowR`…); tư thế, hitbox, âm thanh, cửa sổ combo nằm chung một dòng thời gian, sửa được ngay trong editor. Cần dáng mềm hơn thì chuyển sang Blender sau | Đã chốt (25/12/2026) | [kien-truc.md](kien-truc.md), mục 8; [phong-cach-art.md](phong-cach-art.md), mục 4 |
| QĐ-027 | Né khi không bấm hướng: lùi ra sau, quãng ngắn hơn 30%. Đánh bằng chuột: đòn theo con trỏ, chiếu ở ngang thân người (lúc chốt ghi "xuống mặt đất", sửa khi làm S3 vì chỉ vào thân địch thì tia chiếu chạm đất ở phía sau địch); đánh bằng tay cầm: theo hướng cần | Lùi ra sau hợp với bản năng tránh đòn trước mặt, quãng ngắn để né có hướng vẫn lợi hơn. Người dùng chuột ngắm được mà không phải quay người bằng phím chạy | Đã chốt (25/12/2026) | [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 2, 11 |
| QĐ-028 | Né Chuẩn vừa kích hoạt thì người chơi bất tử ngay và được Đánh ngay, không phải chờ mốc 0,40 giây của cú né. Nhát vừa né chuẩn không trúng lại được. Phản kích tự quay về kẻ vừa ra đòn nếu nó trong 4 m | Thời gian chậm chỉ dài 0,5 giây thực, tức 0,15 giây thời gian game; chờ tới 0,40 giây mới được Đánh thì Phản kích luôn ra sau khi hết chậm, phần thưởng mất cảm giác | Đã chốt (25/12/2026) | [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 5, 6 |
| QĐ-029 | Quái thường không bị khựng từ lúc chớp báo đòn tới hết khung hiệu lực (đặc tả cũ: chỉ trong khung hiệu lực). Trúng đòn lúc khác vẫn khựng, kể cả đang lấy đà trước chớp và đang hồi | Các nhát của người chơi cách nhau 13, 17 và nhiều nhất 38 khung; quái cần 18 khung khựng + 30 khung báo đòn = 48 khung, nên theo đặc tả cũ thì một quái bị đánh liên tục không bao giờ ra được đòn. Theo cách mới, chớp hiện ở khung 33, đòn tới ở khung 48; người chơi thấy chớp vẫn kịp hủy đòn để né | Đã chốt (25/12/2026) | [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 8; [dac-ta/ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 2 |
| QĐ-030 | Thủy tặc tinh anh ở S4 chỉ là bản thử: đổi màu và có thanh Thế, chưa thêm chiêu | S4 chỉ cần một kẻ địch có Thế để thử Phá Thế và Đoạt Mệnh; chiêu riêng của tinh anh là nội dung Giai đoạn 3 | Đã chốt (25/12/2026) | [dac-ta/ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 4 |
| QĐ-031 | Vách cao quá ngực (từ 2 m) chặn đòn cận chiến của cả hai bên, tên và phép; vách 1 m thì không. Trả lời CQ-10, phương án (a) | Nấp sau trụ có tác dụng với mọi loại đòn. Dò bằng một tia ngang ngực, 1,2 m, từ người ra đòn tới mục tiêu, cùng độ cao với đường tên bay. Thứ tự bay tới mục tiêu (tên, sóng) thì tự dò vách riêng hoặc không bị chặn | Đề xuất (26/12/2026), đã làm ở S5 | [kien-truc.md](kien-truc.md), mục 8; [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 4 |
| QĐ-032 | Bí Kỹ và Pháp bấm bằng chuột hay bàn phím đều ngắm theo con trỏ; bấm bằng tay cầm thì theo hướng cần. Sau đó tự xoay về địch gần hướng ngắm: phép tới 12 m, Bí Kỹ tới 5,9 m (quãng lướt cộng tầm chém) | Phím mặc định của Pháp là Q, bấm lúc tay phải vẫn cầm chuột, nên ngắm theo con trỏ như nút Đánh (QĐ-027). Riêng nút Đánh bấm bằng phím thì vẫn theo hướng chạy | Đề xuất (26/12/2026), đã làm ở S5 | [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 10 |
| QĐ-033 | Trong trận boss, khung hình lệch về phía boss 35% quãng cách, nhiều nhất 3,4 m | Khung hình cao 11,25 m, đấu trường rộng 24 m: camera chỉ bám người chơi thì boss ở đầu kia nằm ngoài khung hình, không thấy nó báo đòn. Phóng khung hình ra thì sai mật độ pixel đã chốt ở QĐ-021 | Đề xuất (26/12/2026), đã làm ở S5 | [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 11; `partner_*` của `CameraRig` |
| QĐ-034 | "Đấu trường 10 phút" của cổng M1 là cảnh riêng, tên trong game là Thí Luyện: quái ra theo 12 đợt khó dần rồi quay vòng, chết thì đánh lại đợt đó, hết giờ thì hỏi muốn làm gì tiếp | `test_arena` là sân thử đòn, quái đứng yên một chỗ nên không có gì để đo sau 10 phút. Nút người chơi tự chọn lúc hết giờ trả lời thẳng câu "có muốn đánh tiếp không" của cổng M1 | Đề xuất (26/12/2026), đã làm ở S6 | [can-bang.md](can-bang.md), mục 6; [playtest.md](playtest.md), mục 5 |
| QĐ-035 | Game mở ra ở màn hình chính, thay cho cảnh đầm lầy. Đồ họa tự chọn mức Thấp trên máy chỉ có GPU tích hợp | Người chơi thử dùng bản release, không có tham số dòng lệnh để chọn cảnh | Đề xuất (26/12/2026), đã làm ở S6 | [dac-ta/luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 7–8 |
| QĐ-036 | Game tự ghi một sổ cho mỗi buổi chơi vào `user://playtest/`, chỉ trên máy người chơi, không có tên, không gửi đi đâu | Đếm tay số lần chết, lần thử boss trong lúc quan sát thì dễ sót; người chơi ở xa thì không quan sát được. Bỏ khi hết chơi thử | Đề xuất (26/12/2026), đã làm ở S6 | [playtest.md](playtest.md), mục 5, 10; `levels/test/trial.gd` |
| QĐ-037 | Chỉ `TimeScale` được dừng hẳn game, mỗi menu xin bằng một `id` (`hold_pause()`) | F8, console, Tạm dừng, bảng kết quả mở chồng lên nhau được. Từng menu tự nhớ trạng thái cũ thì đóng lệch thứ tự là game kẹt đứng | Đề xuất (26/12/2026), đã làm ở S6 | [kien-truc.md](kien-truc.md), mục 9 |
| QĐ-038 | Bản đúng của số liệu là `data/csv/` trong git. Bảng tính `docs/bang-can-bang.xlsx` (mở bằng Excel hoặc tải lên Google Sheets) là chỗ sửa và xem cho tiện: dựng từ CSV, tách ngược về CSV bằng `tools/data/sheet.py`. Thay phần "Google Sheets là nguồn" của QĐ-007 | Bảng nằm trên mạng thì git không giữ lịch sử, trợ lý không đọc được, và hai bên lệch nhau lúc nào không biết. Tách cả file một lượt đỡ phải tải tám tab bằng tay | Đề xuất (26/12/2026), đã làm ở S7 | [du-lieu.md](du-lieu.md), mục 1, 8 |
| QĐ-039 | Không dùng GdUnit4; test công thức viết cùng bộ `tests/scenarios/kit.gd` với các bài thử trong sân | Bản GdUnit4 mới nhất lúc này (6.2.3) chỉ ghi hỗ trợ tới Godot 4.7.1. Bộ sẵn có đã chạy được bằng dòng lệnh, có mã thoát, bắt được lỗi script | Đề xuất (26/12/2026), đã làm ở S7 | [kiem-thu.md](kiem-thu.md), mục 2 |
| QĐ-040 | Khung giấy cuộn là Theme riêng `scroll_theme.tres`, chỉ gắn vào khung của menu. HUD, màn hình chính, gợi ý phím giữ `main_theme` | Chữ trên HUD nằm đè lên cảnh nên cần chữ sáng viền tối; chữ trên giấy cần ngược lại. Một Theme chung thì mỗi bên phải sửa màu tay | Đề xuất (26/12/2026), đã làm ở S7 | [kien-truc.md](kien-truc.md), mục 15; [phong-cach-art.md](phong-cach-art.md), mục 7 |
| QĐ-041 | Chỉ số giữ số lẻ, chỉ làm tròn khi hiện lên màn hình: Thể Lực ở 99 điểm là 189,5 | Tải trọng vốn giữ số lẻ; làm tròn giữa chừng thì cộng phần trăm của ngọc bội lệch dần | Đề xuất (26/12/2026), đã làm ở S7 | [du-lieu.md](du-lieu.md), mục 5.3 |
| QĐ-042 | Không cầm vũ khí nào thì đánh tay không: vẫn ra đòn, có công và bộ đòn riêng, yếu hơn mọi vũ khí. Trả lời CQ-11, phương án (a) | Bạn chốt. Người chơi tháo được mọi ô mà không bị đứng chịu trận | Đã chốt (27/12/2026), làm ở S9 | [dac-ta/trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 2 |
| QĐ-043 | Nhân vật (tên, xuất thân, giới tính, tín vật, bộ màu, thuộc tính, cảnh giới, Thiên Phú) nằm trong `GameState` và sống tới lúc tắt game. Chơi lại trận thì giữ nhân vật và Linh Thạch, chỉ khu và boss về như cũ. "Thí Luyện", "Đánh Hà Bá" luôn dùng Kiếm Khách mặc định, và nhân vật này về cấp 8 ở mỗi trận mới | S12 mới có lưu game; làm lại nhân vật sau mỗi lần thua thì không thử được lên cấp. Hai mục chơi thử của cổng M1 cần mọi người cùng một nhân vật thì số đo mới so được | Đề xuất (27/12/2026), đã làm ở S8 | [dac-ta/nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 1 |
| QĐ-044 | Đột phá: chọn Thiên Phú xong mới đổi cảnh giới, cả hai trong một lượt. Đặc tả cũ đổi cảnh giới trước rồi mới mở màn chọn | Lùi lại giữa chừng thì chưa mất gì; không có lúc nào đã đột phá mà thiếu Thiên Phú, nên S12 không phải lưu trạng thái dở dang | Đề xuất (27/12/2026), đã làm ở S8 | [dac-ta/nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 6 |
| QĐ-045 | Từ S9, Kiếm Khách mặc định của "Thí Luyện", "Đánh Hà Bá" né theo tải trọng thật, tức né nhanh (nặng 8 trên 54), và mang phép Phi Tiêu Phù thay Hỏa Phù. Người chơi thử của cổng M1 vẫn dùng bản 0.1.0: né thường, có Hỏa Phù | Đặc tả tính kiểu né theo đồ đang mặc, và Hỏa Phù cần Ngộ Tính 12 mà Kiếm Khách chỉ có 9. Số đo của cổng M1 vì thế chỉ so được trong bản 0.1.0; muốn đo trên bản mới thì cho nhân vật mặc định mặc thêm giáp để về né thường | Đề xuất (27/12/2026), đã làm ở S9 | [dac-ta/trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 2, 3 |
| QĐ-046 | Ba ô lưu, mỗi ô một nhân vật, game tự lưu, không có nút lưu tay. Chỉ ván chơi bắt đầu từ một ô mới được ghi: Thí Luyện, Đánh Hà Bá và cảnh mở thẳng từ Godot không lưu gì | Cho lưu tay thì tải lại là xóa được cái chết, luật Tàn Niệm mất nghĩa. Hai mục chơi thử phải cho mọi người cùng một nhân vật (QĐ-043), ghi vào ô thì lẫn với nhân vật thật | Đề xuất (01/01/2027), đã làm ở S12 | [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 1 |
| QĐ-047 | GitHub Actions chỉ chạy khi gắn tag `v*` hoặc bấm tay; tag phải trùng `config/version`; file build nằm ở artifact 14 ngày, không tự tạo trang phát hành công khai | Mỗi lượt tải hết file LFS, tính vào hạn mức của tài khoản. Đưa game ra công khai là việc bạn tự quyết từng lần | Đề xuất (01/01/2027), đã làm ở S12, chưa chạy thật trên GitHub | [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 9 |
| QĐ-048 | Tạo nhân vật trên **một trang**, mọi thứ chọn sẵn nên bấm Bắt đầu lúc nào cũng được. Lệnh Bài Tán Tu và Chìa Đá Cổ không đưa ra chọn tới khi có tác dụng | Bạn chơi thử 01/01 thấy năm trang nối nhau khó dùng, lại có hai tín vật chọn xong chẳng để làm gì | Đã chốt (01/01/2027), đã làm ở S12A | [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 1 |
| QĐ-049 | Mỗi xuất thân một vẻ ngoài riêng (vóc người, tóc, trang phục, phụ kiện), có bản nam và bản nữ: mười hai bộ, đều sờn rách và còn đeo còng. Thay chỗ "mọi người mặc áo tử tù" của thiết kế. Giáp nhặt được vẫn không đổi ngoại hình | Sáu xuất thân dùng chung một mô hình, chỉ khác màu, nên chọn ai cũng như nhau. Làm bản nữ sau thì phải sửa lại cả sáu | Đã chốt (01/01/2027), đã làm ở S12A | [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 2; [phong-cach-art.md](phong-cach-art.md), mục 3 |
| QĐ-050 | Linh Lực thêm 50 gốc; ngừng dùng 2 giây thì tự hồi 4 mỗi giây. Thiết kế cũ chỉ cho hồi khi đánh trúng | Võ Phu có 90, mỗi chiêu 25: ba lần là cạn, muốn dùng tiếp phải đánh thường rất lâu | Đã chốt (01/01/2027), đã làm ở S12A | [chien-dau.md](dac-ta/chien-dau.md), mục 7; [du-lieu.md](du-lieu.md), mục 5.3 |
| QĐ-051 | Bản đồ nhỏ ở góc phải trên và dấu chỉ đường: dấu trên đích, hoặc mũi tên kèm số mét khi đích ở ngoài khung hình | Nhận nhiệm vụ xong không biết đi đâu; một dòng chữ mục tiêu chưa đủ | Đã chốt (01/01/2027), đã làm ở S12A | [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 12 |
| QĐ-052 | **Sách công pháp**, đọc một lần là học mãi, ba loại: sách chiêu vũ khí, sách phép, sách tâm pháp (đổi lối đánh, mỗi lúc dùng một). Một vũ khí mang hai chiêu: bấm nút Bí Kỹ ra chiêu 1, **giữ** ra chiêu 2. Đại đao và côn có bộ đòn riêng | Ngoài chiêu khởi đầu, người chơi chỉ lấy thêm được hai chiêu, và mọi vũ khí vung giống nhau. Giữ nút thì không phải thêm phím | Đã chốt (01/01/2027), làm ở S12B; tên và số ở QĐ-056 | [cong-phap.md](dac-ta/cong-phap.md) |
| QĐ-053 | Làm Mở đầu trước mọi nội dung khác: phim mở đầu, Trảm Tiên Đài, Linh Đài đầu tiên; thẻ tên khi sang Hồi; nhật ký ghi Hồi này đang ở bước mấy | Vào chơi thẳng bản đồ thử thì không hiểu mình là ai, phải làm gì, và đâu là hết Hồi 1 | Đã chốt hướng (01/01/2027), làm ở S12C | [sprint-gd3-gd4.md](sprint-gd3-gd4.md), S12C |
| QĐ-054 | Khu chính của một Hồi rộng khoảng 120 × 100 m, gấp năm Gò Hoang | Gò Hoang khoảng 52 × 46 m, chạy 10 giây là hết | Đã chốt hướng (01/01/2027), áp dụng từ S13 | [sprint-gd3-gd4.md](sprint-gd3-gd4.md), S13, S16 |
| QĐ-055 | Chơi thử hai cổng M1 và M2 bằng bản sau S12C, không dùng bản 0.1.0 đã đóng gói | S12B đổi cách đánh, nên số đo trên bản cũ không còn nói được gì về game đang làm | Đã chốt (01/01/2027) | [sprint-gd3-gd4.md](sprint-gd3-gd4.md), mục 2; [playtest.md](playtest.md), mục 1 |
| QĐ-056 | Tên và con số của S12B: ba loại sách **Võ Phổ, Pháp Quyển, Tâm Quyết**; sáu Bí Kỹ, ba phép, bốn tâm pháp; bộ đòn đại đao và côn; chỗ nhặt ở Gò Hoang. Nghịch Triều Kiếm là đỡ đòn nhưng là một chiêu tốn Linh Lực, game vẫn không có nút đỡ. Giữ nút Bí Kỹ 0,25 giây ra chiêu 2; ai không giữ được thì bật nút riêng (C, LT). Đọc sách xong dùng được ngay | Bạn muốn chiêu thức đa dạng hơn. Mỗi chiêu một công dụng khác nhau, mỗi tâm pháp có một cái giá, nên không có bộ nào "đúng nhất" | Đã chốt (01/01/2027), làm ở S12B | [cong-phap.md](dac-ta/cong-phap.md) |
| QĐ-057 | Nội dung và số của Mở đầu: kịch bản phim sáu tranh; Trảm Tiên Đài năm chặng, mỗi chặng dạy một nút; **Đao Phủ Thiên Lao** Khí Huyết 4.000, công 200 (đo xong đề xuất 160, mục 4), thua hay thắng đều đi tiếp; **Phù Quan Trạch**, Đăng Nhi, Linh Đài đầu tiên. Tên mới: Ngục Tốt, Giám Trảm Quan, Lão Tù, Phù Quan Trạch, Nghịch Mệnh Bội, "Thoát Trảm Tiên Đài". Vào game tay không, lấy lại vũ khí ở chặng 2. Nhân vật mới bắt đầu ở Phàm Thai; ô lưu cũ và cảnh chơi thử giữ nguyên. Đã qua Mở đầu một lần thì nhân vật sau được đi thẳng tới Gò Hoang, không có thưởng Đao Phủ. Phim không nói người cầm cờ nay là ai | Vào chơi mà biết mình là ai, vừa chơi vừa học nút. Đi thẳng được thì chơi lại không phải xem lần hai | Đã chốt (01/01/2027), làm ở S12C | [mo-dau.md](dac-ta/mo-dau.md) |
| QĐ-058 | Kịch bản Hồi 1 và tám khu của Demo: chủ tuyến "Tụ nghĩa" bảy bước, ba huynh đệ mỗi người hai nhiệm vụ, tổng cộng 18 nhiệm vụ; tên mới (Ngoại Trạch, Nội Trạch, Thảo Thị, Hắc Thủy Vực, Vạn Lau, Sẹo Cả, Mụ Cân…) ở mục 8 của kịch bản; sáu khu nối nhau bằng biển, ba lối khóa: hai lối tắt cài then, Cổng Cờ mở khi đã hạ Hà Bá | Có kịch bản trước thì mỗi chỗ trên bản đồ có lý do để tới. Hồi 1 chưa bắt chọn phe, chỉ cho thấy ai cũng bị bức, khác nhau ở chỗ bị bức rồi thì làm gì | Đề xuất (02/01/2027), đã dựng khối xám ở S13; bạn duyệt ở S13-10 | [hoi-1.md](dac-ta/hoi-1.md); [khu-hoi-1.md](dac-ta/khu-hoi-1.md) |
| QĐ-059 | Khu mới dựng từ **sơ đồ chữ**, mỗi ký tự một ô 2 × 2 m: sửa sơ đồ rồi chạy công cụ, không sửa thẳng `.tscn`. Khu nào đã dựng đẹp bằng tay thì bỏ sơ đồ, từ đó sửa bằng editor | Đi thử thấy dài, trống hay lạc thì sửa vài ký tự là xong; công cụ tự soát chỗ không tới được, chỗ không thấy vật mốc | Đề xuất (02/01/2027), đã làm ở S13-03 | [khu-hoi-1.md](dac-ta/khu-hoi-1.md), mục 2 |
| QĐ-060 | Sáu hiệu ứng trạng thái dùng chung một luật cho người chơi và kẻ địch: đòn mang hệ nào thì dồn thanh tích của hiệu ứng hệ đó, đầy thì phát tác; đang phát tác thì không tích thêm; kẻ địch phát tác xong một lần thì ngưỡng ×1,3. Không giết được người chơi. Sát thương tính theo phần trăm Khí Huyết tối đa, boss chịu ít hơn quái thường | Phú Linh và phép có hệ mà trước đây chỉ khác nhau ở hệ khắc. Ngưỡng tăng dần để không giữ boss trong một hiệu ứng mãi | Đề xuất (02/01/2027), đã làm ở S13-07 | [chien-dau.md](dac-ta/chien-dau.md), mục 16; [du-lieu.md](du-lieu.md), mục 5.13 |
| QĐ-061 | Mỗi tinh anh thêm **đúng một chiêu dạy một cách né mới**: hai nhát liền (Thủy tặc tinh anh, Lau Lang đầu đàn), đạn xòe quạt (Chấp Pháp Sứ), vòng đỏ quanh mình (Lão Độc Thiềm, Thủy quỷ thổi sáo), đạn hàn băng (Thủy Mãng vảy đen). Chuỗi hai nhát dùng chung `chain_next` với boss; đòn đỏ quét cả vòng có vòng báo trên đất | Thiết kế ghi tinh anh thêm một chiêu mà chưa nói chiêu gì. Chiêu chỉ mạnh hơn thì người chơi không học được gì mới. Thay phần "chưa thêm chiêu" của QĐ-030 | Đề xuất (02/01/2027), đã làm ở S14 | [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 4 |
| QĐ-062 | Mô hình thú ghép từ khối như mô hình người, **bàn chân khóa vào mặt đất** rồi tính ngược góc khớp, không làm animation đi, chạy bằng tay. Hai khung dùng lại: bốn chân và thân rắn | Mỗi loài có tốc độ riêng, lại bị hàn băng làm chậm: animation vẽ sẵn thì trượt chân ở mọi tốc độ trừ một. Ngục Khuyển, Ma Lang, Thạch Tích, Lôi Thú các Hồi sau dùng lại được | Đề xuất (02/01/2027), đã làm ở S14 | [phong-cach-art.md](phong-cach-art.md), mục 3, 4; [kien-truc.md](kien-truc.md), mục 8 |
| QĐ-063 | **Thủy quỷ tách làm hai:** con thường 480 Khí Huyết gặp dọc đường, và tinh anh Thủy quỷ thổi sáo là con của nhiệm vụ "Tiếng sáo trong lau", giữ cuốn Nhiên Huyết. Mười hai đợt Thí Luyện viết lại để gặp đủ sáu loài, sáu tinh anh | Bản tạm của S11 là một con tinh anh dùng mô hình Thủy tặc; kịch bản Hồi 1 đặt Thủy quỷ ở năm chỗ nên phải có con thường | Đề xuất (02/01/2027), đã làm ở S14 | [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 3, 4; [can-bang.md](can-bang.md), mục 6 |

### QĐ-019 · Nhân vật 3D toon, dựng hình pixel

- **Trạng thái:** Đã chốt (24/12/2026) hướng đi. Con số 540 px và 48 px = 1 m đi cùng camera ở QĐ-021.
- **Bối cảnh:** hết S1, bạn thấy hình đã pixel nhưng còn thô và to, nhân vật sprite chưa đẹp, không có hồn. Bạn đưa một game tham khảo: cảnh 3D dựng ở độ phân giải thấp rồi phóng nguyên lần, nhân vật 3D tô kiểu hoạt hình, hậu kỳ viền, dither, hạt nhiễu. Chỉ lấy cách làm, không lấy nhân vật, asset hay code của game đó.
- **Các phương án:** A. Giữ sprite (QĐ-004), dựng hình 960×540, 48 px = 1 m, vẽ lại nhân vật 96×96. B. Đổi nhân vật sang mô hình 3D toon. C. Để nguyên tới S2.
- **Quyết định:** B. Bạn chọn thêm: cảnh trời sáng (thay sương sớm của S2-01), dáng nhân vật trung tính, có đốm sao sáng ở ngực.
- **Hệ quả:**
  - Đã làm (24/12/2026): `PixelView` trong `CameraRig` (F12 bật tắt), `HumanModel` (`actors/human_model/`), Player dùng mô hình thay `AnimatedSprite3D`, shader toon cho khối và nhân vật, 7 ảnh khối 48×96, ánh sáng trời sáng, bụi lau, bông lau bay. Xóa sprite tạm của S1-07.
  - Việc trong kế hoạch sprint bị thay: bảng ngay dưới.
  - Animation đòn đánh 3D làm bằng gì: QĐ-026.
  - Tài liệu đã sửa: [phong-cach-art.md](phong-cach-art.md), [kien-truc.md](kien-truc.md) mục 1, 2, 8, 13, 16, [quy-uoc.md](quy-uoc.md) mục 1, [thuat-ngu.md](thuat-ngu.md), [am-thanh.md](am-thanh.md), [kiem-thu.md](kiem-thu.md) mục 3–4, [SETUP.md](SETUP.md), các đặc tả [chien-dau.md](dac-ta/chien-dau.md), [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md).

### QĐ-021 · Camera và mật độ pixel

- **Trạng thái:** Đã chốt (25/12/2026).
- **Bối cảnh:** S2-10 yêu cầu chốt chế độ camera, góc, size hoặc FOV và mật độ pixel sau khi đã có góc đầm hoàn chỉnh (CQ-02).
- **Đã thử** trên cùng một góc đầm:

| Phương án | Được | Mất |
|---|---|---|
| **Orthographic, 11,25 m, nghiêng 40°, xoay 45° (chọn)** | Pixel khóa vào lưới: camera chạy, chỉ 0,4% pixel đổi màu giữa hai khung hình liền nhau; thấy hai mặt bên của khối; nhân vật cao khoảng 80 px, đọc được dáng | Không có cảm giác xa gần theo phối cảnh, bù bằng tilt-shift và sương |
| Perspective FOV 30° | Có chiều sâu, giống sa bàn thật | Pixel không khóa vào lưới được: 2,6% pixel đổi màu, gấp khoảng 6 lần, thấy thành lấm tấm; vật xa gần to nhỏ khác nhau |
| Xoay ngang 0° (nhìn thẳng) | Đường đi, cầu thẳng hàng với màn hình | Chỉ thấy một mặt bên, khối trông phẳng, khó thấy độ cao |
| Khung nhìn 14 m | Thấy rộng hơn | Nhân vật còn khoảng 64 px, khó đọc dáng và báo đòn |
| Nghiêng 35° hoặc 45° | | Khác rất ít so với 40° |

Số đo lấy ở `test_camera` ngày 25/12/2026, đã dời khớp hai khung hình với nhau, tính cả khối đỏ đang chạy.

![Trái sang phải, trên xuống dưới: đang chọn; perspective; xoay 0°; khung nhìn 14 m](anh/camera-thu.jpg)

- **Hệ quả:** mọi con số nằm ở biến `@export` của `CameraRig`, đổi trong Inspector là thấy ngay; F7 vẫn đổi qua perspective để so. Đổi mật độ pixel thì phải vẽ lại ảnh khối và sửa `PIXELS_PER_METER` trong `shaders/water.gdshaderinc`.

### Chỗ trong kế hoạch sprint đã được thay

| Ở đâu | Ghi chú cũ | Thay bằng |
|---|---|---|
| S3, ghi chú kỹ thuật | `hit_stop.gd` tự gán `Engine.time_scale` | `TimeScale.request(&"hitstop", 0.05, 0.06)` (QĐ-008) |
| S11, ghi chú kỹ thuật | `do GameState.dao_tam += 10` | `do GameState.change_dao_tam(10)` (QĐ-012) |
| S1-10 | Board Kanban; nhập việc S1–S12 vào Backlog | Bỏ việc này; trạng thái việc và lỗi ghi trong nhật ký sprint (QĐ-017) |
| S1-11 | Bảng tính cân bằng dạng khung | [can-bang.md](can-bang.md); Google Sheets lập ở S7 (QĐ-018) |
| Phụ lục, lịch tuần: Chủ Nhật | Cập nhật board | Cập nhật nhật ký sprint (QĐ-017) |
| [thiet-ke.md](thiet-ke.md), mục "Kiến trúc kỹ thuật trên Godot 4", "Nhịp làm việc" và "Giai đoạn 0" | Board Kanban (Trello hoặc GitHub Projects) | Nhật ký sprint (QĐ-017) |
| S1-07 | `AnimatedSprite3D`; chọn animation xuống, lên, ngang (lật gương); "sprite đúng hướng" | Mô hình `HumanModel` xoay mượt về hướng chạy (QĐ-019) |
| S1-08 | Nhân vật 64×64 tư thế đứng 3 hướng, 2 frame mỗi hướng; file `.aseprite` trong `art/` | Ba bảng màu thử là file `.gpl` trong `art/palette/` (QĐ-020); nhân vật là mô hình 3D dựng từ khối, đổi màu vật liệu thay cho vẽ sprite (QĐ-019) |
| S1-09 | 6 khối đầm 32×32 | Ảnh khối 48×96, mỗi mặt 48×48 (QĐ-019), vẽ bằng script (QĐ-023) |
| S1-12 | Tài liệu phong cách: 32 px = 1 m, quy tắc viền | 48 px = 1 m; viền 1 px do hậu kỳ vẽ ([phong-cach-art.md](phong-cach-art.md), QĐ-019) |
| S2-01 | "Cảnh có không khí sương sớm" | Trời sáng: nắng ấm, bầu trời làm ánh sáng môi trường, sương mỏng sát mặt đất (bạn chọn 24/12/2026; khung đã có trong `test_marsh`) |
| S2-03 | Bóng sprite: đổ bóng cho `AnimatedSprite3D` (alpha cut), bóng tròn decal dự phòng | Mô hình 3D tự đổ bóng, đã chạy từ 24/12/2026; không cần decal. Đã soát bóng ở cả hai mức đồ họa (25/12/2026) |
| S2-06 | Nhân vật chạy 3 hướng, 6 frame mỗi hướng | Dáng chạy bằng code trong `HumanModel`, sải chân khớp 5 m/giây, đã có từ 24/12/2026; 25/12 chỉnh cho bàn chân không trượt ở mọi tốc độ. Còn chỉnh dáng theo cảm giác chơi thử |
| S2-07 | 6 khối đầm còn lại + 3 vật trang trí, vẽ tay | 13 khối và 4 vật trang trí, vẽ bằng script (QĐ-023) |
| S3-04 | Track frame sprite trong AnimationPlayer | Track góc các khớp của `HumanModel` (QĐ-019, QĐ-026) |
| S3-09 | Animation tạm cho kiếm, 3 hướng | Animation 3D một bộ cho mọi hướng (QĐ-019), khóa bằng AnimationPlayer (QĐ-026) |
| S4-08 | Animation tạm cho 2 quái: báo đòn, đánh, trúng đòn, chết; 3 hướng | Mô hình 3D dựng từ khối (QĐ-019), động tác khóa góc khớp (QĐ-026), một bộ cho mọi hướng |
| S5-08 | Sprite tạm boss (128 px) + đạo cụ hồ lô, Linh Đài | Mô hình 3D dựng từ khối (QĐ-019): Hà Bá có đuôi bảy khúc uốn bằng code, hồ lô cầm tay, bùa Hỏa Phù, Linh Đài, Tàn Niệm |
| S5-09 | Âm trúng đòn từ thư viện miễn phí | Bốn bộ âm trúng đòn đã có từ S3, tổng hợp bằng script. S5 làm tiếng gầm và âm của boss, cùng cách; không tải gì |
| S6, ghi chú kỹ thuật | `remap()` xóa phím cũ cùng loại thiết bị rồi gán phím mới | `Settings.rebind()`: phím mới đang thuộc hành động khác thì hai hành động đổi chỗ, nên không hành động nào mất phím |
| S6-02, demo cuối sprint | Đấu trường 10 phút | Cảnh `test_thi_luyen` (QĐ-034) |
| S8-02 | Đổi bảng màu bằng shader trên sprite, hoặc xuất sẵn sprite cho từng bộ màu | Mô hình 3D: mỗi bộ màu là một `PaletteData`, gán màu cho vật liệu bằng `ActorModel.recolor()` (QĐ-019) |
| S8-04 | Menu Linh Đài có mục "Đột phá" | Mục này cần Tinh Hạch trong túi đồ nên vào menu ở S9; S8 thử bằng lệnh console `breakthrough` |
| S9-02, S9-04 | Ô trang bị; đổi vũ khí | Thêm: ô vũ khí đang cầm để trống thì đánh tay không, có bộ đòn `tay` (QĐ-042) |
| S10-02 | Đan, túi Linh Thạch làm ở S10 | Class `ConsumableData` và bốn món đầu làm từ S9, để vòng chọn có đan mà thử |
| S12-01 | Tự lưu khi nghỉ Linh Đài | Lưu cả khi sang khu, chết, nhặt Tàn Niệm, hạ boss, xong nhiệm vụ, rời game (QĐ-046) |
| S12-02 | Độ khó nằm trong cài đặt | Độ khó theo từng nhân vật, lưu trong ô lưu; chọn lúc tạo nhân vật, đổi trong màn Cài đặt |
| S8-01 | Năm bước nối nhau: xuất thân, tín vật, bảng màu, tên, xác nhận | Một trang (QĐ-048) |
| S13-06, S14-05, S14-06; một phần của S13-01 và S15 | Khung cảnh truyện ở S13, bộ đòn đại đao và côn ở S14, Mở đầu ở S15 | Kéo lên S12B và S12C (QĐ-052, QĐ-053). Kế hoạch đã sửa thẳng |
| [thiet-ke.md](thiet-ke.md), mục "Chiến đấu", "Mở đầu", "UI / UX" | Linh Lực chỉ hồi khi đánh trúng; tạo nhân vật chọn bảng màu; HUD không có bản đồ | Đã sửa thẳng theo QĐ-048 đến QĐ-051 |
| S13-03, ghi chú kỹ thuật | Mỗi ký tự một khối, đặt thẳng vào GridMap | Mỗi ký tự là một ô 2 × 2 m; công cụ tự ghép bờ, dốc, rào, hướng ván (QĐ-059) |
| S4 đến S12 | Nghỉ Tết 01/02 – 07/02; M1 14/03/2027, M2 06/06/2027 | Nghỉ Tết 01/02 – 14/02, S5–S12 lùi 1 tuần; M1 21/03/2027, M2 13/06/2027 (QĐ-025). Riêng ngày tháng đã sửa thẳng trong kế hoạch |
| [thiet-ke.md](thiet-ke.md), mục "Tóm tắt một trang", "Hướng nghệ thuật & cách làm 2.5D", "Chiến đấu" (sprite chớp trắng), "Kiến trúc kỹ thuật trên Godot 4" (Sprite3D, chọn hướng sprite, nhập sprite) | Nhân vật sprite pixel billboard, 32 px = 1 m, 4 hướng | Mô hình 3D toon, dựng hình 540 px, 48 px = 1 m (QĐ-019) |

Kế hoạch sprint giữ nguyên văn để đối chiếu; khi làm, theo cột "Thay bằng".

## 2. Câu hỏi cần chốt

| ID | Câu hỏi | Lựa chọn | Đề xuất | Hạn chốt |
|---|---|---|---|---|
| CQ-01 | Lịch nghỉ Tết 2027 (mục 3) | A, B, C ở mục 3 | **Đã chốt (25/12/2026):** A (QĐ-025) | Đã chốt |
| CQ-02 | Camera: orthographic hay perspective; size hoặc FOV; góc nghiêng; nhìn thẳng hay nhìn chéo (góc xoay ngang) | So sánh bằng phím F7 và biến `yaw_deg` của `CameraRig` (0° nhìn thẳng, 45° nhìn chéo) trong cảnh thử | Chọn ở S2 khi đã có ảnh "ra chất" và khối có texture thật: nhìn chéo làm pixel trên mặt khối rộng hẹp không đều. Thêm điều thấy ở S1-07: camera nghiêng 40°, sprite billboard trục Y có mỗi pixel rộng 3 px màn hình nhưng chỉ cao khoảng 2,3 px (3 × cos 40°), nên các hàng pixel cao thấp không đều; một cách bù là kéo cao sprite 1/cos 40° ≈ 1,31 lần. Từ QĐ-019 nhân vật là mô hình 3D nên điều thấy ở S1-07 không còn; `PixelView` chỉ bám lưới pixel khi orthographic. **Đã chốt (25/12/2026):** QĐ-021 | Đã chốt |
| CQ-03 | Font pixel tiếng Việt | Thử bằng chuỗi trong ghi chú S2 | Ưu tiên giấy phép SIL OFL; ghi vào [CREDITS.md](../CREDITS.md). **Đã chốt (25/12/2026):** Galmuri11 (QĐ-022) | Đã chốt |
| CQ-04 | Aseprite hay Pixelorama | Xem bảng ở [SETUP.md](SETUP.md), mục 8 | Aseprite nếu ngân sách cho phép. Từ QĐ-019 chỉ dùng cho ảnh khối, icon, UI, nên lợi thế nhập sprite của Aseprite Wizard không còn. S1–S2 không cần tới vì ảnh khối vẽ bằng script (QĐ-023) | Trước ảnh vẽ tay đầu tiên (icon, UI) |
| CQ-05 | Board Kanban: Trello hay GitHub Projects | | **Đã chốt (24/12/2026):** không dùng board (QĐ-017) | Đã chốt |
| CQ-06 | Tên chính thức của game | | **Đã chốt (23/12/2026):** Thiên Mạc / Heavenveil (QĐ-015). Vẫn kiểm tra trùng tên trên Steam và nhãn hiệu trước khi làm trang Steam | Đã chốt |
| CQ-07 | Bán thương mại hay làm portfolio, miễn phí | | Cứ giả định **có thể bán**: không dùng asset giấy phép phi thương mại (CC BY-NC) ngay từ đầu, tránh phải thay sau. **Còn mở.** Giờ quyết định này kéo theo phí Steam 100 USD không hoàn lại và giấy phép nhạc | Trước khi nộp phí Steamworks ([phat-hanh-demo.md](phat-hanh-demo.md), mục 1) |
| CQ-08 | Giấy phép của repo | Giữ mọi quyền (mặc định khi không ghi giấy phép), hoặc mở mã nguồn một phần | Giữ mọi quyền khi repo còn private | Khi định công khai repo |
| CQ-09 | Animation đòn đánh của mô hình 3D làm bằng gì | (a) AnimationPlayer khóa góc các khớp ngay trong Godot; (b) Blender: rig xương, xuất glTF; (c) dáng tính bằng code như dáng chạy | (a): mô hình đã có khớp đặt tên sẵn (`%ShoulderL`, `%ElbowL`…), làm và chỉnh ngay trong editor, AnimationPlayer vẫn khóa hitbox, âm thanh cùng dòng thời gian; sang (b) nếu cần dáng mềm hơn. **Đã chốt (25/12/2026):** (a) (QĐ-026) | Đã chốt |
| CQ-10 | Đòn cận chiến có xuyên vách không. Hiện nay có, cả của người chơi lẫn của quái: đứng hai bên trụ đá cao 2 m, dày 1 m vẫn chém trúng nhau. Tên, tự nhắm, khóa mục tiêu và Đoạt Mệnh thì bị vách chặn | (a) Vách cao quá ngực chặn đòn, vách thấp 1 m thì không; (b) giữ như hiện nay | (a): nấp sau trụ có tác dụng với mọi loại đòn; dò bằng một tia ngang ngực như mũi tên. **Đã chốt (26/12/2026):** (a), bạn cho làm theo đề xuất (QĐ-031); đổi lại được ở `Hitbox.blocked_by_walls` | Đã chốt |
| CQ-11 | Không cầm vũ khí thì đánh thế nào. Hiện nay đòn vẫn ra nhưng gây 0 sát thương (chưa gặp trong game, vì chưa có túi đồ để tháo) | (a) Đánh tay không: có công và đòn riêng; (b) ô vũ khí 1 không được để trống, chỉ đổi chứ không tháo; (c) giữ như hiện nay | (b): không phải làm thêm bộ đòn. **Đã chốt (27/12/2026):** (a), bạn chọn (QĐ-042) | Đã chốt |

## 3. Lịch nghỉ Tết 2027 (CQ-01)

**Vấn đề:** kế hoạch nghỉ 01–07/02/2027, nằm trong S4 (25/01–14/02). Theo lịch âm, mùng 1 Tết Đinh Mùi rơi vào **thứ Bảy 06/02/2027**, nên đợt nghỉ kết thúc vào mùng 2 Tết và tuần 08–14/02 (mùng 3 tới mùng 9) vẫn tính là tuần làm việc.

**Đã chốt (25/12/2026):** phương án A (QĐ-025). Đã kiểm tra bằng cách tính ngày trăng non: 22:56 ngày 06/02/2027, giờ Việt Nam, nên mùng 1 đúng là 06/02.

| Phương án | Cách làm | Cột mốc mới | Được | Mất |
|---|---|---|---|---|
| **A (chọn)** | Nghỉ 01–14/02; S4 kéo tới 21/02; S5–S12 lùi 1 tuần | M1: 21/03/2027; M2: 13/06/2027 | Nghỉ trọn Tết, không phải đuổi giờ | Mọi mốc sau lùi 1 tuần |
| B | Giữ nghỉ 01–07/02, tuần 08–14/02 làm nhẹ (khoảng 5 giờ); bù giờ thiếu bằng cách cắt việc theo bảng "Khi bị trễ" | Giữ nguyên: M1 14/03, M2 06/06 | Giữ lịch | S4 thiếu khoảng 10 giờ; dễ trễ cổng M1 |
| C | Dời đợt nghỉ sang 04–14/02, giữ tổng thời gian S4 | Giữ nguyên | Nghỉ đúng Tết | S4 chỉ còn khoảng 1,5 tuần làm việc, thiếu giờ như B |

Lịch theo phương án A:

| Sprint | Thời gian |
|---|---|
| S4 | 25/01 – 21/02/2027 (nghỉ Tết 01/02 – 14/02) |
| S5 | 22/02 – 07/03/2027 |
| S6 | 08/03 – 21/03/2027 · cổng M1 |
| S7 | 22/03 – 04/04/2027 |
| S8 | 05/04 – 18/04/2027 |
| S9 | 19/04 – 02/05/2027 |
| S10 | 03/05 – 16/05/2027 |
| S11 | 17/05 – 30/05/2027 |
| S12 | 31/05 – 13/06/2027 · cổng M2 |

Ngày trong [sprint-gd0-gd2.md](sprint-gd0-gd2.md) và các đợt chơi thử trong [playtest.md](playtest.md), mục 1, đã sửa theo bảng này.

## 4. Đề xuất trong các đặc tả chờ duyệt

Mỗi dòng là một chỗ đặc tả đã chọn sẵn phương án để làm được ngay. Đổi ý thì sửa đặc tả và ghi ở đây.

| Đặc tả | Đề xuất | Phương án còn lại |
|---|---|---|
| [chien-dau.md](dac-ta/chien-dau.md), mục 17 | Người chơi chưa có thanh Thế riêng ở Giai đoạn 1 | Có ngay |
| [chien-dau.md](dac-ta/chien-dau.md), mục 2 (S3) | Nhấn Đánh là vào đòn ngay; chưa nhả nút thì đứng lại ở tư thế lấy đà, quá 0,35 giây mới tụ lực; đứng chờ như vậy thì né được | Luôn chém trọn đòn 1 rồi mới tụ; hoặc chờ nhả nút mới ra đòn |
| [chien-dau.md](dac-ta/chien-dau.md), mục 3 (S3) | Giữ sẵn nút Đánh từ giữa đòn trước thì vừa rảnh tay là tụ lực | Nhấn sớm quá 0,2 giây là bỏ, phải nhấn lại |
| [chien-dau.md](dac-ta/chien-dau.md), mục 4 (S3) | Tầm, góc quét, bước tiến, đẩy lùi của bốn đòn kiếm (v0) | Chỉnh sau khi đánh thử |
| [chien-dau.md](dac-ta/chien-dau.md), mục 7 (S3) | Né và đòn tụ lực cần đủ Thể Lực | Còn trên 0 là dùng được, Thể Lực xuống tới 0 |
| [chien-dau.md](dac-ta/chien-dau.md), mục 12 (S3) | Rung màn hình lệch 0,15 m × mức rung | Bình phương của mức rung như bản cũ: đòn thường rung không thấy được |
| [am-thanh.md](am-thanh.md), mục 13 (S3) | Hiệu ứng âm thanh tạm tổng hợp bằng script | Tải gói CC0 hoặc mua gói có sẵn |
| [chien-dau.md](dac-ta/chien-dau.md), mục 4 (S4) | Bước tiến nhanh lúc đầu rồi chậm dần, tổng đúng bằng số trong bảng; sửa cho cả bốn đòn của S3 | Tốc độ đều như bản S3: đòn trượt thêm 0,1–0,5 m, cú đâm của Thủy tặc trượt thêm 1,3 m so với bảng |
| [chien-dau.md](dac-ta/chien-dau.md), mục 8 (S4) | Đứng gần địch choáng thì nút Đánh ra Đoạt Mệnh trước, rồi mới tới Phản kích, đòn thường. Địch nhấp nháy hổ phách là còn Đoạt Mệnh được | Chỉ khi quay mặt về nó; hoặc một nút riêng |
| [chien-dau.md](dac-ta/chien-dau.md), mục 8, 11 (S4) | Thanh máu, thanh Thế nổi trên đầu địch | Một thanh cố định trên HUD cho mục tiêu đang khóa |
| [chien-dau.md](dac-ta/chien-dau.md), mục 11 (S4) | Khóa bằng chuột giữa thì lấy con gần con trỏ nhất, bằng R3 thì lấy con gần nhất; lăn chuột đi lần lượt quanh người chơi | Luôn lấy con ở gần giữa màn hình nhất |
| [chien-dau.md](dac-ta/chien-dau.md), mục 11 (S4) | Mục tiêu chết thì nhả khóa | Tự khóa sang con gần nhất |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 1 (S4) | Quái chỉ bắt đầu ra đòn khi đang ở trong khung hình | Cho đánh từ ngoài màn hình, kèm âm báo |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 2 (S4) | Quái được báo tin không báo tiếp; đang quay về chỗ thì chỉ bị đánh mới đuổi lại; áp sát 3 giây không ra được đòn thì nhường vé | Báo dây chuyền cả khu; thấy người chơi là đuổi lại ngay |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 3 (S4) | Mũi tên đẩy lùi 0,3 m, bay về chỗ người chơi đang đứng, không đón đầu | Không đẩy lùi; bắn đón đầu |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 3 (S4) | Lính Chấp Pháp lùi mỗi lần tối đa 1,2 giây; hết chỗ lùi thì tính như hết lượt; đá xong mới được lùi tiếp | Lượt lùi hồi lại theo thời gian |
| [phong-cach-art.md](phong-cach-art.md), mục 3 (S4) | Dáng và màu của Thủy tặc, bản tinh anh, Lính Chấp Pháp | Chỉnh sau khi xem trong game |
| [chien-dau.md](dac-ta/chien-dau.md), mục 9 (S5) | Hồ lô hồi dần trong 0,5 giây; đã trừ lượt thì hồi đủ, kể cả khi bị đánh trúng, đang né hay đang đánh | Trúng đòn thì ngừng hồi |
| [chien-dau.md](dac-ta/chien-dau.md), mục 7 (S5) | Một nhát trúng nhiều địch thì hồi Linh Lực theo từng địch | Mỗi nhát chỉ hồi một lần |
| [chien-dau.md](dac-ta/chien-dau.md), mục 10 (S5) | Bí Kỹ trừ Linh Lực lúc bấm; phép trừ lúc bay ra, nên bị đánh cắt ngang khi đang niệm thì không mất. Hết niệm thì hướng tính lại một lần, để phép vẫn bay về phía mục tiêu đã dời chỗ | Cả hai trừ lúc bấm; giữ hướng lúc bấm |
| [chien-dau.md](dac-ta/chien-dau.md), mục 10 (S5) | Nhất Thiểm không bất tử khi lướt; né được từ lúc hết khung hiệu lực | Bất tử trong lúc lướt |
| [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 3 (S5) | Vào menu Linh Đài thì ngồi xuống, không nhận đòn, tới khi Rời đi | Vẫn đứng, quái đánh được |
| [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 4 (S5) | Chưa nghỉ ở Linh Đài nào thì hồi sinh ở chỗ vào khu; quái vẫn hồi sinh, hồ lô vẫn đầy | Hồi sinh tại chỗ chết |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 5 (S5) | Tới ngưỡng máu thì boss bỏ dở chiêu để gầm; riêng đang choáng hoặc đang bị Đoạt Mệnh thì đợi xong mới gầm | Đánh nốt chiêu rồi mới gầm |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 5 (S5) | "Không tấn công liên tục quá 4 giây" tính từ khung hiệu lực đầu tới khung hiệu lực cuối của một chuỗi, vì trong khoảng đó người chơi chỉ né được | Tính cả thời gian báo đòn |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 6 (S5) | Vồ cắn dùng được từ 0 m | 3–8 m như kế hoạch: áp sát suốt phase 1 thì boss đứng không 3–4 giây giữa hai chiêu |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 6 (S5) | Cú vồ dừng khi còn cách người chơi 1,7 m (`lunge_stop`) | Luôn lao đủ quãng: chạy vòng sát quanh boss thì không bao giờ trúng |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 6 (S5) | Tầm, góc quét, đẩy lùi, khựng hình của từng chiêu; bề rộng tia nước 1,1 m; sóng ôm trọn bề ngang đấu trường; xoáy hút 2,5 m/giây | Chỉnh sau khi đánh thử |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 6 (S5) | Giữ Khí Huyết 5.000 như đặc tả. Đo bằng người chơi máy: tay nghề mới khoảng 3,0 phút, vừa 2,0 phút, giỏi 1,3 phút ([can-bang.md](can-bang.md), mục 4) | Nâng lên 6.500 nếu đánh thử thấy ngắn |
| [phong-cach-art.md](phong-cach-art.md), mục 3 (S5) | Dáng và màu của Hà Bá: thân người, đầu cá sấu, đuôi rắn bảy khúc; phase 2 thì vằn trên thân sáng lên | Chỉnh sau khi xem trong game |
| [am-thanh.md](am-thanh.md), mục 3 (S5) | Nhạc trận, hai đoạn nhạc ngắn, âm nền tổng hợp bằng script như SFX; phase 2 thêm lớp trống | Tìm nhạc có giấy phép dùng được, hoặc đặt làm |
| [kiem-thu.md](kiem-thu.md), mục 4 (S5) | Console mở ra thì game dừng; `kill_all` bỏ qua boss chưa vào trận | Game vẫn chạy phía sau |
| [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 7 (S6) | Đòn nặng ở nút riêng mặc định là F và RT; khóa mục tiêu, phép, Bí Kỹ giữ nguyên | Phím khác, chọn sau khi thử tay cầm thật |
| [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 7 (S6) | Giao diện phóng theo nấc nửa lần từ 1080p trở lên, nhỏ hơn thì thu vừa khít | Thanh trượt cỡ chữ riêng |
| [kiem-thu.md](kiem-thu.md), mục 4 (S6) | F8 không tự mở Explorer, chỉ có nút "Mở thư mục" | Tự mở như bản đặc tả đầu: cửa sổ che mất game giữa trận |
| [can-bang.md](can-bang.md), mục 6 (S6) | Bảng 12 đợt của Thí Luyện, nghỉ 6 giây, quay lại từ đợt 7 | Chỉnh sau khi có người chơi thử |
| [chien-dau.md](dac-ta/chien-dau.md) (S6) | Bảng gợi ý phím: làm đủ 3 lần thì dòng đó mất. Ở mép phải tới S12, từ S12A sang mép trái để nhường chỗ cho bản đồ nhỏ | Một màn hướng dẫn trước khi vào trận |
| [am-thanh.md](am-thanh.md) (S6) | Sáu âm giao diện tổng hợp bằng script; ảnh nền màn hình chính là ảnh chụp góc đầm | Tìm âm có giấy phép; vẽ ảnh riêng |
| [phong-cach-art.md](phong-cach-art.md), mục 7 (S7) | Khung menu là bức trướng: trục gỗ, nẹp lụa chàm, giấy ngà; nút đang chọn nền son | Cuộn giấy nằm ngang; nẹp lụa màu khác |
| [can-bang.md](can-bang.md), mục 5 (S7) | Kiểm kinh tế giả định Hồi 2 đến 5 có số quái như Hồi 1, mỗi Hồi nâng một vũ khí hết phẩm. Hồi 4 vì thế chỉ còn dư 640 Linh Thạch | Giảm giá thăng Thiên phẩm, hoặc tăng quái ở Hồi 4; xem lại khi làm dữ liệu Hồi 2 trở đi |
| `data/csv/` (S7) | Để trống `family` của Hà Bá: chưa có trong tài liệu nào. Icon đã có từ S9, giá từ S10 | Bạn đặt |
| [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 1 (S8) | Bảy tên gợi ý: Vô Danh, Lý Thanh Vân, Trần Tiểu Vũ, Hàn Mặc, Cố Dạ Vũ, Diệp Vô Ưu, Mộ Dung Tuyết. Từ S12A chia theo nam, nữ, không thêm tên mới | Bạn đặt tên khác: `NAMES` trong `ui/menus/character_menu.gd` |
| [phong-cach-art.md](phong-cach-art.md), mục 3 (S8) | Tên và màu của sáu bộ màu: Màu gốc (trước S12A là Vải Thô), Khói Lam, Nghệ Vàng, Ngọc Bích, Sen Hồng, Sương Bạc | Chỉnh sau khi xem trong game, sửa thẳng trong `data/palettes/` |
| [phong-cach-art.md](phong-cach-art.md), mục 7 (S8) | Hình của tám icon thuộc tính; nền trời đêm và tinh bàn | Vẽ tay khi làm bản đẹp ở Giai đoạn 3 |
| [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 5 (S8) | Tinh Đồ có vòng sao để nhìn và danh sách tám dòng để thao tác; xác nhận xong thì ở lại để thắp tiếp | Đi thẳng trên vòng sao bằng cần tay cầm; xác nhận xong thì đóng |
| [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 7 (S8) | Linh Lực của Bí Kỹ làm tròn sau khi giảm; Thiên Phú của cảnh giới chưa mở thì có dữ liệu trước, nối vào trận sau | Giữ số lẻ; nối cả mười hai cái ngay |
| `data/csv/` (S8) | Một câu mô tả cho mỗi tín vật, Tẩy Tủy Đan, Tinh Hạch Hà Bá và mười hai Thiên Phú | Bạn viết lại, hoặc nhờ `narrative-designer` viết nháp |
| [am-thanh.md](am-thanh.md) (S8) | Tiếng thắp sao và đột phá tổng hợp bằng script | Tìm âm có giấy phép |
| [dac-ta/trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 2 (S9) | Đánh tay không: công gốc 50, ăn theo Lực Đạo E và Thân Pháp E, hệ vật lý; chuỗi ba đòn, tầm ngắn hơn kiếm; không có Bí Kỹ. Kiếm Khách hạ Thủy tặc sau khoảng 13 nhát, cầm kiếm là 5 | Công gốc 40 (18 nhát) hoặc 60 (10 nhát); dùng tạm bộ đòn của kiếm |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 1, 2 (S9) | Túi Càn Khôn và Trang bị mở từ menu Tạm dừng, thay đồ được cả giữa trận; đan chọn trong túi thì menu đóng rồi mới uống | Chỉ thay đồ ở Linh Đài; đan dùng ngay trong túi như nhiều game |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 2 (S9) | Đổi sang ô vũ khí trống thì thành tay không | Bỏ qua ô trống, giữ vũ khí đang cầm |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 4 (S9) | Không đeo pháp khí thì phép còn 0,7 công và không ăn theo thuộc tính nào. Hàng của `vnd_cho_trai` theo đặc tả chưa có pháp khí | Không phạt, hoặc cho chợ trại bán pháp khí |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 5 (S9) | Bí Kỹ gốc của vũ khí luôn lắp lại được dù chưa học. Phú Linh đổi tự do ở Linh Đài, chưa tốn Hồn Thạch | Phải học mới lắp lại được |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 6 (S9) | Vòng chọn: ở chế độ nhấn, nhấn Pháp là mở, nhấn lần nữa là đóng và dùng luôn, bấm Đánh thì chỉ chọn; trúng đòn thì đóng mà không đổi ô; ô trống không chọn được | Chế độ nhấn vẫn chạm để dùng, mở vòng bằng một nút riêng |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 6 (S9) | Hồi chiêu pháp bảo về 0 khi nghỉ hoặc hồi sinh; chết thì mất mọi buff; Định Thân Phù không có mục tiêu thì không tốn hồi chiêu; Phá Thế làm quái thoát khỏi bị giữ; quái chưa thấy người chơi mà bị giữ thì hết giờ mới đuổi theo | Hồi chiêu chạy tiếp qua lần nghỉ |
| [chien-dau.md](dac-ta/chien-dau.md), mục 4, 5 (S9) | Thời gian, tầm, Thế của sáu đòn tay không, năm Bí Kỹ và các phép mới; lúc được làm việc khác của né nhanh (0,38 giây) và né nặng (0,55 giây) | Chỉnh sau khi đánh thử, sửa trong `data/csv/attacks.csv`, `balance.csv` |
| [phong-cach-art.md](phong-cach-art.md), mục 7 (S9) | 36 icon món đồ 16×16; vũ khí theo loại, giáp theo ô, ngọc bội và pháp khí dùng chung một hình. Mô hình đại đao, côn, thương, đoản đao dựng bằng khối | Vẽ riêng từng món ở Giai đoạn 3 |
| `data/csv/` (S9) | Một câu mô tả cho mỗi Bí Kỹ, phép, pháp bảo, đan, Phú Linh. Vũ khí, giáp, ngọc bội, pháp khí vẫn để trống mô tả và giá | Bạn viết lại, hoặc nhờ `narrative-designer` viết nháp |
| [am-thanh.md](am-thanh.md) (S9) | Sáu âm mới tổng hợp bằng script: đổi vũ khí, dùng món, niệm chú, sét, thay đồ, mở vòng chọn | Tìm âm có giấy phép |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 9, 13 (S10) | Giá mua của mọi trang bị: vũ khí Phàm 200–1.800, Lam Thủy Kiếm 3.000, bộ Ngư Phủ 2.800, Chấp Pháp 4.500, Thiết Giáp 7.700, ngọc bội 2.000–3.200, pháp khí 1.500, pháp bảo 3.000–4.000. Bán lại được 1/4. Một món giáp Chấp Pháp rơi ra bán được 200–450, bằng 5–11 Thủy tặc | Chỉnh trong `data/csv/`, cột `price` |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 13 (S10) | Thủy tặc tinh anh có bảng rơi riêng: chắc chắn 1–2 Cường Hóa Thạch hạ phẩm, 60% Hắc Thiết, 25% Hồi Xuân Đan. Đặc tả chưa ghi | Dùng chung bảng với Thủy tặc thường |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 8 (S10) | Đan trung, thượng phẩm tốn Linh Thạch × 2, × 3 như nguyên liệu | Chỉ nhân nguyên liệu |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 8 (S10) | Hai ô dược dẫn không pha cùng một loại; một phần dược dẫn dùng mãi, luyện thêm phần thứ hai không để làm gì ngoài bán | Pha trùng thì cộng dồn; mỗi lần nghỉ tốn một phần |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 7 (S10) | Lên Thiên phẩm chỉ nhận Yêu Đan cực phẩm. Tài liệu thiết kế ghi "hoặc Tinh Hạch", nhưng Tinh Hạch còn dùng để đột phá, nhận nhầm là mất | Cho chọn một trong hai, hỏi lại trước khi dùng Tinh Hạch |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 9 (S10) | Không bán được phép trong Tâm Khiếu, Bí Kỹ đang gắn, dược dẫn đang pha; phải tháo ra trước | Bán thì tự tháo |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 10 (S10) | Vật phẩm truyện không nhặt thì 3 giây sau tự bay về người chơi. Đồ thường nằm yên tới khi nhặt hoặc rời khu | Mọi món đều phải tới nhặt |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 11 (S10) | Hái tới 0,4 giây (cả động tác 0,6) mới có đồ; né hoặc trúng đòn trước đó thì điểm còn nguyên | Có đồ ngay lúc bấm |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 12 (S10) | Vạn Thú Lục mở từ menu Tạm dừng; loài chưa hạ con nào hiện "???"; bù nhìn không có trang | Để trong Túi Càn Khôn |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 7 đến 9 (S10) | Ba trạm và chín điểm hái đặt ngay đầu lối vào trận Hà Bá để thử được vòng đánh → rèn; đứng ở trạm thì game dừng | Dời sang cảnh `test_systems` ở S12 |
| [kiem-thu.md](kiem-thu.md), mục 3 (S10) | Bảng kết quả sau khi hạ Hà Bá có thêm "Ở lại", đứng đầu, để nhặt đồ boss và chế tạo tiếp. "Đánh lại Hà Bá" vẫn dựng lại cả cảnh, nên điểm hái hiếm và hàng bán có hạn cũng đầy lại, còn nhân vật tự tạo thì giữ đồ trong túi | Bỏ "Đánh lại" khi có lưu game ở S12 |
| `data/csv/` (S10) | Một hoặc hai câu mô tả cho mỗi nguyên liệu, đan, dược dẫn, pháp bảo, vật phẩm nâng cấp; lời Vạn Thú Lục cho bốn loài. Vũ khí, giáp, pháp khí vẫn để trống mô tả | Bạn viết lại, hoặc nhờ `narrative-designer` viết nháp |
| [phong-cach-art.md](phong-cach-art.md) (S10) | 17 icon mới: nguyên liệu, đan, bốn loài quái; mô hình Lò Rèn, Đan Phòng, sạp hàng, bốn loại điểm hái dựng bằng khối | Vẽ riêng ở Giai đoạn 3 |
| [am-thanh.md](am-thanh.md) (S10) | Bảy file âm mới tổng hợp bằng script: rèn (2), cường hóa, luyện đan, nhặt đồ, hái, mua bán | Tìm âm có giấy phép |
| [kien-truc.md](kien-truc.md), mục 3 (S11) | "Tạo nhân vật" vào `main.tscn`, khu Gò Hoang. Đánh Hà Bá và Thí Luyện ở màn hình chính vẫn mở riêng như cũ, để người chơi thử của cổng M1 không bị đổi bài | Gộp hết vào `main.tscn` |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 1 (S11) | Chủ tuyến "Gò Hoang" tự nhận khi vào khu; hai nhiệm vụ kia nhận qua lời thoại | Mọi nhiệm vụ đều phải nói chuyện mới nhận |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 5, 14 (S11) | Theo dõi một nhiệm vụ, hiện dưới số Linh Thạch; nhận nhiệm vụ đầu tiên thì tự theo dõi. Chưa bỏ được nhiệm vụ nào | Theo dõi nhiều nhiệm vụ; bỏ được phụ tuyến |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 6 (S11) | Đang nói chuyện thì thế giới vẫn chạy, nhưng người chơi không nhận đòn. HUD ẩn đi; thông báo nhiệm vụ chờ nói xong mới hiện | Dừng hẳn game; hoặc bị đánh thì cắt lời |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 6 (S11) | Chữ hiện dần khoảng 50 chữ mỗi giây; bấm để hiện hết câu, bấm nữa để sang câu. Câu trả lời khóa 0,3 giây đầu, để người đang bấm nhanh không chọn nhầm | Hiện cả câu ngay; thanh chỉnh tốc độ chữ trong Cài đặt (S12) |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 7, 11 (S11) | Người đổi chỗ theo truyện (Thiết Tý dọn lên gò) chỉ biến mất hay hiện ra khi người chơi ở xa hơn 15 m; riêng hồn cô gái hiện và tan ngay trước mắt | Mọi người đều đổi chỗ ngay |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 8 (S11) | Bậc 0 của mọi phe ghi "Người lạ"; tên bốn bậc trên chép theo tài liệu thiết kế, sáu phe dùng chung một bộ, ba hội mỗi hội một bộ | Mỗi phe một bộ tên bậc |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 9 (S11) | Biển chỉ đường đi bộ sang khu bên cạnh: giữ nguyên Khí Huyết, hồ lô, không tính là nghỉ. Truyền tống thì tính là nghỉ | Chỉ đi bằng truyền tống |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 9 (S11) | Chết ở khu khác khu có Linh Đài đã nghỉ thì về Linh Đài đó; Tàn Niệm nằm lại khu cũ, quay lại mới nhặt được | Hồi sinh ở Linh Đài gần chỗ chết |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 11 (S11) | Lính Chấp Pháp đã hạ trước khi nhận việc thì đứng dậy lại lúc Lão Ngư giao việc; dựng cờ rồi thì không trở lại nữa | Tính cả số đã hạ từ trước |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 11 (S11) | Lời thoại, tên hiện ra, lời nhật ký của ba nhiệm vụ viết mới theo tài liệu thiết kế. Phần thưởng: 1.000 và 300 Linh Thạch, 2 Cường Hóa Thạch hạ phẩm, danh vọng Tán Tu +1 | Bạn viết lại, hoặc nhờ `narrative-designer` viết nháp |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 3; [chien-dau.md](dac-ta/chien-dau.md), mục 10 (S11) | Mũi tên và Hỏa Phù nhắm kẻ đứng cao hoặc thấp hơn trên 0,2 m thì bay chếch tới đó. Bay ngang như cũ thì lính trên gò bắn qua đầu người đứng dưới | Đứng thấp là nấp được tên |
| [phong-cach-art.md](phong-cach-art.md), mục 7 (S11) | Chân dung 48×48 phóng 4 lần; bốn chân dung và bốn icon vẽ bằng script, là bản tạm | Ảnh to hơn, vẽ tay (Giai đoạn 3) |
| [am-thanh.md](am-thanh.md) (S11) | Bảy âm mới tổng hợp bằng script: nhiệm vụ mới, xong, chữ thoại, truyền tống, mở rương, mở cửa, kéo cờ | Tìm âm có giấy phép |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 9 | Quái hồi đầy máu khi quay về chỗ cũ | Giữ máu đã mất |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 9 | Chết trong trận boss: Tàn Niệm đặt trước cửa sương | Đúng chỗ chết |
| [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 1 | Mọi xuất thân bắt đầu với món giáp Áo Tử Tù (Phòng ngự 6). Vẻ ngoài thì mỗi người một bộ (QĐ-049) | Mỗi xuất thân một bộ giáp |
| [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 7, 10 | Thiên Phú: 3 cái cố định cho mỗi cảnh giới | Bốc ngẫu nhiên từ nhóm lớn hơn |
| [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 10 | Tẩy Tủy Đan không giới hạn số lần dùng; hồi sinh ở Linh Đài nghỉ gần nhất | Có giới hạn; Linh Đài gần chỗ chết |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 3 | Nhân vật mới đều né "nhanh" (tải dưới 30%): phải đánh thử lại Hà Bá ở S9 khi có giáp nặng | — |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 5, 15 | Bí Kỹ học một lần, lắp được cho mọi vũ khí; Phú Linh đổi toàn bộ sát thương sang một hệ | Mỗi bản một vũ khí; chia đôi sát thương |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 8, 15 | Dược dẫn chỉ tác dụng ở lượt uống đầu sau khi nghỉ | Mọi lượt |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 10, 15 | Đồ rơi chạm là nhặt; bảng rơi có cột `group`, mỗi nhóm rơi tối đa một món | Bấm Tương tác để nhặt |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 9 | Truyền tống chỉ từ Linh Đài, đến nơi tính như đã nghỉ | Không tính là nghỉ |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 14 | Không bỏ được nhiệm vụ chủ tuyến; HUD theo dõi một nhiệm vụ | Theo dõi nhiều nhiệm vụ |
| [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 1, 11 (S12) | Mỗi ô lưu một nhân vật, chỉ tự lưu (QĐ-046); độ khó theo ô lưu, chọn lúc tạo nhân vật, mặc định Tu Sĩ | Lưu tay nhiều bản; độ khó chung |
| [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 1 (S12) | Tắt game lúc đang ngã thì Linh Thạch rơi luôn; vật phẩm truyện còn nằm dưới đất thì tải lại là có sẵn trong túi | Tắt kịp thì giữ được Linh Thạch; món rơi nằm lại đúng chỗ |
| [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 7 (S12) | Tốc độ game 70–100% chỉ làm chậm trận đánh, menu và âm thanh giữ nguyên; màn Cài đặt chia hai cột | Làm chậm cả menu |
| [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 7 (S12) | Không có thanh tốc độ chữ thoại: bấm một lần đã hiện hết câu | Thêm một dòng trong Cài đặt |
| [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 8 (S12) | Thí Luyện, Đánh Hà Bá ở lại màn hình chính tới khi xong đợt chơi thử M1 | Bỏ khỏi bản 0.2.x; chỉ để trong bản debug |
| [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 8 (S12) | Màn Ghi công chưa ghi tên người làm game: bạn cho biết muốn ghi tên gì | Để trống; dùng tên nhóm |
| [chien-dau.md](dac-ta/chien-dau.md), mục 14 (S12) | Tay cầm rung cùng lúc và cùng độ mạnh với màn hình, chỉ khi đang chơi bằng tay cầm | Mỗi sự kiện một kiểu rung riêng |
| [du-lieu.md](du-lieu.md), mục 5.11 (S12) | Đổi độ khó giữa trận thì Khí Huyết của địch đổi theo, giữ nguyên tỉ lệ máu còn lại; "sát thương địch gây" tính cả nước dâng của Hà Bá | Chỉ áp cho quái sinh ra sau đó |
| [phong-cach-art.md](phong-cach-art.md) (S12) | Biểu tượng lưu là một thẻ ngọc giản 48×48 vẽ bằng script, là bản tạm | Vẽ tay (Giai đoạn 3) |
| [phong-cach-art.md](phong-cach-art.md), mục 3 (S12A) | Dáng, màu, phụ kiện của mười hai vẻ ngoài | Bạn nói bộ nào cần đổi; sửa trong `tools/art/build_outfits.gd` |
| [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 1 (S12A) | Con trỏ tới xuất thân nào là chọn luôn người đó; bấm Enter hoặc A thì nhảy tới nút Bắt đầu | Phải bấm mới chọn; bấm thì sang cột bên phải |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 12 (S12A) | Bản đồ nhỏ xoay theo camera, không có phím phóng to; không hiện quái trừ con đang phải hạ. Chưa có bản đồ cả khu (S16-07) | Luôn để hướng bắc ở trên; hiện mọi quái gần |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 12 (S12A) | Người đang có nhiệm vụ mới thì có dấu chấm than trên bản đồ nhỏ, nhưng không có mũi tên chỉ tới | Có thêm dấu trên đầu người đó ngoài thế giới |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 12 (S13) | Đích ở khu khác thì dấu chỉ tới biển sang khu đó, theo đường qua ít khu nhất; lối tắt còn cài then thì không dẫn vào | Dẫn theo đường ít mét nhất |
| [phong-cach-art.md](phong-cach-art.md), mục 7 (S12A) | Bản đồ nhỏ ở góc phải trên; Linh Thạch và nhiệm vụ dời xuống ngay dưới; bảng gợi ý phím sang mép trái | Bản đồ ở góc phải dưới |
| [du-lieu.md](du-lieu.md), mục 5 và 7 | Mọi con số không có trong tài liệu thiết kế là bản v0, chỉnh qua playtest | — |
| [chien-dau.md](dac-ta/chien-dau.md), mục 4 (S12B) | Khung hình, góc quét, bước tiến, đẩy lùi, khựng hình của hai bộ đòn mới và sáu chiêu mới | Chỉnh sau khi đánh thử, sửa trong `data/csv/attacks.csv` |
| [cong-phap.md](dac-ta/cong-phap.md), mục 1 (S12B) | Phép đọc xong tự vào Tâm Khiếu nếu còn đủ khiếu; đọc sách không đòi thuộc tính | Phải tự lắp; đòi thuộc tính mới đọc được |
| [cong-phap.md](dac-ta/cong-phap.md), mục 4 (S12B) | Ba thanh kiếm của Ngự Kiếm Thuật lao ra cách nhau 0,6 giây; bùa chôn có tác dụng sau 0,5 giây, địch tới trong 1,2 m thì nổ | Chỉnh sau khi đánh thử |
| [cong-phap.md](dac-ta/cong-phap.md), mục 1 (S12B) | Tâm Quyết giá 1.500. Hiện chưa ai bán, nên chỉ quyết định tiền nhận được khi bán lại (375) | Bằng Pháp Quyển, 1.200 |
| [cong-phap.md](dac-ta/cong-phap.md), mục 3 (S12B) | Nghịch Triều Kiếm: đang chém trả thì không trúng đòn. Lạc Nham Côn: không có mục tiêu thì nhảy đủ 4 m | Chém trả vẫn bị đánh ngang; nhảy tại chỗ |
| [cong-phap.md](dac-ta/cong-phap.md), mục 4 (S12B) | Ngự Kiếm Thuật: sức mạnh mỗi thanh 50, hạ từ số đã duyệt là 70, để không nhanh gấp đôi các phép khác | Giữ 70 và tăng Linh Lực từ 35 lên 50 |
| [cong-phap.md](dac-ta/cong-phap.md), mục 6 (S12B) | Rương trong trại và rương ven nước chỉ có sách, không kèm món khác | Thêm Linh Thạch hoặc đan |
| [mo-dau.md](dac-ta/mo-dau.md), mục 2 (S12C) | Chín tranh dựng bằng script là bản tạm: sáu tranh của phim, ba tranh của cảnh sao rơi | Giữ tới S15; hoặc thuê vẽ sớm |
| [mo-dau.md](dac-ta/mo-dau.md), mục 3–5 (S12C) | Các câu ghi *(đề xuất)*: lời Giám Trảm Quan, lính canh, Lão Tù, chữ đọc được, phần giữa của thoại Đăng Nhi, lời kể cảnh sao rơi | Sửa thẳng trong bảng rồi báo mình, mình chép vào game |
| [mo-dau.md](dac-ta/mo-dau.md), mục 3 (S12C) | Lão Tù nói chuyện được và có chân dung; nhân vật nữ thì gọi "nha đầu" | Chỉ có một câu lúc còng đứt |
| [mo-dau.md](dac-ta/mo-dau.md), mục 4 (S12C) | Tên bốn chiêu của Đao Phủ: Quét Ngang, Bổ Đầu, Xoay Đao, Nhảy Chém. Không có phase 2, chỉ nói thêm một câu khi còn nửa Khí Huyết | Thêm phase 2 ở S15 |
| [can-bang.md](can-bang.md), mục 4.5 (S12C) | Đao Phủ: công 160 thay cho 200 đã duyệt ở QĐ-057, hệ số ba chiêu nặng 1,15 / 1,3 / 1,1, để người mới trụ được 60–90 giây như đã định | Giữ 200: người mới gục sau 20–50 giây |
| [mo-dau.md](dac-ta/mo-dau.md), mục 3 (S12C) | Thêm một cổng giữa hành lang và sân canh, chỉ mở khi đã lấy vũ khí, để không ai đi vào sân tay không | Bỏ cổng, vào sân tay không cũng được |
| [mo-dau.md](dac-ta/mo-dau.md), mục 1 (S12C) | Màn hỏi "Bắt đầu từ đâu" của nhân vật thứ hai trở đi: lời hỏi và hai nút "Từ Mở đầu", "Thẳng tới Gò Hoang (bản đồ thử)" | Đặt lựa chọn này trong màn tạo nhân vật |
| [mo-dau.md](dac-ta/mo-dau.md), mục 3, 4 (S12C) | Lời giới thiệu Ngục Tốt, Đao Phủ trong Vạn Thú Lục; mô tả Lão Tù, Đăng Nhi; lời từng bước của nhiệm vụ Mở đầu | Sửa thẳng trong `data/csv/` và file nhiệm vụ |
| [mo-dau.md](dac-ta/mo-dau.md), mục 5 (S12C) | Đoạn Kiếm nhặt lên thì vào ô vũ khí thứ hai; vũ khí khởi đầu vẫn ở ô đầu. Riêng Võ Phu thì tải trọng lên 31%, vượt mốc 30%, nên từ né nhanh thành né thường | Chỉ cho vào túi; hoặc hạ cân nặng Đoạn Kiếm từ 3,5 xuống 2,5 để Võ Phu vẫn né nhanh |
| [mo-dau.md](dac-ta/mo-dau.md), mục 6 (S12C) | Nhiệm vụ Mở đầu sáu bước, bước cuối là lên đò, để dấu chỉ đường dẫn tới tận bến | Năm bước, hết ở ngôi sao đầu tiên |
| [hoi-1.md](dac-ta/hoi-1.md), mục 2–6 (S13) | Trọn kịch bản: chuyện đằng sau, mười hai cảnh, lựa chọn và thưởng của từng nhiệm vụ | Sửa thẳng trong file; chưa có dòng thoại nào được chép vào game |
| [hoi-1.md](dac-ta/hoi-1.md), mục 8 (S13) | Tên mới của Hồi 1 | Cột "Cách khác" ở mục đó |
| [hoi-1.md](dac-ta/hoi-1.md), mục 5 (S13) | Phi Ngư chưa nói giới tính; thoại tránh "chàng", "nàng" | Chốt khi làm chân dung (S19) |
| [khu-hoi-1.md](dac-ta/khu-hoi-1.md), mục 4 (S13) | Bố cục sáu khu, chỗ đặt quái, rương, chỗ hái | Đi thử rồi nói chỗ nào dài, trống, lạc |
| [khu-hoi-1.md](dac-ta/khu-hoi-1.md), mục 5 (S13) | Sáu khu có 74 con quái, kinh tế Hồi 1 cần khoảng 250. Để nguyên tới S16 | Thêm quái; hoặc nâng Linh Thạch mỗi con; hoặc dồn vào thưởng nhiệm vụ |
| [chien-dau.md](dac-ta/chien-dau.md), mục 16 (S13) | Mọi con số của sáu hiệu ứng: điểm tích 20 mỗi nhát, ngưỡng 60/120/180/250, thời gian, phần trăm Khí Huyết | Chỉnh sau khi đánh thử, sửa ở tab `statuses` và các khóa `status_*` của tab `balance` |
| [chien-dau.md](dac-ta/chien-dau.md), mục 16 (S13) | Trúng độc, thiêu đốt không giết được người chơi, còn lại ít nhất 1 Khí Huyết | Chết được như mọi sát thương |
| [chien-dau.md](dac-ta/chien-dau.md), mục 16 (S13) | Trong trận boss, người chơi gục trước thì thua, dù boss sắp chết cháy. Để boss chết lúc người chơi đang nằm thì đồ nó rơi ra mất theo khi đổi khu | Cùng chết thì tính thắng, và giữ lại đồ rơi |
| [nhac-demo.md](nhac-demo.md), mục 5 (S13) | CQ-21: nghe thử, hợp ít nhất ba trong năm chỗ thì mua gói 17 USD; gửi thư hỏi giá ba người viết; quyết thuê hay không sau cổng M3 | Thuê cả năm bài ngay; giữ bản tổng hợp |
| [phat-hanh-demo.md](phat-hanh-demo.md), mục 5 (S13) | Không làm trang cửa hàng riêng cho Demo, để nút tải nằm trên trang game | Làm trang riêng, phải có trailer và năm ảnh riêng |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 3.2 (S14) | Mọi chỉ số và đòn của Lau Lang, Độc Thiềm, Thủy Mãng, Thủy quỷ | Chỉnh sau khi đánh thử, sửa ở `enemies.csv`, `attacks.csv` |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 3.2 (S14) | Ma thú đánh trúng thì hồi 6% Khí Huyết tối đa (`ma_thu_heal`) | 3% cho dễ hơn; hoặc hồi theo sát thương gây ra |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 3.2 (S14) | Lau Lang chạy 5,5 m/giây, nhanh hơn người chơi (5): không chạy thoát được, phải đánh | 4,8 m/giây để chạy thoát được |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 3.3 (S14) | Bảng rơi của bốn loài mới và của Chấp Pháp Sứ | Chỉnh khi tính lại kinh tế Hồi 1 ở S16 |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 4 (S14) | Tên tinh anh: Chấp Pháp Sứ, Lau Lang đầu đàn, Lão Độc Thiềm, Thủy Mãng vảy đen, Thủy quỷ thổi sáo; tên chiêu: Liên Hoàn Đao, Tam Liên Tiễn, Liên Vồ, Nổ Độc, Phun Hàn Thủy, Tiếng Sáo Gọi Hồn | Sửa thẳng ở cột `name` của `enemies.csv`; tên chiêu chưa hiện trong game |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 4 (S14) | Lời giới thiệu tám trang mới trong Vạn Thú Lục, và lời mới của Thủy quỷ | Sửa cột `bestiary_text` của `enemies.csv` |
| [can-bang.md](can-bang.md), mục 6.1 (S14) | Bảng mười hai đợt Thí Luyện | Sửa trong `data/waves/thi_luyen.tres` |
| [phong-cach-art.md](phong-cach-art.md), mục 3 (S14) | Dáng, màu bốn loài và món nhận ra của sáu tinh anh | Chỉnh sau khi xem trong game |
| [am-thanh.md](am-thanh.md), mục 10, 13 (S14) | Khoảng hai chục âm của bốn loài, tiếng vung đại đao và côn: đều tổng hợp bằng script, bản tạm | Thay bằng bản thu thật ở S19 |

## 5. Thêm một quyết định

Thêm một dòng vào bảng mục 1 (số tiếp theo), hoặc chuyển một câu hỏi từ mục 2 lên mục 1 khi đã chốt. Quyết định cần giải thích dài thì thêm mục con ngay dưới bảng:

```markdown
### QĐ-0xx · Tên ngắn
- **Trạng thái:** Đã chốt (dd/mm/yyyy)
- **Bối cảnh:** vấn đề gì, vì sao phải chọn
- **Các phương án:** …
- **Quyết định:** …
- **Hệ quả:** phải sửa gì, tài liệu nào
```
