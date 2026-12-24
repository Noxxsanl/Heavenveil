# Đặc tả: Nhiệm vụ, hội thoại và thế giới

> **Phạm vi:** S11 (QuestManager, nhật ký, Dialogue Manager, cờ thế giới, danh vọng, truyền tống, NPC, 3 nhiệm vụ mẫu).
> **Nguồn:** [thiet-ke.md](../thiet-ke.md), mục "Nhiệm vụ ngoài & đạo lộ sức mạnh" và "Đạo Tâm, Dị Hóa & các lựa chọn lớn"; [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), S11.
> **Số liệu:** tên NPC, lời thoại và phần thưởng trong tài liệu này là tạm, chỉ để thử cơ chế; nội dung thật viết ở Giai đoạn 3.
> **Cập nhật:** 24/12/2026

## 1. Mô hình nhiệm vụ

Nhiệm vụ tạo trong editor, không qua CSV ([du-lieu.md](../du-lieu.md), mục 4.13): mỗi nhiệm vụ một file `data/quests/qst_<…>.tres`, các bước và mục tiêu là sub-resource nằm trong cùng file.

```gdscript
# data/classes/quest_data.gd
class_name QuestData
extends Resource

@export var id: StringName
@export var title: String
@export_multiline var summary: String
@export_enum("chinh", "dao_lo", "huynh_de", "phu", "lap", "di_tich") var kind: String = "phu"
@export var faction: StringName                 # fac_…; trống nếu không thuộc phe nào
@export var giver: StringName                   # npc_…
@export var act := 1

@export_group("Điều kiện mở")
@export var requires_flags: Array[StringName] = []
@export var blocked_by_flags: Array[StringName] = []
@export var requires_quests: Array[StringName] = []
@export var dao_tam_min := -100
@export var dao_tam_max := 100

@export_group("Nội dung")
@export var stages: Array[QuestStage] = []

@export_group("Khi xong")
@export var reward_linh_thach := 0
@export var reward_items: Dictionary = {}       # item_id → số lượng
@export var reward_reputation: Dictionary = {}  # faction_id → số bậc cộng thêm
@export var flags_on_complete: Array[StringName] = []
```

```gdscript
# data/classes/quest_stage.gd
class_name QuestStage
extends Resource

@export var id: StringName
@export_multiline var journal_text: String
@export var objectives: Array[QuestObjective] = []
@export var next_stage: StringName   # trống: xong bước này là xong nhiệm vụ
@export var branches: Dictionary = {}  # choice_id → id bước kế tiếp (bước có mục tiêu chọn lựa)
```

```gdscript
# data/classes/quest_objective.gd
class_name QuestObjective
extends Resource

@export_enum("kill", "collect", "talk", "reach", "deliver", "choice", "flag") var type: String = "talk"
@export var target: StringName   # enemy_id, item_id, npc_id, area_id, flag_id; với choice là tiền tố của choice_id
@export var count := 1
@export var optional := false
@export var hint: String         # dòng hiện trên HUD, ví dụ "Hạ lính Chấp Pháp"
```

- **Khóa đạo lộ** (thiết kế: "các đạo lộ bị khóa khi xong"): nhiệm vụ đặt một cờ trong `flags_on_complete`, nhiệm vụ của đạo lộ kia có cờ đó trong `blocked_by_flags`.
- Importer (S7) quét thêm `data/quests/` để đưa nhiệm vụ vào `data/index.tres`. Thêm nhiệm vụ mới thì chạy lại importer.

## 2. Mục tiêu

Sáu loại của S11-01, thêm loại `flag` cho các tương tác như dựng cờ, mở cửa.

| Loại | Hoàn thành khi | Nghe signal |
|---|---|---|
| `kill` | Hạ đủ `count` con có `enemy_id = target`, tính từ lúc bước này bắt đầu | `enemy_killed` |
| `collect` | Trong túi có ít nhất `count` món `target`; tính cả đồ đã có trước khi nhận | `item_collected`, `item_removed` |
| `talk` | Bắt đầu hội thoại với NPC `target` | `npc_talked` |
| `reach` | Vào vùng `target` | `area_entered` |
| `deliver` | Lệnh `do QuestManager.deliver("<quest_id>")` trong thoại: kiểm tra đủ đồ, lấy đồ khỏi túi, đánh dấu xong | — |
| `choice` | Có `choice_id` bắt đầu bằng `target`; bước kế tiếp lấy theo `branches[choice_id]` | `dialogue_choice` |
| `flag` | Cờ `target` thành `true` (hoặc đã `true` khi bước bắt đầu) | `flag_changed` |

