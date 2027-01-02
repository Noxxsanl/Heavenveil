# Nhạc cho Demo

> **Mục đích:** Demo cần năm bài nào, yêu cầu kỹ thuật và quyền sử dụng; bốn phương án kèm giá để chốt CQ-21; thư hỏi giá gửi người viết nhạc.
> **Dùng khi:** S13-09 (hỏi giá), S14-09 (chốt nguồn, đặt hàng), S19-03 (ghép nhạc vào game).
> **Nguồn:** [am-thanh.md](am-thanh.md), mục 1, 8, 11, 12 (moodboard); trang bán nhạc và trang báo giá đọc ngày 02/01/2027, link ở mục 8.
> **Cập nhật:** 02/01/2027

Trợ lý không nghe được nhạc: gói nào hợp tai là do bạn quyết, sau khi nghe thử theo mục 4.3. Mọi chọn lựa dưới đây là (đề xuất).

## 1. Năm bài cần có

| # | ID | Dùng ở | Dài | Lớp | Cảm giác | Nhạc cụ chính |
|---|---|---|---|---|---|---|
| 1 | `mus_menu` | Menu chính, trailer; chủ đề chính của game | 2:00 | 1 | Một mình, buồn mà không chịu thua; nửa sau dâng lên | Đàn tranh, nhị; trống chỉ vào ở nửa sau |
| 2 | `mus_boss_ha_ba` | Trận Hắc Thủy Hà Bá | 2:00 | 2, thêm lớp thứ ba nếu được | Nặng, nước sâu, dồn dần | Lớp 1 dây trầm và tỳ bà; lớp 2 trống trận; lớp 3 giọng trầm hoặc kèn |
| 3 | `mus_tu_nghia_trai` | Tụ Nghĩa Trại từ lúc dựng cờ | 1:45 | 1 | Ấm, hào sảng, đông người quanh bếp lửa | Tỳ bà, sáo, trống nhỏ |
| 4 | `mus_boss_dao_phu` | Đao Phủ Thiên Lao ở Mở đầu | 1:30 | 1 | Lạnh, đều như nhịp hành hình | Trống lớn, chiêng, dây trầm |
| 5 | `mus_kham_pha_dam` | Ngoại Trạch, Nội Trạch, Thảo Thị | 2:15 | 1 | Sương, nước, vắng người; nhiều khoảng lặng | Sáo trúc, đàn tranh gảy rời |

- Tổng khoảng 9 phút rưỡi, cộng hai đoạn ngắn: `mus_sting_chet` (2–3 giây), `mus_sting_thang` (4–6 giây).
- Bảng xếp theo mức cần. Thiếu tiền thì bỏ từ dưới lên: bài 5 có thể để âm nền đầm lo thay, bài 4 dùng tạm bài 2 như hiện nay.
- Bài 2, 4 đang dùng chung một bản tổng hợp; menu và trại chưa có nhạc.

## 2. Yêu cầu kỹ thuật

- File WAV, 44,1 hoặc 48 kHz, 16 bit trở lên, stereo. Lúc đưa vào game mới nén OGG.
- Mỗi bài có bản **lặp liền mạch**: không mờ dần ở cuối, tiếng vang cuối bài chờm sang đầu bài. Ghi kèm nhịp (BPM) và số ô nhịp.
- Bài có lớp: mỗi lớp một file, **dài bằng nhau tới từng mẫu**, cùng nhịp, phát chồng lên nhau là ra bản đủ. Game mở dần lớp trống khi Hà Bá sang phase 2 (`AudioStreamSynchronized`).
- Khoảng −20 LUFS, không nén kịch trần. Chừa chỗ cho tiếng báo đòn và tiếng trúng đòn: bài boss không dùng cồng hay chuông đánh lẻ, vì cồng là tiếng báo Phá Thế, chuông là tiếng báo Né Chuẩn.

## 3. Quyền cần có

- Dùng trong game bán trên mọi cửa hàng, không giới hạn số bản bán và thời gian.
- Dùng trong trailer, devlog, video quảng bá của game.
- Người chơi quay video và phát trực tiếp không bị đánh bản quyền. Với nhạc thuê viết, người viết không đăng ký bài vào Content ID.
- Không cần độc quyền, vì độc quyền đắt hơn. Nếu sau này muốn giữ riêng chủ đề chính thì thương lượng đúng bài đó.
- Không nhận CC BY-NC (CQ-07). Mua hay nhận bài nào thì ghi ngay [CREDITS.md](../CREDITS.md), mục 5, và chép giấy phép vào `audio/licenses/`.

