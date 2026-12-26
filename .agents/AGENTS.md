# Thiên Mạc: quy tắc cho trợ lý AI

Action RPG 2.5D pixel kiểu HD-2D về tu tiên cổ trang. Godot 4.8 bản Standard, GDScript có kiểu tĩnh. Một người làm, bán thời gian, trên Windows.

`docs/` là căn cứ để làm. File này chỉ ghi điều cần nhớ ở mọi phiên và chỗ để tra.

## Làm việc với người dùng

- Trả lời bằng tiếng Việt có dấu, gọi người dùng là "bạn".
- **Người dùng duyệt trước mọi thay đổi.** Nêu ngắn gọn sẽ tạo, sửa, xóa, tải hay cài gì, rồi chờ đồng ý. Một lần đồng ý tính cho cả kế hoạch đã nêu; phát sinh ngoài kế hoạch thì hỏi lại. Yêu cầu đã chỉ đích danh thay đổi ("xóa file X", "đổi số này thành 6") thì làm luôn.
- **Ghi bàn giao thì không cần hỏi.** Mục "Bàn giao" trong nhật ký sprint và file `docs/context.md` là phần kết của việc đã duyệt: tự viết, rồi nói đã ghi gì.
- **Git.** Mặc định chỉ chạy lệnh đọc (`git status`, `git diff`, `git log`). Khi người dùng yêu cầu rõ ràng Claude commit và/hoặc push hộ, được chạy các lệnh đó sau khi kiểm tra thay đổi và tóm tắt nội dung sẽ commit. Không tự đổi `user.name`, `user.email` hay remote; dùng danh tính Git đã có của người dùng. Không thêm `Co-Authored-By`, `Claude-Session` hoặc dòng nhận diện Claude vào commit/PR.
- Mỗi lần một việc trong kế hoạch sprint. Thấy vấn đề ngoài phạm vi thì nêu ra, không tự sửa.
- Số cân bằng, tên riêng, cốt truyện chưa có trong `docs/` thì hỏi, không tự đặt.
- Chỉ nói "chạy được" khi đã chạy. Phần cần mắt nhìn, tay cầm hoặc bản build thì ghi rõ là người dùng phải thử.

## Đọc ít mà đủ

Mở phiên làm sprint thì đọc hai thứ: bối cảnh và kế hoạch của sprint đó. Một lệnh in cả hai:

- `<context> sprint S5`: `docs/context.md`, tiến độ, bàn giao của phiên trước, kế hoạch S5, chỗ kế hoạch bị thay, câu hỏi còn mở. **Bắt đầu bằng lệnh này.**
- `<context> spec S5`: đúng các mục đặc tả S5 cần.
- `<context> doc kien-truc 6-8`: vài mục của một tài liệu. Bỏ số mục thì in mục lục.
- `<context> code`: mỗi script một dòng. `<context> code actors/enemies combat`: signal, biến, hàm công khai của các script đó.

`<context>` là `<godot> --headless --no-header --path . --script .agents/skills/start-task/scripts/context.gd --`.

- Không mở cả file trong `docs/` khi chỉ cần một mục; không đọc nhật ký sprint cũ, vì điều còn đúng đã nằm trong `docs/context.md`.
- Xem `code` trước, rồi chỉ mở file sẽ sửa và file nó gọi thẳng tới.
- Mỗi phiên làm một nhóm 2–4 việc, theo mục "Thứ tự làm" của nhật ký. Xong nhóm thì ghi "Bàn giao" và mời người dùng mở phiên mới.
- Ngữ cảnh vừa bị nén: chạy lại `sprint S5`, mở lại file đang sửa dở, rồi làm tiếp. Không đọc lại từ đầu.

## Quy trình

| Khi | Skill | Kết quả |
|---|---|---|
| Mở phiên làm sprint, hoặc bắt đầu một việc | `start-task S5`, `start-task S5-05` | Kế hoạch của nhóm việc, chờ duyệt |
| Viết, sửa code hoặc scene | `godot-code` | Đúng quy ước dự án, đúng API 4.8 |
| Sau mỗi lần sửa | `check-project` | Không còn dòng `LỖI` |
| Xong một việc hoặc một nhóm việc | `finish-task S5-05` | Rà soát, cập nhật nhật ký, ghi bàn giao, gợi ý commit |
| Hết sprint | `next-sprint` | Review sprint cũ, `docs/context.md` mới, nhật ký sprint mới |

## Lệnh

