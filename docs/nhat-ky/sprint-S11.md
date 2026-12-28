# Nhật ký sprint S11 — Nhiệm vụ, hội thoại, cờ thế giới, danh vọng

> **Thời gian:** 17/05 – 30/05/2027 · GĐ2 · 29,5 giờ dự kiến. Làm sớm: 28/12/2026, trong lúc S3 đến S10 đang chờ bạn chơi thử.
> **Mục đích:** theo dõi giờ thực tế, trạng thái từng việc, ghi chú các buổi làm và review cuối sprint.
> **Kế hoạch:** [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), mục S11. Chỗ đã được thay: [quyet-dinh.md](../quyet-dinh.md), mục 1.
> **Demo cuối sprint:** ba nhiệm vụ mẫu chạy từ lúc nhận tới lúc trả, có lựa chọn đổi Đạo Tâm.
> **Cập nhật:** 28/12/2026

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S11-01 | QuestManager: mục tiêu, trạng thái, phần thưởng | 6 | | Chờ test | `autoload/quest_manager.gd`; bảy loại mục tiêu, bước tùy chọn, rẽ nhánh theo lựa chọn |
| S11-02 | Nhật ký nhiệm vụ, gợi ý trên HUD | 3 | | Chờ test | `ui/quest/`; mở từ menu Tạm dừng, theo dõi một nhiệm vụ |
| S11-03 | Dialogue Manager, khung thoại, lệnh gọi `GameState` | 5 | | Chờ test | Addon 4.3.0; `ui/dialogue/dialogue_box.gd` |
| S11-04 | Cờ thế giới, vật thể bền vững | 3 | | Chờ test | `PersistentObject`; rương, lối tắt, cột cờ |
| S11-05 | Danh vọng phe 0–4 | 2 | | Chờ test | `factions.csv` có sáu phe, ba hội; xem bằng F2 và lệnh `rep` |
| S11-06 | Truyền tống giữa các Linh Đài | 3 | | Chờ test | `main.tscn`, `SceneManager`, `ui/menus/travel_menu.gd`; kèm biển chỉ đường đi bộ sang khu bên |
| S11-07 | NPC cơ bản | 2 | | Chờ test | `actors/npcs/npc.gd`; đổi chỗ theo truyện bằng `WorldCondition` |
| S11-08 | Ba nhiệm vụ mẫu kèm thoại | 4 | | Chờ test | `data/quests/`, `dialogue/test/`, khu Gò Hoang (`levels/test/test_systems.tscn`) |
| S11-09 | Khung chân dung tạm | 1,5 | | Chờ test | Bốn ảnh 48×48 vẽ bằng `tools/art/build_portraits.gd` |
| | **Tổng** | **29,5** | | | |

## 2. Thứ tự làm

Kế hoạch đã duyệt (28/12): bạn cho làm hết S11 theo đề xuất, báo lại khi xong, kể cả cài hay tải gì.

1. S11-04, S11-05, S11-01: cờ, danh vọng trong `GameState`, rồi `QuestManager`.
2. S11-03, S11-07, S11-09: addon, khung thoại, NPC, chân dung.
3. S11-06: `main.tscn`, `SceneManager`, truyền tống, biển chỉ đường.
4. S11-08, S11-02: khu Gò Hoang, ba nhiệm vụ, nhật ký, HUD.
5. Bài thử, rà soát độc lập, tài liệu.

## 3. Việc bạn cần thử hoặc quyết

Mở game (F5 trong Godot) → Tạo nhân vật: vào thẳng khu Gò Hoang. Bản 0.1.0 đã gửi người chơi thử chưa có khu này.

**A. Chủ tuyến "Gò Hoang"** (tự nhận khi vào khu)

| Làm | Đúng thì thấy |
|---|---|
| Vừa vào khu | Báo "Nhiệm vụ mới: Gò Hoang"; dưới số Linh Thạch có tên nhiệm vụ và việc cần làm |
| Tới Lão Ngư ở bến, bấm Tương tác | Ông quay mặt về bạn, khung thoại có chân dung, chữ hiện dần |
| Qua cầu ván, lên gò, hạ ba lính Chấp Pháp | Số đếm 1/3, 2/3, 3/3 dưới số Linh Thạch |
| Dựng cờ trên gò, quay về báo tin | Cờ kéo lên có tiếng; báo hoàn thành, +1.000 Linh Thạch, danh vọng Tán Tu "Quen Mặt" |

**B. "Tiếng Sáo Trong Lau"** (nhận từ Dân Chài, đi về bãi lau phía tây)

