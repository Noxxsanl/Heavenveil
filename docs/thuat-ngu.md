# Thuật ngữ và quy ước đặt tên

> **Mục đích:** một bảng duy nhất nối thuật ngữ trong game với tên tiếng Anh (để tra cứu, dịch sau này) và tên dùng trong code, dữ liệu.
> **Dùng khi:** đặt tên biến, class, ID dữ liệu; viết chữ hiển thị trong game; viết thoại.
> **Quy tắc:** thuật ngữ chưa có trong bảng thì thêm vào bảng **trước**, rồi mới đặt tên trong code.
> **Cập nhật:** 02/01/2027

## 1. Quy tắc đặt tên trong code

| Loại tên | Quy tắc | Ví dụ |
|---|---|---|
| Cơ chế chung của thể loại (máu, né, túi đồ, nhiệm vụ…) | Tiếng Anh | `health`, `dodge`, `inventory`, `PoiseComponent` |
| Khái niệm riêng của thế giới game (thuộc tính, cảnh giới, phe, tiền tệ, địa điểm…) | Tiếng Việt không dấu | `luc_dao`, `linh_thach`, `dao_tam`, `LinhDai` |
| ID dữ liệu | Tiền tố loại + tên tiếng Việt không dấu | `wpn_thanh_phong_kiem`, `boss_ha_ba` |
| Hành động trong Input Map | Tiếng Anh | `attack`, `dodge`, `art`, `cast`, `flask` |

- Kiểu chữ (`snake_case`, `PascalCase`…) theo [quy-uoc.md](quy-uoc.md).
- Danh sách tiền tố ID: [du-lieu.md](du-lieu.md), mục 3.
- Bỏ dấu có thể làm hai tên trùng nhau: Đoạn Kiếm và Đoản Kiếm cùng thành `doan_kiem`. Khi trùng, đặt ID theo nghĩa (Đoản Kiếm → `wpn_kiem_ngan`) và ghi lại trong bảng dưới.
- Cột "Tiếng Anh" là bản dịch đề xuất cho bản tiếng Anh sau này; chốt khi bắt đầu dịch.

## 2. Chỉ số và tài nguyên chiến đấu

| Trong game | Nghĩa | Tiếng Anh | Trong code |
|---|---|---|---|
| Khí Huyết | Máu | Health (HP) | `health`, `HealthComponent` |
| Linh Lực | Năng lượng cho Bí Kỹ và Pháp; hồi khi đánh trúng, và tự hồi chậm | Mana | `mana`, `ManaComponent` |
| Thể Lực | Chỉ tốn khi né và tụ lực | Stamina | `stamina`, `StaminaComponent` |
| Thế | Thanh choáng của boss và quái tinh anh | Poise | `poise`, `PoiseComponent` |
| Hồ Lô Linh Tửu | Bình hồi máu, nạp lại ở Linh Đài | Healing Gourd | `flask` |
| Linh Thạch | Tiền duy nhất; cũng dùng để lên cấp | Spirit Stones | `linh_thach` |
| Tàn Niệm | Linh Thạch rơi lại tại chỗ chết | Lingering Will | `tan_niem` |
| Tải trọng | Tổng trọng lượng đồ đang mặc | Equip Load | `equip_load` |
| Phòng ngự | Giảm sát thương nhận vào | Defense | `defense` |
| Kháng | Giảm sát thương theo hệ, chống hiệu ứng | Resistance | `resist_<hệ>` |

## 3. Tám thuộc tính

| Thuộc tính | Tác dụng chính | Giống Elden Ring | Tiếng Anh | Trong code |
|---|---|---|---|---|
| Căn Cốt | Khí Huyết; kháng độc, bỏng | Vigor | Constitution | `can_cot` |
| Thần Thức | Linh Lực | Mind | Mind | `than_thuc` |
| Nại Lực | Thể Lực, Tải trọng | Endurance | Endurance | `nai_luc` |
| Lực Đạo | Đại đao, côn, thương | Strength | Strength | `luc_dao` |
| Thân Pháp | Kiếm, song đoản; niệm phép nhanh | Dexterity | Agility | `than_phap` |
| Ngộ Tính | Đạo Thuật, Dị Thuật; kháng phép | Intelligence | Insight | `ngo_tinh` |
| Tín Niệm | Phật Ấn, Long Ngôn; kháng ma khí | Faith | Faith | `tin_niem` |
| Cơ Duyên | Rơi đồ; chảy máu, độc; Ma Công, Long Ngôn | Arcane | Fortune | `co_duyen` |

Thứ tự chuẩn của 8 thuộc tính (dùng cho cột bảng tính, UI, file lưu): `can_cot, than_thuc, nai_luc, luc_dao, than_phap, ngo_tinh, tin_niem, co_duyen`.