- Mọi mục tiêu không `optional` xong → bước xong → sang `next_stage` (hoặc nhánh) → hết bước thì nhiệm vụ xong.
- Mục tiêu `collect` và `flag` được kiểm tra ngay khi bước bắt đầu, vì có thể đã thỏa từ trước.

## 3. Trạng thái và phần thưởng

- Trạng thái: `inactive` → `active` → `completed`. Có sẵn `failed` cho Giai đoạn 3; Giai đoạn 2 không dùng.
- **Nhận nhiệm vụ:** thoại gọi `do QuestManager.start("<quest_id>")`. Không thỏa điều kiện mở thì trả `false`, không làm gì.
- **Khi xong:** cộng Linh Thạch, trao vật phẩm, cộng danh vọng, đặt cờ trong `flags_on_complete`, phát `quest_completed`.
- Phần thưởng khác nhau theo lựa chọn thì viết trong file thoại (lệnh `do` ở từng nhánh), không ghi trong `QuestData`.

## 4. QuestManager (S11-01)

Autoload thứ 6 ([kien-truc.md](../kien-truc.md), mục 4). Chỉ nhiệm vụ `active` mới nghe signal.

| Hàm | Việc |
|---|---|
| `start(quest_id) -> bool` | Kiểm tra điều kiện, chuyển sang `active`, vào bước đầu, phát `quest_started` |
| `state_of(quest_id) -> StringName` | `inactive`, `active`, `completed`, `failed` |
| `is_active(quest_id)`, `is_completed(quest_id)` | Dùng trong điều kiện của thoại |
| `deliver(quest_id) -> bool` | Xử lý mục tiêu `deliver` của bước hiện tại |
| `track(quest_id)` | Chọn nhiệm vụ hiện trên HUD |
| `to_dict()`, `from_dict(data)` | Cho SaveManager |

Tiến độ lưu theo dạng: `{"qst_x": {"state": "active", "stage": "s2", "progress": [2, 0]}}`, mỗi số ứng với một mục tiêu của bước hiện tại.

## 5. Nhật ký và HUD (S11-02)

- **Nhật ký:** hai tab "Đang làm" và "Đã xong". Nhiệm vụ đang theo dõi đứng đầu, rồi chủ tuyến, rồi các loại khác. Khung chi tiết: tên, người giao, tóm tắt, lời của bước hiện tại, mục tiêu kèm tiến độ ("Hạ lính Chấp Pháp 1/3", mục tiêu xong có dấu ✓).
- **HUD:** dưới số Linh Thạch, hiện tên nhiệm vụ đang theo dõi và mục tiêu đầu tiên chưa xong. Không theo dõi nhiệm vụ nào thì ẩn.
- Nhận nhiệm vụ mới khi chưa theo dõi nhiệm vụ nào thì tự theo dõi nhiệm vụ đó.
- Thông báo giữa phía trên màn hình: "Nhiệm vụ mới", "Hoàn thành", mỗi thông báo 3 giây.

## 6. Hội thoại với Dialogue Manager (S11-03)

**Cài đặt**

- Addon Dialogue Manager, bản hỗ trợ đúng phiên bản Godot của dự án; ghi phiên bản vào [SETUP.md](../SETUP.md), mục 15. Cú pháp và cách gọi khung thoại xem README của đúng bản đã cài (ghi chú S11).
- File thoại: `dialogue/<khu>/<npc>.dialogue`, ví dụ `dialogue/test/lao_ngu.dialogue`. Mỗi file có tiêu đề `~ start`.
- Khung thoại: chép khung mẫu của addon vào `ui/dialogue/` rồi sửa theo Theme chung (font pixel, viền giấy cuộn), thêm chân dung bên trái (S11-09).

**Quy tắc viết**