| Làm | Đúng thì thấy |
|---|---|
| Vào bãi lau | Thủy quỷ hiện ra (bản tạm: Thủy tặc đổi màu, trâu hơn) |
| Hạ nó, nói chuyện với hồn cô gái, chọn một trong hai | Báo Đạo Tâm +10 hoặc −10; hồn tan đi, không chọn lại được |
| Về kể lại | Lời của Dân Chài khác nhau theo lựa chọn |

**C. "Bàn Tay Sắt"** (nhận từ Thiết Tý ở chợ). Gom ba Hắc Thiết, giao, rồi mời về trại. Chưa dựng cờ thì y không theo; dựng rồi thì y nhận lời, đi khuất rồi quay lại sẽ thấy y ở trên gò.

**D. Rương, lối tắt, truyền tống**

| Làm | Đúng thì thấy |
|---|---|
| Mở rương ở góc tây bắc khu; gỡ then cửa cầu phía đông (chỉ gỡ được từ phía bắc); nghỉ ở Linh Đài | Rương vẫn mở, cửa vẫn thông |
| Thắp cả hai Linh Đài, chọn Truyền tống | Đi được hai chiều; tới nơi thì máu đầy, quái đứng lại |
| Đi theo biển "Bến Lau", hạ Hà Bá, quay về | Giữ nguyên máu và đồ; nhiệm vụ đang làm không mất |

**E. Tay cầm thật.** Đi hết A tới D chỉ bằng tay cầm; máy mới chỉ giả lập được nút bấm.

**F. Nhìn và nghe:** khung thoại và chân dung, bốn người, gò và cầu, rương, cửa, cột cờ, bốn icon, bảy âm mới. Chưa ai nhìn khu Gò Hoang trong game thật.

**G. Đọc lời thoại:** `dialogue/test/`, bốn file ngắn, viết mới theo tài liệu thiết kế. Sửa thẳng trong file hoặc trong tab Dialogue của Godot.

**H. Duyệt đề xuất:** các dòng "(S11)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4. Quan trọng nhất: thế giới vẫn chạy khi đang nói chuyện, chủ tuyến tự nhận, và biển chỉ đường không tính là nghỉ.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 28/12/2026 | | Mở S11; S11-01 đến S11-09: nhiệm vụ, hội thoại, cờ, danh vọng, truyền tống, khu Gò Hoang, chân dung, icon, âm, năm bài thử mới; rà soát độc lập rồi sửa (mục 6); tài liệu | Chỉ chạy `--headless`, không mở cửa sổ game lần nào. Tải addon Dialogue Manager 4.3.0 từ GitHub (zip 0,26 MB, bung ra 1,1 MB trong `addons/`, giấy phép MIT); không cài gì vào máy |
| | | | |

## 5. Số đo và kiểm tra

- **Bài thử:** 44 bài, 2.557 mục đều đạt (28/12, sau khi sửa điểm rà soát). Mới: `test_quests`, `test_dialogue`, `test_world`, `test_quest_log`, `test_sample_quests`. `test_shake_pixels` chưa chạy vì cần mở cửa sổ game.
- **`check-project`:** 284 script, 375 scene và resource, 0 lỗi, 0 cảnh báo; mở thử `main.tscn`, màn hình chính, Gò Hoang, Hà Bá, Thí Luyện không lỗi.
- **Importer:** 196 file khớp CSV, 0 lỗi. 9 cảnh báo cũ: ba cảnh giới Giai đoạn 3 mà các Thiên Phú sau trỏ tới.
- **Bản xuất release** (`build/s11/`, 107 MB, không commit): đọc từ gói thì vào được Gò Hoang, ba người ở bến và chợ có lời và chân dung, đủ ba nhiệm vụ, có kèm giấy phép của addon. Kiểm bằng `--headless`, chưa ai chơi bản này.
- **Bảng tính:** dựng lại đủ 29 tab.
- **Bố cục:** nhật ký nhiệm vụ, truyền tống, khung thoại, Tạm dừng, Linh Đài ở 1600×1080 và 1920×1080: không gì tràn khung.
- **Đường đi:** từ đầu khu Gò Hoang đi bộ tới được mọi người, mọi trạm, điểm hái, rương, Linh Đài; người và quái lên xuống gò được bằng cả bậc đá và dốc đất.

## 6. Lỗi

Rà soát độc lập (28/12): không có P0, ba điểm P1, ba điểm P2, sáu điểm P3 và một điểm nghi ngờ. Đã sửa hết.