| Trong game | Nghĩa | Tiếng Anh | Trong code |
|---|---|---|---|
| Ăn theo thuộc tính | Vũ khí mạnh lên theo điểm thuộc tính của người cầm | Scaling | `StatScaling`; cột `scaling` |
| Đường cong ăn theo | Phần của hệ số bậc mà số điểm đang có cho được | Scaling curve | `scaling_curve`, `StatScaling.curve()` |
| Mốc giảm hiệu quả | Quá mốc này thì mỗi điểm cộng thêm được ít hơn | Soft cap | `attr_soft_caps`, `can_cot_soft_caps` |
| Chỉ số dẫn xuất | Khí Huyết, Linh Lực, Thể Lực, Tải trọng, Phòng ngự tính từ thuộc tính và cấp | Derived stat | `StatScaling.base_stats()`, `StatsComponent.value()` |
| Modifier | Một thay đổi lên một chỉ số, do trang bị, Thiên Phú, buff | Modifier | `StatModifier` |
| Nguồn của modifier | Thứ đã thêm modifier, để gỡ cho đúng | Source | `equip:<ô>`, `talent:<id>`, `buff:<id>` |
| Yêu cầu thuộc tính | Điểm tối thiểu để dùng tốt món đồ | Requirement | cột `requirements`, `StatScaling.unmet()` |

## 4. Hành động và chiến đấu

| Trong game | Nghĩa | Tiếng Anh | Trong code |
|---|---|---|---|
| Đánh | Nhấn liên tiếp ra combo | Attack | action `attack` |
| Tụ lực, đòn nặng | Giữ nút Đánh rồi thả | Charge, Heavy attack | `charge`; action `heavy_attack` (tùy chọn trợ năng) |
| Né | Lộn né, có khung bất tử | Dodge | action `dodge` |
| Khung bất tử | Khoảng thời gian không nhận sát thương | I-frames | `iframes` |
| Né Chuẩn | Né sát lúc trúng đòn: chậm thời gian, đòn sau thành phản kích | Perfect Dodge | `perfect_dodge` |
| Phản kích | Đòn đánh ngay sau Né Chuẩn | Counter | `counter`; đòn `atk_kiem_phan_kich` |
| Cửa sổ Né Chuẩn, cửa sổ phản kích | Khoảng đầu cú né mà trúng đòn thì thành Né Chuẩn; khoảng sau đó mà Đánh thì thành Phản kích | Perfect window, Counter window | `perfect_window`, `counter_window` |
| Bí Kỹ | Chiêu riêng của vũ khí, tốn Linh Lực | Weapon Art | action `art`; `SkillData` loại `art` |
| Chiêu 1, chiêu 2 | Hai Bí Kỹ trên một vũ khí: bấm nút ra chiêu 1, giữ ra chiêu 2 | First, second art | `art_id`, `art_2_id`; action `art_2` (tùy chọn trợ năng) |
| Sách công pháp | Đọc một lần là học mãi: chiêu vũ khí, phép, hoặc tâm pháp | Manual, book | `BookData`, tiền tố `bok_`; `GameState.read_book()` |
| Võ Phổ; Pháp Quyển; Tâm Quyết | Ba loại sách: dạy Bí Kỹ; dạy phép; dạy tâm pháp | Weapon, spell, inner manual | theo thứ sách dạy (`teaches`) |
| Tâm pháp | Công pháp đổi lối đánh, mỗi lúc dùng một | Inner art | `InnerArtData`, tiền tố `inn_`; `InnerArtComponent`; `GameState.inner_art` |
| Tùy Phong; Bàn Thạch; Tích Vân; Nhiên Huyết | Bốn tâm pháp đầu tiên | | `inn_tuy_phong`, `inn_ban_thach`, `inn_tich_van`, `inn_nhien_huyet` |
| Nghịch Triều Kiếm; Xuất Phong | Chiêu kiếm: đỡ rồi chém trả; nhát thường bắn kiếm khí | | `art_nghich_trieu_kiem`, `art_xuat_phong` |
| Liệt Địa Trảm; Quyển Lãng Đao | Chiêu đại đao: vết nứt chạy trên đất; vừa quay vừa đi | | `art_liet_dia_tram`, `art_quyen_lang_dao` |
| Lạc Nham Côn; Bát Phương Côn | Chiêu côn: nhảy rồi nện; múa côn gạt tên | | `art_lac_nham_con`, `art_bat_phuong_con` |
| Ngự Kiếm Thuật; Độn Thổ; Phục Địa Phù | Phép: kiếm bay tự đánh; chui đất ra sau lưng địch; bùa chôn dưới đất | | `spl_ngu_kiem_thuat`, `spl_don_tho`, `spl_phuc_dia_phu` |
| Thế đỡ | Tư thế của Nghịch Triều Kiếm: trúng đòn thì không mất máu và chém trả | Parry | `parry`; `Player.parrying` |
| Trụ vững | Trúng đòn vẫn mất máu nhưng không bị choáng | Super armor | `steady` |
| Pháp | Nút dùng phép, pháp bảo, đan, lệnh bài | Cast | action `cast` |
| Vòng chọn | Giữ nút Pháp để chọn 1 trong 8 ô | Radial Menu | `GameState.radial`; `RadialSelector`, `RadialMenu`, `RadialRing` |
| Uống hồ lô | | Drink | action `flask`; trạng thái `Drink` |
| Tương tác | Nhặt đồ, nói chuyện, nghỉ | Interact | action `interact` |
| Khóa mục tiêu | | Lock-on | action `lock_on`; `Targeting` |
| Tự nhắm mềm | Tự quay về kẻ địch gần trước mặt | Soft lock | `soft_lock` |
| Đổi vũ khí | | Swap weapon | action `swap_weapon`; trạng thái `SwapWeapon` |
| Tay không | Ô vũ khí đang cầm để trống: đấm, đá, không có Bí Kỹ | Bare hands | bộ đòn `tay`; `Loadout.is_bare_handed()` |
| Bộ đòn | Các đòn của một loại vũ khí | Moveset | `MovesetData` |
| Kiểu né: nhanh, thường, nặng; quá tải | Theo tải trọng so với mức tối đa | Load: fast, normal, heavy, overloaded | `nhanh`, `thuong`, `nang`, `qua_tai`; `DodgeProfile` |
| Bị giữ | Quái đứng yên vì Định Thân Phù | Bound | trạng thái `Bound` |
| Buff | Tác dụng có thời hạn từ phép, đan, pháp bảo | Buff | `EffectsComponent`; nguồn modifier `buff:<id>` |
| Phá Thế, choáng | Thế đầy làm địch choáng | Poise break, Stagger | signal `broken` của `PoiseComponent`; trạng thái `Stagger` |
| Đoạt Mệnh | Đòn kết liễu khi địch choáng | Execution | `execution`; đòn `atk_doat_menh` |
| Báo đòn | Tư thế và chớp sáng trước đòn của địch | Telegraph | `Telegraph`, `telegraph` |
| Chớp đỏ | Đòn không Né Chuẩn được, phải né ra xa | Red flash | cờ `red` trong `AttackData` |
| Vé tấn công | Quái phải giữ vé mới được ra đòn, để không bị cả đám đánh cùng lúc | Attack ticket | `EnemyDirector`, `ticket` |
| Khựng của quái | Quái thường đứng khựng lại khi trúng đòn | Flinch | `enemy_hitstun`, trạng thái `Hurt` |
| Đạn | Thứ bay ra từ đòn đánh xa: tên, phù | Projectile | `Projectile` |
| Khoảng thở | Lúc boss ngừng tấn công, đủ để uống hồ lô | Breather | `boss_rest_min`, `boss_rest_max`, `BossBase.roll_rest()` |
| Chuỗi đòn | Nhiều đòn của boss nối liền nhau, chỉ có một khoảng thở ở cuối | Chain | cột `chain_next` |
| Phase | Giai đoạn của trận boss, đổi theo Khí Huyết | Phase | `current_phase`; cột `phase`, `phase_thresholds` |
| Gầm | Boss gầm lúc mở trận và lúc đổi phase: không nhận đòn, đẩy lùi người đứng gần | Roar | trạng thái `Roar` |
| Chiêu riêng | Phần code của một chiêu boss có vùng gây đòn không phải hình quạt | Attack move | `AttackMove` |
| Vòng báo | Vòng tròn đỏ trên đất, đầy dần tới lúc đòn diện rộng đánh xuống | Warning ring | `WarningRing` |
| Khựng hình | Dừng hình rất ngắn khi đòn trúng | Hitstop | `hitstop` |
| Rung màn hình | | Screen shake | `screen_shake` |
| Chớp trắng | Nhân vật chớp trắng khi trúng đòn | Hit flash | `hit_flash` |
| Hệ số đòn | Nhân sát thương riêng cho từng đòn | Motion value | `motion_value` |
| Vùng gây đòn, vùng nhận đòn | | Hitbox, Hurtbox | `Hitbox`, `Hurtbox` |
| Bộ chiêu | Bộ animation đòn đánh của một loại vũ khí | Moveset | `moveset` |
| Đánh tay không | Đòn đánh khi ô vũ khí đang cầm để trống; có bộ chiêu riêng, không phải một món đồ (QĐ-042) | Unarmed | `moveset` là `tay` |
| Nối đòn | Nhấn Đánh trong cửa sổ nối đòn để ra đòn kế của combo | Combo window | `combo`; cột `combo_from_f` |
| Bộ đệm phím | Phím bấm sớm được nhớ một lúc rồi mới làm | Input buffer | `InputBuffer`, `input_buffer` |
| Bước tiến | Quãng người tự lao tới khi ra đòn | Lunge | `lunge` |
| Đẩy lùi | Quãng mục tiêu bị đẩy ra sau khi trúng đòn | Knockback | `knockback` |
| Vệt chém | Dải sáng theo lưỡi kiếm lúc vung | Slash trail | `SlashTrail` |
| Lùi né | Né không bấm hướng: nhảy lùi ra sau | Backstep | `backstep`; animation `dodge_back` |
| Choáng nhẹ | Người chơi khựng lại khi trúng đòn | Hitstun | `player_hitstun`, trạng thái `Hurt` |
| Bù nhìn | Hình nhân rơm để tập đánh | Training dummy | `TrainingDummy`; ID `enm_bu_nhin` |
| Vùng thử né | Vòng tròn trên đất gây sát thương theo nhịp, chỉ có trong cảnh thử | Pulse zone | `PulseZone`; đòn `atk_thu_ne` |