- Đổi trạng thái chỉ qua hàm của `GameState` và `QuestManager`, để signal được phát ([kien-truc.md](../kien-truc.md), mục 4): viết `do GameState.change_dao_tam(10)`, **không** viết `do GameState.dao_tam += 10` như ví dụ trong ghi chú S11.
- Ghi lại lựa chọn bằng `do GameState.record_choice("<choice_id>")`: hàm này lưu lựa chọn (thiết kế: lưu "các lựa chọn") và phát `dialogue_choice`. ID lựa chọn dạng `<việc>_<lựa chọn>`, ví dụ `tieng_sao_giai_thoat`.
- ID trong file thoại viết bằng chuỗi thường (`"f_h1_trai_da_chiem"`); hàm của `GameState` nhận `StringName`, Godot tự chuyển.
- Lời thoại theo [thuat-ngu.md](../thuat-ngu.md), mục 11: tối đa 2 dòng mỗi khung, đúng cách xưng hô.
- Khi khung thoại đang mở, Player đứng yên và bỏ qua mọi input chiến đấu. NPC chỉ đặt ở nơi không có quái.

**Mẫu** — bắt đầu "Tiếng sáo trong lau":

```text
~ start
if QuestManager.is_completed("qst_phu_h1_tieng_sao")
	Dân Chài: Từ hôm ấy đêm nào cũng yên. Đa tạ đại hiệp.
	=> END
if QuestManager.is_active("qst_phu_h1_tieng_sao")
	Dân Chài: Tiếng sáo vẫn còn đó... đại hiệp cẩn thận.
	=> END
Dân Chài: Đêm nào trong đám lau cũng có tiếng sáo.
Dân Chài: Người ta bảo thủy quỷ gọi hồn. Đại hiệp giúp chúng tôi được không?
- Để ta xem thử.
	do QuestManager.start("qst_phu_h1_tieng_sao")
	Dân Chài: Đa tạ! Tiếng sáo vọng ra từ bãi lau phía đông.
- Ta còn việc khác.
	Dân Chài: Vâng... đổi ý thì đại hiệp cứ quay lại.
=> END
```

## 7. Cờ thế giới và vật thể bền vững (S11-04)

- `GameState.flags`: từ điển `StringName → bool` hoặc số nguyên. `set_flag(id, value = true)` phát `flag_changed`; `get_flag(id, default = false)` để đọc.
- Đặt tên cờ: [du-lieu.md](../du-lieu.md), mục 3. Boss đã hạ dùng chính ID boss làm cờ (`boss_ha_ba`).
- **Vật thể bền vững** (rương, lối tắt, Tinh Phách) có component `PersistentObject` với `uid`; khi vào khu thì đọc cờ để hiện đúng trạng thái (rương đã mở, cửa đã thông). Scene không tự lưu ([kien-truc.md](../kien-truc.md), mục 14).
- Cờ không tự xóa, trừ điểm thu thập thường ([trang-bi-va-che-tao.md](trang-bi-va-che-tao.md), mục 11).

## 8. Đạo Tâm, Dị Hóa và danh vọng (S11-05)

- **Đạo Tâm** từ −100 (Ma) đến +100 (Chính): `change_dao_tam(delta)` giới hạn trong khoảng, phát `dao_tam_changed`.
- **Dị Hóa** từ 0 đến 100, chỉ tăng (thiết kế): `change_di_hoa(delta)` bỏ qua giá trị âm. Giai đoạn 2 chưa có nội dung làm tăng Dị Hóa; chỉ có biến và phần lưu.
- **Danh vọng:** mỗi phe và hội một bậc từ 0 đến 4. `change_reputation(faction_id, delta)` giới hạn 0–4, phát `reputation_changed`. Bậc 0 hiện "Người lạ"; bậc 1–4 lấy từ `rank_names`.
- Giai đoạn 2 chỉ hiện Đạo Tâm, Dị Hóa, danh vọng trong UI debug (S11-05); màn danh vọng thật làm ở Giai đoạn 4a.

