# Kiến trúc kỹ thuật

> **Mục đích:** cách tổ chức code, scene và dữ liệu trên Godot 4. Chi tiết hóa mục "Kiến trúc kỹ thuật trên Godot 4" của [tài liệu thiết kế](thiet-ke.md).
> **Dùng khi:** bắt đầu một hệ thống mới; trước khi thêm autoload, signal, physics layer hay hành động trong Input Map.
> **Cập nhật:** 02/01/2027. Đổi quyết định nào ở đây thì ghi vào [quyet-dinh.md](quyet-dinh.md).

## 1. Nguyên tắc

1. **Dữ liệu tách khỏi code.** Mọi con số cân bằng nằm trong bảng tính → CSV → `.tres` ([du-lieu.md](du-lieu.md)). Code chỉ chứa hằng số kỹ thuật (tên node, layer…).
2. **Ghép từ component.** Player và Enemy là `CharacterBody3D` gắn các node component; mỗi component làm một việc.
3. **AnimationPlayer làm nhạc trưởng** cho mọi đòn đánh: tư thế của mô hình, hitbox, âm thanh, cửa sổ combo nằm trên cùng một dòng thời gian.
4. **Gọi xuống, báo lên.** Node cha gọi hàm của node con; node con báo cho cha bằng signal; hệ thống ở xa nhau nói chuyện qua `EventBus`.
5. **`GameState` là nguồn sự thật cho mọi thứ cần lưu.** Scene đọc trạng thái từ `GameState` khi tải, không tự lưu chính nó.
6. **Tốc độ thời gian chỉ đổi qua `TimeScale`.** Không node nào khác gán `Engine.time_scale`.
7. **GDScript có kiểu tĩnh** ở mọi nơi.

## 2. Cấu trúc thư mục

Theo tài liệu thiết kế, bổ sung `camera/`, `combat/`, `objects/`, `tests/`, `data/csv/` và `main.tscn`.

```text
res://
├─ main.tscn         # scene gốc khi đang chơi (mục 3)
├─ addons/           # addon từ AssetLib, commit vào repo
├─ autoload/         # singleton (mục 4)
├─ data/
│  ├─ classes/       # script các class Resource: item_data.gd, quest_data.gd…
│  ├─ csv/           # bảng số gốc, sửa ở đây (du-lieu.md, mục 1); có .gdignore để Godot không nhập
│  ├─ index.tres     # danh sách file dữ liệu cho Database, do importer tạo
│  ├─ balance.tres   # hằng số cân bằng chung
│  ├─ graphics/      # mức đồ họa thap.tres, chuan.tres (GraphicsPreset, mục 16)
│  ├─ waves/         # các đợt quái của Thí Luyện (WaveSet, WaveData)
│  ├─ world_map.tres # bảng đường giữa các khu (WorldMap), do tools/level/ tính từ chính các khu
│  └─ weapons/ armors/ talismans/ catalysts/ tools/ consumables/ materials/ key_items/
│     skills/ books/ inner_arts/ affinities/ statuses/ attacks/ enemies/ origins/ talents/ realms/ recipes/ loot/ vendors/
│     factions/ npcs/ quests/ story/ (cảnh truyện: StoryReel)
├─ dialogue/         # file .dialogue theo khu vực: h0/ là Mở đầu, test/ là Gò Hoang
├─ actors/           # ActorModel: phần chung của mọi mô hình: HumanModel, mô hình thú, mô hình boss
│  ├─ beast_model/   # BeastModel: mô hình bốn chân (sói, cóc); SerpentModel: mô hình thân rắn (S14)
│  ├─ human_model/   # HumanModel: mô hình người 3D toon dùng chung (QĐ-019); outfits/: vẻ ngoài của từng xuất thân (Outfit)
│  ├─ player/        # player.tscn, player.gd, Loadout (đồ đang dùng), SkillUser (phép, pháp bảo),
│  │                 # RadialSelector (vòng chọn), ArtSelector (nút Bí Kỹ), SwordOrbit, states/,
│  │                 # movesets/ (bộ đòn kiếm, đại đao, côn, tay không)
│  ├─ enemies/       # EnemyBase, BossBase, EnemyDirector (vé tấn công, báo tin), EnemySpawner (tạo quái,
│  │                 # hồi sinh khi nghỉ), states/, mỗi loài một thư mục con: ha_ba/ là boss Hồi 1,
│  │                 # dao_phu/ là boss Mở đầu; beast_base.tscn: gốc của quái không dùng mô hình người (S14);
│  │                 # thuy_quy/ có GhoulModel: mô hình người đi còng lưng
│  └─ npcs/          # Npc: người nói chuyện được; mỗi người một scene kế thừa npc.tscn
├─ camera/           # CameraRig: camera 3/4 bám Player, đổi orthographic ↔ perspective (S1-05);
│                    # PixelView: dựng 3D ở ảnh cao 540 px rồi phóng lên màn hình (QĐ-019)
├─ components/       # Health, Stamina, Mana, Poise, Stats, Talents, Effects, StatusEffect, Hitbox, Hurtbox, HitFlash,
│                    # StateMachine, Interactable, Interactor, PersistentObject, MapMark…
├─ combat/           # DamageInfo, DamageCalculator, StatScaling (công thức thuộc tính), Targeting (nhắm mục tiêu), Projectile (đạn; hoa_phu.tscn
│                    # là phép Hỏa Phù), TalismanMine (bùa chôn), AttackMove (phần riêng của một chiêu boss)
├─ objects/          # linh_dai/, tan_niem/, fog_gate/ (cửa sương của đấu trường), loot_drop/ (đồ rơi),
│                    # gather_point/ (điểm hái, mỗi loại cây và mỏ một scene), station/ (Lò Rèn, Đan Phòng, sạp hàng);
│                    # chest/ (rương), shortcut/ (cửa lối tắt), banner/ (cột cờ), signpost/ (biển sang khu khác);
│                    # flag_gate/ (cổng mở theo cờ), story_item/ (đồ nhặt của truyện), story_note/ (chữ đọc được);
│                    # greybox/ (GreyboxProp: khối xám có tên, thay cho vật chưa có hình)
├─ levels/           # Level: gốc của một khu (âm nền, chết, hồi sinh); LevelLook: không khí và mức đồ họa;
│                    # GroundBody, GroundSound: mặt đất dưới chân và tiếng bước; BossArena, ArenaFloor,
│                    # DeepWater; AreaTrigger (vùng có tên), WorldCondition (có mặt theo truyện);
│                    # WaveDirector (thả quái theo đợt); arenas/ (đấu trường boss), test/
│                    # (EnemyPost: chỗ đứng của quái trong sân thử, tự dựng lại không cần nghỉ; Trial: ghi
│                    # lại một buổi chơi thử), prologue/ (Mở đầu); StoryTrigger (vùng phát lời nói, bài học, cờ),
│                    # Checkpoint (mốc đứng dậy); act1/ (sáu khu Hồi 1, mỗi khu một sơ đồ .txt, mục 3)
├─ ui/               # theme/ (main_theme, scroll_theme), hud/ (Hud, ActionSlot, BossBar, EnemyBars, WaveHud, ControlHints, Minimap, GoalMarker, QuestGuide,
│                    # StatusGauges: thanh tích hiệu ứng), menus/
│                    # (GameMenu: phần chung; MainMenu, PauseMenu, SettingsMenu, KeyBindMenu, ResultMenu;
│                    # RestMenu: menu Linh Đài; UiSound: âm của nút),
│                    # Fader (màn đen), InputPrompt (tên phím theo Input Map); star_chart/ (Tinh Đồ),
│                    # inventory/ (Túi Càn Khôn, Trang bị, Tâm Khiếu, Bí Kỹ, RadialRing); crafting/ (Lò Rèn, Đan Phòng,
│                    # cửa hàng, hồ lô); dialogue/ (khung thoại); quest/ (nhật ký, dòng nhắc trên HUD);
│                    # story/ (StoryPlayer: cảnh truyện, TitleCard: thẻ tên, Subtitle: lời nói dọc đường)
├─ vfx/              # dùng lại ở nhiều khu: bong_lau.tscn, suong_nuoc.tscn, Sway (đung đưa nhẹ);
│                    # HitImpact (sao, hạt, tiếng khi trúng đòn), SlashTrail (vệt chém),
│                    # Telegraph (chớp báo đòn), WarningRing (vòng báo vùng gây đòn của boss và tinh anh),
│                    # DodgeRing (vệt sáng khi Né Chuẩn)
├─ shaders/          # toon, foliage, water, mist, star_glow, slash_trail, impact_star,
│                    # ground_ring (vòng báo trên đất), telegraph_glint (tia chớp báo đòn);
│                    # water_jet, wave, whirl (chiêu nước của Hà Bá), fog_veil (cửa sương);
│                    # pixel_edges, pixel_screen của PixelView; phần dùng chung là file .gdshaderinc
├─ audio/            # music/, sfx/, ambient/
├─ art/              # characters/, enemies/, weapons/, environment/, props/ (hồ lô, linh phù), ui/, fonts/,
│                    # palette/, licenses/
├─ tools/            # data/ importer CSV và script bảng tính (du-lieu.md, mục 1), console (DebugConsole), phím debug (DebugKeys) và các bảng của nó, đo
│                    # FPS, BugReport (F8 báo lỗi); art/ dựng ảnh khối và mesh (phong-cach-art.md, mục 5), audio/ tổng hợp SFX và
│                    # nhạc tạm (am-thanh.md, mục 13), level/ dựng khu từ sơ đồ chữ, vẽ bản đồ, chụp ảnh
│                    # (dac-ta/khu-hoi-1.md, mục 2): data/, art/, audio/, level/ không vào bản build;
│                    # AreaClock (lệnh area: số phút từng khu)
├─ tests/            # scenarios/: test công thức và bài thử trong sân (kiem-thu.md, mục 2). Không vào bản build
└─ docs/             # tài liệu (.gdignore)
```