## 5. Ngũ hành và hiệu ứng

| Hệ | Khắc | Hiệu ứng khi tích đủ thanh | Tiếng Anh | Hệ trong code | Hiệu ứng trong code |
|---|---|---|---|---|---|
| Kim | Mộc | Phá giáp | Metal | `kim` | `pha_giap` |
| Mộc | Thổ | Trúng độc | Wood | `moc` | `trung_doc` |
| Thủy | Hỏa | Hàn băng | Water | `thuy` | `han_bang` |
| Hỏa | Kim | Thiêu đốt | Fire | `hoa` | `thieu_dot` |
| Thổ | Thủy | Chấn động | Earth | `tho` | `chan_dong` |
| Huyết (ngoài ngũ hành) | — | Chảy máu | Blood | `huyet` | `chay_mau` |
| Vật lý | — | — | Physical | `vat_ly` | — |
| Thánh (chỉ có ở Phú Linh) | — | Mạnh với ma vật | Holy | `thanh` | — |

Đánh đúng hệ khắc: sát thương ×1,25. Lôi pháp tính là hệ Kim (theo Lôi Thú trong tài liệu thiết kế).

**Cách tích** (S13), luật ở [chien-dau.md](dac-ta/chien-dau.md), mục 16:

| Tên | Nghĩa | Tiếng Anh | Trong code |
|---|---|---|---|
| Hiệu ứng trạng thái | Sáu thứ ở cột "Hiệu ứng" bảng trên | Status effect | `StatusData`, ID `sta_…` (`sta_pha_giap`), `StatusEffectComponent` |
| Điểm tích | Mỗi đòn có hệ dồn thêm bao nhiêu vào thanh | Status points | `status_points`, `status_build` |
| Thanh tích | Đang tích tới đâu, mỗi hiệu ứng một thanh | Status gauge | `StatusEffectComponent.Gauge`, `StatusGauges` (chỗ hiện trên màn hình) |
| Ngưỡng | Đầy tới đây thì phát tác; tăng sau mỗi lần | Threshold | `status_threshold` |
| Phát tác | Hiệu ứng bắt đầu có tác dụng | Trigger | `trigger()`, signal `status_triggered` |

