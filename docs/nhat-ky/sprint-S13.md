# Nhật ký sprint S13 — Kịch bản Hồi 1 và khối xám cả Demo

> **Thời gian:** 02/01/2027, làm sớm hơn kế hoạch (15/02 – 21/02/2027) · GĐ3 · bạn 9,25 giờ
> **Mục đích:** theo dõi trạng thái từng việc, số đo, việc bạn cần thử và bàn giao.
> **Kế hoạch:** [sprint-gd3-gd4.md](../sprint-gd3-gd4.md), mục S13. Kịch bản: [hoi-1.md](../dac-ta/hoi-1.md). Bản đồ các khu: [khu-hoi-1.md](../dac-ta/khu-hoi-1.md). Quyết định: QĐ-058 đến QĐ-060 trong [quyet-dinh.md](../quyet-dinh.md).
> **Demo cuối sprint:** đi bộ từ Trảm Tiên Đài tới Tàn Kỳ Nguyên bằng khối xám, có số phút của từng khu.
> **Cập nhật:** 02/01/2027

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S13-01 | Kịch bản Hồi 1 | 2,5 | | Chờ test | [hoi-1.md](../dac-ta/hoi-1.md): mười hai cảnh, chủ tuyến bảy bước, ba huynh đệ, 18 nhiệm vụ. Bạn đọc và duyệt |
| S13-02 | Sơ đồ 8 khu | 1 | | Chờ test | [khu-hoi-1.md](../dac-ta/khu-hoi-1.md), mục 4, có hình từng khu |
| S13-03 | Công cụ dựng khu từ sơ đồ chữ | 0 | | Chờ test | `tools/level/`; đổi một ký tự thì đúng ô đó đổi (`test_act1`) |
| S13-04 | Khối xám cả 8 khu, nối bằng biển chỉ đường | 1,5 | | Chờ test | Sáu khu mới ở `levels/act1/`; máy đã đi hết, không lọt sàn |
| S13-05 | Chụp ảnh theo điểm | 0,5 | | Chờ test | Lệnh xong, chưa chụp thật lần nào: phải mở cửa sổ game nên bạn chạy |
| S13-06 | Khung cảnh truyện | 0 | | Xong | Đã kéo lên S12C-02 |
| S13-07 | `StatusEffectComponent`, sáu hiệu ứng | 0,75 | | Chờ test | [chien-dau.md](../dac-ta/chien-dau.md), mục 16 |
| S13-08 | Tài khoản Steamworks | 1 | | Chưa làm | Việc của bạn. Từng bước ở [phat-hanh-demo.md](../phat-hanh-demo.md) |
| S13-09 | Hỏi giá nhạc Demo | 1 | | Đang làm | Bốn phương án kèm giá, thư hỏi giá đã soạn ở [nhac-demo.md](../nhac-demo.md). Còn nghe thử và gửi thư: việc của bạn |
| S13-10 | Duyệt gom, chơi bản cuối sprint | 1 | | Chưa làm | Việc của bạn, mục 3 |

Cột "Giờ dự kiến" là giờ của bạn.

## 2. Thứ tự làm

Kế hoạch đã duyệt (02/01): làm hết sprint trong một phiên, theo đề xuất.

1. S13-01, S13-02: kịch bản, sơ đồ tám khu.
2. S13-03, S13-04: công cụ dựng khu, khối xám, nối khu, đo đường.
3. S13-07: sáu hiệu ứng trạng thái.
4. S13-05, S13-08, S13-09: lệnh chụp ảnh, các bước Steamworks, giá nhạc.

## 3. Việc bạn cần thử

Khoảng hai tiếng rưỡi cho cả mục, chia làm nhiều buổi được. Bản chơi: `build/s13/windows/Heavenveil.exe`, bản debug nên có console và biển sang khối xám.

