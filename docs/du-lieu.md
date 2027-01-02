# Dữ liệu và cân bằng

> **Mục đích:** một chỗ duy nhất mô tả bảng tính cân bằng, định dạng CSV, cách nhập vào Godot và các công thức. Đây cũng là việc "chốt tên cột CSV" của sprint S7.
> **Dùng khi:** thêm vật phẩm, kẻ địch, đòn đánh; chỉnh cân bằng; sửa importer.
> **Cập nhật:** 02/01/2027

**Về các con số:** số nào đã có trong [tài liệu thiết kế](thiet-ke.md) thì ghi "(thiết kế)". Các số còn lại là **v0 đề xuất**: điểm khởi đầu để có thứ chạy được, sẽ chỉnh qua playtest. Từ S7, giá trị trong `data/csv/` là đúng; tài liệu này chỉ cập nhật khi đổi cấu trúc hoặc công thức.

## 1. Quy trình

```text
data/csv/<tên tab>.csv                    bản đúng, nằm trong git (QĐ-038)
  → chạy importer
  → data/<loại>/<id>.tres, data/index.tres, data/balance.tres
  → autoload Database đọc khi chạy game
```

**Không sửa thẳng `.tres` trong các thư mục có tab:** lần nhập sau sẽ ghi đè.

**Sửa số, chọn một trong hai cách:**

- Sửa thẳng file CSV bằng trình soạn chữ. Nhanh nhất khi đổi vài số.
- Sửa trong bảng tính [bang-can-bang.xlsx](bang-can-bang.xlsx), mở bằng Excel hoặc tải lên Google Sheets (File → Import). Bảng có sẵn các tab phụ tự tính lại (mục 8). Lưu file, rồi tách ra CSV: `py -3.12 tools/data/sheet.py csv <file>`. Với Google Sheets thì tải về bằng File → Download → Microsoft Excel trước. Tab không đổi thì CSV giữ nguyên từng byte, nên `git diff` chỉ hiện ô vừa sửa.

`sheet.py csv` in từng ô sẽ đổi. Bảng tính thiếu dòng hoặc cột mà CSV đang có (thường vì nó cũ hơn CSV) thì lệnh dừng và không ghi gì; đúng là muốn xóa thì thêm `--cho-xoa` vào cuối lệnh. Đổi ID cũng tính là xóa dòng cũ.

Sửa thẳng CSV rồi muốn bảng tính theo kịp: `py -3.12 tools/data/sheet.py build`. Lệnh này dựng lại cả file, đừng để số chưa tách trong đó. Script cần Python và thư viện `openpyxl`; không có thì tải từng tab dạng CSV rồi lưu đè vào `data/csv/`.

**Chạy importer, chọn một trong hai cách:**

- Trong editor: mở `tools/data/import_csv.gd` ở Script Editor, chọn File → Run (Ctrl+Shift+X). Kết quả ở khung Output.
- Dòng lệnh: `<godot> --headless --path . --script tools/data/run_import.gd`. Thêm `-- --check` thì chỉ so CSV với `.tres`, không ghi gì. Mã thoát 1 là có lỗi, hoặc `--check` thấy khác.

**Quy tắc cho bảng tính**

- Đặt Locale của bảng tính là **United States** (File → Settings → Locale). Locale Việt Nam dùng dấu phẩy thập phân, CSV sẽ ra `1,25` và importer đọc sai.
- Dòng 1 là tên cột, **trùng tên biến `@export`** trong class Resource tương ứng, vì importer gán giá trị theo tên. Đổi tên biến thì đổi tên cột cùng lúc.
- Cột đầu tiên là `id`. Riêng `loot` và `vendors` thì cột đầu là ID của bảng hoặc người bán, nhiều dòng cùng ID ghép thành một bảng; `enhance_costs` bắt đầu bằng `level`, `grade_up_costs` bằng `to_grade`.
- Cột có tên bắt đầu bằng `_` là ghi chú, importer bỏ qua (ví dụ `_ghi_chu`).
- Không gộp ô; dòng có `id` trống thì bỏ qua. Được dùng công thức trong bảng tính — CSV chỉ chứa giá trị.
- CSV là UTF-8, giữ nguyên chữ tiếng Việt có dấu, ngăn cột bằng dấu phẩy. Đừng dùng "Save as CSV" của Excel: nó chọn dấu ngăn và bảng mã theo máy, có khi ra `;`. Lưu `.xlsx` rồi dùng `sheet.py`. Gặp file ngăn bằng `;`, importer báo lỗi và không nhập tab đó.
- Thư mục `data/csv/` có file `.gdignore`, để Godot không tự nhập CSV thành bản dịch (Translation).

## 2. Định dạng giá trị trong ô

| Kiểu | Cách viết | Ví dụ |
|---|---|---|
| Số nguyên | | `450` |
| Số thực | Dấu chấm thập phân | `1.25` |
| Đúng / sai | `TRUE` hoặc `FALSE` | `TRUE` |
| ID | ASCII, `snake_case` | `wpn_thanh_phong_kiem` |
| Chữ hiển thị | Tiếng Việt có dấu | `Thanh Phong Kiếm` |
| Danh sách | Ngăn bằng `;` | `kiem;song_doan` |
| Từ điển | `khóa:giá trị`, ngăn bằng `;` | `than_phap:D;luc_dao:E` |
| Modifier | `chỉ_số:+giá trị` (cộng phẳng) hoặc `chỉ_số:+giá trị%` (phần trăm) | `max_health:+5%;flask_max:+1` |
| Đường dẫn | Tính từ `res://` | `art/icons/wpn_thanh_phong_kiem.png` |
| Màu | `#rrggbb` | `#98ae58` |
| Ô trống | Về giá trị mặc định của biến trong class | |

Với biến kiểu mảng có kiểu (`Array[StringName]`…), importer dùng `assign()` thay vì gán thẳng, vì Godot không cho gán mảng không kiểu vào biến mảng có kiểu.

## 3. ID và tiền tố

- ID không dấu, `snake_case`, **không đổi sau khi đã dùng**: file lưu game ghi ID, đổi ID là phải viết hàm chuyển đổi save.
- Tên sau tiền tố theo [thuat-ngu.md](thuat-ngu.md).

| Tiền tố | Loại | Ví dụ |
|---|---|---|
| `org_` | Xuất thân | `org_kiem_khach` |
| `wpn_` | Vũ khí | `wpn_thanh_phong_kiem` |
| `arm_` | Giáp | `arm_ngu_phu_than` |
| `tsm_` | Ngọc bội | `tsm_huyet_ngoc` |
| `cat_` | Pháp khí | `cat_phat_tran` |
| `tool_` | Pháp bảo | `tool_dinh_than_phu` |
| `aff_` | Phú Linh | `aff_cuong` |
| `sta_` | Hiệu ứng trạng thái | `sta_trung_doc` |
| `con_` | Đồ tiêu hao (đan, phù ném, dầu, túi Linh Thạch) | `con_hoi_xuan_dan` |
| `add_` | Dược Dẫn | `add_cuong_luc` |
| `mat_` | Nguyên liệu | `mat_hac_thiet` |
| `key_` | Vật phẩm truyện, vật phẩm nâng cấp | `key_tinh_hach_ha_ba` |
| `art_` | Bí Kỹ | `art_nhat_thiem` |
| `spl_` | Phép | `spl_hoa_phu` |
| `inn_` | Tâm pháp | `inn_tuy_phong` |
| `bok_` | Sách công pháp: `bok_` cộng phần sau tiền tố của thứ nó dạy | `bok_liet_dia_tram` |
| `atk_` | Đòn đánh | `atk_kiem_1`, `atk_thuy_tac_chem` |
| `enm_` | Kẻ địch | `enm_thuy_tac` |
| `boss_` | Boss | `boss_ha_ba` |
| `tln_` | Thiên Phú | `tln_bo_phap_nhe` |
| `rlm_` | Cảnh giới | `rlm_lien_tu` |
| `pal_` | Bộ màu nhân vật | `pal_khoi_lam` |
| `rcp_` | Công thức | `rcp_hoi_xuan_dan_0` |
| `loot_` | Bảng rơi đồ | `loot_thuy_tac` |
| `vnd_` | Người bán | `vnd_cho_trai` |
| `fac_` | Phe, hội | `fac_tan_tu` |
| `qst_` | Nhiệm vụ | `qst_phu_h1_tieng_sao` |
| `npc_` | Người nói chuyện được | `npc_lao_ngu` |
| `ld_` | Linh Đài | `ld_test_01` |

**Không nằm trong bảng tính:**