| ID | Tên | `kind` | `rank_names` |
|---|---|---|---|
| `fac_thien_dao`, `fac_long_toc`, `fac_the_gia`, `fac_tan_tu`, `fac_ma_vuc`, `fac_ngoai_vuc` | 6 phe | `phe` | `Quen Mặt;Tin Cậy;Thân Tín;Tâm Phúc` (tạm, dùng chung) |
| `fac_dan_minh` | Đan Minh | `hoi` | `Học Đồ;Đan Sư;Đại Đan Sư;Đan Tông` (thiết kế) |
| `fac_khi_minh` | Khí Minh | `hoi` | `Học Đồ;Khí Sư;Đại Khí Sư;Khí Tông` (thiết kế) |
| `fac_thuong_minh` | Thương Minh | `hoi` | `Đồng Bài;Bạc Bài;Kim Bài;Ngọc Bài` (thiết kế) |

## 9. Truyền tống (S11-06)

- Chỉ dùng được từ menu của Linh Đài, khi đã thắp ít nhất 2 Linh Đài.
- Lúc thắp một Linh Đài, `GameState.discovered_linh_dai[linh_dai_id]` lưu tên hiển thị và đường dẫn level, nên không phải tải scene để biết Linh Đài nằm đâu.
- Chọn đích → `SceneManager.load_level(level_path, linh_dai_id)` ([kien-truc.md](../kien-truc.md), mục 3).
- Tới nơi tính như **nghỉ** ở Linh Đài đích: hồi đầy, nạp hồ lô, quái hồi sinh, tự lưu ([nhan-vat-va-tien-trien.md](nhan-vat-va-tien-trien.md), mục 3).

## 10. NPC (S11-07)

- Scene `actors/npcs/npc.tscn`: mô hình 3D (bản thể `HumanModel` hoặc mô hình riêng, QĐ-019 trong [quyet-dinh.md](../quyet-dinh.md)), `Interactable` (chữ nhắc "Nói chuyện"), các biến export `npc_id`, `dialogue` (file `.dialogue`), `start_title` (mặc định `start`).
- Khi nói chuyện: NPC xoay mặt về phía người chơi (xoay mô hình như Player), phát `npc_talked(npc_id)`, mở khung thoại. Xong thì quay về hướng cũ.
- Hiện hay ẩn theo cờ: biến export `visible_if_flag` và `hidden_if_flag`. Dùng để chuyển NPC sang chỗ khác theo truyện: đặt hai bản NPC ở hai nơi, mỗi bản điều kiện một cờ.

## 11. Ba nhiệm vụ mẫu (S11-08)

Đặt trên bản đồ thử của S12-05. Các vùng `area_test_*` là `Area3D` phát `area_entered` khi người chơi bước vào.

**`qst_chinh_h1_go_hoang` — Gò Hoang** (chủ tuyến, bản thử)

| Bước | Mục tiêu | Loại |
|---|---|---|
| `s1` | Nói chuyện với Lão Ngư (`npc_lao_ngu`) | `talk` |
| `s2` | Tới gò hoang | `reach` `area_test_go_hoang` |
| `s3` | Đuổi lính Chấp Pháp khỏi gò (0/3) | `kill` `enm_linh_chap_phap` ×3 |
| `s4` | Dựng lá cờ Tụ Nghĩa trên gò | `flag` `f_h1_trai_da_chiem` (cột cờ là vật tương tác, đặt cờ này) |
| `s5` | Báo tin cho Lão Ngư | `talk` |

Phần thưởng: 1.000 Linh Thạch, danh vọng `fac_tan_tu` +1.

**`qst_phu_h1_tieng_sao` — Tiếng Sáo Trong Lau** (phụ tuyến, bản thô theo tài liệu thiết kế)

| Bước | Mục tiêu | Loại |
|---|---|---|
| `s1` | Tìm nơi phát ra tiếng sáo | `reach` `area_test_bai_lau` |
| `s2` | Hạ thủy quỷ | `kill` `enm_thuy_quy` ×1 |
| `s3` | Quyết định số phận hồn cô gái | `choice` `tieng_sao_` → nhánh `s4` |
| `s4` | Kể lại với dân chài (`npc_dan_chai`) | `talk` |

| Lựa chọn | Lệnh trong thoại |
|---|---|
| `tieng_sao_giai_thoat` | Đạo Tâm +10; nhận `mat_hon_thach_thuy` ×1 |
| `tieng_sao_hap_thu` | Đạo Tâm −10; nhận 1.500 Linh Thạch và `spl_phe_huyet_trao` (phép Ma Công đầu tiên) |

