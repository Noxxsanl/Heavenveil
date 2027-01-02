# Đặc tả: Chiến đấu của người chơi

> **Phạm vi:** S3 (đòn cơ bản, cảm giác đánh), S4 (Né Chuẩn, Thế, nhắm mục tiêu), S5 (hồ lô, Linh Lực, Bí Kỹ, Pháp), S6 (trợ năng), S13 (hiệu ứng trạng thái). Kẻ địch và boss: [ke-dich-va-boss.md](ke-dich-va-boss.md).
> **Nguồn:** [thiet-ke.md](../thiet-ke.md), mục "Chiến đấu"; [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), S3–S6.
> **Số liệu:** v0 đề xuất, sẽ chỉnh qua playtest. Tên trong ngoặc là key của `BalanceConfig` ([du-lieu.md](../du-lieu.md), mục 7) hoặc cột của `AttackData`.
> **Cập nhật:** 02/01/2027

## 1. Nguyên tắc

- 5 nút là đủ chơi; không bắt bấm nhiều nút cùng lúc; thao tác giữ nút nào cũng có cách thay bằng nhấn.
- Mọi đòn của địch đọc được trước. Người chơi chết phải thấy đó là lỗi của mình.
- Chỉnh cảm giác (hitstop, âm thanh, rung) trước, chỉnh con số sát thương sau.
- Né thường luôn có khung bất tử; Né Chuẩn là phần thưởng thêm, không bắt buộc.

## 2. Trạng thái của người chơi

| Trạng thái | Vào khi | Chuyển đi | Ghi chú |
|---|---|---|---|
| Idle, Move | Mặc định | Nhấn Đánh → Attack; giữ Đánh → Charge; Né → Dodge; Bí Kỹ → Art; nhấn Pháp → Cast; giữ Pháp → vòng chọn; Hồ lô → Drink; Tương tác → tương tác | Chạy 5 m/giây (`move_speed`); nghiêng cần ít thì đi chậm |
| Attack (đòn 1 → 2 → 3) | Nhấn Đánh | Nhấn Đánh trong cửa sổ nối đòn → đòn kế; Né từ khung `cancel_from_f`, hoặc lúc còn giữ nút ở tư thế lấy đà → Dodge; hết animation → Idle | Đòn 3 kết thúc chuỗi |
| Charge | Giữ Đánh quá 0,35 giây (`charge_threshold`) | Thả → đòn tụ lực; Né → hủy, không mất Thể Lực | Đi chậm còn 40% (`charge_move_scale`); xoay theo hướng ngắm. Đã né để hủy thì phải nhấn lại mới tụ tiếp, dù nút vẫn giữ |
| Dodge | Nhấn Né khi đủ Thể Lực | Từ 0,40 giây (`dodge_cancel_from`) được Đánh hoặc Né tiếp; vừa Né Chuẩn thì được Đánh ngay (mục 6); hết → Idle | Hướng né theo cần; không nghiêng cần thì lùi ra sau, quãng ngắn hơn 30% (`backstep_scale`), mặt giữ hướng cũ (QĐ-027) |
| Hurt | Trúng đòn | Hết 0,30 giây (`player_hitstun`) → Idle | Được Né từ 0,15 giây (`hurt_dodge_from`) |
| Drink | Nhấn Hồ lô khi còn lượt | Trước 0,3 giây: Né → Dodge, không mất lượt; hết 0,9 giây → Idle | Mục 9 |
| Art | Nhấn Bí Kỹ khi đủ Linh Lực | Né từ khung `cancel_from_f` → Dodge; hết animation → Idle | Linh Lực trừ lúc bấm |
| Cast | Nhấn Pháp khi đủ Linh Lực | Né từ khung `cancel_from_f` → Dodge; hết animation → Idle | Linh Lực trừ lúc phép bay ra |
| Burrow | Nhấn Pháp khi đang chọn Độn Thổ (S12B) | Né từ khung `cancel_from_f` → Dodge; hết animation → Idle | Dưới đất thì không nhận đòn; [cong-phap.md](cong-phap.md), mục 4 |
| SwapWeapon | Nhấn Đổi vũ khí | Trước 0,2 giây (`swap_commit_time`): Né → Dodge, chưa đổi; hết 0,4 giây (`swap_duration`) → Idle | [trang-bi-va-che-tao.md](trang-bi-va-che-tao.md), mục 2 |
| UseItem | Nhấn Pháp khi đang chọn đan, pháp bảo; hoặc chọn Dùng trong túi đồ | Trước 0,3 giây (`item_commit_time`): Né → Dodge, không mất gì; hết 0,8 giây (`item_duration`) → Idle | [trang-bi-va-che-tao.md](trang-bi-va-che-tao.md), mục 6 |
| Gather | Tương tác với điểm hái, mỏ (S10) | Trước 0,4 giây (`gather_commit_time`): Né → Dodge, điểm còn nguyên; hết 0,6 giây (`gather_duration`) → Idle |
| Execution | Nhấn Đánh trong 2,0 m quanh địch đang choáng (mục 8) | Hết animation → Idle | Bất tử suốt đòn |
| Rest | Tương tác với Linh Đài | Chọn "Rời đi" trong menu → Idle | Ngồi xuống, không nhận đòn, không nhận phím điều khiển ([nhan-vat-va-tien-trien.md](nhan-vat-va-tien-trien.md), mục 3) |
| Dead | Khí Huyết về 0 | Hồi sinh ở Linh Đài | Cảnh thử không có gốc `Level` thì sống lại tại chỗ sau 2,5 giây |

Sau khi hết choáng, có 0,5 giây (`stun_immunity`) trong đó đòn kế tiếp vẫn trừ máu nhưng không làm choáng lại — tránh bị khóa liên hoàn.