- Bộ màu nhân vật (`PaletteData`, `data/palettes/`) và nhiệm vụ: tạo trong editor, vì màu phải nhìn mới chọn được. Importer vẫn đưa chúng vào `data/index.tres`, nên thêm bộ màu xong thì chạy importer một lần.
- Vật thể bền vững đặt trong level: `<loại>_<khu>_<số>`, ví dụ `chest_test_01`, `shortcut_test_01`, `gather_test_01`, `tinh_phach_h1_01`. Đây cũng là tên cờ của chúng trong `GameState`.
- Cờ truyện: `f_<hồi>_<sự_việc>`, ví dụ `f_h1_trai_da_chiem`. Cờ của một huynh đệ: `f_hd_<tên>`.
- Lựa chọn trong thoại: `<việc>_<lựa chọn>`, ví dụ `tieng_sao_giai_thoat`. Vùng có tên trong khu: `area_<khu>_<chỗ>`.

## 4. Các tab và cột

Mỗi tab ứng với một class Resource ([kien-truc.md](kien-truc.md), mục 10). Cột chung của các tab vật phẩm: `id`, `name` (tên hiển thị), `description`, `icon`, `price`, `grade` (phẩm 0–5), `weight` (trọng lượng). Tab nào không cần thì bỏ cột.

### 4.1 `balance` → `data/balance.tres` (từ S1-07, nhập tự động từ S7)

Hai cột `key`, `value` (thêm `_ghi_chu` tùy ý). Mỗi `key` là một biến của `BalanceConfig`; danh sách ở mục 7. Thêm key thì thêm cả biến trong `data/classes/balance_config.gd` lẫn dòng trong CSV: thiếu một bên là importer báo lỗi.

### 4.2 `origins` → OriginData (S7)

| Cột | Ý nghĩa |
|---|---|
| `name`, `description` | Tên và một dòng tả lối chơi, hiện ở màn chọn xuất thân |
| `can_cot` … `co_duyen` | 8 cột thuộc tính khởi đầu, theo thứ tự chuẩn |
| `start_equipment` | Ô → ID, ví dụ `weapon_1:wpn_thanh_phong_kiem;body:arm_tu_tu_than` |
| `start_items` | ID → số lượng, ví dụ `con_hoi_xuan_dan:2` |
| `start_spells` | Danh sách ID phép |

Không có cột cấp: importer tính cấp = tổng thuộc tính − 79, in ra để so, và báo lỗi nếu nhỏ hơn 1. `test_data` giữ cấp đúng của từng xuất thân.

### 4.3 `weapons` → WeaponData (S7)

| Cột | Ý nghĩa |
|---|---|
| `weapon_type` | `kiem`, `dai_dao`, `con`, `thuong`, `song_doan` |
| `moveset` | Bộ chiêu. Tới hết Giai đoạn 2 mọi vũ khí dùng chung bộ chiêu `kiem` (thay cho `&"sword"` trong ví dụ S7); riêng đánh tay không có bộ `tay` từ S9 (QĐ-042) |
| `grade` | Phẩm 0–5 |
| `base_attack` | Công gốc |
| `weight` | Trọng lượng |
| `requirements` | Ví dụ `luc_dao:16` |
| `scaling` | Ví dụ `than_phap:D;luc_dao:E`. Đoạn Kiếm dùng khóa đặc biệt `cao_nhat:D` |
| `element` | Hệ sát thương mặc định, thường là `vat_ly` |
| `default_art` | Bí Kỹ lắp sẵn |
| `fixed_art` | `TRUE` với thần binh (không tháo Bí Kỹ) |

Không có cột cường hóa tối đa: suy ra từ phẩm (mục 5.4).

### 4.4 `armors` → ArmorData (S7)

| Cột | Ý nghĩa |
|---|---|
| `slot` | `head`, `body`, `arms`, `legs` |
| `set_id` | Bộ giáp, để nhóm trong UI |
| `defense` | Phòng ngự |
| `resists` | Kháng theo hệ, ví dụ `hoa:0.1;thuy:0.05` |
| `weight` | Trọng lượng |

### 4.5 `talismans` → TalismanData (S7)

| Cột | Ý nghĩa |
|---|---|
| `modifiers` | Ví dụ `max_health:+5%`. Kháng và `flask_max` có gốc bằng 0 nên chỉ cộng phẳng được |
| `hook` | ID hiệu ứng viết trong code, khi modifier không đủ diễn tả; trống nếu không cần |

### 4.6 `catalysts` → CatalystData (S9)

| Cột | Ý nghĩa |
|---|---|
| `school` | Hệ phép được tăng: `dao_thuat`, `phat_an`, `long_ngon`, `ma_cong`, `di_thuat`, `bach_gia` |
| `power` | Hệ số sức phép, 1.0 là chuẩn |
| `scaling` | Như vũ khí, ví dụ `ngo_tinh:C` |
| `requirements`, `weight` | Như vũ khí |

### 4.7 `skills` → SkillData: Bí Kỹ và phép (S7; S5–S6 tạo tay)

| Cột | Ý nghĩa |
|---|---|
| `kind` | `art` (Bí Kỹ) hoặc `spell` (phép) |
| `school` | Hệ phép (chỉ phép) |
| `weapon_types` | Loại vũ khí lắp được (chỉ Bí Kỹ); trống là mọi loại |
| `slots` | Số Tâm Khiếu chiếm, 1–2 (chỉ phép) |
| `mana_cost` | Linh Lực tiêu |
| `health_cost` | Phần trăm Khí Huyết tối đa bị đốt (Ma Công), ví dụ `0.05` |
| `base_power` | Sức mạnh gốc của phép |
| `attack` | ID `AttackData` mô tả thời gian, hệ số đòn, Thế của chiêu |
| `element` | Hệ |
| `requirements` | Yêu cầu thuộc tính |
| `dao_tam_min`, `dao_tam_max` | Ngưỡng Đạo Tâm (thiết kế: Phật Ấn bậc cao ≥ +30, Ma Công bậc cao ≤ −30); trống là không giới hạn |
| `effect` | ID hiệu ứng viết trong code (buff, hồi máu, tàng hình…) |

| `magnitude`, `duration` | Độ lớn và thời gian (giây) của `effect` |
| `modifiers` | Buff chỉ số trong `duration` giây, viết như ngọc bội |

Từ S9 game dùng mọi cột. Hết S12B có 12 Bí Kỹ và 11 phép. Các `effect`:

| `effect` | Việc | `magnitude` |
|---|---|---|
| `pierce` | Lướt xuyên qua thân địch | — |
| `backstep` | Lùi ra sau, không gây đòn | Số giây bất tử |
| `strike` | Đánh thẳng xuống chỗ mục tiêu, không có đường bay | — |
| `buff` | Đăng ký `modifiers` trong `duration` giây | — |
| `heal` | Hồi dần trong `duration` giây | Phần Khí Huyết tối đa |
| `lifesteal` | Hồi theo sát thương gây ra | Phần sát thương |
| `stealth` | Ẩn thân `duration` giây | Quái ở xa hơn chừng này mét thì không thấy |
| `parry` | Thế đỡ trong khung hiệu lực; bị đánh thì ra đòn `chain_next` (S12B) | — |
| `sword_qi` | `duration` giây, mỗi nhát thường bắn thêm đòn `chain_next` (S12B) | — |
| `whirl` | Vừa đánh vừa đi, trụ vững (S12B) | Phần tốc độ chạy |
| `leap` | Nhảy tới mục tiêu trong lúc khởi động, không trúng đòn (S12B) | Khung bắt đầu rời đất |
| `deflect` | Gạt tên, đạn bay vào vùng chém (S12B) | — |
| `orbit` | Kiếm bay quanh người `duration` giây, tự lao vào địch (S12B) | Giây giữa hai thanh |
| `burrow` | Độn thổ tới sau lưng mục tiêu (S12B) | Tầm, mét |
| `mine` | Chôn bùa nằm `duration` giây (S12B) | Số lá tối đa |

`chain_next` của đòn người chơi là đòn đi kèm của chiêu: nhát chém trả, luồng kiếm khí. `pierce` bằng `TRUE` là đạn xuyên qua người.

### 4.8 `tools` → ToolData (S9)

Cột: `cooldown` (giây), `effect`, `magnitude`, `duration` (giây). `effect` là `bind` (giữ một kẻ đứng yên `duration` giây, tầm `magnitude` mét) hoặc `death_ward` (đòn chí mạng đầu tiên trong `duration` giây để lại 1 Khí Huyết).

### 4.9 `consumables` → ConsumableData (S9)