## 6. Tiến triển nhân vật

| Trong game | Nghĩa | Tiếng Anh | Trong code |
|---|---|---|---|
| Cấp | Tổng 8 thuộc tính − 79 | Level | `level` |
| Tinh Đồ | Màn lên cấp: thắp sao, cộng thuộc tính | Star Chart | `StarChart` |
| Thắp sao | Cộng điểm thuộc tính bằng Linh Thạch; mỗi điểm là một cấp | Light a star, Level up | `raise_attributes()`; signal `level_up` |
| Tẩy tủy | Chia lại các điểm đã cộng thêm so với xuất thân | Respec | `respec()`, `StarChart.Mode.RESPEC` |
| Cảnh giới | Bậc tu luyện, nâng trần thuộc tính | Realm | `realm`, `RealmData` |
| Đột phá | Lên cảnh giới mới | Breakthrough | `BreakthroughMenu`, `advance_realm()` |
| Thiên Kiếp | Trận thử thách khi đột phá | Heavenly Tribulation | `thien_kiep` |
| Tâm Ma | Thử thách đột phá cuối Hồi 4 | Inner Demon | `tam_ma` |
| Tinh Hạch | Lõi của boss chính, cần để đột phá | Star Core | `tinh_hach`; vật phẩm `key_tinh_hach_<boss>` |
| Thiên Phú | Chọn 1 trong 3 mỗi lần đột phá | Talent | `TalentData`, `TalentsComponent` |
| Hook của Thiên Phú | Đoạn code chạy khi có sự kiện, cho Thiên Phú không chỉ là một con số cộng thêm | Hook | cột `hook`, `hook_value` |
| Tâm Khiếu | Ô lắp phép | Spell Slot | `spell_slots` |
| Trần thuộc tính | Điểm tối đa mỗi thuộc tính theo cảnh giới | Attribute cap | `attribute_cap` |
| Xuất thân | Tiền kiếp chọn khi tạo nhân vật | Origin | `origin`, `OriginData` |
| Tín vật | Vật phẩm khởi đầu chọn thêm | Keepsake | `keepsake` |
| Bộ màu | Màu tóc, da, áo của nhân vật, chọn lúc tạo | Palette | `PaletteData`, `palette_id` |
| Vẻ ngoài | Vóc người, tóc, trang phục của một xuất thân | Outfit | `Outfit`, `HumanModel.wear()` |
| Dáng | Nam hoặc nữ; chỉ đổi vẻ ngoài | Gender | `gender`: `nam`, `nu` |
| Tẩy Tủy Đan | Đặt lại điểm thuộc tính | Marrow Pill | `con_tay_tuy_dan` |

**Cảnh giới:**

| Cảnh giới | ID |
|---|---|
| Phàm Thai | `rlm_pham_thai` |
| Điểm Tinh | `rlm_diem_tinh` |
| Liên Tú | `rlm_lien_tu` |
| Ngưng Hà | `rlm_ngung_ha` |
| Khai Cực | `rlm_khai_cuc` |
| Tự Thiên | `rlm_tu_thien` |
| Vô Ngân | `rlm_vo_ngan` |

## 7. Trang bị và vật phẩm