**Nhấn hay giữ (S3-05).** Nhấn Đánh là vào đòn ngay, không chờ xem có giữ hay không. Tới 3 khung trước khung hiệu lực (`swing_lead_f`) mà nút vẫn chưa nhả thì đòn đứng lại ở tư thế lấy đà:

- Nhả ra: chém tiếp. Chém 1 đứng lại từ khung 5, nên nhấn nhanh dưới khoảng 0,08 giây không trễ khung nào; nhấn lâu hơn thì trễ đúng phần giữ thêm.
- Giữ đủ 0,35 giây tính từ lúc nhấn: sang Charge. Vì vậy giữ nút không ra đòn thường trước rồi mới tụ.
- Bấm Né lúc đang đứng chờ: né ngay, như lúc đang tụ lực.
- Giữ đủ lâu mà thiếu Thể Lực cho đòn tụ lực: báo hiệu (mục 7) rồi chém thường.
- Bật tùy chọn đòn nặng ở nút riêng (mục 14): giữ Đánh không tụ; nhấn `heavy_attack` là vào Charge, nhả sớm vẫn lấy đà đủ 0,35 giây.

## 3. Bộ đệm phím

- Nhấn Đánh, Né hoặc Bí Kỹ khi chưa được phép thì phím được giữ 0,20 giây (`input_buffer`) và thực hiện ngay khi được phép.
- Chỉ nhớ phím bấm sau cùng.
- Nút Đánh còn giữ thì lần nhấn đó chưa hết hạn: giữ sẵn từ giữa phần hồi của đòn trước hay giữa cú né thì vừa rảnh tay là lấy đà rồi tụ lực. Thời gian giữ sẵn chỉ được tính tối đa 0,20 giây, nên không tụ đầy trước được.
- Đếm bằng thời gian game (cộng `delta`) để hitstop không ăn mất bộ đệm.

Code: `actors/player/input_buffer.gd`. Trạng thái xét phím chờ trước rồi mới trừ giờ trong cùng nhịp vật lý, nên bấm sớm đúng 0,20 giây vẫn nhận.

## 4. Bảng thông số đòn — bộ chiêu kiếm (việc S3-10)

Thời gian tính bằng khung hình ở 60 FPS (8 khung ≈ 0,13 giây). "Nối đòn từ" và "Né hủy từ" tính từ khung đầu tiên của đòn.

| ID | Đòn | Khởi động | Hiệu lực | Hồi | Tổng | Nối đòn từ | Né hủy từ | Hệ số đòn | Thế | Thể Lực | Linh Lực hồi | Hitstop (giây) | Rung |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `atk_kiem_1` | Chém 1 | 8 | 4 | 15 | 27 | 12 | 12 | 1,00 | 10 | 0 | 4 | 0,05 | 0,15 |
| `atk_kiem_2` | Chém 2 | 9 | 4 | 16 | 29 | 13 | 13 | 1,05 | 12 | 0 | 4 | 0,05 | 0,15 |
| `atk_kiem_3` | Chém 3 (kết chuỗi) | 13 | 6 | 24 | 43 | — | 19 | 1,40 | 25 | 0 | 6 | 0,07 | 0,25 |
| `atk_kiem_tu_luc` | Tụ lực (khi thả) | 7 | 6 | 27 | 40 | — | 13 | 1,60 → 2,20 | 35 → 50 | 25 | 8 | 0,08 | 0,30 |
| `atk_kiem_phan_kich` | Phản kích | 5 | 6 | 21 | 32 | 11 (vào Chém 2) | 11 | 1,80 | 40 | 0 | 10 | 0,08 | 0,30 |
| `atk_doat_menh` | Đoạt Mệnh | 12 | 6 | 36 | 54 | — | — | 4,00 | — | 0 | 15 | 0,10 | 0,50 |
| `atk_nhat_thiem` | Bí Kỹ Nhất Thiểm | 6 | 9 | 24 | 39 | — | 15 | 1,50 | 30 | 0 | 0 | 0,06 | 0,25 |

**Vùng chém và di chuyển** (v0; bốn đòn đầu đề xuất 25/12/2026, hai đòn S4 bạn đã duyệt 25/12/2026):

| ID | Tầm (`hit_range`) | Góc quét (`hit_arc`) | Bước tiến (`lunge`) | Đẩy lùi (`knockback`) |
|---|---|---|---|---|
| `atk_kiem_1` | 2,0 m | 130° | 0,4 m | 0,3 m |
| `atk_kiem_2` | 2,0 m | 150° | 0,4 m | 0,3 m |
| `atk_kiem_3` | 2,3 m | 90° | 0,8 m | 0,9 m |
| `atk_kiem_tu_luc` | 2,6 m | 170° | 1,2 m | 1,5 m |
| `atk_kiem_phan_kich` | 2,4 m | 120° | 1,2 m | 0,9 m |
| `atk_doat_menh` | 2,4 m | 60° | Bước tới cách địch 1,1 m (`execution_gap`) | 0 |
| `atk_nhat_thiem` (đề xuất, S5) | 1,9 m | 150° | 4,0 m, chỉ trong khung hiệu lực | 0,8 m |