Cột: `kind` (`pill` đan, `throwable` phù ném, `oil` dầu bôi, `additive` dược dẫn, `bag` túi Linh Thạch), `effect`, `magnitude`, `duration`, `max_stack`.

Thêm `modifiers` như phép. `effect` đang có: `heal`, `mana`, `buff` (đưa `modifiers` vào trong `duration` giây), `linh_thach`, `respec`. Độ lớn ghi ở mức hạ phẩm; đan trung, thượng phẩm nhân `magnitude` và `modifiers` với `quality_mult`, không nhân thời gian. Dược dẫn không có mức chất lượng.

### 4.10 `materials`, `key_items` → ItemData (`key_items` từ S8, `materials` từ S10)

Cột: `grade` (phẩm của nguyên liệu, nếu có), `price` (trống là không mua bán được), `max_stack`, `use_effect` (chỉ vật phẩm nâng cấp hồ lô: `flask_charge` cho Linh Quả Tử, `flask_potency` cho Linh Lộ).

### 4.11 `attacks` → AttackData: đòn của người chơi và kẻ địch (S7; S3–S6 tạo tay)

Mọi thời gian tính bằng **khung hình ở 60 FPS**, hậu tố `_f` (30 khung = 0,5 giây).

| Cột | Dùng cho | Ý nghĩa |
|---|---|---|
| `owner` | Cả hai | Bộ chiêu (`kiem`) hoặc ID kẻ địch |
| `animation` | Cả hai | Tên animation, không kèm hướng |
| `startup_f`, `active_f`, `recovery_f` | Cả hai | Khởi động (với quái: thời gian báo đòn), hiệu lực, hồi |
| `combo_from_f` | Người chơi | Bắt đầu nhận nút nối đòn |
| `cancel_from_f` | Người chơi | Bắt đầu được né để hủy |
| `motion_value`, `motion_value_max` | Cả hai | Hệ số đòn; hệ số khi tụ lực đầy (0 là đòn không tụ lực được) |
| `poise_damage`, `poise_damage_max` | Cả hai | Lượng Thế gây ra; lượng khi tụ lực đầy |
| `stamina_cost` | Người chơi | Thể Lực tiêu |
| `mana_gain` | Người chơi | Linh Lực hồi khi trúng |
| `hitstop` | Cả hai | Giây |
| `shake` | Cả hai | Mức rung 0–1 |
| `knockback` | Cả hai | Quãng đẩy lùi mục tiêu (m) |
| `hit_range`, `hit_arc` | Cả hai | Bán kính (m) và góc quét (độ) của vùng chém hình quạt: nhiều nhất 175, hoặc 360 là cả vòng tròn. Từ 180 tới dưới 360 thì thành hình tròn cắt phẳng phía sau lưng, vì vùng chém phải là hình lồi (Quất Đuôi của Thủy Mãng, 220). `hit_range` bằng 0 thì dùng hình đặt sẵn trong scene. Với tia nước, `hit_arc` là góc tia quét qua |
| `hit_step_f` | Cả hai | Chiêu kéo dài, trúng nhiều nhát: cứ chừng này khung một nhát. 0 là cả đòn chỉ trúng một nhát |
| `lunge` | Cả hai | Bước tiến khi ra đòn (m) |
| `lunge_stop` | Quái, boss | Đang lao tới thì dừng khi người chơi còn ở trước mặt chừng này (m, giữa hai tâm), để đánh gần không vọt qua. 0 là luôn đi hết `lunge` |
| `pull_speed` | Boss | Hút người chơi lại gần với tốc độ này trong lúc báo đòn (m/giây) |
| `red` | Quái | `TRUE` là đòn chớp đỏ |
| `flash_before_f` | Quái | Chớp báo trước khung hiệu lực bao nhiêu khung |
| `tracking_stop_f` | Quái | Ngừng xoay theo người chơi trước khung hiệu lực bao nhiêu khung. Với chiêu lặn là lúc bóng nước thôi bám theo người chơi |
| `range_min`, `range_max` | Quái | Khoảng cách dùng chiêu (m) |
| `weight`, `cooldown` | Quái | Trọng số khi bốc chiêu; hồi chiêu (giây) |
| `phase` | Boss | Phase dùng được, ví dụ `1;2`; trống là phase nào cũng dùng |
| `chain_next` | Quái, boss | ID đòn ra tiếp ngay khi hết khung hiệu lực, thành một chuỗi; phần hồi tính ở đòn cuối. Đòn nối theo để `weight` bằng 0 cho khỏi bị bốc riêng |
| `projectile` | Cả hai | Đường dẫn scene đạn, nếu có. Đòn có đạn thì `hit_range` bằng 0 |
| `projectile_speed`, `projectile_range` | Cả hai | Tốc độ đạn, hoặc con sóng của boss (m/giây); bay hết quãng này thì mất (m) |
| `pierce` | Cả hai | `TRUE` là đạn xuyên qua người, mỗi kẻ trúng một lần; chỉ dừng khi chạm vách hoặc hết quãng |
| `projectile_count`, `projectile_spread` | Cả hai (quái từ S14) | Số viên mỗi lần bắn; góc xòe từ viên ngoài cùng bên này sang bên kia (độ) |
| `element` | Cả hai | Hệ riêng của đòn (S13). Trống: đòn của người chơi theo Phú Linh của vũ khí hoặc hệ của phép, đòn của kẻ địch là vật lý |
| `status` | Cả hai | ID hiệu ứng mà đòn dồn thanh tích, dù đòn mang hệ gì. Trống là hiệu ứng của hệ đó (S13) |
| `status_mult` | Cả hai | Điểm tích của đòn nhân chừng này; trống là 1 (S13) |

### 4.12 `enemies` → EnemyData (S7)

| Cột | Ý nghĩa |
|---|---|
| `icon` | Hình trong Vạn Thú Lục (S10) |
| `family`, `role`, `act` | Dòng, vai, Hồi (0 là Mở đầu) |
| `health`, `defense`, `attack_power` | Khí Huyết, phòng ngự, sức công |
| `poise` | Thế tối đa; 0 là không có thanh Thế (quái thường) |
| `walk_speed`, `run_speed` | m/giây |
| `detect_range`, `leash_range` | Tầm phát hiện; khoảng cách tối đa rời chỗ đứng trước khi quay về (m) |
| `keep_min`, `keep_max` | Quái đánh xa: khoảng cách muốn giữ với người chơi (m); 0 là quái cận chiến |
| `retreat_range`, `retreat_speed`, `retreat_time`, `retreat_limit` | Quái đánh xa: người chơi tới gần dưới mức này (m) thì lùi, với tốc độ này (m/giây), mỗi lần dài nhất chừng này giây, tối đa chừng này lần rồi mới đánh gần |
| `weakness` | Hệ khắc |
| `phase_thresholds` | Boss: Khí Huyết còn dưới tỉ lệ này thì sang phase kế, mỗi phase một số, ví dụ `0.5` |
| `resists` | Kháng theo hệ |
| `attacks` | Danh sách ID `AttackData` |
| `loot_table` | ID bảng rơi đồ |
| `linh_thach` | Trống là tự tính theo Hồi và vai (mục 5.9) |
| `bestiary_text` | Lời trong Vạn Thú Lục. Trống là loài không có trang và không được đếm, như bù nhìn |

### 4.13 Các tab còn lại