| Trong game | Nghĩa | Tiếng Anh | Trong code |
|---|---|---|---|
| Vũ khí | | Weapon | `WeaponData` |
| Loại vũ khí | Kiếm, đại đao, côn, thương, song đoản | Weapon type | `kiem`, `dai_dao`, `con`, `thuong`, `song_doan` |
| Phẩm | Phàm, Linh, Huyền, Địa, Thiên, Tiên | Grade | `grade` = 0…5 |
| Cường hóa | +0 đến +15 | Enhance | `enhance` |
| Thăng phẩm | Lên phẩm cao hơn, giữ cấp cường hóa | Grade up | `grade_up` |
| Bậc ăn theo | E, D, C, B, A, S: ăn theo ít hay nhiều | Scaling | cột `scaling`; hệ số `scaling_letters` |
| Yêu cầu thuộc tính | Điểm tối thiểu để dùng tốt | Requirements | `requirements` |
| Phú Linh | Đổi cách vũ khí ăn theo chỉ số | Affinity | `AffinityData`, `affinity` |
| Hồn Thạch | Nguyên liệu để phú linh | Soul Stone | `mat_hon_thach_<hệ>` |
| Pháp khí | Đeo sau lưng, tăng một hệ phép | Catalyst | `CatalystData` |
| Giáp: mũ, giáp thân, hộ uyển, hài | | Armor: head, body, arms, legs | `ArmorData`; ô `head`, `body`, `arms`, `legs` |
| Ngọc bội | Hiệu ứng bị động | Talisman | `TalismanData` |
| Pháp bảo | Đồ dùng trong vòng chọn, có hồi chiêu | Tool | `ToolData` |
| Đan dược, phù ném, dầu bôi | Đồ tiêu hao | Consumable | `ConsumableData` |
| Dược Dẫn | Pha vào hồ lô để có buff | Flask Additive | `additives`; ID `add_`, `kind` là `additive` |
| Nguyên liệu | Khoáng, thảo dược, yêu tài… | Material | `material` |
| Vật phẩm truyện, vật phẩm nâng cấp | Tinh Hạch, Linh Quả Tử, chìa khóa… | Key Item | `key_item` |
| Túi Càn Khôn | Túi đồ, không giới hạn trọng lượng | Inventory | `Inventory`; một món là `ItemInstance` |
| Thần binh | Vũ khí có Bí Kỹ cố định | Divine Weapon | cờ `fixed_art` |
| Đoạn Kiếm | Vũ khí bản mệnh, ăn theo thuộc tính cao nhất | Broken Blade | `wpn_doan_kiem` |
| Đoản Kiếm | Kiếm ngắn khởi đầu của Đạo Sĩ | Short Sword | `wpn_kiem_ngan` |
| Lò Rèn | Cường hóa, thăng phẩm, phú linh | Forge | `forge`; `ForgeMenu` |
| Đan Phòng | Luyện đan, dược dẫn | Alchemy | `alchemy`; `AlchemyMenu` |
| Cửa hàng, người bán | | Shop, Vendor | `shop`, `VendorData`; `ShopMenu` |
| Trạm | Chỗ đứng để mở Lò Rèn, Đan Phòng, cửa hàng | Station | `Station`, `station_opened` |
| Công thức | Nguyên liệu và Linh Thạch để làm ra một món | Recipe | `RecipeData`, `rcp_` |
| Hạ, trung, thượng phẩm (đan) | Chất lượng của đan, nhân vào độ mạnh | Quality | `quality` = 0…2, `quality_mult`; lưu ở `grade` của món |
| Linh Quả Tử, Linh Lộ | Thêm lượt hồ lô; tăng độ hồi của hồ lô | Spirit Fruit, Spirit Dew | `flask_charge`, `flask_potency` |
| Đồ rơi | Đốm sáng ở chỗ quái chết, chạm là nhặt | Loot | `LootDrop`, `LootTableData` |
| Điểm thu thập | Mỏ, cây thuốc; điểm hiếm chỉ hái một lần | Gathering point | `GatherPoint`, `gather_<khu>_<số>` |

**Phú Linh:** Cương `cuong`, Linh `linh`, Kim `kim`, Mộc `moc`, Thủy `thuy`, Hỏa `hoa`, Thổ `tho`, Thánh `thanh`, Huyết `huyet`.

**Hệ phép:** Đạo Thuật `dao_thuat`, Phật Ấn `phat_an`, Long Ngôn `long_ngon`, Ma Công `ma_cong`, Dị Thuật `di_thuat`, Bách Gia `bach_gia`.

## 8. Thế giới và hệ thống