- Vùng chém là hình quạt quanh hướng đánh, cao 1,9 m, đỉnh lùi 0,3 m ra sau người để địch đứng sát vẫn trúng. Một nhát trúng mọi mục tiêu trong vùng, mỗi mục tiêu một lần.
- Bước tiến đi từ 3 khung (`swing_lead_f`) trước khung hiệu lực tới hết khung hiệu lực, nhanh lúc đầu rồi chậm dần, tổng đúng bằng số trong bảng. Bù nhìn đứng yên nên chỉ lắc mạnh hơn theo đẩy lùi; quái thì bị đẩy đúng quãng đó.
- Đánh thường không tốn Thể Lực (thiết kế).
- Tụ lực: hệ số đòn và Thế tăng đều theo thời gian giữ, từ 0,35 đến 1,0 giây (`charge_max_time`). Thể Lực trừ lúc thả.
- Vách cao quá ngực (từ 2 m) đứng giữa người đánh và mục tiêu thì chặn đòn, của cả người chơi lẫn quái; vách 1 m thì không (QĐ-031 trong [quyet-dinh.md](../quyet-dinh.md)).
- Nhất Thiểm tốn 20 Linh Lực (cột `mana_cost` của `SkillData`), đánh trúng không hồi Linh Lực.
- Mỗi đòn một animation dùng cho mọi hướng: mô hình xoay về hướng đánh rồi mới ra đòn ([kien-truc.md](../kien-truc.md), mục 8; QĐ-019 trong [quyet-dinh.md](../quyet-dinh.md)).

**Đòn tay không** (S9, đề xuất; QĐ-042), viết như bảng trên:

| ID | Khởi động | Hiệu lực | Hồi | Nối đòn từ | Né hủy từ | Hệ số đòn | Thế | Linh Lực hồi | Tầm | Góc | Bước tiến |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `atk_tay_1` | 7 | 4 | 13 | 11 | 11 | 0,90 | 8 | 3 | 1,5 m | 100° | 0,35 m |
| `atk_tay_2` | 7 | 4 | 14 | 12 | 12 | 0,95 | 10 | 3 | 1,5 m | 100° | 0,35 m |
| `atk_tay_3` | 12 | 5 | 22 | — | 18 | 1,30 | 20 | 5 | 1,7 m | 80° | 0,7 m |
| `atk_tay_tu_luc` | 7 | 6 | 27 | — | 13 | 1,50 → 2,00 | 30 → 45 | 7 | 1,9 m | 120° | 1,0 m |
| `atk_tay_phan_kich` | 5 | 6 | 21 | 11 | 11 | 1,70 | 35 | 8 | 1,9 m | 110° | 1,0 m |
| `atk_tay_doat_menh` | 12 | 6 | 36 | — | — | 3,50 | — | 12 | 2,4 m | 60° | Như Đoạt Mệnh |

**Bộ đòn đại đao** (S12B-07; nhịp, hệ số, Thế, tầm bạn duyệt 01/01/2027, phần còn lại đề xuất (S12B)). Ba nhát mất 1,70 giây, kiếm là 1,13:

| ID | Khởi động | Hiệu lực | Hồi | Nối đòn từ | Né hủy từ | Hệ số đòn | Thế | Linh Lực hồi | Tầm | Góc | Bước tiến | Đẩy lùi |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `atk_dao_1` | 14 | 5 | 20 | 20 | 20 | 1,35 | 20 | 6 | 2,5 m | 150° | 0,5 m | 0,6 m |
| `atk_dao_2` | 15 | 5 | 22 | 22 | 22 | 1,45 | 24 | 6 | 2,5 m | 170° | 0,5 m | 0,7 m |
| `atk_dao_3` | 22 | 6 | 32 | — | 32 | 2,10 | 45 | 9 | 2,8 m | 80° | 1,0 m | 1,4 m |
| `atk_dao_tu_luc` | 12 | 6 | 34 | — | 20 | 2,00 → 3,00 | 50 → 75 | 12 | 3,0 m | 160° | 1,0 m | 1,8 m |
| `atk_dao_phan_kich` | 8 | 6 | 26 | 15 | 15 | 2,20 | 55 | 14 | 2,7 m | 140° | 1,0 m | 1,2 m |
| `atk_dao_doat_menh` | 12 | 6 | 36 | — | — | 4,00 | — | 15 | 2,4 m | 60° | Như Đoạt Mệnh | 0 |

Tụ lực bằng đại đao tốn 30 Thể Lực; kiếm, côn, tay không là 25.

**Bộ đòn côn** (S12B-08, như trên). Ba nhát mất 1,23 giây; nhát ba quét tròn:

| ID | Khởi động | Hiệu lực | Hồi | Nối đòn từ | Né hủy từ | Hệ số đòn | Thế | Linh Lực hồi | Tầm | Góc | Bước tiến | Đẩy lùi |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `atk_con_1` | 10 | 4 | 16 | 14 | 14 | 0,95 | 14 | 4 | 2,6 m | 160° | 0,35 m | 0,5 m |
| `atk_con_2` | 9 | 4 | 16 | 13 | 13 | 0,95 | 14 | 4 | 2,6 m | 175° | 0,35 m | 0,5 m |
| `atk_con_3` | 15 | 8 | 24 | — | 23 | 1,50 | 30 | 7 | 2,6 m | 360° | 0,4 m | 1,3 m |
| `atk_con_tu_luc` | 9 | 6 | 27 | — | 15 | 1,50 → 2,10 | 45 → 65 | 8 | 3,2 m | 60° | 1,4 m | 2,0 m |
| `atk_con_phan_kich` | 6 | 6 | 22 | 12 | 12 | 1,70 | 45 | 10 | 2,8 m | 150° | 1,0 m | 1,2 m |
| `atk_con_doat_menh` | 12 | 6 | 36 | — | — | 4,00 | — | 15 | 2,4 m | 60° | Như Đoạt Mệnh | 0 |

Đoạt Mệnh của mọi bộ đòn giữ 12 / 6 / 36 khung để khớp với động tác của kẻ bị đâm. Song đoản và thương còn dùng bộ đòn kiếm.

**Năm Bí Kỹ mới** (S9, đề xuất; hệ số và Thế theo [trang-bi-va-che-tao.md](trang-bi-va-che-tao.md), mục 13):

