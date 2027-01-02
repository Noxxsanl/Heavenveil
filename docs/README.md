# Tài liệu dự án — Thiên Mạc

> **Mục đích:** mục lục mọi tài liệu; đọc gì trước; sprint nào cần mở tài liệu nào.
> **Dùng khi:** mới vào dự án; đầu mỗi sprint; khi không nhớ một quy tắc nằm ở đâu.
> **Cập nhật:** 02/01/2027

## 1. Danh sách tài liệu

**Kế hoạch gốc** (giữ nguyên văn; chỗ đã được thay ghi ở [quyet-dinh.md](quyet-dinh.md), mục 1)

| File | Nội dung |
|---|---|
| [thiet-ke.md](thiet-ke.md) | Tài liệu thiết kế game: tầm nhìn, thế giới, các Hồi, chiến đấu, xây dựng nhân vật, vật phẩm, kỹ thuật; kế hoạch tới hết Hồi 2 |
| [sprint-gd0-gd2.md](sprint-gd0-gd2.md) | Kế hoạch 12 sprint S1–S12 (14/12/2026 – 13/06/2027), cổng M0, M1, M2; phụ lục quy ước, định nghĩa "xong", mẫu review, thứ tự cắt giảm |
| [sprint-gd3-gd4.md](sprint-gd3-gd4.md) | Kế hoạch 40 sprint (01/01/2027 – 09/01/2028): S12A–S12C sửa nền sau chơi thử, rồi S13–S49 từ Demo tới hết Hồi 5, cổng M3 tới M7; câu hỏi CQ-12 tới CQ-22; thứ tự cắt giảm. Đề xuất, chờ duyệt |

**Nền tảng**

| File | Nội dung |
|---|---|
| [context.md](context.md) | Bối cảnh hiện tại: đã có gì, nằm ở đâu, cách thêm, dễ vấp, việc còn treo. Viết lại mỗi khi xong một sprint |
| [SETUP.md](SETUP.md) | Cài môi trường trên Windows; tạo dự án Godot và repo |
| [quy-uoc.md](quy-uoc.md) | Quy ước đặt tên, GDScript, scene, Git, nhịp sprint và nhật ký, tài liệu |
| [thuat-ngu.md](thuat-ngu.md) | Thuật ngữ trong game ↔ tiếng Anh ↔ tên trong code; quy tắc chữ hiển thị và văn phong thoại |
| [quyet-dinh.md](quyet-dinh.md) | Sổ quyết định; câu hỏi cần chốt và hạn chốt; lịch nghỉ Tết 2027 |

**Kỹ thuật**

| File | Nội dung |
|---|---|
| [kien-truc.md](kien-truc.md) | Thư mục, scene gốc, autoload, EventBus, component, state machine, luồng đòn đánh, `TimeScale`, Resource, modifier, physics layer, Input Map, ngân sách hiệu năng |
| [du-lieu.md](du-lieu.md) | Bảng tính → CSV → `.tres`; ID và tiền tố; cột của từng tab; công thức; hằng số cân bằng |
| [can-bang.md](can-bang.md) | Bảng cân bằng: thuộc tính và chỉ số dẫn xuất, giá lên cấp C(L), Linh Thạch theo Hồi (S1-11), số tính từ công thức của `du-lieu.md`; nhịp chiêu và thời lượng trận Hà Bá đo bằng máy (S5-10); bảng đợt Thí Luyện và bảng "người chơi nói gì thì chỉnh số nào" (S6-04) |
| [bang-can-bang.xlsx](bang-can-bang.xlsx) | Bảng tính dựng từ `data/csv/`: mọi tab dữ liệu và năm tab tự tính (đường cong, công vũ khí, kinh tế, thời lượng đòn). Cách dùng: [du-lieu.md](du-lieu.md), mục 1 |
| [kiem-thu.md](kiem-thu.md) | Test tự động, cảnh thử, phím và lệnh debug, lệnh chụp ảnh mọi khu, smoke test, xuất bản build, báo lỗi, đánh số phiên bản |