- Scene và script chính cùng tên, cùng thư mục: `actors/player/player.tscn` + `player.gd`.
- File gốc `.aseprite` (ảnh khối, icon, UI) và PNG xuất ra nằm cùng thư mục trong `art/`. Mô hình dựng trong Godot nằm cùng scene của nó; sau này dùng Blender (QĐ-026) thì glTF nằm trong `art/characters/`, `art/enemies/`.
- `PixelView` giữ camera của `CameraRig` làm camera logic trong cửa sổ, nên `get_viewport().get_camera_3d()` vẫn trả về camera đó; ảnh thật do camera dựng hình trong `SubViewport` vẽ, chép vị trí camera logic mỗi khung hình và bám lưới pixel. Khi bật, cửa sổ đặt `disable_3d`.

## 3. Scene gốc và chuyển khu vực

```text
Main (Node)                   main.gd
├─ LevelRoot (Node3D)         level đang chơi được gắn vào đây
├─ Player                     instance actors/player/player.tscn
├─ CameraRig                  bám theo Player
├─ HUD, ControlHints          thanh máu, bản đồ nhỏ, nhiệm vụ đang theo dõi, dấu chỉ đường; bảng gợi ý phím
├─ DialogueBox                khung thoại
├─ Subtitle, TitleCard        lời nói dọc đường, thẻ tên: không chặn phím, không dừng game
├─ RestMenu, CraftingMenus,
│  PauseMenu                  mỗi menu là một CanvasLayer riêng, nghe signal của Player
├─ Fader (CanvasLayer)        màn đen khi chuyển khu
├─ StoryPlayer                cảnh truyện, nằm trên màn đen; dừng game trong lúc chiếu
└─ DebugKeys                  chỉ có trong bản debug
```

- Main scene của project là menu chính (`ui/menus/main_menu.tscn`). Tạo nhân vật xong → `SceneManager.load_level()` → mở `main.tscn` → gắn level. Thí Luyện và "Đánh Hà Bá" ở menu chính vẫn mở thẳng cảnh thử, không qua `main.tscn`.
- Đổi khu vực chỉ thay con của `LevelRoot`; Player, camera, HUD giữ nguyên nên không mất trạng thái.
- `SceneManager.load_level(level_path, spawn_id)`: làm tối → bỏ level cũ → tạo level mới → phát `EventBus.area_entered` → đặt Player tại `spawn_id` (một Linh Đài hoặc `Marker3D`; bỏ trống là `Level.start`) → làm sáng. Player đứng yên và không nhận đòn trong lúc đó; `SceneManager.is_busy` cho menu biết để khoan mở.
- `load_level()` nhận thêm một `StoryReel`: màn tối xong thì chiếu cảnh truyện đó rồi mới mở khu mới (S12C).
- `SceneManager.resume()` mở lại ở Linh Đài nghỉ gần nhất. Chưa nghỉ ở đâu thì mở khu ghi trong `GameState.wake_level`, rỗng thì là `Main.first_level` (S12C).
- `SceneManager.travel_to(linh_dai_id)` là truyền tống: tới nơi thì nghỉ ở Linh Đài đó; đích ở ngay khu đang chơi thì không nạp lại.
- **Một cảnh, hai cách mở.** Cảnh Hà Bá vẫn mở riêng được: người chơi, camera, HUD, menu của nó thuộc nhóm `solo` và là con trực tiếp của gốc. Vào `main.tscn` thì `Level.adopt()` bỏ các node đó, dùng bộ của `Main`. Khu mới (`test_systems.tscn`) không có bộ riêng: bấm F6 thì `Level` tự nhờ `SceneManager` mở `main.tscn`.

**Cấu trúc một level**

```text
TestSystems (Node3D)          level.gd — export: area_id, start, look, âm nền; player, camera_rig, fader do Main gán
├─ WorldEnvironment
├─ DirectionalLight3D
├─ LevelLook                  mức đồ họa, bóng mây (mục 16)
├─ NavigationRegion3D         navmesh nướng sẵn, lưu ở <tên cảnh>_nav.tres
│  └─ GridMap
├─ Props (Node3D)             vật trang trí
├─ EnemyDirector              vé tấn công, chuyền tin giữa quái trong khu; khu có quái mới cần
├─ LinhDai (Node3D)           các Linh Đài, mỗi cái một linh_dai_id
├─ Spawns (Node3D)            EnemySpawner: tạo quái, hồi sinh khi nghỉ, có mặt theo nhiệm vụ
├─ Npcs (Node3D)              người nói chuyện được
├─ Areas (Node3D)             AreaTrigger: vùng có tên, cho mục tiêu "tới nơi"
├─ BossArena (nếu có boss)    một scene trong levels/arenas/, đặt gốc ở tâm đấu trường
├─ Persistent (Node3D)        rương, lối tắt, Tinh Phách — mỗi cái một uid
└─ Markers (Node3D)           Marker3D để đặt người chơi khi vào khu
```

**Gốc `Level` và cái chết** (S5-06)

- `Level.active` là khu đang chơi. Người chơi chết: Player phát `player_died` → `Level` gọi `GameState.drop_tan_niem()`, cho màn tối, đưa người chơi về Linh Đài nghỉ gần nhất (`Player.respawn()`), gọi `GameState.rest_at()` rồi phát `player_respawned`.
- Cảnh thử nhỏ không cần Linh Đài thì để gốc là `Node3D` thường: `Level.active` là `null`, người chơi sống lại tại chỗ.
- `Level` giữ `tan_niem_marker` và `camera_rig` để `BossArena` mượn trong lúc đánh boss: Tàn Niệm đặt trước cửa sương, khung hình lệch về phía boss (`CameraRig.partner`, QĐ-033).
- Trong `main.tscn`, Player, `CameraRig`, `Fader` nằm ngoài level: `Level.adopt()` nhận ba thứ đó, và đưa camera cho `LevelLook`. Linh Đài đã nghỉ nằm ở khu khác thì `SceneManager.revive_elsewhere()` đưa người chơi về đó.

**Đấu trường boss** (`BossArena`, S5)

- Giữ scene của boss, cửa sương (`FogGate`), vùng vào, mặt sàn (`ArenaFloor`), nước (`DeepWater`), nhạc trận. Boss đã hạ (cờ trong `GameState`) thì không tạo nữa.
- Vào vùng: đóng cửa, bật nhạc, `BossBase.start_fight()`, phát `boss_fight_started`. Người chơi hồi sinh: boss về như chưa đánh (`reset_fight()`), mở cửa, nước rút. Boss chết: mở cửa, nhạc thắng.
- Boss không dùng navmesh: `BossBase` tự giữ mình trong vòng tròn của đấu trường. Đấu trường đặt vật cản ở giữa thì phải sửa chỗ này.
- Mặt sàn cong là một mesh tròn xoay, không phải GridMap. `ArenaFloor.height_at()` cho độ cao ở mỗi bán kính; mesh, va chạm (`tools/art/build_arena_floor.gd`) và vòng báo đòn đều theo hàm đó. Đổi `PROFILE` thì chạy lại script dựng mesh.
- Mặt sàn cong và nước là phần tùy chọn: đấu trường phẳng (`arena_dao_phu.tscn`) không có `ArenaFloor`, `DeepWater`, và lấy độ cao của chính node `BossArena` (S12C).
- `GroundSound` tìm mặt đất dưới chân để chọn tiếng bước: tên khối của GridMap, hoặc hỏi `GroundBody.surface_at()` nếu mặt đất dựng riêng.

**Khu có luật riêng** (S12C)

- Trảm Tiên Đài và Phù Quan Trạch có script kế thừa `Level` (`levels/prologue/`), vì cái chết và lối ra ở đó khác mọi khu: chết thì đứng dậy ở `Checkpoint` có cờ mới nhất, thua boss thì sang khu sau. Phần còn lại vẫn theo quy ước: script level không viết gameplay, lời nói và bài học do `StoryTrigger` đặt trong cảnh phát ra.
- `Level.settle_death()` viết lại được: khu không lấy Linh Thạch thì bỏ trống. `SaveManager` gọi nó khi game tắt giữa lúc gục, nên chỗ thức dậy tiếp theo cũng phải chốt ở đó.

**Khu dựng từ sơ đồ chữ** (S13)

- Sáu khu Hồi 1 sinh ra từ `levels/act1/<khu>.txt` bằng `tools/level/build_levels.gd`. Sửa sơ đồ rồi chạy lại, **không sửa thẳng** `.tscn` và `_nav.tres` của chúng. Cách viết sơ đồ, khi nào thì bỏ sơ đồ để sửa bằng editor: [dac-ta/khu-hoi-1.md](dac-ta/khu-hoi-1.md), mục 2.
- Cảnh sinh ra theo đúng khung ở trên và dùng lại các scene có sẵn (Linh Đài, rương, trạm, `EnemySpawner`, đấu trường). Vật chưa có hình là `GreyboxProp`: một khối màu có tên nổi.

**Nối các khu** (S13)

- `Signpost` là lối sang khu khác. `lock` là cờ của lối tắt hoặc cổng đứng trước nó: chưa bật thì dấu chỉ đường không dẫn vào. `debug_only` là lối chỉ có ở bản debug, cho khu còn là khối xám.
- `data/world_map.tres` (`WorldMap`) ghi khu nào sang được khu nào, và người, quái, món hái, trạm nào ở khu nào. `QuestGuide` không thấy đích trong khu thì hỏi `WorldMap.next_area()` rồi chỉ tới biển sang khu đó. Bảng do `build_levels.gd` tính từ scene của mọi khu: thêm vật, thêm biển ở khu nào thì chạy lại. Biển `debug_only` không được ghi vào bảng, vì bản phát hành không có lối đó.
- Vật nào làm đích nhiệm vụ được thì có hàm `map_targets()` trả về các ID của nó. `MapMark` và bảng đường cùng hỏi hàm này, nên chỉ khai một chỗ.

**Navmesh** (S4-07)