| ID | Khởi động | Hiệu lực | Hồi | Né hủy từ | Tầm | Góc | Ghi chú |
|---|---|---|---|---|---|---|---|
| `atk_ba_dao_tram` | 22 | 5 | 33 | 36 | 2,6 m | 70° | Bước tới 1,4 m, bổ dọc |
| `atk_huyet_anh` | 8 | 24 | 18 | 34 | 2,0 m | 130° | Bốn nhát, 6 khung một nhát, mỗi nhát Thế 10 |
| `atk_kim_cang_quyen` | 20 | 5 | 30 | 32 | 2,0 m | 360° | Hệ số 1,4 |
| `atk_phong_bo` | 2 | 15 | 9 | 18 | — | — | Lùi 3 m, bất tử 0,25 giây đầu, không gây đòn |
| `atk_luu_van_kiem_y` | 16 | — | 26 | 26 | 8 m | Xòe 24° | Ba luồng kiếm khí 16 m/giây, mỗi luồng Thế 15 |

## 5. Né

| Tải trọng | Kiểu né | Thời lượng | Quãng | Khung bất tử |
|---|---|---|---|---|
| Dưới 30% | Nhanh | 0,45 giây | 4,0 m | 0,08–0,38 giây |
| 30–70% | Thường | 0,50 giây | 3,5 m | 0,10–0,40 giây |
| 70–100% | Nặng | 0,70 giây | 2,8 m | 0,12–0,40 giây |
| Trên 100% | Không né được, chỉ đi bộ (thiết kế) | — | — | — |

Dòng thời gian một cú né thường:

```text
0,00        0,10   0,15                         0,40       0,50
|---Né Chuẩn--------|
            |------------- bất tử -------------|
                                                |---hồi---|   từ 0,40 được Đánh hoặc Né tiếp
```

- Được Đánh hoặc Né tiếp từ 0,38 giây (né nhanh), 0,40 giây (thường), 0,55 giây (nặng) (S9, đề xuất). Quá tải mà bấm né thì HUD báo "Quá tải, không né được".
- Né tốn 20 Thể Lực (`dodge_stamina`). Thiếu Thể Lực thì không né; thanh Thể Lực nháy và có âm báo.
- Né hủy được giai đoạn hồi của đòn, từ khung `cancel_from_f`.
- Đi nhanh ở đầu cú né, chậm dần về cuối (`dodge_burst`); tổng quãng đúng bằng bảng trên. Lùi ra sau dài 2,45 m với cú né thường.
- Trong 0,10 giây đầu chưa có khung bất tử, nhưng đòn trúng lúc đó rơi vào cửa sổ Né Chuẩn, nên đầu cú né không có khe hở. Riêng đòn chớp đỏ không né chuẩn được, nên trúng trong 0,10 giây đầu vẫn mất máu.

## 6. Né Chuẩn (S4)

- **Điều kiện:** bị đánh trúng trong 0,15 giây đầu của cú né (`perfect_window`), và đòn không phải chớp đỏ.
- **Kết quả:** không mất máu; thời gian chậm còn 0,3 trong 0,5 giây thực; đòn Đánh kế tiếp trong 1,0 giây (`counter_window`) thành Phản kích; tiếng chuông, nhân vật lóe xanh lam và một vệt sáng quét quanh người.
- **Ngay khi kích hoạt** (QĐ-028), khung bất tử bật luôn tới mốc 0,40 giây như thường, và được Đánh ngay, không phải chờ 0,40 giây. Đánh thì cú né dừng, hết khung bất tử; nhát vừa né chuẩn không trúng lại được, nhưng đòn của địch khác thì có.
- **Phản kích** tự quay về kẻ vừa ra đòn nếu nó trong 4 m (`soft_lock_range`), xa hơn thì theo mục 11. Đánh tiếp trong cửa sổ nối đòn thì sang Chém 2. Mỗi lần Né Chuẩn được một Phản kích.
- Mỗi cú né chỉ kích hoạt Né Chuẩn một lần. Đòn nhiều nhát chỉ tính nhát đầu; các nhát sau được khung bất tử che.
- Đạn (tên, phù) cũng kích hoạt Né Chuẩn.
- Độ rộng cửa sổ: Phàm Nhân ×2 (0,30 giây); Thiên Phú Ngộ Đạo Né +30%; các hệ số nhân với nhau.
- **Đòn chớp đỏ** không kích hoạt Né Chuẩn. Khung bất tử vẫn che, nhưng đòn đỏ thường kéo dài hơn khung bất tử, nên cách an toàn là né ra khỏi vùng.
- **Nhịp chuẩn:** chớp trắng của địch hiện 0,25 giây trước khung hiệu lực (mục 13). Nhấn né ngay khi thấy chớp, với phản xạ khoảng 0,2 giây, là đòn trúng trong cửa sổ Né Chuẩn.

## 7. Thể Lực và Linh Lực

**Thể Lực**

- Tối đa theo Nại Lực ([du-lieu.md](../du-lieu.md), mục 5.3).
- Chỉ tốn khi né (20) và tụ lực (25).
- Hồi 45 mỗi giây, sau khi ngừng tiêu 0,6 giây.
- Cần đủ lượng mới dùng được: còn 6 Thể Lực thì không né được cú tốn 20. Thiếu, hoặc vừa về 0, thì thanh nháy và có âm báo.

**Linh Lực**

- Tối đa theo Thần Thức ([du-lieu.md](../du-lieu.md), mục 5.3).
- Ngừng dùng 2 giây (`mana_regen_delay`) thì tự hồi 4 mỗi giây (`mana_regen`) (QĐ-050 trong [quyet-dinh.md](../quyet-dinh.md)).
- Hồi thêm khi đánh trúng theo cột `mana_gain` của đòn; một nhát trúng mấy địch thì hồi bấy nhiêu lần. Hồi đầy ở Linh Đài.
- Thiếu Linh Lực: nút không phản hồi, có âm báo và thanh nháy.
- Ma Công đốt Khí Huyết theo `health_cost`, nhưng không làm người chơi chết (còn ít nhất 1).