**Đặc tả hệ thống** (`dac-ta/`)

| File | Sprint | Nội dung |
|---|---|---|
| [chien-dau.md](dac-ta/chien-dau.md) | S3–S6, S13 | Trạng thái người chơi, bộ đệm phím, thông số đòn kiếm, né, Né Chuẩn, Thể Lực, Thế, hồ lô, nhắm mục tiêu, phản hồi trúng đòn, báo đòn, hiệu ứng trạng thái |
| [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md) | S4–S5, S14 | EnemyBase, sáu loài của Hồi 1 và bảng rơi, sáu tinh anh, BossBase, Hà Bá bản khối xám |
| [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md) | S5, S8 | Tạo nhân vật, Linh Đài, Tàn Niệm, Tinh Đồ, cảnh giới, Thiên Phú, Tẩy Tủy Đan |
| [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md) | S9–S10 | Túi đồ, ô trang bị, tải trọng, Bí Kỹ, Phú Linh, vòng chọn, Lò Rèn, Đan Phòng, cửa hàng, rơi đồ, Vạn Thú Lục, dữ liệu thử |
| [mo-dau.md](dac-ta/mo-dau.md) | S12C | Kịch bản và cách chạy của Mở đầu: phim, Trảm Tiên Đài, Đao Phủ, Phù Quan Trạch, thoại, nhiệm vụ, cờ |
| [cong-phap.md](dac-ta/cong-phap.md) | S12B | Sách công pháp, hai chiêu trên một vũ khí, chiêu và phép mới, tâm pháp, chỗ nhặt ở bản thử |
| [hoi-1.md](dac-ta/hoi-1.md) | S13 | Kịch bản Hồi 1: từng cảnh, chủ tuyến, ba huynh đệ, phụ tuyến, giọng từng người, tên mới, cờ |
| [khu-hoi-1.md](dac-ta/khu-hoi-1.md) | S13 | Tám khu của Demo: hình, chỗ nào có gì, số phút; cách viết sơ đồ chữ và công cụ dựng khu |
| [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md) | S11 | Nhiệm vụ, QuestManager, hội thoại, cờ thế giới, Đạo Tâm, danh vọng, truyền tống, 3 nhiệm vụ mẫu |
| [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md) | S6, S12 | Ô lưu, cấu trúc save, ghi an toàn, chuyển đổi phiên bản, cài đặt, menu, build tự động |

**Art, âm thanh, người chơi**

| File | Nội dung |
|---|---|
| [phong-cach-art.md](phong-cach-art.md) | Dựng hình pixel, mật độ pixel, bảng màu, nhân vật 3D toon, animation, khối, ánh sáng, UI, kiểm tra asset |
| [am-thanh.md](am-thanh.md) | Bus, `AudioManager`, âm 3D, âm báo gameplay, danh sách SFX và nhạc, moodboard, nguồn và giấy phép |
| [playtest.md](playtest.md) | Tổ chức chơi thử cho cổng M1 và M2: kịch bản, phiếu hỏi, tổng hợp |
| [huong-dan-choi-thu.txt](huong-dan-choi-thu.txt) | Hướng dẫn cho người chơi thử, đi kèm bản build trong file zip |
| [nhac-demo.md](nhac-demo.md) | Nhạc cho Demo: năm bài cần có, yêu cầu, bốn phương án kèm giá, thư hỏi giá tiếng Việt và tiếng Anh |
| [phat-hanh-demo.md](phat-hanh-demo.md) | Phát hành Demo: mở Steamworks, phí, thuế, trang cửa hàng, itch.io, trailer, mốc tính ngược |