- Nướng sẵn lúc dựng cảnh, không nướng lúc chạy. Nguồn là khối va chạm tĩnh của mọi node trong nhóm `navmesh_source` (GridMap, Props). Đặt thêm vật cản ở nơi khác thì cho node cha của nó vào nhóm này.
- Đổi bố cục thì nướng lại: chọn `NavigationRegion3D`, bấm Bake NavigationMesh, lưu cảnh, rồi xem `git status` đã thấy file `_nav.tres` đổi. Quên thì quái đâm vào vách mới hoặc tránh chỗ đã trống; `test_navigation` ([kiem-thu.md](kiem-thu.md), mục 2) bắt được ở hai cảnh thử.
- Ô lưới 0,125 m, khai ở cả `NavigationMesh` lẫn Project Settings → Navigation → 3D: hai nơi lệch nhau là Godot cảnh báo. Đường đi chừa vách 0,5 m, rộng hơn thân quái (0,3 m) nên không cọ góc tường.
- Navmesh không biết tới người chơi và quái khác. Trạng thái cần đi tới đâu thì gọi `EnemyState.way_to()` hoặc `run_to()`, đừng gọi thẳng `EnemyBase.path_direction()`: hai hàm đó bước lệch sang bên khi bị người đứng chắn, và coi như đã tới khi có người đứng đúng chỗ cần tới. `wall_min_slide_angle` của quái bằng 0 để chạm lệch một chút là trượt qua.
- `test_systems` là cảnh đầu tiên nướng cả gò cao 1 m: `filter_baking_aabb` cao tới 1,75 m, `agent_max_slope` 48° để qua được bậc đá và dốc 45°. Ba cảnh cũ (`test_arena`, `test_marsh`, `test_boss_ha_ba`) chỉ nướng tầng mặt đất (cắt ở 0,75 m), nên quái ở `test_marsh` chưa lên gò. `test_world` cho quái và người đi lên xuống cả hai lối.
- NPC không nằm trong navmesh, nên đừng đặt NPC ở lối đi hẹp hay chỗ có quái.
- **Đánh khác độ cao:** đạn bay ngang; kẻ bị nhắm đứng cao hay thấp hơn quá 0,2 m thì đạn bay chếch cho vừa tầm (`Projectile`).

## 4. Autoload

Đăng ký theo **đúng thứ tự** dưới đây (Project Settings → Globals → Autoload); autoload đứng sau được dùng autoload đứng trước trong `_ready()`.

| # | Tên | File | Việc | Từ sprint |
|---|---|---|---|---|
| 1 | `EventBus` | `autoload/event_bus.gd` | Chỉ khai báo signal (mục 5) | S5 |
| 2 | `Database` | `autoload/database.gd` | Tra dữ liệu theo ID (mục 10) | S7 |
| 3 | `Settings` | `autoload/settings.gd` | Đọc, ghi, áp dụng `user://settings.cfg` | S6 |
| 4 | `TimeScale` | `autoload/time_scale.gd` | Mọi thay đổi tốc độ thời gian (mục 9); tốc độ game trong Cài đặt từ S12 | S3 |
| 5 | `GameState` | `autoload/game_state.gd` | Toàn bộ trạng thái cần lưu | S5 |
| 6 | `QuestManager` | `autoload/quest_manager.gd` | Tiến độ nhiệm vụ | S11 |
| 7 | `SaveManager` | `autoload/save_manager.gd` | `GameState` ↔ JSON | S12 |
| 8 | `AudioManager` | `autoload/audio_manager.gd` | Nhạc, âm nền, SFX, bus | S5 |
| 9 | `SceneManager` | `autoload/scene_manager.gd` | Chuyển khu vực, truyền tống | S11 |
| 10 | `BugReport` | `tools/bug_report.tscn` | F8: chụp màn hình, ghi chú, lưu ra `user://bug_reports/`; có trong mọi bản build | S6 |
| 11 | `DialogueManager` | `addons/dialogue_manager/dialogue_manager.gd` | Addon: chạy file `.dialogue`. Tự tắt addon trong editor thì dòng này mất theo, bật lại là có | S11 |

**Quy tắc**

- Script autoload **không** khai báo `class_name` trùng tên autoload — Godot báo lỗi "hides an autoload singleton".
- Autoload không giữ tham chiếu tới node trong level, vì level bị giải phóng khi chuyển khu. Cần biết gì thì nghe signal.
- `EventBus` không chứa logic.
- Các hàm của `GameState` là cách duy nhất để đổi trạng thái cần lưu; thoại, nhiệm vụ, UI đều gọi qua đây: `give_item()`, `remove_item()`, `add_linh_thach()`, `spend_linh_thach()`, `set_flag()`, `change_dao_tam()`, `change_reputation()`… Mỗi hàm tự phát signal tương ứng trên `EventBus`.

## 5. EventBus

Chỉ đưa lên `EventBus` những sự kiện mà hệ thống ở xa cần biết (nhiệm vụ, Vạn Thú Lục, Thiên Phú, HUD). Sự kiện nội bộ của chiến đấu (trúng đòn, mất Thể Lực, Né Chuẩn) là signal của component.

| Signal | Phát bởi | Nghe bởi | Từ sprint |
|---|---|---|---|
| `player_died()` | Player (trạng thái Dead, khi ngã xong) | `Level` (tạo Tàn Niệm qua `GameState`, màn tối, hồi sinh) | S5 |
| `player_respawned(linh_dai_id)`; rỗng là chưa nghỉ ở đâu, hồi sinh ở chỗ vào khu | `Level` | `BossArena` (trận đang đánh dở về như cũ) | S5 |
| `linh_dai_rested(linh_dai_id)`; rỗng như trên | GameState (`rest_at()`; LinhDai và lúc hồi sinh gọi) | Player (hồi đầy), EnemySpawner (hồi sinh quái), SaveManager (tự lưu) | S5 |
| `linh_dai_discovered(linh_dai_id)` | GameState (`discover_linh_dai()`; LinhDai gọi) | HUD (thông báo, từ S11) | S5 |
| `enemy_killed(enemy_id, role)` | EnemyBase (Linh Thạch cộng thẳng qua `GameState.add_linh_thach()`, vì số tính từ `EnemyData` của nó) | GameState (đếm cho Vạn Thú Lục), QuestManager | S5 |
| `bestiary_advanced(enemy_id, rank)`: một loài vừa tới mốc 1, 2 hoặc 3 trong Vạn Thú Lục | GameState (`add_kills()`) | HUD (thông báo) | S10 |
| `enemy_staggered(enemy_id)` | EnemyBase (nghe `broken` của `PoiseComponent`, vì component không biết ID) | `TalentsComponent` | S8 |
| `boss_fight_started(boss)` | `BossArena`: cửa sương vừa đóng | HUD (thanh máu boss) | S5 |
| `boss_fight_ended(boss_id)` | `BossArena`: boss chết, hoặc người chơi hồi sinh | HUD | S5 |
| `boss_defeated(boss_id)` | BossBase (tự đặt cờ `boss_id` trong `GameState`) | QuestManager; `BossArena` nghe thẳng signal `died` của boss | S5 |
| `linh_thach_changed(total)` | GameState | HUD | S5 |
| `flask_changed(charges, maximum)` | GameState | HUD | S5 |
| `tan_niem_recovered(amount)` | GameState (`recover_tan_niem()`; TanNiem gọi) | `TalentsComponent` (khi nối hook `heal_on_tan_niem`, Giai đoạn 3) | S5 |
| `character_changed()`: thuộc tính, cảnh giới, Thiên Phú, hoặc cả nhân vật vừa đổi | GameState | Player (lấy lại chỉ số, Thiên Phú, bộ màu) | S8 |
| `item_collected(item_id, count)`, `item_removed(item_id, count)` | GameState (`give_item()`, `remove_item()`) | HUD (số lượng ở ô Pháp; báo nhặt, `PickupList`), QuestManager | S9 |
| `book_read(book_id)`: đọc xong một cuốn sách công pháp | GameState (`read_book()`) | HUD (dòng báo) | S12B |
| `equipment_changed()`: đồ đang mặc, vũ khí đang cầm, Bí Kỹ hoặc Phú Linh của vũ khí | GameState | Player (`Loadout.refresh()`), HUD | S9 |
| `radial_changed()`: phép trong Tâm Khiếu, món trong tám ô, hoặc ô đang chọn | GameState | HUD | S9 |
| `level_up(new_level)` | GameState (`raise_attributes()`), sau `character_changed` | HUD (thông báo, tiếng thắp sao) | S8 |
| `realm_advanced(realm_id)` | GameState (`advance_realm()`), sau `character_changed` | HUD (thông báo, tiếng đột phá), QuestManager | S8 |
| `npc_talked(npc_id)`, ngay trước khi khung thoại mở | `Npc` | QuestManager | S11 |
| `dialogue_choice(choice_id)`; mỗi lựa chọn chỉ một lần | GameState (`record_choice()`; file thoại gọi) | QuestManager | S11 |
| `area_entered(area_id)` | SceneManager (vào khu), `AreaTrigger` (bước vào vùng) | QuestManager | S11 |
| `flag_changed(flag_id, value)`; `value` là bool hoặc int | GameState (`set_flag()`) | `PersistentObject`, `Npc`, QuestManager | S11 |
| `world_reset()`: chơi lại từ đầu, cờ và nhiệm vụ xóa hết | GameState (`restart()`, `start_new()`) | QuestManager | S11 |
| `quest_started(quest_id)`, `quest_updated(quest_id)`, `quest_completed(quest_id)`; `updated` là có thêm tiến độ hoặc sang bước mới | QuestManager | HUD (thông báo, `QuestTracker`), `WorldCondition` (chỗ đặt NPC, quái, cột cờ), `AreaTrigger` | S11 |
| `quest_tracked(quest_id)`; rỗng là không theo dõi gì | QuestManager (`track()`) | `QuestTracker` | S11 |
| `reputation_changed(faction_id, rank)` | GameState (`change_reputation()`) | Màn danh vọng (Giai đoạn 4a) | S11 |
| `dao_tam_changed(value)` | GameState (`change_dao_tam()`) | HUD (phép có ngưỡng Đạo Tâm) | S9 |
| `game_saved(slot)`, `save_failed(slot)`; ô 0 là bản lưu nhanh của phím F5 | SaveManager | HUD (biểu tượng lưu; báo không lưu được) | S12 |
| `game_loaded(slot)`: đã nạp xong vào `GameState`, khu chưa mở | SaveManager | Chưa ai nghe | S12 |
| `difficulty_changed(difficulty)` | GameState (`set_difficulty()`) | Player, EnemyBase (tính lại Khí Huyết tối đa, sát thương nhận vào) | S12 |
| `settings_changed(section, key)`; `section` là `input` thì `key` là tên hành động, rỗng khi khôi phục cả bộ | Settings | Player, CameraRig, LevelLook, AudioManager, HUD | S6 |
| `input_device_changed(with_pad)` | Settings | HUD, bảng gợi ý phím: đổi tên phím | S6 |
| `line_spoken(speaker, text)`; `speaker` rỗng là lời kể | `StoryTrigger`, `StoryNote`, khu Mở đầu, boss | `Subtitle` | S12C |
| `lesson_started(row, times)`: dạy nút này tới khi làm đúng chừng đó lần; `row` là một dòng của `ControlHints`, rỗng là thôi dạy | `StoryTrigger`, khu Mở đầu | `ControlHints` | S12C |
| `title_shown(title, text)` | Khu Mở đầu, `Ferry` | `TitleCard` | S12C |