## 8. Thế, Phá Thế và Đoạt Mệnh (S4)

- Chỉ boss và quái tinh anh có thanh Thế, hiện dưới thanh máu (thiết kế).
- **Thanh trên đầu địch** (`EnemyBars`): thanh máu hiện khi đang bị khóa mục tiêu và trong 4 giây sau khi mất máu; địch có Thế thì hiện cả hai thanh suốt lúc giao chiến. Đang choáng thì thanh Thế cạn dần, cạn hết là địch tỉnh.
- Thế tăng theo `poise_damage` của đòn. Đòn nặng, Bí Kỹ, phản kích tăng nhiều; đúng hệ khắc ×1,25. Chấn động (mục 16) đầy thêm 30%.
- Không bị đánh 2,0 giây thì Thế giảm 15% mức tối đa mỗi giây.
- Thế đầy → choáng: boss 3,0 giây, tinh anh 2,5 giây; Thế về 0. Sau mỗi lần choáng, Thế tối đa của boss ×1,15 để không khóa choáng liên tục.
- Trong lúc địch choáng, người chơi đứng trong 2,0 m (`execution_range`, đo giữa hai tâm) và nhấn Đánh → **Đoạt Mệnh** (hệ số đòn 4,0; bất tử suốt đòn). Không bắt phải quay đúng mặt. Mỗi lần choáng được một Đoạt Mệnh; đang choáng thì đòn trúng không cộng Thế.
  - Địch nhấp nháy màu hổ phách là còn Đoạt Mệnh được. Nhiều con cùng choáng thì chọn con gần nhất; bị vách che thì không tính.
  - Trong tầm mà nhấn Đánh thì xét theo thứ tự: Đoạt Mệnh, Phản kích, đòn thường. Phá Thế bằng Chém 3 thì phải hết đòn, hoặc né hủy, rồi mới Đoạt Mệnh được.
  - Người chơi bước tới (hoặc lùi ra) cho cách địch đúng 1,1 m rồi đâm. Địch choáng ít nhất tới hết động tác, 1,5 giây, nên không tỉnh giữa chừng.
  - Địch chết vì Đoạt Mệnh thì đứng gập trên lưỡi kiếm, rút kiếm ra mới ngã.
- **Quái thường không có thanh Thế:** mỗi đòn trúng làm khựng 0,3 giây (`enemy_hitstun`), trừ khi quái đang ở khoảng từ lúc chớp báo tới hết khung hiệu lực của đòn: vẫn mất máu nhưng đòn vẫn ra (QĐ-029). Như vậy không đánh khóa quái mãi được, mà lúc quái hồi đòn thì vẫn đánh trả được. Địch có thanh Thế thì không khựng, chỉ choáng khi Thế đầy.

## 9. Hồ lô (S5)

- Lượt: 3 lúc đầu, tối đa 10 (thiết kế); nạp đầy ở Linh Đài.
- Động tác dài 0,9 giây:
  - 0–0,3 giây: nâng hồ lô. Né để hủy, không mất lượt.
  - Tại 0,3 giây: trừ lượt, bắt đầu hồi 35% Khí Huyết tối đa trong 0,5 giây.
  - 0,3–0,9 giây: khóa động tác, đi chậm còn 40%.
- Bị đánh sau mốc 0,3 giây vẫn hồi đủ, không mất lượt oan. Đây là cách hiểu "uống bị đánh trúng thì vẫn hợp lý" của S5-04. Bị đánh trước mốc đó thì không mất lượt.
- Hết lượt: không có động tác, chỉ âm báo và biểu tượng hồ lô nháy.
- Dược dẫn (S10) áp buff tại lúc trừ lượt.

## 10. Bí Kỹ và Pháp (S5)

- **Bí Kỹ:** dùng Bí Kỹ đang lắp trên vũ khí đang cầm. Nhất Thiểm lướt tới 4 m trong khung hiệu lực, chém xuyên qua; hướng lướt là hướng của mục tiêu tự nhắm, trong 5,9 m (quãng lướt cộng tầm chém), nếu không có thì theo hướng ngắm. Lướt xuyên qua thân địch mà không đẩy nó đi; hết đà khi còn ở trong thân một con to thì được trườn ra ngoài. Vách thì chặn lại. Không bất tử khi lướt.
- **Hướng ngắm** (QĐ-032): bấm bằng chuột hoặc bàn phím thì theo con trỏ, bấm bằng tay cầm thì theo hướng cần; đang khóa mục tiêu thì luôn về phía nó.
- **Pháp:** chạm rồi thả trước 0,25 giây là dùng món đang chọn trong vòng chọn; món có tác dụng lúc thả nút.
- **Hỏa Phù:** khởi động 0,35 giây, đứng yên khi niệm; phù bay thẳng 14 m/giây, tầm 12 m, hệ Hỏa, tốn 15 Linh Lực; tự nhắm trong 12 m (`spell_lock_range`); kẻ bị nhắm đứng cao thấp hơn quá 0,2 m thì phù bay chếch (đề xuất (S11)). Hồi 0,3 giây, né được từ 0,4 giây. Sức mạnh gốc 90 ([trang-bi-va-che-tao.md](trang-bi-va-che-tao.md), mục 13), hệ số đòn 1,3 và Thế 15 (đề xuất), nhân thêm bậc ăn theo của pháp khí ([du-lieu.md](../du-lieu.md), mục 5.5). Chạm gì cũng nổ, mỗi lá bùa chỉ trúng một địch; đứng sát vách mà niệm thì nổ ngay trên vách. Trúng thì khựng hình và rung như đòn kiếm. Niệm xong thì nhắm lại một lần, nên mục tiêu dời chỗ trong lúc niệm vẫn trúng.
- Bị đánh cắt ngang khi đang niệm thì không mất Linh Lực. Bí Kỹ đã trừ lúc bấm nên bị cắt ngang vẫn mất.
- Giữ Pháp quá 0,25 giây mở vòng chọn (S9): [trang-bi-va-che-tao.md](trang-bi-va-che-tao.md), mục 6.
- **Hai chiêu trên một vũ khí, sáu chiêu và ba phép thêm ở S12B:** [cong-phap.md](cong-phap.md), mục 2 đến 4.