| Tab | Class | Cột | Từ sprint |
|---|---|---|---|
| `talents` | TalentData | `realm_min` (ID cảnh giới mà Thiên Phú này hiện ra để chọn), `modifiers`, `hook` (tên đoạn code chạy khi có sự kiện), `hook_value` (con số của hook). Trong `description`, `{value}` được thay bằng con số của modifier hoặc hook, nên đổi cân bằng không phải sửa lời | S8 |
| `realms` | RealmData | `order`, `attribute_cap`, `spell_slots_bonus` và `talisman_slots_bonus` (cộng dồn từ Phàm Thai lên), `talent_choices` (số Thiên Phú bày ra để chọn lấy một), `required_item` | S8 |
| `affinities` | AffinityData | `element` (hệ sát thương sau khi phú linh), `attribute` (thuộc tính được nâng), `raise` và `letter` (nâng chừng này nấc, và ít nhất là bậc này), `lower` (thuộc tính khác giảm chừng này nấc, dưới E thì mất), `poise_mult`, `attack_speed_mult`, `bane_family` và `bane_mult` (đánh dòng quái này thì sát thương nhân thêm) | S9 |
| `recipes` | RecipeData | `station` (`forge`, `alchemy`), `output`, `output_count`, `inputs` (ID:số lượng), `linh_thach`, `quality` (0 hạ, 1 trung, 2 thượng phẩm; các dòng cùng `output` hiện chung một mục trong Đan Phòng), `unlock` (cờ hoặc vật phẩm; trống là có sẵn) | S10 |
| `enhance_costs` | BalanceConfig | `level` (1–15), `material`, `material_count`, `linh_thach` | S10 |
| `grade_up_costs` | BalanceConfig | `to_grade` (1–4; Tiên phẩm lên theo truyện nên không có giá), `ore`, `ore_count`, `core`, `core_count`, `linh_thach` | S10 |
| `loot` | LootTableData, gồm các `LootEntry` | `table_id`, `item`, `chance` (0–1), `min_count`, `max_count`, `group` — nhiều dòng cùng `table_id` thành một bảng; dòng không có `group` tung riêng, các dòng cùng `group` rơi tối đa 1 món ([dac-ta/trang-bi-va-che-tao.md](dac-ta/trang-bi-va-che-tao.md), mục 10) | S10 |
| `vendors` | VendorData, gồm các `VendorEntry` | `vendor_id`, `item`, `price` (trống là giá của vật phẩm), `stock` (−1 là không giới hạn), `restock` (`never`, `rest`) | S10 |
| `factions` | FactionData | `kind` (`phe`, `hoi`), `rank_names` (tên bậc 1–4, ví dụ `Học Đồ;Đan Sư;Đại Đan Sư;Đan Tông`) | S11 |
| `npcs` | NpcData | `icon` (chân dung 48×48 trong khung thoại). `name` phải trùng tên người nói trong file thoại, vì chân dung tra theo tên | S11 |

**Nhiệm vụ không dùng CSV:** mỗi nhiệm vụ có nhiều bước lồng nhau, nên tạo `QuestData` trực tiếp trong editor ([dac-ta/nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md)).

### 4.14 Importer làm gì (S7-03)

Code nằm trong `tools/data/`: `csv_importer.gd`, `csv_table.gd` (đọc file), `cell_parser.gd` (đổi ô thành giá trị). Có ba kiểu tab: mỗi dòng một file (hằng `TABS`), nhiều dòng cùng ID ghép thành một file (`GROUPED`: `loot`, `vendors`), và bảng giá ghi vào `balance.tres` (`COSTS`: `enhance_costs`, `grade_up_costs`; các bậc phải liền nhau từ 1).

1. Với mỗi file CSV: tìm class theo tên tab. Tab nào thiếu file thì giữ nguyên các `.tres` đang có và cảnh báo; file có tên không phải tên tab cũng bị cảnh báo.
2. Với mỗi dòng: mở file `.tres` đã có (giữ UID, các tham chiếu không vỡ) hoặc tạo mới → gán từng cột vào biến cùng tên, đổi kiểu theo kiểu của biến → ghi file, chỉ khi có gì đổi.
3. Không tự xóa `.tres` khi dòng bị xóa khỏi bảng tính; in danh sách "mồ côi" để xóa tay.
4. Kiểm tra và **báo lỗi nhưng không dừng giữa chừng**; ô lỗi thì giữ giá trị cũ. Các lỗi bắt được: cột không có biến tương ứng, ID trùng hoặc sai tiền tố, giá trị ngoài khoảng hoặc ngoài danh sách lựa chọn đã khai báo ở biến, sai kiểu, tên chỉ số lạ trong modifier, ô bắt buộc bị trống, file hay scene không có, ID khác loại (chiêu trỏ tới vũ khí, giáp thân đặt vào ô mũ), công thức hỏng (`#REF!`).
   - Dòng có số ô khác dòng tên cột thì bỏ cả dòng, giữ file cũ: thừa hay thiếu một dấu phẩy là mọi ô phía sau lệch cột.
   - Tab ghép (`loot`, `vendors`) có một dòng sai ID thì giữ nguyên mọi bảng của tab đó: ghi tiếp là mất dòng mà không ai để ý.
   - Không ghi được file thì báo lỗi, và lần nhập sau vẫn thấy là còn khác.
5. ID vật phẩm, phép tham chiếu tới thứ chưa có dữ liệu (`default_art`, `start_spells`…) chỉ là **cảnh báo**, vì bảng tính được viết trước cho sprint sau. Riêng `attacks`, `attack`, `chain_next` là lỗi: game cần đòn đó ngay.
6. Ghi `data/index.tres`, gồm cả nhiệm vụ tạo tay trong `data/quests/`.
7. In tóm tắt: số file tạo mới, cập nhật, giữ nguyên, số lỗi. Chạy lại bao nhiêu lần cũng ra cùng kết quả, không tạo bản trùng.

**Thêm một tab mới:** viết class trong `data/classes/` (có `@tool`, không dùng mảng Packed: [kien-truc.md](kien-truc.md), mục 10), thêm một dòng vào `TABS` (hoặc `GROUPED`), thêm tên tab vào `TABS` của `tools/data/sheet.py`, tạo file CSV.

### 4.15 `inner_arts` → InnerArtData: tâm pháp (S12B)

Là vật phẩm: có trong túi là đã học. Cột riêng:

| Cột | Ý nghĩa |
|---|---|
| `modifiers` | Viết như ngọc bội; nguồn là `inner:<id>` |
| `dodge_stamina`, `dodge_mana` | Trả lại mỗi lần Né Chuẩn |
| `steady` | `TRUE`: đang ra đòn thì trúng đòn không bị choáng, trừ đòn chớp đỏ |
| `rage`, `rage_floor` | Sát thương cộng thêm nhiều nhất, và phần Khí Huyết còn lại mà từ đó trở xuống thì được đủ mức; tăng đều từ lúc đầy Khí Huyết |

### 4.16 `books` → BookData: sách công pháp (S12B)

Cột riêng: `teaches`, ID của Bí Kỹ, phép hoặc tâm pháp mà cuốn sách dạy. Loại sách (Võ Phổ, Pháp Quyển, Tâm Quyết) suy ra từ đó, `name` viết sẵn cả hai phần.

### 4.17 `statuses` → StatusData: hiệu ứng trạng thái (S13)