**Nhật ký** (`nhat-ky/`): mỗi sprint một file: [S1](nhat-ky/sprint-S01.md), [S2](nhat-ky/sprint-S02.md), [S3](nhat-ky/sprint-S03.md), [S4](nhat-ky/sprint-S04.md), [S5](nhat-ky/sprint-S05.md), [S6](nhat-ky/sprint-S06.md), [S7](nhat-ky/sprint-S07.md), [S8](nhat-ky/sprint-S08.md), [S9](nhat-ky/sprint-S09.md), [S10](nhat-ky/sprint-S10.md), [S11](nhat-ky/sprint-S11.md), [S12](nhat-ky/sprint-S12.md), [S12A](nhat-ky/sprint-S12A.md), [S12B](nhat-ky/sprint-S12B.md), [S12C](nhat-ky/sprint-S12C.md), [S13](nhat-ky/sprint-S13.md), [S14](nhat-ky/sprint-S14.md); kết quả chơi thử ghi vào [playtest-M1.md](nhat-ky/playtest-M1.md) (đã có mẫu), `playtest-M2.md`.

**Devlog** (`devlog/`): bài viết cho người theo dõi dự án, đăng ra ngoài; [devlog-00.md](devlog/devlog-00.md), [devlog-01.md](devlog/devlog-01.md). Ảnh dùng trong tài liệu nằm ở `anh/`.

**Ở thư mục gốc:** [README.md](../README.md), [CHANGELOG.md](../CHANGELOG.md), [CREDITS.md](../CREDITS.md).

## 2. Đọc theo thứ tự nào

**Người mới vào dự án**

1. [README.md](../README.md) ở thư mục gốc.
2. [thiet-ke.md](thiet-ke.md): "Tóm tắt một trang" và "Tầm nhìn & trụ cột thiết kế".
3. [sprint-gd0-gd2.md](sprint-gd0-gd2.md), mục 1: lịch và cột mốc.
4. [SETUP.md](SETUP.md), rồi [quy-uoc.md](quy-uoc.md).
5. [kien-truc.md](kien-truc.md), mục 1–8.
6. [thuat-ngu.md](thuat-ngu.md) và [du-lieu.md](du-lieu.md): tra khi cần, không cần đọc hết.

**Đầu mỗi sprint**

1. Đọc [context.md](context.md): dự án đang có gì.
2. Đọc phần sprint đó trong [sprint-gd0-gd2.md](sprint-gd0-gd2.md) và câu hỏi sắp tới hạn ở [quyet-dinh.md](quyet-dinh.md), mục 2.
3. Đọc các mục ở hàng của sprint đó trong bảng mục 3.
4. Tạo file nhật ký `nhat-ky/sprint-SNN.md` từ khung của sprint gần nhất, chia việc thành nhóm.

Script `.agents/skills/start-task/scripts/context.gd` in sẵn: `sprint S5` cho bước 1 và 2, `spec S5` cho bước 3. Cách gọi ghi ở đầu file.

## 3. Sprint → tài liệu

Lệnh `spec` của `context.gd` đọc bảng này, nên ghi đúng số mục và ngăn các tài liệu bằng dấu `;`. Tài liệu không ghi mục thì lệnh chỉ in mục lục.