| Trong game | Nghĩa | Tiếng Anh | Trong code |
|---|---|---|---|
| Linh Đài | Điểm nghỉ, lên cấp, hồi sinh | Shrine | `LinhDai`; ID `ld_<khu>_<số>` |
| Thắp | Lần đầu tương tác với một Linh Đài | Light, discover | `discover_linh_dai()` |
| Nghỉ | Hồi đầy, nạp hồ lô, quái thường hồi sinh | Rest | `rest_at()`; trạng thái `Rest` |
| Khu | Một level đang chơi | Level | `Level`, `area_id` |
| Đấu trường | Chỗ đánh boss, có cửa đóng lại sau lưng | Arena | `BossArena` |
| Thí Luyện | Sân đánh quái theo đợt trong 10 phút, dùng để chơi thử | Trial | `Trial`, `test_thi_luyen` |
| Đợt | Một tốp quái ra cùng lúc trong Thí Luyện | Wave | `WaveData`, `WaveSet`, `WaveDirector` |
| Màn hình chính | Menu đầu tiên khi mở game | Main menu | `MainMenu` |
| Tạm dừng | Menu dừng trận đang chơi | Pause menu | `PauseMenu`; action `pause` |
| Cài đặt | Âm lượng, đồ họa, trợ năng, phím | Settings | `Settings`, `SettingsMenu` |
| Đổi phím | Màn gán lại phím cho từng hành động | Key bindings | `KeyBindMenu`, `rebind()` |
| Báo lỗi | F8: ảnh màn hình kèm ghi chú | Bug report | `BugReport` |
| Cửa sương | Cửa vào đấu trường: mở thì đi xuyên qua được, vào trận thì đóng | Fog gate | `FogGate` |
| Nước sâu | Chỗ ngập ở phase 2 của Hà Bá: chạy chậm, né ngắn | Deep water | `DeepWater`, `deep_water_run` |
| Chỗ đứng an toàn | Vị trí trên mặt đất ghi mỗi 0,5 giây, để đặt Tàn Niệm | Safe spot | `Player.safe_spot` |
| Truyền tống | Đi nhanh giữa các Linh Đài đã thắp | Fast travel | `SceneManager.travel_to()`, `TravelMenu` |
| Biển chỉ đường | Đi bộ sang khu bên cạnh | Signpost | `Signpost` |
| Lối tắt | Cửa cài then, mở từ một phía, mở rồi thì thông mãi | Shortcut | `ShortcutGate`; `shortcut_<khu>_<số>` |
| Rương | Mở một lần, đồ vào thẳng túi | Chest | `Chest`; `chest_<khu>_<số>` |
| Vật thể bền vững | Rương, lối tắt…: đổi một lần rồi giữ mãi | Persistent object | `PersistentObject`, `uid` |
| Vùng | Chỗ có tên trong khu, bước vào thì nhiệm vụ biết | Area | `AreaTrigger`; `area_<khu>_<chỗ>` |
| Tụ Nghĩa Trại | Sơn trại của người chơi | Camp | `camp` |
| Huynh đệ | 12 đồng đội ở trại | Sworn Brothers | `huynh_de` |
| Tiền Trang | Gửi Linh Thạch để không mất khi chết | Bank | `bank` |
| Đấu Giá Hội | | Auction | `auction` |
| Vạn Thú Lục | Sổ ghi chép các loài | Bestiary | `bestiary`, `BestiaryMenu` |
| Mốc (Vạn Thú Lục) | Hạ 1, 10, 30 con thì biết thêm về loài đó | Rank | `bestiary_marks`, `bestiary_rank()` |
| Cổ vật, Cổ Vật Các | | Relic, Relic Hall | `relic`, `relic_hall` |
| Tinh Phách | 108 mảnh sưu tầm | Star Shard | `tinh_phach` |
| Đạo Tâm | Thanh chính – ma, từ −100 đến +100 | Dao Heart | `dao_tam` |
| Dị Hóa | Mức nhiễm Ngoại Vực, 0 đến 100 | Aberration | `di_hoa` |
| Danh vọng | Bậc 0–4 với mỗi phe và hội; bậc 0 hiện "Người lạ" | Reputation | `reputation`, `change_reputation()` |
| Đạo lộ | Chuỗi nhiệm vụ của một phe | Path | `dao_lo` |
| Nhiệm vụ | | Quest | `quest`, `QuestData`, `QuestManager` |
| Bước, mục tiêu | Một nhiệm vụ đi qua nhiều bước, mỗi bước có một hay nhiều mục tiêu | Stage, Objective | `QuestStage`, `QuestObjective` |
| Nhật ký nhiệm vụ | Màn xem việc đang làm, đã xong | Quest log | `QuestLog` |
| Theo dõi | Nhiệm vụ hiện trên HUD | Track | `QuestManager.track()`, `QuestTracker` |
| Nói chuyện, khung thoại | | Talk, Dialogue box | trạng thái `Talk`; `DialogueBox`, file `.dialogue` |
| Câu trả lời, lựa chọn | Lựa chọn được ghi lại và chỉ chọn một lần | Reply, Choice | `response`; `record_choice()`, `choices` |
| Người nói chuyện được | | NPC | `Npc`, `NpcData`; ID `npc_` |
| Chân dung | Hình người nói trong khung thoại | Portrait | `art/portraits/` |
| Điều kiện có mặt | Khi nào một người, một vật có mặt trong khu | World condition | `WorldCondition`; `appears` |
| Cờ thế giới | Đánh dấu việc đã xảy ra | World flag | `flag` |
| Hồi | Màn truyện; Mở đầu là Hồi 0 | Act | `act`; `h0`…`h5` |
| Luân Hồi | Chơi lại sau khi phá đảo | New Game+ | `new_game_plus` |
| Độ khó | Phàm Nhân, Tu Sĩ, Nghịch Thiên | Difficulty | `pham_nhan`, `tu_si`, `nghich_thien` |
| Mức đồ họa | Thấp cho GPU tích hợp, Chuẩn cho GTX 1650 | Graphics preset | `GraphicsPreset`; `thap`, `chuan` |
| Ô lưu | Một trong ba chỗ giữ nhân vật | Save slot | `SaveManager.slot`; `save_1.json`…`save_3.json` |
| Tự lưu | Game ghi vào ô đang chơi, không có nút lưu | Autosave | `queue_save()`, `save_now()` |
| Bản dự phòng | File lưu của lần ghi trước, dùng khi file chính hỏng | Backup | `.bak`; `Record.from_backup` |
| Lưu nhanh, tải nhanh | Chỉ có trong bản debug, phím F5 và F9 | Quick save, quick load | `quick_save()`, `quick_load()`; `save_debug.json` |
| Tốc độ game | 70–100%, chỉ làm chậm trận đánh | Game speed | `game_speed`, `base_time_scale` |
| Gợi ý nút | Chữ nhắc phím trên HUD | Button prompts | `button_prompts`, `ControlHints` |
| Bản đồ nhỏ | Ô bản đồ ở góc phải trên | Minimap | `Minimap`, `MapImage` |
| Dấu chỉ đường | Viên thoi trên đích của nhiệm vụ, hoặc mũi tên kèm số mét | Goal marker | `GoalMarker`, `QuestGuide` |
| Dấu trên bản đồ | Thứ giúp một vật hiện trên bản đồ nhỏ và làm đích được | Map mark | `MapMark`; nhóm `map_marks` |
| Ghi công | Màn ghi nguồn hình, âm, font, giấy phép | Credits | `CreditsMenu`, `CREDITS.md` |
| Cảnh truyện | Tranh kèm lời kể, bỏ qua được | Story reel | `StoryReel`, `StoryFrame`, `StoryPlayer`; `data/story/`, ID `rel_` |
| Lời nói dọc đường | Câu nói hiện như phụ đề, không dừng game | Spoken line | `line_spoken`, `Subtitle` |
| Thẻ tên | Chữ lớn giữa màn hình khi sang Hồi, tới nơi mới | Title card | `title_shown`, `TitleCard` |
| Bài học | Gợi ý một nút, làm đúng thì tắt | Lesson | `lesson_started`, `StoryTrigger` |
| Mốc | Chỗ đứng dậy khi khu chưa có Linh Đài | Checkpoint | `Checkpoint` |
| Bản đồ thử | Nội dung chơi thử, không thuộc Hồi nào | Trial map | `QuestData.is_trial` |
| Trảm Tiên Đài | Đài chém người tu luyện không phép; khu đầu của Mở đầu | Immortal Execution Platform | `tram_tien_dai`, khu `h0_tram_tien_dai` |
| Phù Quan Trạch | Đầm quan tài nổi; khu sau của Mở đầu | Floating Coffin Marsh | `phu_quan_trach`, khu `h0_phu_quan_trach` |
| Sơ đồ khu | Bản vẽ khu bằng chữ, mỗi ký tự một ô 2 × 2 m | Level sketch | `levels/act1/<khu>.txt`, `tools/level/level_sketch.gd` |
| Khối xám | Khu dựng bằng khối trơn để đi thử trước khi làm đẹp | Greybox | `GreyboxProp`, `objects/greybox/` |
| Vật mốc | Vật cao, dễ nhận, nhìn vào biết mình đang ở đâu | Landmark | loại `landmark` trong sơ đồ khu |
| Bảng đường | Khu nào thông sang khu nào; ai, cái gì ở khu nào | World map | `WorldMap`, `data/world_map.tres` |