## 11. Nhắm mục tiêu (S4)

**Tự nhắm mềm (mặc định)**

- Lúc bắt đầu Đánh, Bí Kỹ hoặc Pháp: chọn địch trong hình nón 70° quanh hướng cần (không nghiêng cần thì quanh hướng đang nhìn), trong 4 m (`soft_lock_range`); phép thì 12 m.
- Ưu tiên địch gần và nằm giữa hình nón: chọn con có (khoảng cách ÷ tầm + góc lệch ÷ nửa hình nón) nhỏ nhất. Bị vách che thì bỏ qua. Xoay mặt về mục tiêu ngay khi bắt đầu đòn; còn giữ nút ở tư thế lấy đà, hay thả đòn tụ lực, thì nhắm lại theo hướng lúc đó.
- Không có ai thì đánh theo hướng cần.
- Dùng chuột (QĐ-027): hướng đòn là hướng từ người tới con trỏ, rồi áp tự nhắm mềm quanh hướng đó. Con trỏ chiếu lên mặt phẳng nằm ngang ở ngang thân người (cao 0,8 m so với chân), không chiếu xuống mặt đất: camera nhìn chéo nên chỉ vào thân địch thì tia chiếu chạm đất ở phía sau địch. Nút Đánh trên tay cầm thì theo hướng cần. Có từ S3; xem lại sau playtest S4.

**Khóa mục tiêu (tùy chọn)**

- R3 hoặc chuột giữa để bật, tắt. Chuột giữa chọn địch gần con trỏ nhất; R3 chọn địch gần nhất, ở sau lưng thì coi như xa gấp đôi. Chỉ khóa được địch trong khung hình, trong 15 m (`lock_on_range`), không bị vách che.
- Khi khóa, chạy hướng nào mặt cũng nhìn mục tiêu; đòn đánh và tụ lực luôn về phía nó, không theo hướng cần hay con trỏ. Né vẫn lộn theo hướng cần; không bấm hướng thì lùi ra xa nó.
- Đổi mục tiêu: lăn chuột xuống là sang con kế tiếp theo chiều kim đồng hồ quanh người chơi, lăn lên là ngược lại; gạt cần phải là sang con gần nhất về phía đó trên màn hình, mỗi lần gạt đổi một lần.
- Nhả khóa khi mục tiêu xa hơn 15 m, khuất tầm nhìn quá 1,5 giây (`lock_break_time`), hoặc đã chết. Không tự nhảy sang con khác. Người chơi chết thì cũng nhả.
- Máu và Thế của mục tiêu hiện ngay trên đầu nó, kèm dấu ▼; boss thì chỉ có dấu ▼, thanh của nó ở đáy màn hình. Camera cố định nên khóa mục tiêu không xoay camera.
- Boss gầm, lặn thì không nhận đòn nhưng vẫn giữ khóa.

**Khung hình trong trận boss** (QĐ-033): lệch về phía boss 35% quãng cách, nhiều nhất 3,4 m, để thấy boss báo đòn khi nó ở đầu kia đấu trường.

## 12. Phản hồi khi trúng đòn (S3)

| Sự kiện | Hitstop (giây) | Rung | Khác |
|---|---|---|---|
| Đánh thường trúng | 0,05 | 0,15 | Chớp trắng 0,08 giây, hạt, âm theo chất liệu |
| Đòn kết chuỗi, tụ lực | 0,07–0,08 | 0,25–0,30 | |
| Phản kích | 0,08 | 0,30 | Âm riêng |
| Phá Thế | 0,10 | 0,50 | Âm cồng |
| Người chơi trúng đòn | 0,06 | 0,35 | Viền màn hình tối lại thoáng qua |
| Né Chuẩn | — (chậm 0,3) | 0 | Âm chuông, vệt sáng quanh người chơi |

- Hitstop gọi qua `TimeScale` ([kien-truc.md](../kien-truc.md), mục 9).
- **Rung màn hình:** mức rung (trauma) cộng dồn, tối đa 1, giảm 1,5 mỗi giây. Độ lệch camera = 0,15 m × mức rung, đổi hướng mỗi 0,03 giây, đặt qua `h_offset` và `v_offset` của `Camera3D`; đếm bằng giờ thực nên vẫn rung trong lúc khựng hình. Công thức cũ dùng bình phương của mức rung, khiến Chém 1 chỉ lệch 0,16 pixel, không thấy được (đổi ở S3, đề xuất). Tắt được trong Cài đặt.
- **Vệt chém:** dải lưỡi liềm dài rộng đúng bằng vùng chém, hiện lúc vung. Màu xanh ngọc nhạt, dưới ngưỡng tỏa sáng, vì trắng sáng và đỏ sáng dành cho báo đòn (mục 13).
- **Chỗ trúng:** ngôi sao vàng nhạt hiện 0,05 giây, hạt văng theo chiều đòn, màu theo chất liệu.
- Âm thanh theo chất liệu của hurtbox: thịt, kim loại, gỗ, đá, nước ([am-thanh.md](../am-thanh.md)).