Phần thưởng chung khi xong: 300 Linh Thạch.

Thủy quỷ thật làm ở Giai đoạn 3. Bản tạm `enm_thuy_quy` dùng lại scene và đòn của Thủy tặc, đổi màu, vai tinh anh theo [ke-dich-va-boss.md](ke-dich-va-boss.md), mục 4: Khí Huyết 1.125, sức công 130, Thế 120, phòng ngự 40, bảng rơi `loot_thuy_quy`. Thêm dòng này vào tab `enemies`.

**`qst_hd_thiet_ty` — Bàn Tay Sắt** (chiêu mộ huynh đệ Thiết Tý)

| Bước | Mục tiêu | Loại |
|---|---|---|
| `s1` | Nói chuyện với Thiết Tý ở chợ (`npc_thiet_ty`) | `talk` |
| `s2` | Kiếm 3 Hắc Thiết | `collect` `mat_hac_thiet` ×3 |
| `s3` | Đưa Hắc Thiết cho Thiết Tý | `deliver` `mat_hac_thiet` ×3 |
| `s4` | Mời Thiết Tý về trại | `choice` `thiet_ty_moi_`; câu trả lời chỉ hiện khi đã có cờ `f_h1_trai_da_chiem` |

Phần thưởng: cờ `f_hd_thiet_ty`; Thiết Tý ở chợ ẩn, bản ở trại hiện (mục 10); mở công thức rèn `rcp_cuong_hoa_thach_ha` ([trang-bi-va-che-tao.md](trang-bi-va-che-tao.md), mục 7); 2 Cường Hóa Thạch hạ phẩm.

Bước `s4` cần chủ tuyến đi trước, nên thử được quan hệ giữa hai nhiệm vụ:

```text
~ moi_ve_trai
if GameState.get_flag("f_h1_trai_da_chiem")
	Thiết Tý: Tay sắt mới nặng tay thật. Ngươi định đưa ta đi đâu?
	- Về Tụ Nghĩa Trại. Huynh đệ ở đó cần một thợ rèn.
		do GameState.record_choice("thiet_ty_moi_ve_trai")
		Thiết Tý: Được. Lò rèn của ta, ta tự dựng.
	- Để sau.
		Thiết Tý: Tùy ngươi.
else
	Thiết Tý: Ngươi đã có chỗ nào cho ta dựng lò chưa? Chưa thì thôi.
=> END
```

Ba nhiệm vụ dùng đủ 7 loại mục tiêu, có lựa chọn đổi Đạo Tâm, có cộng danh vọng và có nhiệm vụ phụ thuộc cờ của nhiệm vụ khác.

## 12. Chỉ tiêu chấp nhận

Ngoài checklist cuối S11 trong [kế hoạch sprint](../sprint-gd0-gd2.md):

- [ ] Hạ lính Chấp Pháp trước khi nhận "Gò Hoang" không được tính vào bước `s3`.
- [ ] Đã có 3 Hắc Thiết trong túi khi nhận "Bàn Tay Sắt": bước `s2` xong ngay.
- [ ] Chưa dựng cờ ở gò hoang thì không mời được Thiết Tý; dựng xong thì mời được.
- [ ] Mỗi lựa chọn của "Tiếng sáo trong lau" đổi Đạo Tâm đúng ±10 và chỉ chọn được một lần.
- [ ] Danh vọng không vượt quá 4 và không xuống dưới 0.
- [ ] Truyền tống đi và về giữa 2 Linh Đài; tới nơi thì quái hồi sinh và hồ lô đầy.
- [ ] Từ S12: lưu giữa chừng một nhiệm vụ rồi tải lại, tiến độ giữ nguyên.

## 13. Câu hỏi mở

- Có cho bỏ nhiệm vụ không? Đề xuất: không bỏ được chủ tuyến; nhiệm vụ khác xem lại ở Giai đoạn 3.
- Theo dõi một nhiệm vụ (đề xuất) hay nhiều nhiệm vụ cùng lúc trên HUD?
- Có thêm cài đặt tốc độ chữ trong khung thoại không (trợ năng)?
- Ngoại Vực có danh vọng như các phe khác, hay chỉ dùng Dị Hóa?