| Sprint | Tài liệu |
|---|---|
| S1 | [SETUP.md](SETUP.md); [kien-truc.md](kien-truc.md), mục 2, 12, 13; [quy-uoc.md](quy-uoc.md); [phong-cach-art.md](phong-cach-art.md); [can-bang.md](can-bang.md) |
| S2 | [phong-cach-art.md](phong-cach-art.md); [am-thanh.md](am-thanh.md), mục 10–12; [kiem-thu.md](kiem-thu.md), mục 10; [quyet-dinh.md](quyet-dinh.md), CQ-02 và CQ-03 |
| S3 | [chien-dau.md](dac-ta/chien-dau.md), mục 1–5, 12; [kien-truc.md](kien-truc.md), mục 6–9; [kiem-thu.md](kiem-thu.md), mục 3–4; [am-thanh.md](am-thanh.md), mục 5–7 |
| S4 | [chien-dau.md](dac-ta/chien-dau.md), mục 6, 8, 11, 13; [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 1–4 |
| S5 | [chien-dau.md](dac-ta/chien-dau.md), mục 7, 9, 10; [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 5–7; [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 3–4; [am-thanh.md](am-thanh.md), mục 2–4, 9; [kien-truc.md](kien-truc.md), mục 4–6; [can-bang.md](can-bang.md), mục 4 |
| S6 | [playtest.md](playtest.md); [kiem-thu.md](kiem-thu.md), mục 7–8; [chien-dau.md](dac-ta/chien-dau.md), mục 14–15; [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 7 (đổi phím); [can-bang.md](can-bang.md), mục 4, 6 |
| S7 | [du-lieu.md](du-lieu.md); [can-bang.md](can-bang.md), mục 1–3, 5; [kien-truc.md](kien-truc.md), mục 10–11; [kiem-thu.md](kiem-thu.md), mục 2 |
| S8 | [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 1–2, 5–9; [can-bang.md](can-bang.md), mục 1–2; [du-lieu.md](du-lieu.md), mục 1, 6; [kien-truc.md](kien-truc.md), mục 11, 15 |
| S9 | [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 1–6, 13 |
| S10 | [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 7–14 |
| S11 | [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md) |
| S12 | [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md); [kiem-thu.md](kiem-thu.md), mục 5–9; [playtest.md](playtest.md), mục 8 |
| S12A | [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 1–2; [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 12; [phong-cach-art.md](phong-cach-art.md), mục 3, 7 |
| S12B | [cong-phap.md](dac-ta/cong-phap.md), mục 1–7; [trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 4–6, 13; [chien-dau.md](dac-ta/chien-dau.md), mục 4, 7, 10; [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 7 |
| S12C | [mo-dau.md](dac-ta/mo-dau.md); [nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 1, 3–6; [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 5–7, 10, 12; [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 1, 3, 5 |
| S13 | [hoi-1.md](dac-ta/hoi-1.md), mục 1, 3, 8; [khu-hoi-1.md](dac-ta/khu-hoi-1.md), mục 1–3; [chien-dau.md](dac-ta/chien-dau.md), mục 16; [du-lieu.md](du-lieu.md); [kiem-thu.md](kiem-thu.md); [phat-hanh-demo.md](phat-hanh-demo.md); [nhac-demo.md](nhac-demo.md) |
| S14 | [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 1–4; [chien-dau.md](dac-ta/chien-dau.md), mục 13, 16; [can-bang.md](can-bang.md), mục 6; [phong-cach-art.md](phong-cach-art.md), mục 3, 4; [am-thanh.md](am-thanh.md), mục 10, 13; [nhac-demo.md](nhac-demo.md), mục 4, 5 |

## 4. Viết và sửa tài liệu

- Quy tắc viết: [quy-uoc.md](quy-uoc.md), mục 6.
- Đổi một quyết định: sửa [quyet-dinh.md](quyet-dinh.md) trước, rồi sửa đặc tả.
- Làm khác đặc tả: sửa đặc tả trong cùng commit với code.
- Thêm tài liệu mới: thêm một dòng vào mục 1 và mục 3 của file này.

## 5. Tài liệu sẽ cần sau Giai đoạn 2

Chưa viết:

| Tài liệu | Cần từ | Nội dung |
|---|---|---|
| Đặc tả boss bản cuối | Giai đoạn 3 | Hà Bá bản cuối, 2 thú vương, Tàn Kỳ Tướng Quân |
| Brief thuê vẽ | Khi quyết định thuê | Brief cho ảnh bìa, tranh truyện, chân dung, gửi kèm [phong-cach-art.md](phong-cach-art.md). Nhạc đã có ở [nhac-demo.md](nhac-demo.md) |
| Bản địa hóa | Khi quyết định làm bản tiếng Anh | Quy trình dịch, độ dài chuỗi, font |