## 13. Quy ước báo đòn (việc S4-09)

- Mọi đòn của địch có tư thế chuẩn bị: ít nhất 0,4 giây với quái thường, 0,5 giây với đòn nặng của boss.
- **Chớp trắng:** tia sáng bốn cánh lóe trên vũ khí, hoặc ở chỗ ra đòn khi không dùng vũ khí (cú đá thì ở bàn chân), 0,25 giây (15 khung, cột `flash_before_f`) trước khung hiệu lực. Đây là nhịp để né.
- **Chớp đỏ:** đòn không Né Chuẩn được. Chớp 0,4 giây (24 khung) trước khung hiệu lực, tia dài hơn, kèm âm trầm riêng; đòn diện rộng có thêm vòng tròn trên mặt đất, đầy dần tới lúc đánh (`WarningRing`: lặn và xoáy nước của Hà Bá). Người không phân biệt được màu vẫn nhận ra nhờ âm thanh và hình dạng.
- Màu trắng và đỏ ở độ sáng này **chỉ dành cho báo đòn**; hiệu ứng khác không dùng.
- Địch ngừng xoay theo người chơi 0,15 giây (9 khung, cột `tracking_stop_f`) trước khung hiệu lực, để né ngang có tác dụng.

## 14. Độ khó và trợ năng

- Ba mức độ khó: [du-lieu.md](../du-lieu.md), mục 5.11. Chọn lúc tạo nhân vật, đổi được bất cứ lúc nào trong Cài đặt (thiết kế); có tác dụng ngay, kể cả giữa trận. Màn hình ghi rõ mỗi mức đổi những gì, lấy số từ `BalanceConfig`. Khí Huyết mất vì hiệu ứng trạng thái cũng nhân theo mức này. Thí Luyện và Đánh Hà Bá luôn là Tu Sĩ.
- **S6** (đã làm 26/12/2026): đổi phím mọi hành động (bàn phím và tay cầm riêng); tùy chọn đòn nặng ở nút riêng (`heavy_attack`, mặc định F và RT) — bật thì giữ Đánh không còn tụ lực; tắt rung màn hình.
- **S9** (đã làm 27/12/2026): vòng chọn có chế độ nhấn: nhấn để mở, nhấn lần nữa để đóng và dùng, không phải giữ nút nào.
- **S12** (đã làm 01/01/2027): tốc độ game 70–100%; rung tay cầm và nút tắt; ẩn gợi ý nút. Tay cầm rung cùng lúc và cùng độ mạnh với màn hình, chỉ khi đang chơi bằng tay cầm (đề xuất (S12)).
- Không QTE, không bắt bấm liên tục (thiết kế).

## 15. Chỉ tiêu chấp nhận

Ngoài checklist cuối S3, S4, S5 và cổng M1 trong [kế hoạch sprint](../sprint-gd0-gd2.md). Trong ngoặc là bài thử tự động kiểm ý đó ([kiem-thu.md](../kiem-thu.md), mục 2):

- [ ] Bấm Đánh sớm tới 0,2 giây trước cửa sổ nối đòn vẫn nối được (`test_combo`).
- [ ] Cảnh thử né: trúng trong 0–0,15 giây → Né Chuẩn 10/10 lần; trúng trong 0,15–0,40 giây → không mất máu, không Né Chuẩn; trúng sau 0,40 giây → mất máu (`test_perfect_dodge`).
- [ ] Hitstop xảy ra giữa lúc bấm nút không làm mất phím trong bộ đệm (`test_hitstop`).
- [ ] Hitstop chồng lên slow-mo của Né Chuẩn không làm slow-mo kết thúc sớm (`test_perfect_dodge`).
- [ ] Địch đứng lệch hướng đánh tới 30° mà không khóa mục tiêu: đòn vẫn xoay về và trúng (`test_targeting`).
- [ ] Hai combo đủ phá Thế quái tinh anh, nhấn Đánh tiếp thì Đoạt Mệnh (`test_poise`).
- [ ] Uống hồ lô bị đánh sau mốc 0,3 giây vẫn hồi đủ (`test_flask`).
- [ ] Bí Kỹ, phép tốn đúng Linh Lực; đánh trúng thì hồi; ngừng dùng 2 giây thì tự hồi; thiếu thì không ra chiêu và có báo (`test_skills`).
- [ ] Đứng hai bên trụ 2 m không chém trúng nhau; hai bên vách 1 m thì trúng (`test_skills`).
- [ ] Cả sáu hiệu ứng trạng thái phát tác đúng việc của nó trên quái thường, tinh anh và người chơi; thanh tích hiện trên đầu địch và trên HUD (`test_status`), trên thanh boss (`test_status_boss`).
- [ ] Trúng độc còn 1 Khí Huyết thì người chơi vẫn sống (`test_status`).

## 16. Hiệu ứng trạng thái (S13)

Mọi con số ở mục này là đề xuất (S13). Dữ liệu: [du-lieu.md](../du-lieu.md), mục 4.17; công thức: mục 5.13. Code: `StatusEffectComponent`, dùng chung cho người chơi, kẻ địch, bù nhìn.

Đòn mang hệ nào thì dồn **thanh tích** của hiệu ứng hệ đó. Thanh đầy thì hiệu ứng **phát tác**.