**A. Đi khối xám** (khoảng 45 phút). Lấy một nhân vật đã qua Mở đầu, hoặc chơi mới. Ở Phù Quan Trạch đọc biển "Ngoại Trạch (khối xám)" cạnh bến đò; hoặc bấm `` ` ``, gõ `area ngoai_trach`.

Nhân vật từng hạ Hà Bá ở Gò Hoang thì Hắc Thủy Vực không còn boss và Cổng Cờ mở sẵn, vì cùng một cờ. Muốn đánh lại thì gõ `flag boss_ha_ba false` rồi vào lại khu.

| Làm | Đúng thì thấy |
|---|---|
| Đi theo đường Ngoại Trạch → Tụ Nghĩa Trại → Nội Trạch → Hắc Thủy Vực, đánh như chơi thật | Lúc nào cũng thấy một vật lớn có tên để biết mình đang ở đâu |
| Mở hai lối tắt: Nội Trạch về Ngoại Trạch, Hắc Thủy Vực về trại | Mở từ phía trong; từ đó hai khu thông nhau |
| Hạ Hà Bá rồi đi bộ ra khỏi đấu trường | Cổng Cờ ở đông bắc mở; qua đó là Tàn Kỳ Nguyên |
| Rẽ vào Thảo Thị | Chợ trên sàn gỗ; người ở đây còn là tượng xám, chưa nói chuyện |
| Cuối buổi, gõ `area` trong console | In ra số phút, số mét, số quái đã hạ của từng khu: chép cho mình |

Ghi lại chỗ nào **dài**, chỗ nào **trống**, chỗ nào **lạc**. Đó là thứ máy không đo được.

**B. Sáu hiệu ứng trạng thái** (khoảng 20 phút). Vào Gò Hoang hoặc sân nào có quái.

| Làm | Đúng thì thấy |
|---|---|
| Gõ `affinity aff_hoa`, chém một con Thủy tặc | Vạch đỏ dài dần ngay trên thanh máu của nó; nhát thứ ba thì nó bốc cháy, kêu một tiếng lửa bùng, máu tụt dần |
| Khóa một con (bù nhìn cũng được) rồi gõ lần lượt `status pha_giap`, `trung_doc`, `han_bang`, `thieu_dot`, `chan_dong`, `chay_mau` | Mỗi thứ một biểu tượng, một màu, một tiếng; nhìn là phân biệt được |
| Không khóa ai, tắt bất tử (F4), gõ `status trung_doc` | Thanh ở góc trái trên của bạn; máu tụt dần nhưng dừng ở 1, không chết |
| Chém Hà Bá bằng vũ khí đã phú linh | Thanh tích nằm cạnh thanh máu lớn ở đáy màn hình, khoảng 12 nhát thì đầy |

**C. Chụp ảnh mọi khu** (3 phút). Lệnh này **mở cửa sổ game**, và máy từng màn hình xanh lúc mở cửa sổ: lưu hết việc khác trước, đừng thu nhỏ cửa sổ.

```text
E:/Tools/Godot/4.8-stable/Godot_v4.8-stable_win64_console.exe --path . res://tools/level/photo_tour.tscn
```

Xong thì báo mình: ảnh nằm ở `build/photos/`, mình mở ra soát được.

**D. Đọc và duyệt** (khoảng 45 phút): [hoi-1.md](../dac-ta/hoi-1.md) từ đầu tới mục 8 (tên mới, mỗi tên có cách gọi khác để chọn); các dòng "(S13)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4. Câu nào không hợp thì sửa thẳng vào file rồi báo mình.

**E. Nhạc** (khoảng 30 phút): nghe thử hai gói theo bảng ở [nhac-demo.md](../nhac-demo.md), mục 4.3; gửi thư ở mục 6 cho ba người.

**F. Steamworks:** chốt CQ-07 (bán hay chỉ làm portfolio) trước, vì 100 USD không hoàn lại. Nếu bán thì làm [phat-hanh-demo.md](../phat-hanh-demo.md), mục 2 và 3, càng sớm càng tốt: phần lớn là chờ Valve duyệt.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 02/01/2027 | | S13-01 đến S13-05, S13-07, phần tra giá của S13-09, tài liệu cho S13-08; sáu bài thử mới | Chỉ chạy `--headless`. Không tải, không cài gì; chỉ đọc trang web của Steam và vài trang bán nhạc |
| | | | |

## 5. Số đo và kiểm tra

- **Bài thử:** 61 bài, 3.778 mục, 0 hỏng, chạy lại đủ sau khi sửa theo rà soát. Không chạy `test_shake_pixels` (phải mở cửa sổ), `test_duel_headsman` và `test_waves` (chỉ để đo).
- **`check-project`:** 364 script, 540 scene và resource, 0 lỗi, 0 cảnh báo.
- **Importer:** 276 file khớp CSV, 0 lỗi, 9 cảnh báo cũ (cảnh giới sau Liên Tú chưa có dữ liệu). Bảng tính dựng lại đủ 32 tab.
- **Rà soát độc lập:** agent `code-reviewer` đọc toàn bộ thay đổi của sprint. Không có lỗi nặng (P0, P1); một lỗi vừa, mười một lỗi nhẹ, đã sửa hết (mục 6). Còn một chuyện có từ S9, S12B, chưa sửa: menu Bí Kỹ (`ui/inventory/art_menu.gd`) tạo hai nút ngay lúc scene được tạo ra, nên bài thử, công cụ nào tạo scene mà không đưa vào cây thì lúc thoát báo rò vài nút. Chơi thật không gặp.
- **Đường đi** (máy chạy bộ, không đánh): sáu khu có đường chính 703 m, 2,2 phút; ghé hết mọi chỗ thêm 3.617 m, 10,9 phút. Quãng dài nhất trên đường chính mà không gặp gì: 35 m.
- **Độ dài Demo** (ước, chưa ai chơi): 83 phút nếu chỉ làm chủ tuyến và ba huynh đệ, 149 phút nếu làm hết; mục tiêu là 1,5–2 giờ. Cách ước: [khu-hoi-1.md](../dac-ta/khu-hoi-1.md), mục 5.
- **Nặng nhẹ** (không dựng hình): khu 26 con quái tốn 2,4 ms mỗi khung khi chúng đứng yên, 4,6 ms khi năm con cùng đánh; vào khu mất 1,0–1,2 giây. FPS thật thì bạn bật F10 xem giúp.
- **Hiệu ứng trạng thái:** kiếm đã phú linh, chém thường: quái thường 3 nhát là đầy thanh, tinh anh 6, Hà Bá 12.
- **Trận Hà Bá** (người chơi máy, 3 trận mỗi loại): mới chơi 2,5 phút, vừa 2,1, giỏi 1,3, gần như trước. Huyết Ảnh từ 139 xuống 109 giây nhờ chảy máu, giờ đáng dùng; bốn chiêu và phép khác có hiệu ứng thì chưa thấy khác rõ ([can-bang.md](../can-bang.md), mục 4.2, 4.4).
- **Bản xuất:** `build/s13/windows/Heavenveil.exe`, 111 MB, không commit. Nhỏ hơn bản S12C vì dùng lõi debug thay cho lõi release; file bên trong nhiều hơn. Chạy `--headless` tới màn hình chính không lỗi. Chạy `test_act1_flow`, `test_status`, `test_status_boss` ngay trên dữ liệu đã đóng gói: 155 mục đều đạt. Công cụ và bài thử không lẫn vào gói. Chưa ai mở nó bằng cửa sổ.

## 6. Lỗi

Tự tìm ra và đã sửa:

| Lỗi | Cách sửa |
|---|---|
| **Hạ Hà Bá xong không đi bộ ra khỏi đấu trường được:** mép sàn thấp hơn nền đất 0,18 m, chạm vào là bị chặn. Có từ trước, không lộ vì cảnh thử hiện bảng kết quả rồi thoát | Sàn lên dốc sớm hơn (`ArenaFloor.PROFILE`), nướng lại navmesh, thêm phép thử đi ra |
| Độc vẫn rút máu Hà Bá lúc nó gầm đổi phase, khi mọi đòn khác bị chặn | Đang bất tử thì hiệu ứng đứng yên |
| Nhát chém đầu tiên sau khi mở game khựng thêm khoảng 10 ms, vì dữ liệu sáu hiệu ứng nạp đúng lúc trúng đòn. Chỉ `test_shake` lộ ra | Nạp sẵn lúc mở game (`Database.use_index()`) |
| `test_boss_flow` thỉnh thoảng báo hỏng giả, từ trước S13 | Nới khoảng đo, đo nhiều lượt |
| Kim Cang Quyền và vũ khí hệ Thổ mất đẩy lùi đúng nhát làm chấn động phát tác: quái đứng yên thay vì lùi 1,5 m | Chấn động đẩy theo chính đòn đó |
| Hà Bá, Đao Phủ chết vì lửa, độc **sau khi bạn đã gục** vẫn tính là thắng | Ai gục trước thì thua; dòng "(S13)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4, chờ bạn duyệt |
| Hàn băng, phá giáp nhẹ đi khi bạn mặc đồ cộng thêm phòng ngự, hồi Thể Lực | Nhân vào con số cuối, sau trang bị và buff |
| Quái dính ba hiệu ứng trở lên thì thanh máu trên đầu nó giãn ra | Thanh máu giữ nguyên bề rộng |
| Lệnh `status` khi đang khóa bù nhìn lại dính vào bạn | Dính vào đúng thứ đang khóa |
| Công cụ dựng khu ghi file rồi mới soát đường đi, và lẳng lặng bỏ qua tùy chọn gõ sai | Soát xong mới ghi; gõ sai thì báo đúng dòng, không ghi gì |
| Bảng đường giữ mảng Packed bên trong Dictionary (bản xuất có thể mất dữ liệu), và có lẫn lối chỉ mở ở bản debug | Đổi kiểu mảng, bỏ các lối đó; `test_data` giờ soi cả Dictionary |
| Vài phép thử đạt dù code hỏng | Siết lại rồi cố ý làm hỏng sáu chỗ: bài thử đều bắt được. Thêm `test_act1_flow` |

Chưa làm, đã biết:

- Lau Lang, Độc Thiềm, Thủy Mãng, Chiến Hồn chưa có mô hình: loài gần giống đứng thay (S14, S18).
- Sáu khu có 74 con quái, kinh tế Hồi 1 cần khoảng 250 con: chỉnh ở S16.
- Chưa kẻ địch nào gây hiệu ứng cho người chơi: cột đã có, loài mới ở S14 mới dùng.
- Hạt lửa, hơi băng riêng cho từng hiệu ứng để tới S19-05.

## 7. Checklist cuối sprint

- [ ] Kịch bản đã duyệt; không còn tên nào trợ lý tự đặt mà bạn chưa xem.
- [x] Đi hết 8 khu bằng khối xám, có bảng số phút: máy đi, `test_act1_walk`, `test_prologue`. Bạn đi bằng tay thì theo mục 3.
- [ ] Ảnh chụp của mọi khu nằm trong một thư mục: chờ bạn chạy lệnh.
- [x] Sáu hiệu ứng trạng thái có bài thử: `test_status`, `test_status_boss`.

## 8. Review S13 (bản nháp)

- **Đã xong:** phần viết, code và tra cứu của cả sprint; việc code đều "Chờ test". Còn S13-08, S13-10, và phần nghe nhạc, gửi thư của S13-09 là việc của bạn.
- **Khác với kế hoạch:** làm trước cổng M1, M2, trong khi kế hoạch để S13 sau hai cổng. Phần đã làm ít phụ thuộc kết quả chơi thử; **S14 thì nên chờ kết quả M1**, vì S14 dựng đủ sáu loài quái theo đúng cách đánh hiện nay.
- **Điều học được:** dựng khu từ sơ đồ chữ thì sửa bố cục chỉ mất vài giây, và máy soát được thứ mắt hay sót (chỗ không tới được, chỗ không thấy vật mốc, vách che người). Đi bộ bằng nhân vật thật mới lộ lỗi đấu trường Hà Bá; xem trong editor không thấy.
- **Rủi ro còn lại:** chưa ai nhìn sáu khu trong cửa sổ game; độ dài mới là ước tính; kịch bản và tên chưa được duyệt mà S14 tới S18 đều dựa vào đó.
- **Tiếp theo:** bạn chơi thử S12C và S13, mời người ngoài chơi cho M1, M2, rồi mới mở S14.

## 9. Bàn giao

- Ngày 02/01/2027: S13-01 đến S13-05, S13-07 xong, đều "Chờ test"; S13-09 còn phần nghe thử và gửi thư. Đã commit và push lên `main`. Bối cảnh cho phiên sau: [context.md](../context.md).
- Việc kế tiếp của bạn: mục 3 ở trên, cùng mục 3 của [nhật ký S12C](sprint-S12C.md) nếu chưa thử. Việc gấp nhất là CQ-07 và hồ sơ Steamworks, vì phần lớn là chờ.
- Phiên sau của trợ lý: sửa theo lời bạn sau khi chơi, mở `build/photos/*_tat_ca.png` ra soát nếu bạn đã chụp, rồi viết lại hướng dẫn và đóng gói bản chơi thử cho M1, M2 ([playtest.md](../playtest.md)). S14 mở sau khi có kết quả M1.