`<godot>` là `E:/Tools/Godot/4.8-stable/Godot_v4.8-stable_win64_console.exe`. Chạy từ thư mục gốc dự án.

- Kiểm tra cả dự án: `<godot> --headless --path . --script .agents/skills/check-project/scripts/check_project.gd`
- Nhập dữ liệu sau khi sửa `data/csv/`: `<godot> --headless --path . --script tools/data/run_import.gd` (`-- --check` thì chỉ so)
- Mở một scene để chơi thử: `<godot> --path . res://levels/test/test_marsh.tscn`

## Tra ở đâu

| Cần biết | Mở |
|---|---|
| Dự án đang có gì, dễ vấp ở đâu, việc còn treo | `docs/context.md` |
| Việc của sprint, "xong khi", tiến độ | Lệnh `sprint S5` |
| Đặc tả sprint này cần | Lệnh `spec S5`, lấy theo bảng ở `docs/README.md`, mục 3 |
| Thư mục, autoload, signal, component, state machine, layer, Input Map | `docs/kien-truc.md` |
| Đặt tên, GDScript, git, định nghĩa "xong", cách viết tài liệu | `docs/quy-uoc.md` |
| Tên trong code của một thuật ngữ | `docs/thuat-ngu.md` |
| ID, cột dữ liệu, công thức, con số | `docs/du-lieu.md` |
| Hành vi từng hệ thống, chỉ tiêu chấp nhận | `docs/dac-ta/` |
| Điều đã chốt, câu hỏi còn mở | `docs/quyet-dinh.md` |
| Test, phím debug, xuất build, số phiên bản | `docs/kiem-thu.md` |
| Hình ảnh; âm thanh | `docs/phong-cach-art.md`; `docs/am-thanh.md` |

- Hai tài liệu nói khác nhau: theo `quyet-dinh.md` trước, rồi đặc tả và `kien-truc.md`, rồi kế hoạch sprint, cuối cùng là `thiet-ke.md`. Báo cho người dùng chỗ lệch.
- `docs/thiet-ke.md` dài hơn 90 KB và mục không đánh số: dò từ khóa rồi đọc quanh chỗ đó.

## Luật code hay bị phá

- Ghi kiểu cho mọi biến, tham số, giá trị trả về. Thụt lề bằng tab. Chú thích bằng tiếng Việt có dấu.
- Số cân bằng nằm trong Resource (`BalanceConfig`, `AttackData`…), không viết trong code. Sửa số ở `data/csv/` rồi nhập, đừng sửa thẳng `.tres`: lần nhập sau sẽ ghi đè.
- Chỉ autoload `TimeScale` được gán `Engine.time_scale`. Thời gian gameplay cộng bằng `delta`.
- Node cha gọi hàm của node con, node con báo lên bằng signal, hệ thống ở xa nhau nói qua `EventBus`.
- Dữ liệu cần lưu chỉ đổi qua hàm của `GameState`. Resource dùng chung thì `duplicate()` trước khi sửa lúc chạy.
- Thêm autoload, signal của `EventBus`, physics layer hay hành động Input Map thì sửa bảng trong `docs/kien-truc.md` trước. Thuật ngữ mới thì thêm vào `docs/thuat-ngu.md` trước.

## Dễ vấp

- Godot 4.8 ra tháng 12/2026, có thể mới hơn dữ liệu huấn luyện của bạn. Không chắc một hàm hay thuộc tính thì tra theo skill `godot-code`, đừng đoán.
- Code mẫu trong kế hoạch sprint thụt lề bằng dấu cách, và vài chỗ đã bị thay (`docs/quyet-dinh.md`, mục 1).
- Godot editor đang mở giữ bản của nó trong bộ nhớ, nên lưu từ editor sẽ ghi đè `project.godot` hoặc `.tscn` vừa sửa từ ngoài. Nhắc người dùng lưu và đóng dự án trước khi sửa hai loại file này.
- `.godot/` là cache, không sửa tay. File `.uid`, `.import` đi cùng file gốc: chuyển hay xóa thì làm cả cặp, và đều phải commit.

## Sửa bộ quy tắc này

- Nội dung skill nằm ở `.agents/skills/`. `.claude/skills/` chỉ trỏ sang đó, nên thêm hoặc đổi tên skill thì sửa ở cả hai nơi.
- Tên skill, tên agent và tên file của chúng đặt bằng tiếng Anh; nội dung viết bằng tiếng Việt.