## 4. Bốn phương án

Giá là USD, chưa gồm thuế.

| Phương án | Giá | Được | Thiếu |
|---|---|---|---|
| **A. Mua gói có sẵn** | 17, thêm 69 nếu gói đầu chưa đủ | Có ngay trong ngày, đủ chỗ cho cả năm bài, có bản tách lớp | Game khác cũng dùng được; không có giai điệu riêng của Thiên Mạc |
| **B. Thuê viết cả năm bài** | Khoảng 1.150–1.900 ở mức 150–200 một phút | Nhạc riêng, đúng từng phase, đúng nhạc cụ | Đắt nhất; ước 3–6 tuần kể cả các vòng sửa |
| **C. Mua gói, thuê riêng bài Hà Bá** | Khoảng 320–490 | Trận đáng nhớ nhất có nhạc riêng | Một bài viết riêng đứng cạnh bốn bài mua, phải chọn người hợp chất |
| **D. Giữ bản tổng hợp** | 0 | Không phải làm gì | Nghe giả ngay từ giây đầu; menu và trại vẫn im. Chỉ hợp khi Demo không công khai |

### 4.1 Giá thuê viết lấy từ đâu

| Nguồn | Giá một phút nhạc hoàn chỉnh |
|---|---|
| Ba người viết rao trên diễn đàn itch.io | [150](https://itch.io/post/11558816) (gồm sửa; từ ba bài giảm 20%), [180](https://itch.io/post/11566798), [200](https://itch.io/t/5596427/music-composer-audio-programmer-paid-200minute-flexible-revshare-welcome) (gồm ghép vào Godot) |
| [Twine](https://www.twine.net/blog/game-composer-pricing), 09/2025 | 50–150 với người mới vào nghề; 300–1.000 trở lên với người có kinh nghiệm |
| [Ninichi](https://ninichimusic.com/blog/understanding-how-much-an-indie-game-music-composer-costs), 2018 | 200–1.000 |
| [Berklee Online](https://online.berklee.edu/takenote/gaming-music-how-to-price-composition-work/), 2021 | Khoảng 1.000; thường kèm ba lần sửa |

Không tìm thấy bảng giá công khai nào của người viết nhạc ở Việt Nam, kể cả nhạc cụ dân tộc thu thật. Muốn biết thì phải gửi thư hỏi (mục 6).

### 4.2 Các gói đã xem

| Gói | Giá | Có gì | Lặp và lớp | Điều kiện |
|---|---|---|---|---|
| [Age of Deep Earth](https://dimitrioskmusic.itch.io/age-of-deep-earth-eastern-inspired-fantasy-music-pack) | 17 (hôm đọc đang giảm còn 10,20) | 14 bài, 29 file WAV. Nguyệt cầm, đàn zither, nhị, sáo, trống, dây | 12 bài tách 2–3 lớp, lặp được | Không cần ghi công. Không bán lại, không đưa vào danh sách nhạc, không dùng huấn luyện AI |
| [Oriental RPG Music Pack](https://wowsound.itch.io/oriental-rpg-music-pack) | 69 | 5 bài, bản đủ cộng lại khoảng 14 phút, 8 hiệu ứng. Tỳ bà, đàn tranh, sáo, violin, cello | Mọi bài có bản lặp; có bản không trống | Doanh thu dưới 100.000 mỗi năm, không giới hạn số game, không cần ghi công ([bảng giấy phép](https://wowsound.com/pricing)) |
| [Asian Fantasy](https://wowsound.itch.io/asian-fantasy-music-pack) | 19 | 4 bài ngắn, cộng lại chưa tới 5 phút | Có bản thay thế, không tách lớp | Như trên |
| [Asian/Oriental Themes](https://om-official.itch.io/asianoriental-game-music-themes-pack) | 19 (đang giảm còn 11,40) | 13 chủ đề, 33 file nhạc | Chỉ một file ghi rõ là lặp được | Trang không nói về ghi công |
| [Eastern Sunrise](https://eugene-li.itch.io/eastern-sunrise) | 9,99 | 12 bài lặp, khoảng 21 phút, pha chất Nhật | Không tách lớp | **Phải ghi công**; không phân phối lại |
| [Chinese Game Music](https://bitemegames.itch.io/chinese-game-music) | Tùy trả | 2 bài 60 giây: một êm, một đánh nhau | Có bản lặp | Ghi CC0 nhưng kèm câu cấm bán lại, hai chỗ mâu thuẫn |

Cả sáu trang đều ghi không dùng AI tạo sinh. Gói nhạc trên Unity Asset Store thì bỏ qua: điều khoản không nói rõ có được dùng ngoài Unity không.

### 4.3 Nghe thử

Chọn theo tên bài và nhạc cụ ghi trên trang, chưa ai nghe. Mở hai trang, nghe từng bài ở cột tương ứng, khoảng 20 phút, rồi điền cột cuối.

| Chỗ cần | Age of Deep Earth | Oriental RPG Music Pack | Dùng được? |
|---|---|---|---|
| `mus_menu` | *Age of Deep Earth* (chủ đề chính) | *The Phoenix Sword* | |
| `mus_boss_ha_ba` | *Primal Encounter*: đúng hai lớp dây và trống, khớp cách game đang phát | *Imperial Troops*: bản đủ và bản không trống cùng dài 3:22 | |
| `mus_tu_nghia_trai` | *Lilt of the Land* (nguyệt cầm, sáo, trống) | *The Imperial Palace* | |
| `mus_boss_dao_phu` | *A Deep and Pressing Danger* (chủ đề chính bản đánh nhau), *Dead Heat* | *The Bane of Qilin* | |
| `mus_kham_pha_dam` | *Across the Deep Earth* (chủ đề chính bản đi đường), *Deep Reflection* | *Beauty of Suzhou Gardens*, bản Underscore | |

Lúc nghe, tự hỏi ba câu: có bị kéo sang chất Nhật hay Ấn không; nghe 10 phút liền có mệt không; có chỗ nào át tiếng chém không.

## 5. Đề xuất cho CQ-21

1. **Nghe thử theo mục 4.3, rồi mua gói 17 USD** nếu ít nhất ba trong năm chỗ dùng được. Gói này có chủ đề chính kèm ba biến tấu, nên menu, đường đi và trận đánh vẫn chung một giai điệu.
2. **Gửi thư hỏi giá cho ba người** (mục 6), chưa đặt. Câu trả lời cho biết giá thật của nhạc cụ thu thật.
3. **Quyết thuê viết sau cổng M3.** Lúc đó mới biết Demo có người chơi không; 17 bài của bốn Hồi sau cũng quyết cùng lúc.

Lý do: cổng M3 đo bằng số người chơi hết Hồi 1, và nhạc mua có sẵn đủ cho việc đó. Chênh lệch hơn 1.000 USD nên để dành cho lúc đã chắc là làm tiếp.

Nếu bạn chọn thuê ngay (B hoặc C): chốt người ở S14 (22–28/02/2027), nghe bản nháp giữa tháng 3, nhận bản cuối trước 29/03/2027 để kịp S19.

## 6. Thư hỏi giá

Gửi kèm một ảnh ([ra-chat-m0.png](anh/ra-chat-m0.png)) và một đoạn quay trận Hà Bá 30–60 giây. Thay mọi chỗ trong ngoặc vuông. Chỗ tìm người: bảng rao của itch.io, r/gameDevClassifieds, nhóm làm game ở Việt Nam, sinh viên khoa nhạc cụ truyền thống của các nhạc viện.

### 6.1 Tiếng Việt

> **Tiêu đề:** Hỏi giá viết nhạc cho game nhập vai tu tiên (5 bài, khoảng 9 phút rưỡi)
>
> Chào [tên người nhận],
>
> Mình là [tên], đang làm một mình game nhập vai hành động **Thiên Mạc**: pixel 2.5D, bối cảnh tu tiên cổ trang. Nhân vật chính bị chém đầu trên Trảm Tiên Đài rồi sống lại, về dựng một sơn trại giữa đầm lầy. Bản chơi thử dài khoảng hai giờ, dự định ra cuối tháng 4/2027 trên itch.io và Steam.
>
> Mình nghe [tên bài của người nhận] và thấy hợp chất game. Mình cần năm bài:
>
> 1. Chủ đề chính, 2:00: một mình, buồn mà không chịu thua, nửa sau dâng lên. Đàn tranh, nhị.
> 2. Trận trùm Hà Bá, 2:00, hai lớp tách rời (dây trầm và tỳ bà; trống trận): nặng, nước sâu, dồn dần.
> 3. Sơn trại, 1:45: ấm, hào sảng, đông người quanh bếp lửa. Tỳ bà, sáo, trống nhỏ.
> 4. Trận đao phủ, 1:30: lạnh, đều như nhịp hành hình. Trống lớn, chiêng, dây trầm.
> 5. Đi trong đầm sương, 2:15: thưa, nhiều khoảng lặng. Sáo trúc, đàn tranh gảy rời.
>
> Nhạc tham khảo: "Hảo hán ca" (Thủy Hử 1998), nhạc game Black Myth: Wukong, Sekiro, Ghost of Tsushima.
>
> Mỗi bài cần một bản WAV lặp liền mạch. Mình cần quyền dùng trong game bán trên mọi cửa hàng và trong trailer, không giới hạn thời gian và số bản; không cần độc quyền, bạn vẫn giữ tác quyền và được ghi tên trong game. Nhờ bạn đừng đăng ký bài vào Content ID để người chơi quay video không bị chặn.
>
> Bạn cho mình biết:
>
> - Giá cho cả năm bài, và giá nếu chỉ làm bài 2.
> - Nhạc cụ dân tộc thu thật hay dùng thư viện mẫu, giá khác nhau ra sao.
> - Số lần sửa đã tính trong giá, cách chia đợt trả tiền.
> - Nếu chốt cuối tháng 2 thì có kịp giao trước 29/03/2027 không.
>
> Mình gửi kèm một ảnh và một đoạn chơi thử. Cảm ơn bạn đã đọc.
>
> [tên]
> [email]

### 6.2 Tiếng Anh

> **Subject:** Quote request: 5 tracks (about 9.5 minutes) for a xianxia action RPG
>
> Hi [name],
>
> I'm [name], a solo developer working on **Heavenveil**, a 2.5D pixel-art action RPG set in a Chinese-inspired cultivation world. The hero is beheaded on the Immortal Execution Terrace, comes back to life, and builds an outlaw stronghold in the middle of a marsh. A demo of about two hours is planned for late April 2027 on itch.io and Steam.
>
> I liked [their track] and think your style would fit. I need five tracks:
>
> 1. Main theme, 2:00. Alone and sorrowful but unbowed, rising in the second half. Guzheng, erhu.
> 2. Boss: the River Lord, 2:00, in two separate layers (low strings and pipa; war drums). Heavy, deep water, building.
> 3. Stronghold, 1:45. Warm and hearty, a crowd around a fire. Pipa, dizi, small drums.
> 4. Boss: the Headsman, 1:30. Cold and steady, like an execution drum. Large drums, gong, low strings.
> 5. Exploring the misty marsh, 2:15. Sparse, with a lot of silence. Bamboo flute, scattered guzheng.
>
> References: "Haohan Ge" from The Water Margin (1998), and the soundtracks of Black Myth: Wukong, Sekiro and Ghost of Tsushima.
>
> Each track needs a seamless loop in WAV. I need the right to use the music in a commercial game on any store and in its trailers, with no limit on time or copies sold. It can be non-exclusive: you keep the copyright and get a credit in the game. Please don't register the tracks with Content ID, so that players can post videos freely.
>
> Could you let me know:
>
> - your price for all five tracks, and for track 2 alone;
> - whether the traditional instruments would be recorded live or sampled, and how that changes the price;
> - how many revisions are included, and how you split payments;
> - whether delivery by 29 March 2027 is realistic if we agree by the end of February.
>
> I've attached a screenshot and a short gameplay clip. Thanks for reading.
>
> [name]
> [email]

## 7. Ghi báo giá

Người trả lời ghi bằng mã N1, N2…, không ghi tên hay email vào đây.

| Mã | Cả năm bài | Riêng bài 2 | Nhạc cụ thu thật | Số lần sửa | Kịp 29/03? | Nhận xét |
|---|---|---|---|---|---|---|
| N1 | | | | | | |
| N2 | | | | | | |
| N3 | | | | | | |

## 8. Nguồn

Giá và giấy phép đọc ngày 02/01/2027, đổi lúc nào cũng được: đọc lại trang trước khi trả tiền, và lưu một bản điều khoản cùng hóa đơn (hóa đơn để ngoài repo).

- Gói nhạc: link trong bảng mục 4.2.
- Giá thuê viết: link trong bảng mục 4.1. Trang của Ninichi và Berklee đã cũ, chỉ để biết khoảng giá.
- Điều khoản Unity Asset Store: [unity.com/legal/as-terms](https://unity.com/legal/as-terms).