```gdscript
# autoload/event_bus.gd — chỉ chứa signal, không chứa logic
extends Node

@warning_ignore("unused_signal")
signal player_died()
@warning_ignore("unused_signal")
signal enemy_killed(enemy_id: StringName, role: StringName)
# … thêm theo bảng trên, mỗi signal kèm một dòng @warning_ignore
```

Godot cảnh báo `unused_signal` vì signal được phát ở script khác; chú thích `@warning_ignore("unused_signal")` tắt cảnh báo đó.

## 6. Component

| Component | Gắn cho | Giữ gì | Signal chính | Từ sprint |
|---|---|---|---|---|
| `HealthComponent` | Player, Enemy | Khí Huyết tối đa và hiện tại; `set_maximum()` khi đổi mức tối đa, Stamina và Mana cũng vậy | `changed`, `damaged(info)`, `healed(amount)`, `died` | S3 |
| `StaminaComponent` | Player | Thể Lực, tốc độ hồi, độ trễ hồi | `changed`, `depleted`, `refused` (muốn tiêu mà thiếu) | S3 |
| `Hitbox` (Area3D) | Vũ khí, đòn của quái, đạn | `AttackData` đang dùng, `attack_id` | `hit(hurtbox, info)` | S3 |
| `Hurtbox` (Area3D) | Thân Player, Enemy | Chất liệu (thịt, kim loại…), hệ khắc và kháng, cờ bất tử, cửa sổ Né Chuẩn, đang bị khóa mục tiêu, đang trong thế đỡ (`parrying`) | `hit_received(info)`, `perfect_dodged(info)`, `parried(info)`, `locked_changed(on)` | S3–S4, S12B |
| `HitFlash` | Player, Enemy | Các mesh cần chớp; màu ánh giữ lâu (F2) | — | S3 |
| `PoiseComponent` | Enemy; quái thường để Thế tối đa bằng 0 | Thế tối đa, hiện tại, giảm dần; đang choáng còn bao lâu | `changed`, `broken`, `recovered` | S4 |
| `Targeting` (`combat/`) | Player | Hướng tự nhắm mềm; mục tiêu đang khóa. Mục tiêu là `Hurtbox`, nên vật nào đánh được thì nhắm được | `target_changed(target)` | S4 |
| `ManaComponent` | Player | Linh Lực, tốc độ hồi, độ trễ hồi; hồi thêm khi đánh trúng, đầy khi nghỉ | `changed`, `refused` (muốn tiêu mà thiếu) | S5 |
| `StatsComponent` | Player | 8 thuộc tính, modifier theo nguồn, chỉ số dẫn xuất; `value(tên)` cho giá trị cuối | `stats_changed` | S7 |
| `TalentsComponent` | Player | Thiên Phú đang có: modifier đưa vào `StatsComponent`, hook thì nghe `EventBus` rồi tự làm; `apply(danh_sách)` thay cả danh sách | — | S8 |
| `EffectsComponent` | Player | Hiệu ứng có thời hạn mình tự dùng, từ phép, đan, pháp bảo: buff chỉ số (modifier nguồn `buff:<id>`), hồi dần, ẩn thân, đỡ chết. Dùng lại thì tính lại giờ, không cộng dồn | `changed` | S9 |
| `Loadout` (`actors/player/`) | Player | Vũ khí, Bí Kỹ, pháp khí, bộ đòn đang dùng, tải trọng; đọc từ `GameState`, trả lời công, tốc độ đánh, sức phép, thiếu yêu cầu gì | `changed` | S9 |
| `SkillUser` (`actors/player/`) | Player | Bắn đạn, gọi sét của phép và Bí Kỹ; dùng đan, pháp bảo; hồi chiêu; `refusal(món)` nói vì sao chưa dùng được | `struck(target, info)` | S9 |
| `ArtSelector` (`actors/player/`) | Player | Nút Bí Kỹ: bấm ra chiêu 1, giữ ra chiêu 2, hoặc hai nút riêng; đẩy phím vào bộ đệm | — | S12B |
| `InnerArtComponent` | Player | Tâm pháp đang vận dụng: modifier nguồn `inner:<id>`; trả lại Thể Lực khi Né Chuẩn, đứng vững khi ra đòn, mất máu thì mạnh lên | — | S12B |
| `SwordOrbit` (`actors/player/`) | Player | Các thanh kiếm của Ngự Kiếm Thuật: bay quanh người, tự lao vào địch | — | S12B |
| `RadialSelector` (`actors/player/`) | Player | Nút Pháp: chạm hay giữ; vòng chọn đang mở, ô đang trỏ | `opened`, `closed`, `hovered_changed` | S9 |
| `Interactable` (Area3D) | Linh Đài, rương, NPC, cửa | Chữ nhắc, bật tắt | `interacted(by)` | S5 |
| `Interactor` (Area3D) | Player | Vật tương tác được đang ở gần nhất; `enabled` tắt lúc đã chết. Vật bị xóa lúc đang đứng cạnh cũng báo `target_changed(null)` | `target_changed(target)` | S5 |
| `PersistentObject` | Rương, lối tắt, Tinh Phách | `uid`, cũng là tên cờ trong `GameState`; `is_done()`, `mark_done()`. Hai vật trùng `uid` thì báo lỗi | `changed(done)` | S11 |
| `MapMark` (Node3D) | NPC, Linh Đài, trạm, biển chỉ đường, Tàn Niệm, cột cờ, điểm hái, vùng, quái | Loại ký hiệu trên bản đồ nhỏ, các ID mà mục tiêu nhiệm vụ nhắm tới, `active`. Vật tự gắn bằng `MapMark.attach()`; nhóm `map_marks` | — | S12A |
| `StatusEffectComponent` | Player, Enemy, bù nhìn | Thanh tích và giờ còn lại của sáu hiệu ứng trạng thái ([dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 16); `speed_mult()`, `defense_mult()`, `stamina_regen_mult()` cho nhân vật tự nhân vào số cuối của mình. `setup(vai)` lúc vào cảnh, `add(hiệu ứng, điểm)` mỗi lần trúng đòn | `status_triggered(status)`, `status_ended(status)`, `health_drained(status, part)` | S13 |

**Quy tắc**

- Component không biết node cha là gì: nhận tham chiếu qua `@export`, báo ra bằng signal.
- Số liệu lấy từ Resource hoặc `StatsComponent`, không viết hằng số cân bằng trong component. Kích thước theo vóc dáng từng nhân vật (chiều cao vùng chém của `Hitbox`) là `@export` trên node.
- Một component một file, cùng tên: `components/health_component.gd` → `class_name HealthComponent`.
- Quái thường không có `StatsComponent`: chỉ số lấy thẳng từ `EnemyData`.

## 7. State machine

- Mỗi trạng thái là một node con của `StateMachine`, một file trong thư mục `states/` của nhân vật đó.
- Chỉ đổi trạng thái qua `StateMachine.transition_to()`.
- Input đi vào trạng thái hiện tại; trạng thái nào xử lý phím nào thì viết trong trạng thái đó.

Code: `components/state.gd`, `components/state_machine.gd`.

- `State` có `machine`, `actor` (node gốc của scene chứa máy trạng thái) và năm hàm để ghi đè: `enter(msg)`, `exit()`, `update(delta)`, `physics_update(delta)`, `handle_input(event)`. So đồng hồ cộng dồn `delta` với một mốc thì dùng `reached(time, mark)`: cộng 0,0167 nhiều lần có sai số, so thẳng thì lúc được lúc trễ một nhịp.
- `StateMachine` chờ nhân vật sẵn sàng rồi mới vào `initial_state`; đổi trạng thái thì phát `state_changed(from, to)`. Một trạng thái chuyển sang chính nó được: đòn kế trong combo là Attack → Attack.
- Chuyển trạng thái trong `physics_update()` thì trạng thái mới chạy luôn trong nhịp đó (tối đa 4 lần), để không mất một nhịp đứng yên. Vì vậy mỗi `physics_update()` xét chuyển trước và chuyển thì `return` ngay; không chuyển mới di chuyển nhân vật, đúng một lần mỗi nhịp.
- Phần chung của các trạng thái người chơi (ghi phím vào bộ đệm, né, ra đòn) nằm ở `PlayerState` (`actors/player/states/player_state.gd`); của quái (chạy theo navmesh, lách qua người đứng chắn, đi vòng, tìm khi mất dấu) ở `EnemyState`, thêm `EnemyCalmState` cho lúc chưa vào trận (`actors/enemies/states/`).
- Mọi loài quái dùng chung các file trong `actors/enemies/states/`. Loài nào khác ở chỗ nào thì scene của nó thay script của đúng node đó: node `Chase` của Lính Chấp Pháp chạy `chase_ranged.gd`.
- Boss cũng vậy, thêm trạng thái `Roar` (gầm mở trận, gầm đổi phase). `Idle`, `Roar`, `Chase`, `Attack` của nó chạy `boss_*.gd` (kế thừa `BossState`); `Recover`, `Stagger`, `Dead` dùng chung file với quái. `Chase` của boss là khoảng thở giữa hai chiêu.
- `Targeting` tự nghe `lock_on`, lăn chuột và cần phải, không qua trạng thái, vì khóa mục tiêu dùng được trong mọi trạng thái trừ lúc chết.
- Thứ tự trong một nhịp vật lý, theo `process_physics_priority`: ActionPlayer (−2) → Hitbox (−1) → StateMachine (0) → Player trừ giờ bộ đệm (1) → CameraRig (10). Cùng ưu tiên 0 thì theo thứ tự trong cây: `Targeting` đặt trước `StateMachine`; `EnemyBase` là node cha nên cập nhật giác quan và hồi chiêu trước khi trạng thái của nó chạy. Hitbox phải trước StateMachine: trạng thái nối đòn hay né ngay khi hết khung hiệu lực, mà Area3D báo chồng nhau trễ một nhịp, nên xét sau thì mất nhịp hiệu lực cuối.

| Nhân vật | Trạng thái |
|---|---|
| Player | Idle, Move, Attack, Charge, Dodge, Hurt, Drink, Art, Cast, SwapWeapon, UseItem, Gather, Execution, Rest, Talk, Held, Dead, Burrow |
| Quái thường | Idle, Patrol, Chase, Attack, Recover, Hurt, Bound, Return, Dead |
| Quái tinh anh | Như quái thường, thêm Stagger; đòn có `chain_next` thì hết khung hiệu lực là sang đòn nối, vẫn trong Attack, giữ nguyên vé (S14) |
| Boss | Idle, Roar, Chase, Attack, Recover, Bound, Stagger, Dead |

Chi tiết chuyển trạng thái của Player: [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 2.

## 8. Luồng một đòn đánh

1. Trạng thái `Attack` chọn hướng đánh (người chơi: `Player.strike_direction()`, gồm Phản kích, khóa mục tiêu, tự nhắm mềm; quái: đang nhìn đâu đánh đó), gọi `Hitbox.begin(attack, attack_power, charge)` rồi chạy animation của đòn bằng `ActionPlayer`. Các track: góc khớp của mô hình (QĐ-026), bật `CollisionShape3D` của `Hitbox` trong khung hiệu lực, tiếng vung, vệt chém, method `open_combo_window()`. Bản debug so các mốc trong animation với `AttackData` lúc vào cảnh, lệch thì cảnh báo.
2. `begin()` lấy một `attack_id` mới và dựng vùng chém hình quạt theo `hit_range`, `hit_arc` (360 là cả vòng tròn). Trong khung hiệu lực, `Hitbox` quét `get_overlapping_areas()` mỗi nhịp và bỏ qua hurtbox đã trúng trong lần vung này. Quét mỗi nhịp thay cho nghe `area_entered`, vì mục tiêu có thể hết bất tử khi vẫn đứng trong vùng. Vách cao quá ngực đứng giữa kẻ ra đòn và mục tiêu thì chặn đòn (`blocked_by_walls`, một tia ở độ cao 1,2 m, QĐ-031); đạn, sóng, tia nước của boss tắt cờ này.
3. `DamageCalculator.compute()` tạo `DamageInfo` theo công thức ở [du-lieu.md](du-lieu.md), mục 5. Hệ của đòn là `AttackData.element_or(hệ của vũ khí hoặc phép)`; hệ số của người đánh (`Loadout.strike_bonus()`) phải tính theo đúng hệ đó.
4. `Hurtbox.receive(info)` quyết định: Né Chuẩn, bỏ qua vì đang bất tử (cả hai trả về `false`, chưa tính là trúng) hay nhận đòn (trả về `true`). Nhát vừa né chuẩn được nhớ bằng `attack_id`, nên không trúng lại dù còn hiệu lực thêm vài khung.
5. Bên nhận đòn: `HealthComponent.apply_damage()`, rồi `PoiseComponent.add()`, cuối cùng `StatusEffectComponent.add(info.status, info.status_points)`; Thế vừa đầy thì ghi `info.broke_poise`, để người đánh khựng hình và rung mạnh hơn. Hiệu ứng trạng thái xét sau cùng, vì chấn động có thể phá nốt Thế và chảy máu có thể giết luôn. Phản hồi: hitstop qua `TimeScale`, rung màn hình (`Player.shaken` → `CameraRig.add_trauma()`), chớp trắng (`HitFlash`), sao, hạt và âm theo chất liệu của hurtbox (`HitImpact`).

`DamageInfo` (`combat/damage_info.gd`) chở mọi thứ bên nhận cần: `amount` (sát thương sau công thức), `poise_damage`, `status` và `status_points` (điểm tích hiệu ứng trạng thái, `null` là không gây), `element`, `attack_id`, `red`, `is_counter`, `broke_poise`, `parried` (mục tiêu đỡ được), `knockback`, `direction` (hướng đẩy lùi: ra xa kẻ ra đòn, hoặc `Hitbox.push_direction` nếu có, ví dụ sóng), `position` (chỗ trúng, để đặt hạt và số sát thương), `attack` (đọc `hitstop`, `shake`), `source`.

`Hurtbox` (`components/hurtbox.gd`) có ba cờ. `perfect_window` xét trước: đang bật và đòn không phải chớp đỏ thì phát `perfect_dodged(info)`. Sau đó tới `iframes`; cả hai do trạng thái Dodge bật tắt theo thời gian. `invulnerable` cho lúc đã chết, Đoạt Mệnh, ngồi nghỉ, cảnh truyện, F4. Cái khác nhau: hurtbox đang `invulnerable` thì không tự nhắm và không khóa mục tiêu được, còn `iframes` thì vẫn khóa được, nên boss dùng `iframes` lúc gầm, lúc lặn.

**Bước tiến:** `AttackData.lunge_speed(khung, swing_lead_f)` trả về vận tốc của từng khung, nhanh lúc đầu rồi chậm dần tới gần 0, cộng lại đúng bằng cột `lunge`. Quái lao tới mà trúng người thì dừng ngay; hết khung hiệu lực thì đứng hẳn, không trượt theo đà. Đòn có cột `lunge_stop` còn dừng khi đã tới sát người chơi, kể cả lúc bị né: hướng chốt từ trước, chỉ quãng lao là theo người chơi.

**Đạn** (`combat/projectile.gd`): đòn có cột `projectile` thì quái tạo scene đạn ở đầu khung hiệu lực và bắn theo hướng đang nhìn. Đạn mang `Hitbox` riêng, bay độc lập với người bắn, dò vách bằng một tia mỗi nhịp để không xuyên qua vách mỏng; tia đầu tiên đi từ thân người bắn, nên bắn sát vách cũng bị chặn. Trúng ai thì phát `struck`. Mỗi con giữ một viên và dùng lại. Phép của người chơi cũng là `Projectile`, bật `bursts` để chạm gì cũng nổ; niệm liên tiếp thì viên trước còn đang bay, nên Player giữ vài viên. Từ S14 mỗi quái giữ một bể đạn riêng và bắn được nhiều viên một lần theo `projectile_count`, `projectile_spread`; cả loạt dùng chung danh sách kẻ đã trúng (`join_volley()`), nên chỉ tính một lần trúng. Đạn có `rises_from` thì xuất phát từ miệng rồi dần về độ cao ngang ngực.

**Chiêu riêng của boss** (`combat/attack_move.gd`): chiêu có vùng gây đòn không phải hình quạt trước mặt (tia nước, sóng, xoáy, trồi lên từ dưới nước) là một node `AttackMove` trong scene của boss, nối với `AttackData` của nó. Trạng thái `Attack` của boss gọi `begin()`, `tick(frame, delta)` mỗi nhịp, rồi `finish()`, kể cả khi bị cắt ngang; `tick()` gọi `boss.move()` hoặc `boss.brake()` đúng một lần. Khựng hình làm số khung đứng yên vài nhịp, nên nhớ bằng cờ hay số thứ tự nhát, đừng so `frame == x` hay chia hết. Tiếng kéo dài của chiêu thì tắt bằng `fade_out()` trong `finish()`. Chiêu đánh thường, kể cả chuỗi (`chain_next`), không cần node này.

**Đoạt Mệnh:** hai nhân vật chạy hai animation khớp khung nhau, `execution` của người chơi và `executed` của địch, cùng bắt đầu một nhịp (`EnemyBase.begin_execution()`). Khoảng cách giữa hai người do người chơi bước tới cho đúng `execution_gap`, nên sửa tư thế một bên thì phải xem lại bên kia. Con to hơn cỡ người thì đặt `EnemyBase.extra_reach` (Hà Bá: 0,5 m).

**Animation của mô hình 3D** (QĐ-019, QĐ-026)

- Mô hình xoay theo hướng nhìn (`ActorModel.update_motion()`, `snap_facing()`), nên một animation dùng cho mọi hướng; không có bộ `_down`, `_up`, `_side`. `ActorModel` (`actors/actor_model.gd`) giữ phần quay người, chuyển dần giữa hai tư thế và nhường khớp cho animation; `HumanModel`, `HaBaModel`, `BeastModel`, `SerpentModel` chỉ lo dáng riêng.
- Dáng đứng và chạy do `HumanModel` tính bằng code mỗi nhịp vật lý. Đòn đánh, né, trúng đòn là animation khóa góc khớp, do `ActionPlayer` (`actors/human_model/action_player.gd`) chạy: khớp nào animation có track thì `HumanModel` nhường, khớp còn lại vẫn theo dáng đứng, đi. Nhờ vậy lúc tụ lực chân vẫn bước. Thuộc tính mà animation bật tắt (vùng chém, mũi tên cầm tay, dây cung) được `ActionPlayer` trả về giá trị ở khung 0 khi đòn bị cắt ngang.
- Sửa tư thế: mở `player.tscn`, chọn `ActionPlayer`, chọn animation rồi xoay khớp trong `Model` (đã bật Editable Children cho việc này). Thêm animation mới phải có thư viện trong `actors/player/player_animations.tres`.
- Quái có hai thư viện: `actors/enemies/enemy_animations.tres` (trúng đòn, choáng, bị Đoạt Mệnh, chết) dùng chung, và thư viện đòn riêng của loài, tên animation có tiền tố là tên thư viện, ví dụ `thuy_tac/slash`. Hà Bá khác khớp nên có một thư viện riêng đủ cả bốn động tác đó (`ha_ba_animations.tres`). Lau Lang, Độc Thiềm, Thủy Mãng cũng vậy (S14); Thủy quỷ khớp người nên vẫn dùng thư viện chung.
- Mô hình bốn chân (S14): bàn chân đang chạm đất bị khóa vào một chỗ trên mặt đất, góc đùi và gối tính ngược từ đó, nên không trượt ở mọi tốc độ. Động tác đánh không khóa từng chân mà chỉ đặt `grip` (1 là chân bám đất, 0 là chân theo thân), `front_reach`, `hind_reach`; khung 0 luôn để 1, 0, 0. Thân rắn cũng thế với `tail_hold`, `tail_angle`, `tail_curl`.
- Vũ khí gắn vào khớp `WristR` của mô hình, cung gắn vào `ElbowL`. Đổi màu mà vẫn dùng chung mô hình: `ActorModel.tints` (tên vật liệu → màu, từ S14), hoặc `materials` khi cần thay hẳn vật liệu.
- Hitbox nằm dưới một node `HitboxPivot` xoay theo hướng nhìn, nên một bộ hitbox dùng cho mọi hướng.

## 9. TimeScale

**Vấn đề:** kế hoạch sprint có ba chỗ cùng gán `Engine.time_scale`: hitstop (S3), chậm thời gian của Né Chuẩn (S4) và vòng chọn Pháp (S9). Khi chồng lên nhau, hiệu ứng nào kết thúc trước sẽ trả tốc độ về bình thường và xóa luôn hiệu ứng còn lại — ví dụ hitstop hết giữa lúc đang slow-mo của Né Chuẩn.

**Cách làm:** mọi chỗ cần đổi tốc độ đều xin qua `TimeScale`. Tốc độ thực = tốc độ game người chơi chọn × `debug_scale` × mức chậm nhất trong các yêu cầu đang chạy. File này **thay cho** `hit_stop.gd` trong ghi chú S3 của [kế hoạch sprint](sprint-gd0-gd2.md).

Code: `autoload/time_scale.gd`.

| Việc | Cách gọi |
|---|---|
| Hitstop khi đòn trúng | `TimeScale.request(&"hitstop", balance.hitstop_scale, info.attack.hitstop)` |
| Né Chuẩn | `TimeScale.request(&"perfect_dodge", balance.perfect_slow_scale, balance.perfect_slow_duration)` |
| Mở vòng chọn Pháp | `TimeScale.request(&"radial", 0.2)`; đóng: `TimeScale.release(&"radial")` |
| Người chơi đổi tốc độ game | `TimeScale.base_time_scale = 0.8` |
| Lệnh `speed` của console (chỉ bản debug) | `TimeScale.debug_scale = 0.5` |
| Menu dừng hẳn game | `TimeScale.hold_pause(&"pause", true)`; đóng menu: `TimeScale.hold_pause(&"pause", false)` |

- Gọi lại cùng `id` thì ghi đè (hitstop liên tiếp chỉ kéo dài, không cộng dồn).
- Tạm dừng hẳn thì gọi `hold_pause()`, không xin tốc độ bằng 0: mức chậm nhất là 0,01, để không chỗ nào phải chia cho `delta` bằng 0. Chỉ `TimeScale` gán `get_tree().paused`; mỗi menu giữ bằng `id` riêng, game chạy lại khi không còn ai giữ. Từng menu tự nhớ trạng thái cũ rồi trả lại thì hai menu mở chồng, đóng lệch thứ tự là game kẹt đứng (lỗi của S6).
- Khung F8 mở đè lên menu khác được, nên menu nào nhận phím trong lúc game dừng phải bỏ qua khi `BugReport.is_open()`; kế thừa `GameMenu` là có sẵn.
- Thứ vẫn chạy trong lúc khựng hình (rung màn hình) dùng `TimeScale.real_delta`, không lấy `delta / Engine.time_scale`: Godot chốt tốc độ ở đầu khung hình, nên `delta` của khung hình vừa trúng đòn vẫn theo tốc độ cũ và phép chia ra số lớn gấp 20 lần.
- Đo thời gian trong gameplay (bộ đệm phím, khung bất tử) bằng tổng `delta`, tức thời gian game, để hitstop không "ăn" mất các khoảng đó.

## 10. Dữ liệu: Resource và bản thể

- **`XxxData`** là mẫu gốc: Resource lưu thành `.tres`, chỉ đọc khi chạy.
- **`ItemInstance`** là một món cụ thể người chơi đang có (`RefCounted`, lưu được): `uid`, `data_id`, `count`, `grade`, `enhance`, `affinity`, `art_id`, cùng hàm `to_dict()` và `from_dict()`.
- **`Inventory`** là túi đồ: danh sách `ItemInstance`, gộp chồng, phân loại, sắp xếp; cũng có `to_dict()`, `from_dict()`. Chỉ `GameState` được thêm bớt, nơi khác đọc. Đồ đang mặc lưu bằng `uid`, phép trong Tâm Khiếu và tám ô vòng chọn lưu bằng ID.
- Không sửa Resource dùng chung khi đang chạy, vì mọi nơi dùng chung một bản. Cần sửa thì `duplicate()`.
- **`Database`** đọc `data/index.tres` khi khởi động, `load()` khi cần rồi giữ cache; riêng sáu hiệu ứng trạng thái nạp ngay lúc mở game, vì nhát chém nào cũng hỏi tới (`Database.status_of(hệ)`). ID là tên file không đuôi. Gọi: `Database.get_data(&"wpn_thanh_phong_kiem") as WeaponData`. `Database.ids("org_")` cho mọi ID có tiền tố đó, theo thứ tự trong bảng tính.
- **Vì sao dùng index thay vì quét thư mục:** trong bản build xuất ra, file `.tres` có thể thành `.tres.remap`, nên quét bằng `DirAccess` sẽ ra tên khác với khi chạy trong editor. Importer tạo sẵn index nên không cần quét.
- **Class dữ liệu mà importer ghi phải có `@tool`, và không có biến kiểu mảng Packed** (`PackedStringArray`…; dùng `Array[String]`), kể cả nằm trong Dictionary. Thiếu `@tool` thì lúc nhập trong editor và lúc xuất build, Godot chỉ tạo bản giữ chỗ của Resource, và mảng Packed bị mất mà không báo gì: ở S7, `index.tres` chạy từ dự án thì đủ, trong bản xuất ra thì trống. `test_data` kiểm cả hai điều. Đổi class dữ liệu xong thì thử lại trong bản xuất.

| Class | Kế thừa | Thư mục | Tab bảng tính | Từ sprint |
|---|---|---|---|---|
| `ItemData` | Resource | `materials/`, `key_items/` | `materials`, `key_items` | S7; có dòng từ S8 |
| `WeaponData` | ItemData | `weapons/` | `weapons` | S7 |
| `ArmorData` | ItemData | `armors/` | `armors` | S7 |
| `TalismanData` | ItemData | `talismans/` | `talismans` | S7 |
| `CatalystData` | ItemData | `catalysts/` | `catalysts` | S9 |
| `ToolData` | ItemData | `tools/` | `tools` | S9 |
| `ConsumableData` | ItemData | `consumables/` | `consumables` | S9 |
| `SkillData` | ItemData, vì phép và Bí Kỹ cũng nằm trong túi | `skills/` | `skills` | S7 |
| `AffinityData` | Resource | `affinities/` | `affinities` | S9 |
| `StatusData` | Resource | `statuses/` | `statuses` | S13 |
| `MovesetData` | Resource | `actors/player/movesets/` | Tạo trong editor: bộ đòn của một loại vũ khí, và tay không | S9 |
| `AttackData` | Resource | `attacks/` | `attacks` | S7 |
| `EnemyData` | Resource | `enemies/` | `enemies` | S7 |
| `OriginData` | Resource | `origins/` | `origins` | S7 |
| `TalentData` | Resource | `talents/` | `talents` | S8 |
| `RealmData` | Resource | `realms/` | `realms` | S8 |
| `PaletteData` | Resource | `palettes/` | Tạo trong editor | S8 |
| `RecipeData` | Resource | `recipes/` | `recipes` | S10 |
| `LootTableData`, gồm các `LootEntry` | Resource | `loot/` | `loot` | S10 |
| `VendorData`, gồm các `VendorEntry` | Resource | `vendors/` | `vendors` | S10 |
| `FactionData` | Resource | `factions/` | `factions` | S11 |
| `QuestData` | Resource | `quests/` | Tạo trong editor | S11 |
| `BalanceConfig` | Resource | `balance.tres` | `balance` và các bảng chi phí | S1; nhập từ bảng tính từ S7 |
| `DataIndex` | Resource | `index.tres` | Importer tạo | S7 |
| `WorldMap` | Resource | `world_map.tres` | `tools/level/build_levels.gd` tính | S13 |
| `StatModifier` | Resource | Nằm trong món đồ | Ô dạng modifier | S7 |

`CraftCost` (`RefCounted`) là giá của một lần cường hóa, thăng phẩm, luyện: nguyên liệu và Linh Thạch. Màn hình dùng nó để hiện "có / cần", `GameState` dùng chính nó để trừ, nên hai bên không lệch nhau.

`FactionData`, `QuestData` (kèm `QuestStage`, `QuestObjective`) có class từ S7, dùng ở S11. `StatNames` giữ mọi tên thuộc tính, hệ, ô trang bị, chỉ số hợp lệ; thêm tên mới thì thêm ở đó và ở [du-lieu.md](du-lieu.md), mục 6.

## 11. Chỉ số và modifier

- Chỉ số cuối = (gốc + tổng cộng phẳng) × (1 + tổng phần trăm), như tài liệu thiết kế.
- Một `StatModifier` gồm: tên chỉ số, loại (cộng phẳng hoặc phần trăm), giá trị. Nguồn đưa lúc đăng ký: `set_modifiers(nguồn, danh_sách)` thay hẳn danh sách cũ của nguồn đó.
- Trang bị, ngọc bội, Thiên Phú, buff đăng ký modifier kèm nguồn riêng, ví dụ `&"equip:weapon_1"`, `&"talent:tln_bo_phap_nhe"`, `&"buff:con_kim_cuong_dan"`. Gỡ thì gỡ theo nguồn.
- Có thay đổi → `StatsComponent` tính lại → phát `stats_changed` → Health, Stamina, Mana cập nhật giá trị tối đa; giá trị hiện tại giữ nguyên, chỉ cắt bớt nếu vượt mức tối đa mới.
- Tám thuộc tính cũng nhận modifier, và chỉ số dẫn xuất tính theo thuộc tính đã cộng. Riêng cấp tính từ điểm gốc (`points()`), vì đồ mặc trên người không làm lên cấp.
- Công thức nằm ở `StatScaling` (hàm static, không cần scene), số ở `BalanceConfig`. Công của người chơi: `player.attack_power()`. Thay đồ: `GameState.equip(uid, ô)`, `unequip(ô)`; `Loadout` nghe `equipment_changed` rồi đăng ký modifier nguồn `equip:<ô>`. Muốn xem trước thì `GameState.equipment_after(uid, ô)` cho bộ đồ sau khi đổi.
- Nhân vật nằm trong `GameState`, `Player` chỉ đọc: `character_changed` tới thì `Player` đặt lại thuộc tính, gọi `talents.apply()`, tô lại màu. Muốn xem trước một bộ thuộc tính khác thì dùng một `StatsComponent` riêng và `copy_from()`.
- Hệ số nhân thêm vào một đòn của người chơi (`damage_mult`, `physical_damage_mult`, `counter_damage_mult`, `poise_damage_mult`, Phú Linh) gom vào một `StrikeBonus`, `Hitbox` và đạn mang theo tới lúc trúng.
- Chỉ số đã nối vào trận: `perfect_window_mult`, `art_mana_cost_mult`, `dodge_stamina_mult`, `linh_thach_drop_mult`, `flask_max` (S8), cùng các mức tối đa, phòng ngự, kháng (S7); `damage_mult`, `physical_damage_mult`, `counter_damage_mult`, `poise_damage_mult`, `damage_taken_mult`, `stamina_regen_mult`, `dodge_distance_mult`, `cast_speed_mult`, `charge_time_mult`, `mana_on_hit_mult`, `flask_heal_mult` (S9). Chỉ còn `item_drop_mult`, đợi rơi đồ (S10).
- Danh sách tên chỉ số dùng được cho modifier: [du-lieu.md](du-lieu.md), mục 6.

## 12. Physics layer

Project Settings → Layer Names → 3D Physics:

| Layer | Tên | Gắn cho | Mask (va chạm hoặc phát hiện) |
|---|---|---|---|
| 1 | world | GridMap, vật cản tĩnh | — |
| 2 | player | CharacterBody3D của người chơi | world, enemy |
| 3 | enemy | CharacterBody3D của quái | world, player, enemy |
| 4 | player_hitbox | Area3D đòn đánh và đạn của người chơi | enemy_hurtbox |
| 5 | enemy_hitbox | Area3D đòn đánh và đạn của quái | player_hurtbox |
| 6 | player_hurtbox | Area3D nhận đòn của người chơi | — |
| 7 | enemy_hurtbox | Area3D nhận đòn của quái | — |
| 8 | interactable | Linh Đài, rương, NPC, cửa | — (vùng tương tác của người chơi có mask 8) |

- Hitbox: `monitoring = true`. Hurtbox: `monitorable = true`, `monitoring = false`.
- Đạn dò layer world bằng tia (mục 8), chạm thì cắm lại hoặc vỡ; `Hitbox` của nó không cần mask world. Đường nhìn của quái và của `Targeting`, tia dò vách của đòn cận chiến, tia tìm mặt đất của `GroundSound` cũng chỉ dò layer world.
- Vùng phát hiện người chơi (cửa vào đấu trường, Tàn Niệm) là `Area3D` có mask player, không thuộc layer nào.
- Người chơi và quái đặt `platform_floor_layers = 1`: chỉ coi layer world là sàn. Không thì đứng lên đầu nhau và bị kéo đi theo như trên bệ di động.
- Cho hai thân đi xuyên nhau trong chốc lát thì dùng `add_collision_exception_with()`, đừng tắt layer: tắt layer player thì vùng phát hiện người chơi tưởng họ đã ra ngoài. Bật va chạm lại khi hai thân còn lồng vào nhau thì chúng văng ra, nên `Player.pass_through_enemies()` (Nhất Thiểm) chờ người chơi trườn ra hết, theo lối ngắn nhất không vướng vách, rồi mới trả va chạm.
- Cộng thêm một vận tốc ngoài vào `move_and_slide()` (bị hút, bị xô) rồi trừ lại sau đó thì chỉ trừ phần vách không chặn (`Player._unblocked()`), không thì người chơi chạy tại chỗ vào vách.
- Dời một `CharacterBody3D` đi xa (hồi sinh) thì trong bộ vật lý nó còn ở chỗ cũ thêm một nhịp: `Area3D` vừa đặt ở chỗ cũ vẫn báo chạm. `TanNiem` vì vậy đo lại khoảng cách trước khi cho nhặt.
- Thêm layer mới thì sửa bảng này trước.

## 13. Input Map

Project Settings → Input Map. Tên hành động theo [thuat-ngu.md](thuat-ngu.md); phím mặc định theo bảng điều khiển của tài liệu thiết kế.

| Hành động | Bàn phím – chuột | Tay cầm Xbox | Trong Godot | Ghi chú |
|---|---|---|---|---|
| `move_left` | A | Cần trái ← | Joypad Axis 0 − | Deadzone 0,2 |
| `move_right` | D | Cần trái → | Joypad Axis 0 + | Deadzone 0,2 |
| `move_up` | W | Cần trái ↑ | Joypad Axis 1 − | Deadzone 0,2 |
| `move_down` | S | Cần trái ↓ | Joypad Axis 1 + | Deadzone 0,2 |
| `attack` | Chuột trái | X | Joypad Button 2 | Giữ quá 0,35 giây là tụ lực |
| `dodge` | Space | A | Joypad Button 0 | |
| `art` | Chuột phải | Y | Joypad Button 3 | Bí Kỹ: bấm ra chiêu 1, giữ quá 0,25 giây ra chiêu 2 (S12B) |
| `cast` | Q | B | Joypad Button 1 | Giữ quá 0,25 giây mở vòng chọn |
| `flask` | R | LB | Joypad Button 9 | |
| `interact` | E | RB | Joypad Button 10 | |
| `lock_on` | Chuột giữa | R3 | Joypad Button 8 | Tùy chọn |
| `swap_weapon` | 1, 2 | D-pad ←, → | Joypad Button 13, 14 | Đổi được phím (S9) |
| `ui_tab_prev`, `ui_tab_next` | Q; E | LB; RB | Joypad Button 9; 10 | Đổi tab trong Túi Càn Khôn (S9), không đổi được phím |
| `pause` | Esc | Start / Menu | Joypad Button 6 | |
| `heavy_attack` | F | RT | Joypad Axis 5 + | Chỉ dùng khi bật trợ năng "đòn nặng ở nút riêng" |
| `art_2` | C | LT | Joypad Axis 4 + | Chỉ dùng khi bật trợ năng "chiêu 2 ở nút riêng" (S12B) |
| `ui_accept`, `ui_cancel` | Enter, Space; Esc | A; B | Joypad Button 0; 1 | Xác nhận, quay lại trong menu. Hành động có sẵn của Godot nhưng mặc định không có nút tay cầm, nên dự án khai lại (S6) |
| `aim_left`, `aim_right`, `aim_up`, `aim_down` | — (dùng vị trí con trỏ chuột) | Cần phải | Joypad Axis 2, 3 | Đổi mục tiêu khi khóa (S4), chọn ô vòng chọn (S9); deadzone 0,5 |

- Không có hành động nào bắt bấm nhiều nút cùng lúc (yêu cầu trợ năng của tài liệu thiết kế).
- Gợi ý nút trên màn hình đọc từ Input Map, nên đổi phím thì gợi ý đổi theo.
- Bảng trên là phím mặc định. `Settings` đọc phím người chơi đã đổi trong `user://settings.cfg` rồi sửa Input Map lúc mở game. Hành động đổi được nằm trong `Settings.ACTIONS`; thêm hành động mới thì thêm vào đó và vào `InputPrompt.ACTION_NAMES`.
- Xét một phím vừa nhấn trong `_unhandled_input()` thì gọi `Settings.pressed(event, action)`, đừng gọi `event.is_action_pressed(action)`: hành động có thể gán vào cò hoặc cần tay cầm, mà bóp cò thì sự kiện tới liên tục và lần nào Godot cũng báo là nhấn. `Input.is_action_just_pressed_by_event()` không thay được: sự kiện tới trong nhịp vật lý thì nó báo "vừa nhấn" muộn một nhịp, và giao diện phóng to thì sự kiện chuột là bản sao nên nó không nhận ra. Chỗ nào phải chặn sự kiện ngay trong `_input()` (như `StoryPlayer`) thì gọi `Settings.read_device(event)` trước, vì autoload nhận sự kiện sau mọi cảnh.
- Lăn chuột để đổi mục tiêu khi khóa: `Targeting` đọc thẳng `InputEventMouseButton`, không qua Input Map.
- Phím debug (F1–F12) và console (phím `` ` ``) chỉ có trong bản debug, riêng F8 báo lỗi có trong mọi bản: [kiem-thu.md](kiem-thu.md), mục 4.

## 14. Lưu game

- `SaveManager` chuyển `GameState` và `QuestManager` thành JSON và ngược lại (`to_dict()`, `from_dict()` của từng cái); file `user://save_<ô>.json`, có `save_version`.
- Đọc file qua `SaveReader` (`data/classes/save_reader.gd`), không gọi `.get()` thẳng trên từ điển: nó ép kiểu và bù mặc định.
- **Thêm một biến cần lưu:** thêm vào `to_dict()` và `from_dict()` của `GameState`, thêm vào bảng ở đặc tả mục 2, rồi thêm vào `test_save`.
- Tự lưu dựa vào signal của `EventBus` (`linh_dai_rested`, `area_entered`, `player_died`, `tan_niem_recovered`, `boss_defeated`, `quest_completed`). `SaveManager.slot` là `NO_SLOT` (chơi thử, mở thẳng một cảnh) thì không ghi gì.
- Tải xong thì `SceneManager.resume()` mở khu có Linh Đài nghỉ gần nhất và nghỉ ở đó.
- Scene không tự lưu: rương, lối tắt, Tinh Phách đọc cờ trong `GameState` khi vào khu.
- Chi tiết cấu trúc file, cách chuyển đổi phiên bản, ghi an toàn: [dac-ta/luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md).

## 15. UI

- Một Theme chung `ui/theme/main_theme.tres` với font pixel đủ dấu tiếng Việt, đặt ở Project Settings → GUI → Theme → Custom nên mọi `Control` tự dùng. Chữ thân là cỡ mặc định; tiêu đề đặt `theme_type_variation` là `TitleLabel` hoặc `HeadingLabel` thay vì tự đổi cỡ, vì font pixel chỉ nét ở bội số của 12 ([phong-cach-art.md](phong-cach-art.md), mục 7).
- **Khung giấy cuộn** (S7-07): menu gắn `ui/theme/scroll_theme.tres` vào node `Panel` của nó; mọi nút, thanh trượt, ô nhập, chữ, chú thích bên trong tự theo. Chữ phụ đặt `theme_type_variation` là `NoteLabel`, chữ cần để ý là `StrongLabel`; đừng đặt màu tay, vì màu hợp nền tối thì chìm trên giấy. HUD, màn hình chính, bảng gợi ý phím giữ `main_theme`. Xem mọi thành phần ở `levels/test/test_ui.tscn`.
- Chú thích khi rê chuột: đặt `tooltip_text`. Tay cầm không rê được, nên thông tin cần thiết phải hiện sẵn ở chỗ khác.
- **Dùng được bằng tay cầm:** mỗi màn hình đặt focus ban đầu (`grab_focus()`) và nối focus giữa các nút; không có nút nào chỉ bấm được bằng chuột.
- Biểu tượng gợi ý nút đổi theo thiết bị người chơi vừa dùng (bàn phím hay tay cầm): `Settings.with_pad` cho biết thiết bị, `EventBus.input_device_changed` báo khi đổi, `InputPrompt.name_of(action)` cho tên phím theo Input Map.
- Menu mở khi game vẫn chạy (Linh Đài) thì người chơi ở trạng thái `Rest`; menu gọi `player.end_rest()` khi đóng. Menu dừng game (tạm dừng, console) thì đặt `process_mode` là Always.
- Menu mới kế thừa `GameMenu` (`ui/menus/game_menu.gd`): lo mở, đóng, đặt focus đầu tiên, nút quay lại, trả focus về chỗ cũ khi menu con đóng, và âm của nút. Menu con là node con của menu gọi nó, mở bằng `open_child()`.
- Giao diện vẽ cho cửa sổ 1920×1080. `Settings` đặt `content_scale_factor` theo cửa sổ: từ 1080p trở lên thì phóng theo nấc 0,5 để font pixel còn nét, nhỏ hơn thì thu vừa khít.
- **Hỏi lại trước khi làm việc không lùi được** (S12): `ConfirmMenu` (`ui/menus/confirm_menu.tscn`), gọi `ask(tiêu đề, các câu hỏi, chữ trên nút)`, nghe `confirmed`. Mỗi câu hỏi là một lần bấm, con trỏ luôn đặt sẵn ở "Thôi".
- Chữ hiển thị đi qua `tr()` ngay từ đầu, để sau này thêm tiếng Anh không phải sửa từng màn.
- **Màn dạng danh sách** (S10): Lò Rèn, Đan Phòng, cửa hàng, hồ lô, Vạn Thú Lục kế thừa `ListMenu` (`ui/menus/list_menu.gd`): danh sách bên trái, món đang xem ở giữa, việc làm với nó ở bên phải. Chọn một dòng thì con trỏ sang cột phải và danh sách khóa lại, nút quay lại lùi từng bước. Nhật ký nhiệm vụ (S11) cũng vậy. Màn mới chỉ viết các hàm `_list_entries()`, `_paint_row()`, `_show_entry()`, `_act()`, `_why_nothing()`.
- **Trạm** (`objects/station/`): tương tác thì `Station` gọi `player.open_station()`, người chơi phát `station_opened(station)`; node `CraftingMenus` trong level nghe, mở đúng màn và dừng game. Trạm không biết màn nào, nên level nào cũng đặt được. Màn hồ lô là menu con của menu Linh Đài, Vạn Thú Lục là menu con của menu tạm dừng.
- **Món đồ trên màn hình** (`ui/inventory/`): `ItemSlot` là ô vuông có hình, số lượng, dấu đang mặc; `ItemRow` là một dòng trong danh sách; `ItemDetails` là phần xem kỹ. Chữ của món đồ (loại, phẩm, yêu cầu, bậc ăn theo) lấy từ `ItemText`, của chỉ số từ `StatText`; màn mới dùng lại chứ không tự viết.
- **Khung thoại** (S11, `ui/dialogue/dialogue_box.tscn`): nghe `player.talk_started`, chạy file thoại bằng `DialogueManager.get_next_dialogue_line()`, hết lời thì gọi `player.end_talk()`. Không dùng khung mẫu của addon. Game không dừng; HUD ẩn phần góc và để dành thông báo tới khi nói xong.
- **Bản đồ nhỏ và dấu chỉ đường** (S12A): `QuestGuide` trong HUD, mỗi 0,25 giây dò nhóm `map_marks` tìm đích của mục tiêu đang theo dõi, hỏi navmesh lấy đường đi; `Minimap` và `GoalMarker` chỉ vẽ lại kết quả đó. Nền bản đồ là `MapImage.of(level)`, vẽ một lần khi vào khu. Không có signal hay autoload mới. Dấu của khu vừa bỏ còn sót một nhịp, nên hỏi `MapMark.is_here()` trước khi dùng. Đích ở khu khác thì chỉ tới biển sang khu đó (mục 3, S13).
- **Thanh tích hiệu ứng trạng thái** (S13): `StatusGauges` tự vẽ từ `StatusEffectComponent`, đặt ở ba chỗ: `EnemyBars`, `BossBar`, góc trái HUD. Nơi đặt gọi `setup(statuses)`, `null` là thôi.
- So sánh chỉ số: tăng màu xanh kèm ↑, giảm màu đỏ kèm ↓, không chỉ dựa vào màu.

## 16. Ngân sách hiệu năng

| Hạng mục | Mức đề xuất |
|---|---|
| Mức Chuẩn, GTX 1650, 1080p | 60 FPS (16,6 ms) |
| Mức Thấp, GPU tích hợp, 1080p | Trung bình từ 45 FPS, 1% khung chậm nhất từ 30 FPS ([quyet-dinh.md](quyet-dinh.md), QĐ-024) |
| Quái hoạt động cùng lúc | Tối đa 12 trong một khu; quái cách người chơi trên 30 m thì tắt AI. Quái đang chạy AI nằm trong nhóm `active_enemies`, bảng F10 đếm nhóm này |
| Dựng hình 3D | Ảnh cao 540 px rồi phóng lên (QĐ-019), số pixel phải tô bằng khoảng 1/4 so với 1080p |
| Đèn đổ bóng | 1 `DirectionalLight3D`, bóng Orthogonal. Đèn lồng chỉ đổ bóng ở mức Chuẩn, `omni_shadow_mode` Dual Paraboloid: mỗi đèn vẽ lại cảnh 2 lần thay vì 6. Camera orthographic để `far` 45 m: Godot trải bản đồ bóng hết tầm `far` |
| Shader đọc ảnh màn hình | Tránh ở mức Thấp: chỉ cần một vật liệu có `hint_screen_texture` là Godot chép cả ảnh thêm một lượt, tốn khoảng 2,5 ms trên GPU tích hợp |
| Hạt hiệu ứng | `GPUParticles3D` dùng lại, không tạo node mới cho mỗi đòn |

Cách đo: [kiem-thu.md](kiem-thu.md), mục 10. Kết quả ghi vào nhật ký sprint ([nhat-ky/](nhat-ky/)).

**Hai mức đồ họa** (S2-04) là hai Resource `GraphicsPreset` trong `data/graphics/`. Thêm hay đổi mức thì sửa ở đó, không viết số vào code.

| | Thấp (`thap.tres`) | Chuẩn (`chuan.tres`) |
|---|---|---|
| Bản đồ bóng mặt trời | 2048, mép cứng | 4096, mép mềm nhẹ |
| Bóng của đèn lồng | Không | Có |
| Sương thể tích trên mặt nước | Không, chỉ còn sương thường | Có |
| Quầng sáng (glow) | Không | Có |
| Tilt-shift | Không | Có |
| Mặt nước | `water_plain.gdshader`: màu theo độ sâu, bọt, vệt gợn | `water.gdshader`: thêm bóng in của cảnh |
| Hạt trang trí | 50% | 100% |

- `LevelLook` (`levels/level_look.gd`) áp mức đồ họa vào khu: mỗi level một node, trỏ tới `WorldEnvironment`, `CameraRig` và vật liệu nước của khu. Đèn và hạt cần đổi theo mức thì cho vào nhóm `lamp_lights`, `ambient_particles`.
- `LevelLook` cũng đặt `cloud_shadow`, tham số shader toàn cục cho độ đậm của bóng mây (Project Settings → Globals → Shader Globals). Trong nhà để 0.
- Mức đang dùng đọc từ `Settings` (`video/preset`), đổi trong Cài đặt là áp ngay. Máy chỉ có GPU tích hợp mặc định `thap`, máy khác `chuan`. F11 đổi tạm khi thử, không ghi vào cài đặt.
- Khi có `main.tscn`, `CameraRig` nằm ngoài level nên không gán sẵn trong Inspector được: scene gốc gán `camera_rig` cho `LevelLook` lúc gắn level, và gán `level_look` của level mới cho `DebugKeys`.

## 17. Những điều không làm

- Dùng `get_node("../../…")` đường dẫn dài — dùng `@export` hoặc `%TenDuyNhat`.
- Gán `Engine.time_scale` ở ngoài `TimeScale`.
- Viết số cân bằng trong code.
- Giữ tham chiếu node của level trong autoload.
- Đặt `class_name` trùng tên autoload.
- Sửa Resource dùng chung khi đang chạy — trừ vật liệu nước: `LevelLook` đổi shader của nó theo mức đồ họa (mục 16).
- Đo khoảng thời gian gameplay bằng đồng hồ thực (`Time.get_ticks_msec()`) — trừ trong `TimeScale`.