| Mức | Lỗi | Cách sửa |
|---|---|---|
| P1 | Hồn cô gái đứng sẵn trong bãi lau từ đầu game, và hiện lại sau mỗi lần nghỉ | Vắng mặt là ẩn ngay; chỉ lúc đang tan mới còn thấy |
| P1 | Chết khi lội nước sâu ở trận Hà Bá rồi hồi sinh ở khu khác thì chạy chậm mãi | Rời khu thì nước trả lại tốc độ |
| P1 | Người chơi gục rồi boss mới chết, hồi sinh ở khu khác: mất hẳn Tinh Hạch, không đột phá được | Sắp bỏ khu thì vật phẩm truyện chưa nhặt vào thẳng túi |
| P2 | Rời khu giữa trận boss: camera lệch, thanh boss có thể đứng mãi | Rời khu thì trận coi như chưa có |
| P2 | Hạ lính từ dưới chân gò, trước khi lên tới nơi, thì thiếu một con để hạ, phải đi nghỉ | Lên tới gò thì lính đã chết đứng dậy lại |
| P2 | File thoại viết sai, không câu trả lời nào được phép, thì người chơi kẹt trong khung thoại | Báo lỗi rồi đóng khung |

Mỗi lỗi về hành vi có ca thử; với năm điểm (hồn cô gái, nước sâu, Tinh Hạch, thanh boss, phép đang bay lúc đổi khu), bỏ bản sửa đi thì bài thử báo hỏng đúng chỗ.

Tự tìm ra khi kiểm:

- Lính đứng trên gò cao 1 m bắn qua đầu người đứng dưới, Hỏa Phù cũng vậy: đạn vốn chỉ bay ngang. Nay bay chếch khi hai bên đứng cao thấp khác nhau.
- Đi theo biển chỉ đường in lỗi vật lý, vì người chơi bị đóng băng giữa nhịp của chính họ. Đã lùi việc đó sang cuối nhịp.
- Font chưa có dấu ✓ trong nhật ký nhiệm vụ; đổi sang √. `test_dialogue` nay soát mọi chữ trong thoại và nhiệm vụ.
- Addon Dialogue Manager để sót vài vùng nhớ lúc editor thoát, `check-project` đếm nhầm thành lỗi. Đã cho script bỏ qua riêng loại dòng đó.
- Bản xuất chưa kèm giấy phép của addon. Đã thêm `addons/*/LICENSE` vào bộ lọc xuất.

## 7. Checklist cuối sprint

- [x] Ba nhiệm vụ mẫu chạy từ nhận tới trả, có lựa chọn đổi Đạo Tâm: `test_sample_quests`, `test_dialogue`.
- [x] Rương và lối tắt đã mở giữ nguyên sau khi nghỉ: `test_world`.
- [x] Truyền tống được giữa các Linh Đài đã khám phá: `test_world`, `test_quest_log`.

## 8. Review S11 (bản nháp)

- **Đã xong:** cả chín việc, đều "Chờ test".
- **Giờ dự kiến / thực tế:** 29,5 / chưa ghi.
- **Bằng chứng demo:** `test_sample_quests` đi bộ, nói chuyện, chọn, giao đồ, dựng cờ như người chơi, theo hai thứ tự khác nhau. Bạn tự làm theo mục 3.
- **Điều học được:** khu có chỗ cao chỗ thấp làm lộ lỗi mà sân phẳng không thấy (tên bay qua đầu, đường đi qua bậc đá); khu mới nào cũng nên có chênh độ cao.
- **Rủi ro còn lại:** chưa ai nhìn khu Gò Hoang và khung thoại trong game thật; chưa có lưu game nên tắt là mất tiến độ nhiệm vụ.
- **Tiếp theo:** S12, lưu và tải, cổng M2. Có kết quả chơi thử của S6 thì làm S6-03 trước.

## 9. Bàn giao

- Ngày 28/12/2026: S11-01 đến S11-09 code xong, "Chờ test". Bối cảnh cho S12: [context.md](../context.md).
- Việc kế tiếp của bạn: mục 3 ở trên; mục 3 của [sprint-S10.md](sprint-S10.md), [sprint-S09.md](sprint-S09.md), [sprint-S08.md](sprint-S08.md), [sprint-S07.md](sprint-S07.md) và [sprint-S06.md](sprint-S06.md) nếu chưa làm.
- Ngày 28/12/2026, rà soát lại S1–S11 rồi sửa bốn lỗi, chưa commit: buff hết giờ làm mất điểm đang dồn ở Tinh Đồ; tín vật Túi Linh Thạch bị ghi là chưa dùng được; dòng báo trên HUD tắt sớm khi vừa đứng dậy hay nói chuyện xong; món đang mặc bị tính là nguyên liệu. Ca thử nằm trong `test_progress`, `test_character`, `test_crafting`; `test_dialogue` giờ đợi HUD báo hết thay vì chờ cứng 200 nhịp.
- Muốn sang S12 thì gõ `/next-sprint`.