Sáu dòng, mỗi hệ một dòng; luật ở [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 16. Ngoài `id`, `name`, `description`, `icon`:

| Cột | Ý nghĩa |
|---|---|
| `element` | Đòn hệ này thì dồn thanh tích của hiệu ứng. Mỗi hệ nhiều nhất một hiệu ứng |
| `color`, `sound` | Màu của vạch và của lần chớp trên người, viết `#rrggbb`; tiếng lúc phát tác |
| `duration` | Kéo dài bao lâu (giây); trống là xảy ra rồi hết ngay |
| `health_loss` | Vai của người trúng → phần Khí Huyết tối đa bị lấy, tính cho cả thời gian kéo dài |
| `defense_mult`, `speed_mult`, `stamina_regen_mult` | Trong lúc kéo dài: phòng ngự, tốc độ, tốc độ hồi Thể Lực còn chừng này phần; nhân vào số cuối, sau mọi modifier |
| `poise_part`, `stun_time`, `stamina_part` | Xảy ra một lần: phần Thế tối đa cộng ngay; kẻ không có Thế thì choáng chừng này giây; người chơi mất chừng này phần Thể Lực |

Vai: `thuong`, `tinh_anh`, `thu_vuong`, `boss` như cột `role` của `enemies`, thêm `nguoi_choi`.

## 5. Công thức

### 5.1 Cấp (thiết kế)

Cấp = tổng 8 thuộc tính − 79. Lưu thuộc tính, không lưu cấp.

### 5.2 Giá lên cấp (thiết kế)

Giá để lên từ cấp L: **C(L) = 2L² + 30L + 270** Linh Thạch.

Kiểm tra: C(1) = 302, C(30) = 2.970, C(60) = 9.270.

| Khoảng cấp (cuối Hồi theo thiết kế) | Tổng Linh Thạch |
|---|---|
| 8 → 20 (hết Hồi 1) | 12.760 |
| 20 → 32 (hết Hồi 2) | 28.312 |
| 32 → 44 (hết Hồi 3) | 50.776 |
| 44 → 54 (hết Hồi 4) | 64.460 |
| 54 → 62 (hết Hồi 5) | 68.944 |

### 5.3 Chỉ số dẫn xuất (v0)

Mốc giảm hiệu quả theo thiết kế: Căn Cốt sau 25 và 45; thuộc tính khác sau 20 và 40.

| Chỉ số | Theo | Tới mốc 1 | Giữa 2 mốc | Sau mốc 2 |
|---|---|---|---|---|
| Khí Huyết | Căn Cốt | 150 + 30 mỗi điểm | +20 mỗi điểm | +5 mỗi điểm |
| Linh Lực | Thần Thức | 100 + 5 mỗi điểm | +3 mỗi điểm | +1 mỗi điểm |
| Thể Lực | Nại Lực | 70 + 3 mỗi điểm | +1,5 mỗi điểm | +0,5 mỗi điểm |
| Tải trọng tối đa | Nại Lực | 30 + 2 mỗi điểm | +1,2 mỗi điểm | +0,4 mỗi điểm |
| Phòng ngự | Cấp và giáp | 20 + cấp + tổng phòng ngự của giáp | | |

| Điểm thuộc tính | 10 | 20 | 30 | 40 | 50 | 60 | 99 |
|---|---|---|---|---|---|---|---|
| Khí Huyết | 450 | 750 | 1.000 | 1.200 | 1.325 | 1.375 | 1.570 |
| Linh Lực | 150 | 200 | 230 | 260 | 270 | 280 | 319 |
| Thể Lực | 100 | 130 | 145 | 160 | 165 | 170 | 189,5 |
| Tải trọng | 50 | 70 | 82 | 94 | 98 | 102 | 117,6 |

Các chỉ số giữ số lẻ, chỉ làm tròn khi hiện lên màn hình (QĐ-041).

| Xuất thân | Cấp | Khí Huyết | Linh Lực | Thể Lực | Tải trọng |
|---|---|---|---|---|---|
| Kiếm Khách | 8 | 510 | 150 | 106 | 54 |
| Võ Phu | 9 | 600 | 140 | 109 | 56 |
| Đạo Sĩ | 6 | 420 | 175 | 97 | 48 |
| Tăng Nhân | 7 | 540 | 165 | 103 | 52 |
| Thợ Săn Yêu | 5 | 450 | 150 | 100 | 50 |
| Vô Căn | 1 | 450 | 150 | 100 | 50 |

Chỉ số phụ (v0):

- Tốc độ niệm phép: +1% mỗi điểm Thân Pháp trên 10, tối đa +40%.
- Tỉ lệ rơi đồ: × (1 + 0,01 × (Cơ Duyên − 10)), không dưới ×1.
- Hiệu ứng trạng thái (S13, đề xuất): mỗi điểm Căn Cốt trên 10 kháng trúng độc, thiêu đốt thêm 1%, tối đa 40%; mỗi điểm Cơ Duyên trên 10 làm chảy máu, trúng độc mình gây ra tích nhanh hơn 1%, tối đa 50%.
- Kháng hệ (giảm sát thương) chưa ăn theo thuộc tính nào, chỉ có từ ngọc bội, đan, tâm pháp.

### 5.4 Sức công vũ khí (thiết kế và S7)

```text
công = công gốc × hệ số phẩm × (1 + 0,08 × cấp cường hóa) × (1 + Σ bậc[thuộc tính] × đường cong(điểm thuộc tính))
```

| Bậc ăn theo | S | A | B | C | D | E |
|---|---|---|---|---|---|---|
| Hệ số | 1,5 | 1,2 | 0,95 | 0,75 | 0,5 | 0,25 |

Đường cong (mốc giảm hiệu quả 20 và 40, như mã ở S7): tới 20 điểm tăng đều tới 0,5; từ 20 đến 40 tăng tới 0,85; từ 40 đến 99 tăng tới 1,0.

| Điểm | 10 | 16 | 20 | 30 | 40 | 60 | 99 |
|---|---|---|---|---|---|---|---|
| Đường cong | 0,25 | 0,40 | 0,50 | 0,675 | 0,85 | 0,90 | 1,00 |

| Phẩm | Phàm | Linh | Huyền | Địa | Thiên | Tiên |
|---|---|---|---|---|---|---|
| Hệ số phẩm (thiết kế) | 1,0 | 1,3 | 1,7 | 2,2 | 2,9 | 3,8 |
| Cường hóa tối đa (thiết kế) | +5 | +7 | +9 | +12 | +15 | +15 |

- **Ví dụ:** Kiếm Khách (Thân Pháp 16, Lực Đạo 11) cầm Thanh Phong Kiếm (công gốc 100, Thân Pháp D, Lực Đạo E): 100 × (1 + 0,5 × 0,40 + 0,25 × 0,275) ≈ **127**.
- **Thăng phẩm** nâng mọi bậc ăn theo của vũ khí lên 1 nấc, tối đa S (thiết kế).
- **Thiếu yêu cầu thuộc tính (v0):** bỏ phần ăn theo của thuộc tính bị thiếu, công × 0,6, tốc độ đánh × 0,85 — khớp "đánh yếu và chậm" của thiết kế.
- **Đoạn Kiếm:** khóa `cao_nhat` dùng thuộc tính cao nhất của người chơi.

### 5.5 Sát thương (v0)

```text
thô       = công × hệ số đòn
sau phòng = thô² ÷ (thô + phòng ngự)
cuối      = sau phòng × (1 − kháng hệ) × khắc hệ × hệ số độ khó × các modifier sát thương
```

- Phòng ngự bằng sát thương thô thì còn một nửa; gấp đôi thì còn một phần ba; không bao giờ về 0.
- Khắc hệ: ×1,25 (thiết kế), gồm cả Thế. Kháng hệ tối đa 0,8. Đã làm ở S7: `DamageCalculator.apply_element()`. Hệ của đòn lấy từ cột `element` của đòn; trống thì theo vũ khí hoặc phép (S13).

| Thô | Phòng ngự | Sau phòng |
|---|---|---|
| 100 | 50 | 67 |
| 100 | 100 | 50 |
| 100 | 200 | 33 |
| 127 (Kiếm Khách đánh thường) | 40 (Thủy tặc) | 97 |
| 160 (Hà Bá quật đuôi) | 34 (Kiếm Khách cấp 8) | 132 |

- **Ngọc bội, Thiên Phú, buff, Phú Linh** (S9): sát thương × `damage_mult`, × `physical_damage_mult` khi đòn hệ `vat_ly`, × `counter_damage_mult` khi là Phản kích, × `bane_mult` khi đánh đúng dòng; Thế × `poise_damage_mult` và hệ số Thế của Phú Linh. Người chơi trúng đòn thì × `damage_taken_mult`.
- **Phép:** công phép = sức mạnh gốc của phép × hệ số pháp khí × (1 + Σ bậc × đường cong) theo bậc ăn theo của pháp khí; × 0,7 (`catalyst_mismatch`) nếu pháp khí khác hệ với phép (thiết kế). Không đeo pháp khí thì cũng × 0,7 và không có phần ăn theo (đề xuất, S9). Thiếu yêu cầu của pháp khí thì phạt như vũ khí. Sau đó qua cùng công thức phòng ngự.
- **Kẻ địch:** thô = sức công của địch × hệ số đòn.

### 5.6 Thế

Thế mỗi đòn = `poise_damage` của đòn × modifier `poise_damage_mult` × 1,25 nếu đúng hệ khắc. Chấn động phát tác thì cộng thêm 30% Thế tối đa (S13). Giảm dần, thời gian choáng, tăng ngưỡng sau mỗi lần choáng: mục 7.

### 5.7 Cường hóa (v0)

Mỗi cấp +8% công gốc (thiết kế). Luôn thành công, không vỡ đồ (thiết kế). Linh Thạch cho cấp n = 50 × n × (n + 1). Từ S10 giá nằm ở tab `enhance_costs`; bảng dưới chép lại để đọc.

| Lên cấp | Cường Hóa Thạch | Linh Thạch | Lên cấp | Cường Hóa Thạch | Linh Thạch |
|---|---|---|---|---|---|
| +1 | hạ ×1 | 100 | +9 | trung ×3 | 4.500 |
| +2 | hạ ×2 | 300 | +10 | trung ×3 | 5.500 |
| +3 | hạ ×2 | 600 | +11 | thượng ×1 | 6.600 |
| +4 | hạ ×3 | 1.000 | +12 | thượng ×2 | 7.800 |
| +5 | hạ ×3 | 1.500 | +13 | thượng ×2 | 9.100 |
| +6 | trung ×1 | 2.100 | +14 | thượng ×3 | 10.500 |
| +7 | trung ×2 | 2.800 | +15 | thượng ×3 | 12.000 |
| +8 | trung ×2 | 3.600 | | | |

Từ +0 lên +5: 3.500 Linh Thạch và 11 Cường Hóa Thạch hạ phẩm.

### 5.8 Thăng phẩm (v0)

Điều kiện (thiết kế): đã cường hóa tối đa của phẩm hiện tại; giữ nguyên cấp cường hóa sau khi thăng. Từ S10 giá nằm ở tab `grade_up_costs`; mỗi phẩm chỉ ghi được một loại lõi, nên lên Thiên phẩm tạm nhận Yêu Đan cực phẩm, chưa nhận Tinh Hạch.

| Lên phẩm | Khoáng | Lõi | Linh Thạch |
|---|---|---|---|
| Linh | Tinh Thiết ×3 | Yêu Đan hạ phẩm ×1 | 1.000 |
| Huyền | Huyền Thiết ×4 | Yêu Đan trung phẩm ×1 | 4.000 |
| Địa | Địa Mạch Tinh ×5 | Yêu Đan thượng phẩm ×1 | 10.000 |
| Thiên | Thiên Ngoại Vẫn Thiết ×5 | Yêu Đan cực phẩm hoặc Tinh Hạch ×1 | 20.000 |
| Tiên | Theo truyện: chỉ Đoạn Kiếm và thần binh (thiết kế) | — | — |

### 5.9 Linh Thạch rơi

Linh Thạch = mức của Hồi × hệ số vai × modifier `linh_thach_drop_mult`.

| Hồi | Mở đầu | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| Mỗi con thường | 40 (v0) | 40 | 90 | 170 | 210 | 230 |

Hệ số vai (thiết kế): thường ×1, tinh anh ×5, thú vương ×15, boss chính ×40.

**Kiểm tra nhanh Hồi 1 (ước tính):**

| Thu | Linh Thạch | Chi | Linh Thạch |
|---|---|---|---|
| 250 quái thường × 40 | 10.000 | Lên cấp 8 → 20 | 12.760 |
| ~8 tinh anh × 200 | 1.600 | Cường hóa 1 vũ khí +0 → +5 | 3.500 |
| 2 thú vương × 600 | 1.200 | Thăng lên Linh phẩm | 1.000 |
| 2 boss × 1.600 | 3.200 | Còn lại: mua đồ, luyện đan | ~2.700 |
| Rương, nhiệm vụ (+25%) | 4.000 | | |
| **Tổng** | **~20.000** | | |

Lên cấp chiếm khoảng 64% thu nhập, còn 36% cho mua sắm và chế tạo — gần mức "còn khoảng 40%" của thiết kế. Nên có tab `kiem_tra_kinh_te` trong bảng tính để tính lại khi đổi số.

### 5.10 Hồ lô (v0)

- Lượt: 3 lúc đầu, tối đa 10 (thiết kế).
- Mỗi lượt hồi 35% Khí Huyết tối đa trong 0,5 giây; mỗi Linh Lộ +5%, tối đa 60%. `GameState.flask_heal()` trả về mức đang có.

### 5.11 Độ khó (thiết kế)

| Mức | ID | Thay đổi |
|---|---|---|
| Phàm Nhân | `pham_nhan` | Không rơi Linh Thạch khi chết, Tàn Niệm cũ cũng còn; địch gây ×0,7 sát thương; cửa sổ Né Chuẩn ×2 |
| Tu Sĩ | `tu_si` | Chuẩn |
| Nghịch Thiên | `nghich_thien` | Địch ×1,4 Khí Huyết và sát thương; hồ lô tối đa 6 lượt |

- Năm số này nằm ở năm khóa `difficulty_*` của `balance.csv`, mỗi khóa ghi cả ba mức: `pham_nhan:0.7;tu_si:1;nghich_thien:1.4`.
- "Sát thương địch gây" nhân vào mọi thứ người chơi phải chịu, kể cả nước dâng của Hà Bá.
- Đổi độ khó giữa trận thì Khí Huyết của địch đang đứng đó đổi theo cùng tỉ lệ: còn nửa cây máu thì vẫn còn nửa cây.

### 5.12 Mua bán (v0)

Giá bán lại = 1/4 giá của vật phẩm (`sell_ratio`), làm tròn xuống; món giá 0 không bán được. Giá riêng của người bán chỉ đổi giá mua, không đổi giá bán lại.

### 5.13 Điểm tích hiệu ứng trạng thái (S13, đề xuất)

```text
điểm tích = 20 × hệ số đòn × status_mult
          × (1 − min(kháng hệ + kháng hiệu ứng; 0,8))
          × 1,25 nếu đúng hệ khắc
          × status_build_<hệ> của người đánh
ngưỡng    = status_threshold[vai] × 1,3 ^ số lần hiệu ứng này đã phát tác   (người chơi luôn là 60)
```

Hệ số đòn là số đang tụ tới, nên đòn tụ lực đầy tích nhiều hơn. Phòng ngự và các modifier sát thương không đụng tới điểm tích. `DamageCalculator.apply_status()`, rồi `StatusEffectComponent.add()`.

| Kiếm đã phú linh, đánh đủ chuỗi (hệ số 1; 1,05; 1,4) | Quái thường 60 | Tinh anh 120 | Thú vương 180 | Boss 250 |
|---|---|---|---|---|
| Cộng dồn 20, 41, 69… | nhát 3 | nhát 6 | nhát 9 | nhát 12; lần sau 15, rồi 19 |
| Đúng hệ khắc | nhát 3 | nhát 5 | nhát 7 | nhát 9 |

## 6. Tên chỉ số dùng cho modifier

Chỉ số có đuôi `_mult` có giá trị gốc 1,0 nên trong bảng tính phải viết phần trăm: `damage_mult:+10%` cho ra 1,1. Quên dấu `%` thì importer báo lỗi, vì `+10` sẽ thành gấp 11 lần.

| Chỉ số | Nghĩa |
|---|---|
| `can_cot` … `co_duyen` | 8 thuộc tính (ví dụ thức tỉnh huyết mạch +2) |
| `max_health`, `max_mana`, `max_stamina`, `max_equip_load` | Giá trị tối đa |
| `defense` | Phòng ngự |
| `resist_kim` … `resist_tho`, `resist_huyet` | Kháng theo hệ: giảm sát thương, và giảm cả điểm tích hiệu ứng của hệ đó |
| `status_resist_kim` … `status_resist_huyet` | Kháng riêng hiệu ứng của hệ đó; gốc 0, viết số phẳng như `+0.1` (S13) |
| `status_build_kim` … `status_build_huyet` | Điểm tích hiệu ứng của hệ đó mà mình gây ra; gốc 1,0, viết phần trăm (S13) |
| `damage_mult` | Sát thương gây ra, mọi loại |
| `basic_damage_mult` | Sát thương đòn thường: combo, tụ lực, Phản kích (S12B) |
| `skill_damage_mult` | Sát thương Bí Kỹ và phép (S12B) |
| `physical_damage_mult` | Sát thương vật lý gây ra |
| `counter_damage_mult` | Sát thương phản kích |
| `poise_damage_mult` | Thế gây ra |
| `damage_taken_mult` | Sát thương nhận vào |
| `stamina_regen_mult` | Tốc độ hồi Thể Lực |
| `dodge_stamina_mult` | Thể Lực tiêu khi né |
| `dodge_distance_mult` | Quãng né |
| `mana_on_hit_mult` | Linh Lực hồi khi đánh trúng |
| `art_mana_cost_mult` | Linh Lực tiêu cho Bí Kỹ |
| `perfect_window_mult` | Độ rộng cửa sổ Né Chuẩn |
| `charge_time_mult` | Thời gian tụ lực tối đa |
| `cast_speed_mult` | Tốc độ niệm phép |
| `flask_max` | Số lượt hồ lô tối đa |
| `flask_heal_mult` | Lượng hồi của hồ lô |
| `linh_thach_drop_mult` | Linh Thạch rơi |
| `item_drop_mult` | Tỉ lệ rơi vật phẩm |

## 7. Hằng số chung (`BalanceConfig`, v0)

Thời gian tính bằng giây thời gian game, trừ khi ghi "giây thực". Lý do và cách dùng: [dac-ta/chien-dau.md](dac-ta/chien-dau.md).

| Key | Giá trị | Nghĩa |
|---|---|---|
| `move_speed` | 5.0 | Tốc độ chạy (m/giây) |
| `input_buffer` | 0.20 | Bộ đệm phím |
| `charge_threshold` | 0.35 | Giữ nút Đánh quá mức này là tụ lực |
| `charge_max_time` | 1.0 | Tụ lực đầy |
| `charge_move_scale` | 0.4 | Tốc độ đi khi đang tụ lực, so với `move_speed` |
| `swing_lead_f` | 3 | Bước tiến, và tư thế đứng chờ khi còn giữ nút Đánh, bắt đầu trước khung hiệu lực chừng này khung |
| `attack_braking` | 60 | Vừa chạy vừa ra đòn thì tốc độ đang có giảm chừng này mỗi giây (m/giây²) |
| `dodge_duration` | 0.50 | Thời lượng cú né (tải trọng thường) |
| `dodge_distance` | 3.5 | Quãng né (m) |
| `dodge_burst` | 0.7 | Phần quãng né dồn về đầu: 0 là đi đều, 1 là tới cuối cú né thì dừng hẳn |
| `backstep_scale` | 0.7 | Quãng lùi khi né mà không bấm hướng, so với `dodge_distance` |
| `dodge_stamina` | 20 | Thể Lực mỗi lần né |
| `dodge_cancel_from` | 0.40 | Từ lúc này trong cú né được Đánh hoặc Né tiếp |
| `iframes_start`, `iframes_end` | 0.10, 0.40 | Khung bất tử trong cú né |
| `dodge_load_limits` | 0.3;0.7;1 | Tải trọng so với mức tối đa: dưới mốc 1 né nhanh, tới mốc 2 né thường, tới mốc 3 né nặng, hơn nữa là quá tải |
| `dodge_fast`, `dodge_heavy` | 0.45;4;0.08;0.38;0.38 và 0.7;2.8;0.12;0.4;0.55 | Né nhanh, né nặng: thời lượng; quãng (m); bắt đầu và hết bất tử; từ lúc này được làm việc khác |
| `overload_speed` | 2.5 | Quá tải: tốc độ đi bộ (m/giây) |
| `perfect_window` | 0.15 | Cửa sổ Né Chuẩn tính từ lúc bắt đầu né |
| `perfect_slow_scale` | 0.3 | Mức chậm thời gian khi Né Chuẩn |
| `perfect_slow_duration` | 0.5 | Giây thực |
| `counter_window` | 1.0 | Thời gian để tung phản kích sau Né Chuẩn |
| `stamina_regen` | 45 | Thể Lực hồi mỗi giây |
| `stamina_regen_delay` | 0.6 | Chờ sau lần tiêu cuối rồi mới hồi |
| `mana_regen` | 4 | Linh Lực tự hồi mỗi giây (QĐ-050) |
| `mana_regen_delay` | 2 | Chờ sau lần tiêu cuối rồi mới tự hồi |
| `hitstop_scale` | 0.05 | Mức chậm khi hitstop |
| `player_hitstun` | 0.30 | Thời gian choáng nhẹ khi người chơi trúng đòn |
| `hurt_dodge_from` | 0.15 | Từ lúc này trong khi choáng được Né |
| `stun_immunity` | 0.5 | Sau khi hết choáng, đòn kế tiếp không gây choáng lại |
| `poise_break_hitstop`, `poise_break_shake` | 0.10, 0.50 | Hitstop (giây) và mức rung khi Phá Thế |
| `poise_decay_delay` | 2.0 | Không bị đánh trong khoảng này thì Thế bắt đầu giảm |
| `poise_decay_rate` | 0.15 | Phần Thế tối đa giảm mỗi giây |
| `stagger_time_boss`, `stagger_time_elite` | 3.0, 2.5 | Thời gian choáng khi Phá Thế |
| `ma_thu_heal` | 0.06 | Ma thú đánh trúng người chơi thì hồi chừng này phần Khí Huyết tối đa của nó (thiết kế; con số là đề xuất S14) |
| `poise_growth` | 1.15 | Thế tối đa của boss nhân thêm sau mỗi lần choáng |
| `execution_range` | 2.0 | Tầm Đoạt Mệnh (m) |
| `execution_gap` | 1.1 | Đoạt Mệnh bước tới cách địch chừng này (m, giữa hai tâm) |
| `soft_lock_angle`, `soft_lock_range` | 70, 4.0 | Hình nón tự nhắm khi cận chiến (độ, m) |
| `spell_lock_range` | 12.0 | Tầm tự nhắm của phép (m) |
| `lock_on_range`, `lock_break_time` | 15.0, 1.5 | Tầm khóa; mất tầm nhìn quá thời gian này thì nhả khóa |
| `enemy_hitstun` | 0.30 | Quái thường trúng đòn thì khựng chừng này |
| `enemy_view_angle` | 120 | Góc nhìn của quái (độ) |
| `enemy_aim_angle` | 70 | Người chơi ở trong hình nón này trước mặt thì quái mới ra đòn (độ) |
| `enemy_patrol_rest` | 2.5 | Đi tuần tới một điểm thì nghỉ chừng này rồi đi tiếp |
| `enemy_hear_range`, `enemy_alert_range` | 4.0, 6.0 | Nghe tiếng đánh nhau trong chừng này; phát hiện người chơi thì báo cho quái trong chừng này (m) |
| `enemy_listen_time` | 3.0 | Nghe tiếng đánh nhau thì quay sang nhìn chừng này |
| `enemy_lose_time` | 6.0 | Mất dấu người chơi chừng này giây thì quay về |
| `melee_tickets`, `ranged_tickets` | 2, 1 | Số quái cận chiến, đánh xa được ra đòn cùng lúc |
| `enemy_press_time`, `enemy_press_rest` | 3.0, 1.0 | Quái cận chiến có vé mà áp sát chừng này vẫn chưa ra được đòn thì nhường vé; nghỉ chừng này rồi mới xin lại |
| `circle_min`, `circle_max` | 3.0, 5.0 | Quái cận chiến chờ lượt thì đi vòng ở khoảng này (m) |
| `enemy_corpse_time` | 2.0 | Quái chết thì chừng này giây sau biến mất; động tác ngã dài như của boss thì nằm thêm 0,8 giây sau khi ngã xong |
| `enemy_active_range` | 30.0 | Quái cách người chơi xa hơn chừng này thì tắt AI (m) |
| `flask_start`, `flask_cap` | 3, 10 | Lượt hồ lô (thiết kế) |
| `flask_heal` | 0.35 | Phần Khí Huyết mỗi lượt |
| `flask_potency_step`, `flask_heal_cap` | 0.05, 0.6 | Mỗi Linh Lộ cộng chừng này vào `flask_heal`; nhiều nhất tới mức này (thiết kế) |
| `flask_heal_time` | 0.5 | Thời gian hồi |
| `flask_commit_time`, `flask_duration` | 0.3, 0.9 | Uống tới mốc này thì trừ lượt và bắt đầu hồi, trước đó né được để hủy; cả động tác uống |
| `flask_move_scale` | 0.4 | Tốc độ đi khi đang uống, so với `move_speed` |
| `item_commit_time`, `item_duration` | 0.3, 0.8 | Dùng đan, pháp bảo: tới mốc này thì có tác dụng và mất món; cả động tác |
| `bare_attack`, `bare_scaling` | 50, `luc_dao:E;than_phap:E` | Công gốc, bậc ăn theo khi đánh tay không (QĐ-042) |
| `swap_commit_time`, `swap_duration` | 0.2, 0.4 | Đổi vũ khí: tới mốc này mới đổi; cả động tác |
| `catalyst_mismatch` | 0.7 | Phép khác hệ pháp khí, hoặc không đeo pháp khí |
| `art_hold` | 0.25 | Vũ khí mang hai chiêu: giữ nút Bí Kỹ quá chừng này thì ra chiêu 2 (S12B) |
| `mine_reach` | 1.2 | Phục Địa Phù: địch tới gần lá bùa chừng này mét thì nổ (S12B) |
| `mine_arm_time` | 0.5 | Phục Địa Phù: chôn xong chừng này giây mới có tác dụng (S12B) |
| `radial_hold`, `radial_slow` | 0.25, 0.2 | Giữ nút Pháp quá chừng này thì mở vòng chọn; tốc độ thời gian khi đang mở |
| `blind_strike_range` | 6 | Chưởng Tâm Lôi không có ai để nhắm thì đánh xuống trước mặt chừng này mét |
| `bind_boss_time`, `bind_boss_step` | 1.5, 0.5 | Định Thân Phù giữ boss chừng này giây; mỗi lần dùng lại trong trận ngắn đi chừng này |
| `death_time`, `death_fade_time` | 1.5, 1.0 | Từ lúc gục tới lúc phát `player_died`; rồi màn tối dần |
| `safe_spot_interval` | 0.5 | Cứ chừng này giây lại ghi chỗ đứng trên mặt đất, để đặt Tàn Niệm |
| `boss_rest_min`, `boss_rest_max` | 1.2;0.8, 2.0;1.5 | Khoảng thở của boss sau mỗi chuỗi đòn: ngắn nhất, dài nhất, lần lượt cho phase 1, 2 |
| `boss_pressure_max` | 4.0 | Một chuỗi đòn của boss không gây đòn liên tục quá chừng này; bài thử tự động kiểm |
| `boss_max_repeat` | 2 | Boss không dùng một chiêu quá chừng này lần liền |
| `boss_circle_chance` | 0.5 | Trong khoảng thở, chừng này phần số lần boss đi vòng quanh người chơi, còn lại đứng nhìn |
| `boss_circle_min`, `boss_circle_max` | 3.5, 6.0 | Đi vòng thì giữ khoảng này (m) |
| `boss_stand_reach` | 8.0 | Đang đứng nhìn mà người chơi ra xa hơn chừng này thì đi tới gần (m) |
| `boss_preferred_range` | 3.5 | Không có chiêu nào hợp khoảng cách thì tới chỗ cách người chơi chừng này (m) |
| `boss_phase_time` | 2.0 | Boss gầm mở trận, gầm đổi phase: không nhận đòn trong chừng này |
| `boss_roar_range`, `boss_roar_push` | 8.0, 2.0 | Đứng trong chừng này mét khi boss gầm thì bị đẩy lùi chừng này mét; 8,0 là đề xuất (S5) |
| `deep_water_run`, `deep_water_dodge` | 0.7, 0.8 | Lội nước sâu: tốc độ chạy, quãng né còn chừng này phần |
| `level_base` | 79 | Cấp = tổng tám thuộc tính trừ số này (thiết kế) |
| `level_cost` | 2;30;270 | Ba hệ số a;b;c của giá lên cấp C(L) = aL² + bL + c (thiết kế) |
| `attribute_max` | 99 | Thuộc tính cao nhất |
| `health_growth` | 150;30;20;5 | Khí Huyết theo Căn Cốt: gốc; mỗi điểm tới mốc 1; giữa hai mốc; sau mốc 2 |
| `mana_growth` | 100;5;3;1 | Linh Lực theo Thần Thức, ghi như trên (gốc 50 tới S12, QĐ-050) |
| `stamina_growth` | 70;3;1.5;0.5 | Thể Lực theo Nại Lực |
| `equip_load_growth` | 30;2;1.2;0.4 | Tải trọng theo Nại Lực |
| `attribute_neutral` | 10 | Điểm Thân Pháp, Cơ Duyên chưa cộng gì vào tốc độ niệm và tỉ lệ rơi đồ |
| `cast_speed_growth`, `cast_speed_growth_cap` | 0.01, 0.4 | Tốc độ niệm cộng mỗi điểm Thân Pháp; cộng nhiều nhất |
| `item_drop_growth` | 0.01 | Tỉ lệ rơi đồ cộng mỗi điểm Cơ Duyên |
| `scaling_letters` | E:0.25;D:0.5;C:0.75;B:0.95;A:1.2;S:1.5 | Hệ số của từng bậc ăn theo (thiết kế) |
| `scaling_curve` | 0.5;0.85;1 | Đường cong ăn theo: giá trị ở mốc 1; ở mốc 2; ở `attribute_max` điểm (thiết kế) |
| `unmet_power_mult`, `unmet_speed_mult` | 0.6, 0.85 | Thiếu yêu cầu thuộc tính: công, tốc độ đánh còn chừng này phần |
| `resist_cap` | 0.8 | Kháng hệ nhiều nhất |
| `base_defense` | 20 | Phòng ngự gốc |
| `element_bonus` | 1.25 | Hệ số khắc hệ (thiết kế) |
| `status_build` | 20 | Điểm tích của một đòn hệ số 1 (mục 5.13). Mọi khóa `status_*` là đề xuất (S13) |
| `status_threshold` | thuong:60;tinh_anh:120;thu_vuong:180;boss:250;nguoi_choi:60 | Đầy thanh ở chừng này điểm, theo vai của người trúng |
| `status_growth` | 1.3 | Mỗi lần phát tác thì ngưỡng lần sau của kẻ địch nhân chừng này |
| `status_decay_delay`, `status_decay_rate` | 3, 0.1 | Ngừng trúng chừng này giây thì thanh cạn dần; mỗi giây chừng này phần ngưỡng |
| `status_resist_growth`, `status_resist_growth_cap` | 0.01, 0.4 | Mỗi điểm Căn Cốt trên `attribute_neutral` kháng thêm trúng độc, thiêu đốt; nhiều nhất |
| `status_build_growth`, `status_build_growth_cap` | 0.01, 0.5 | Mỗi điểm Cơ Duyên trên `attribute_neutral` tích nhanh thêm chảy máu, trúng độc; nhiều nhất |
| `enhance_bonus` | 0.08 | Mỗi cấp cường hóa (thiết kế) |
| `difficulty_enemy_damage` | 0.7 / 1 / 1.4 | Theo độ khó, mục 5.11 (thiết kế) |
| `difficulty_enemy_health` | 1 / 1 / 1.4 | Như trên |
| `difficulty_perfect_window` | 2 / 1 / 1 | Nhân cửa sổ Né Chuẩn |
| `difficulty_flask_cap` | 10 / 10 / 6 | Lượt hồ lô nhiều nhất |
| `difficulty_death_loss` | 0 / 1 / 1 | Phần Linh Thạch rơi khi chết; 0 là không rơi |
| `sell_ratio` | 0.25 | Giá bán lại |
| `quality_mult` | 1;1.5;2 | Đan hạ, trung, thượng phẩm: độ lớn của hiệu ứng nhân chừng này |
| `craft_batch_max` | 99 | Mỗi lần luyện, mua, bán nhiều nhất chừng này món |
| `loot_pick_range`, `loot_pick_delay`, `loot_fly_delay` | 1, 0.35, 3 | Đồ rơi: tới gần chừng này mét thì nhặt; vừa rơi thì chờ chừng này giây; vật phẩm truyện sau chừng này giây tự bay về người chơi. Đề xuất (S10) |
| `gather_commit_time`, `gather_duration` | 0.4, 0.6 | Hái, đào: tới mốc này thì có đồ, né hoặc trúng đòn trước đó thì điểm còn nguyên; cả động tác. 0,4 là đề xuất (S10) |
| `bestiary_marks` | 1;10;30 | Vạn Thú Lục: số con phải hạ để mở mốc 1; 2; 3 (thiết kế) |
| `bestiary_bonus` | 0.05 | Mở mốc 3 thì sát thương lên loài đó thêm chừng này phần (thiết kế) |
| `linh_thach_by_act` | 40;40;90;170;210;230 | Hồi 0–5 |
| `role_mult` | thuong:1;tinh_anh:5;thu_vuong:15;boss:40 | (thiết kế) |
| `grade_mult` | 1.0;1.3;1.7;2.2;2.9;3.8 | (thiết kế) |
| `max_enhance` | 5;7;9;12;15;15 | (thiết kế) |
| `enhance_material`…, `grade_ore`… | tab `enhance_costs`, `grade_up_costs` | Giá cường hóa, thăng phẩm (mục 5.7, 5.8); lấy qua `CraftCost.enhance()`, `CraftCost.grade_up()` |
| `can_cot_soft_caps` | 25;45 | Mốc giảm hiệu quả của Căn Cốt |
| `attr_soft_caps` | 20;40 | Mốc giảm hiệu quả của thuộc tính khác |

## 8. Tab phụ trong bảng tính (không nhập vào game)

Nằm trong [bang-can-bang.xlsx](bang-can-bang.xlsx), do `tools/data/sheet.py` dựng. Công thức trỏ sang các tab dữ liệu nên đổi số là tính lại; ô vàng là giả định, sửa thử được mà không ảnh hưởng game.

- `thong_so`: tách các ô dạng danh sách của `balance` ra từng số, cho các tab dưới dùng.
- `duong_cong`: chỉ số dẫn xuất và đường cong ăn theo từ 0 tới 99 điểm, kèm biểu đồ.
- `cong_vu_khi`: công của mọi vũ khí với sáu xuất thân, chọn được mức cường hóa và số phẩm đã thăng; ô đỏ là thiếu yêu cầu thuộc tính.
- `kiem_tra_kinh_te`: thu và chi Linh Thạch của Hồi 1 đến 5 (mục 5.9). Giá cường hóa, thăng phẩm lấy thẳng từ hai tab giá.
- `thoi_gian_don`: thời lượng, sát thương, số nhát để hạ của từng đòn, cho cả người chơi và kẻ địch.

Ngày 26/12/2026, `cong_vu_khi` tính bằng Excel khớp `StatScaling.weapon_power()` ở cả 360 phép so: 10 vũ khí, 6 xuất thân, 6 mức nâng cấp.