**Khu, chỗ, người của Hồi 1.** Đề xuất (S13), chờ bạn duyệt; vì sao đặt tên thế và tên thay thế ở [hoi-1.md](dac-ta/hoi-1.md), mục 8.

| Trong game | Là gì | Tiếng Anh | Trong code |
|---|---|---|---|
| Ngoại Trạch | Đầm ngoài, khu đầu của Hồi 1 | Outer Marsh | khu `h1_ngoai_trach` |
| Nội Trạch | Đầm trong, có miếu, trạm gác, hang nước | Inner Marsh | khu `h1_noi_trach` |
| Thảo Thị | Chợ tán tu ở đầu đầm | Grass Market | khu `h1_thao_thi` |
| Hắc Thủy Vực | Chỗ của Hà Bá | Blackwater Deep | khu `h1_hac_thuy` |
| Tàn Kỳ Nguyên | Chiến trường ba nghìn năm trước | Torn Banner Plain | khu `h1_tan_ky_nguyen` |
| Long Tức Động | Hang nước có trứng rồng, trong Nội Trạch | Dragon's Breath Cave | trong khu `h1_noi_trach` |
| Linh Đài Vạn Lau, Tụ Nghĩa, Gốc Hòe | Ba Linh Đài của Hồi 1 | | `ld_h1_01`, `ld_h1_02`, `ld_h1_03` |
| Vạn Lau | Làng chài đã cháy, và những người còn sống | Reed Hamlet | — |
| Làng Cháy, Bãi Sáo, Bãi Xương Sói | Chỗ trong Ngoại Trạch | | — |
| Đê Gãy, Miếu Hà Bá, Rừng Đước, Bãi Bè, Đầm Vảy Đen, Trạm Tuần Hà | Chỗ trong Nội Trạch | | — |
| Cổng Cờ | Lối từ Hắc Thủy Vực sang Tàn Kỳ Nguyên, mở khi Hà Bá đã hạ | | cờ `boss_ha_ba` |
| Quan Tuần Hà | Viên quan thu thuế cá, ở Trạm Tuần Hà | | — |
| Sẹo Cả | Đầu lĩnh thủy tặc khăn đỏ, con rể Lão Ngư | | `npc_seo_ca` |
| Mận | Con của Sẹo Cả | | — |
| Mụ Cân | Người giữ cái cân của Thảo Thị | | `npc_mu_can` |

## 9. Phe và hội

| Tên | Loại | ID |
|---|---|---|
| Thiên Đạo | Phe | `fac_thien_dao` |
| Long tộc | Phe | `fac_long_toc` |
| Thế gia | Phe | `fac_the_gia` |
| Tán tu | Phe | `fac_tan_tu` |
| Ma Vực | Phe | `fac_ma_vuc` |
| Ngoại Vực | Phe | `fac_ngoai_vuc` |
| Đan Minh | Hội | `fac_dan_minh` |
| Khí Minh | Hội | `fac_khi_minh` |
| Thương Minh | Hội | `fac_thuong_minh` |