| Hiệu ứng | Hệ | Kéo dài | Kẻ địch trúng | Người chơi trúng |
|---|---|---|---|---|
| Phá giáp | Kim | 12 giây | Phòng ngự còn một nửa | Như kẻ địch |
| Trúng độc | Mộc | 12 giây | Mất dần 15% Khí Huyết tối đa; tinh anh 10%, thú vương 7%, boss 5% | Mất dần 12% |
| Hàn băng | Thủy | 8 giây | Đi, xoay người, hồi chiêu còn 70% tốc độ; boss nghỉ giữa hai chuỗi đòn lâu hơn 1,4 lần | Chạy còn 70% tốc độ, hồi Thể Lực còn một nửa |
| Thiêu đốt | Hỏa | 4 giây | Mất dần 10%; 7%, 5%, 3,5% | Mất dần 8% |
| Chấn động | Thổ | Tức thì | Thế đầy thêm 30%; quái thường không có Thế thì choáng 1,2 giây, vẫn bị đòn đó đẩy lùi | Mất ngay 30% Thể Lực |
| Chảy máu | Huyết | Tức thì | Mất ngay 15%; 10%, 6%, 4% | Mất ngay 10% |

**Đòn nào gây hiệu ứng**

- Đòn của người chơi lấy hệ từ Phú Linh của vũ khí, phép lấy hệ của phép. Hệ vật lý và hệ Thánh không gây hiệu ứng nào.
- Hai Bí Kỹ gây hiệu ứng dù vũ khí không mang hệ: **Huyết Ảnh** gây chảy máu, **Kim Cang Quyền** gây chấn động (theo thiết kế).
- Đòn của kẻ địch mặc định là vật lý. Từ S14, Độc Thiềm gây độc (Mộc), Thủy Mãng vảy đen và Thủy quỷ gây hàn băng (Thủy); điểm tích mỗi nhát ở [ke-dich-va-boss.md](ke-dich-va-boss.md), mục 3.2 và 4.

**Thanh tích**

- Mỗi nhát cộng 20 điểm × hệ số đòn × hệ số tích riêng của đòn. Đúng hệ khắc thì ×1,25.
- Đầy ở 60 điểm với quái thường và người chơi, 120 với tinh anh, 180 với thú vương, 250 với boss. Kiếm đã phú linh chém thường: ba nhát đầy thanh quái thường, khoảng 12 nhát đầy thanh boss.
- Ngừng trúng 3 giây thì thanh cạn dần, mỗi giây 10% ngưỡng.
- Đang phát tác thì không tích thêm; hết rồi mới tích lại từ 0.
- Kẻ địch phát tác xong một lần thì ngưỡng của hiệu ứng đó ×1,3, nên không giữ boss trong một hiệu ứng mãi được. Quái về chỗ hoặc đánh lại từ đầu thì ngưỡng trở về như cũ. Ngưỡng của người chơi không đổi.

**Kháng**

- Kháng hệ nào thì điểm tích của hiệu ứng hệ đó cũng giảm theo. Kháng riêng từng hiệu ứng (`status_resist_…`) cộng thêm vào. Hai phần cộng lại nhiều nhất 80%.
- Mỗi điểm Căn Cốt trên 10: điểm tích trúng độc và thiêu đốt nhận vào giảm 1%, nhiều nhất 40%.
- Mỗi điểm Cơ Duyên trên 10: chảy máu và trúng độc mình gây ra tích nhanh hơn 1%, nhiều nhất 50%.

**Luật**

- Mất máu vì hiệu ứng không làm khựng, không đẩy lùi, không cộng Thế. Nó giết được kẻ địch, nhưng **không giết người chơi**: còn lại ít nhất 1 Khí Huyết. Chết thì phải vì một đòn nhìn thấy được.
- Phần người chơi mất nhân theo độ khó, như mọi sát thương khác.
- Phá giáp, hàn băng nhân vào số cuối cùng, sau trang bị và buff: đồ cộng thêm phòng ngự hay tốc độ hồi thì vẫn còn đúng một nửa.
- Trong trận boss, **ai gục trước thì người đó thua**: người chơi gục rồi thì boss không chết được nữa, dù nó đang cháy hay phép đã bắn ra còn đang bay.
- Đang bất tử vì Đoạt Mệnh, cảnh truyện, boss gầm hoặc lặn thì hiệu ứng đứng yên: không mất máu, không trôi giờ. Khung bất tử của cú né thì không tính: lăn đi lửa vẫn cháy.
- Nghỉ ở Linh Đài, chết, sống lại thì sạch mọi hiệu ứng.
- Hàn băng không đụng vào khung ra đòn và báo đòn của kẻ địch: chiêu vẫn đọc như cũ, chỉ thưa hơn.

**Trên màn hình**

- Kẻ địch: biểu tượng và vạch màu ngay trên thanh máu trên đầu, nên thanh máu không nhảy chỗ khi vạch hiện ra. Boss: phía trên thanh lớn ở đáy màn hình. Người chơi: góc trái trên, dưới dòng hiệu ứng đang có, phát tác thì hiện thêm tên.
- Đang tích thì mờ, vạch dài dần. Phát tác thì biểu tượng nảy lên, người chớp màu của hệ, kêu một tiếng riêng; vạch sáng rồi cạn theo giờ còn lại.
- Lời mô tả vũ khí đã phú linh, Bí Kỹ, phép có dòng "Tích hiệu ứng". Hạt lửa, hơi băng riêng cho từng hiệu ứng để tới S19-05.
- Thử nhanh: lệnh `status trung_doc` trong ô lệnh ([kiem-thu.md](../kiem-thu.md), mục 4).

## 17. Câu hỏi mở

- Người chơi có thanh Thế riêng (bị đánh ngã bởi đòn nặng) không? Đề xuất: chưa có ở Giai đoạn 1, xem lại ở Giai đoạn 3.
- Chiêu nước của Hà Bá bản cuối (S17) có gây hàn băng không? Đề xuất: có ở phase 2, chỉ với phun nước và sóng, vì chạy chậm giữa nước sâu đã là luật của phase đó.