## 10. Kẻ địch

| Trong game | Trong code |
|---|---|
| Dòng: quái, yêu thú, ma thú, dị thú | `family` = `quai`, `yeu_thu`, `ma_thu`, `di_thu` |
| Vai: thường, tinh anh, thú vương, boss | `role` = `thuong`, `tinh_anh`, `thu_vuong`, `boss` |
| Kẻ địch thường | ID `enm_<tên>`, ví dụ `enm_thuy_tac` |
| Thủy tặc (cướp sông, cận chiến); bản tinh anh | `enm_thuy_tac`, scene `thuy_tac.tscn`; `enm_thuy_tac_tinh_anh`, scene `thuy_tac_tinh_anh.tscn`, chiêu Liên Hoàn Đao `atk_thuy_tac_lien_hoan` |
| Lính Chấp Pháp (quân của Thiên Đạo, bắn tên) | `enm_linh_chap_phap`; scene `linh_chap_phap.tscn` |
| Chấp Pháp Sứ (lính Chấp Pháp tinh anh, S14) | `enm_linh_chap_phap_tinh_anh`; chiêu Tam Liên Tiễn `atk_chap_phap_tam_tien` |
| Lau Lang (sói bãi lau, yêu thú); Lau Lang đầu đàn | `enm_lau_lang`, `enm_lau_lang_tinh_anh`; chiêu Liên Vồ `atk_lau_lang_lien_vo` |
| Độc Thiềm (cóc độc, yêu thú); Lão Độc Thiềm | `enm_doc_thiem`, `enm_doc_thiem_tinh_anh`; Phun Nọc `atk_doc_thiem_phun`, Nổ Độc `atk_doc_thiem_no_doc` |
| Thủy Mãng (trăn nước, yêu thú); Thủy Mãng vảy đen | `enm_thuy_mang`, `enm_thuy_mang_tinh_anh`; Phun Hàn Thủy `atk_thuy_mang_han_thuy` |
| Thủy quỷ (người chết đuối, ma thú); Thủy quỷ thổi sáo | `enm_thuy_quy`, `enm_thuy_quy_tinh_anh`; Tiếng Sáo Gọi Hồn `atk_thuy_quy_sao` |
| Ma thú đánh trúng thì hồi máu | `ma_thu_heal` |
| Boss | ID `boss_<tên>`; `BossBase` |
| Ngục Tốt (lính canh thiên lao, cận chiến) | `enm_nguc_tot`; scene `nguc_tot.tscn` |
| Đao Phủ Thiên Lao (boss Mở đầu, thua thì truyện vẫn đi tiếp) | `boss_dao_phu`; scene `dao_phu.tscn`; chiêu `atk_dao_phu_<tên>` |
| Hà Bá (thủy thần hóa điên, boss Hồi 1) | `boss_ha_ba`; scene `ha_ba.tscn`; chiêu `atk_ha_ba_<tên>` |

## 11. Chữ hiển thị trong game

**Cách viết**

- Viết hoa chữ cái đầu mỗi tiếng của tên riêng và tên hệ thống có trong bảng này: Linh Thạch, Khí Huyết, Né Chuẩn, Lò Rèn, Tinh Đồ. Từ thường thì không: "đòn nặng", "tụ lực", "khung bất tử".
- Số theo kiểu Việt Nam: 2.000 (dấu chấm phân cách hàng nghìn), 1,25 (dấu phẩy thập phân), 15% (viết liền).
- Không trộn tiếng Anh vào chữ hiển thị: viết "Khí Huyết", không viết "HP". Tiếng Anh chỉ dùng trong code.
- Từ Hán – Việt khó (Liên Tú, Thế, Đạo Tâm, Phú Linh…) phải có tooltip giải thích.
- Độ dài: tên vật phẩm tối đa 20 ký tự; mô tả công dụng tối đa 2 dòng; đoạn truyện của vật phẩm tối đa 6 dòng.

**Văn phong thoại**

| Quan hệ | Xưng hô gợi ý |
|---|---|
| Người lớn tuổi, bề trên nói với người trẻ | lão phu, ta – ngươi, tiểu tử |
| Ngang hàng, lịch sự | tại hạ – các hạ, huynh đài |
| Phụ nữ trẻ tự xưng; gọi phụ nữ trẻ | tiểu nữ; cô nương |
| Huynh đệ trong trại | huynh – đệ, muội |
| Thầy trò | sư phụ – đồ nhi |
| Quan lại nói với dân | bản quan – ngươi |
| Vô Danh (lựa chọn của người chơi) | ta – ngươi, hoặc theo người đối diện |

- Mỗi khung thoại tối đa 2 dòng (khoảng 100 ký tự); câu dài thì tách khung.
- Tránh từ hiện đại ("ok", "mình", "bạn", "đúng rồi"); dùng Hán – Việt vừa phải, ưu tiên câu dễ hiểu.
- Mỗi nhân vật giữ một giọng: Đăng Nhi nói nhẹ, úp mở; Lạc Sương lạnh, đúng phép tắc; Lão Hòe chậm, cổ, hay ngắt câu bằng "…".
- Không tiết lộ bí mật cốt truyện (Đạo Tâm của Đạo Tôn, thân phận Đăng Nhi) trước Hồi tương ứng, kể cả trong mô tả vật phẩm.
