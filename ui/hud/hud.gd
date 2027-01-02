class_name Hud
extends CanvasLayer
## HUD: Khí Huyết, Linh Lực, Thể Lực ở góc trái trên, dưới đó là kiểu né, cảnh báo thiếu yêu cầu, hiệu ứng đang
## có, thanh tích hiệu ứng trạng thái; hồ lô và món đang chọn ở góc trái dưới; vũ khí, Bí Kỹ ở góc phải dưới;
## bản đồ nhỏ và Linh Thạch ở góc phải trên; chữ nhắc tương tác; viền tối khi trúng đòn
## (docs/dac-ta/chien-dau.md, mục 7, 9, 10 và 12; docs/dac-ta/trang-bi-va-che-tao.md, mục 3, 4 và 6); dòng báo
## lên cấp, đột phá, Vạn Thú Lục, nhiệm vụ, Đạo Tâm, danh vọng, không lưu được; biểu tượng vừa lưu game ở góc
## phải dưới. Đồ vừa nhặt là PickupList, nhiệm vụ đang theo dõi là QuestTracker, bản đồ nhỏ là Minimap, dấu chỉ
## đường là GoalMarker, thanh của boss là BossBar, số FPS là FpsLabel.

## Thiếu Thể Lực, Linh Lực thì thanh nháy trong BLINK_TIME giây, cứ BLINK_STEP giây đổi một lần.
const BLINK_TIME := 0.5
const BLINK_STEP := 0.1
## Viền tối tan hết sau chừng này giây.
const VIGNETTE_TIME := 0.5
## Số Linh Thạch chạy tới số mới trong chừng này giây; chữ "+N" đứng yên rồi tan trong chừng này giây.
const STONE_COUNT_TIME := 0.5
const STONE_GAIN_HOLD := 1.2
const STONE_GAIN_FADE := 0.6
## Dòng báo lên cấp, đột phá, nhiệm vụ đứng yên rồi tan trong chừng này giây.
const NOTICE_HOLD := 2.4
const NOTICE_FADE := 0.6
## Câu báo việc vừa bấm không làm được.
const REFUSAL_HOLD := 1.2
const REFUSAL_FADE := 0.4
## Vừa lưu game: biểu tượng đứng yên rồi tan trong chừng này giây.
const SAVE_ICON_HOLD := 0.8
const SAVE_ICON_FADE := 0.4
const QUEST_STARTED_SOUND := preload("res://audio/sfx/ui_nhiem_vu_moi.wav")
const QUEST_COMPLETED_SOUND := preload("res://audio/sfx/ui_nhiem_vu_xong.wav")

@export var player: Player

var _stamina_blink_left := 0.0
var _mana_blink_left := 0.0
var _vignette_left := 0.0
# Linh Thạch: tổng thật, số đang hiện (chạy dần tới tổng), và số ghi trong chữ "+N"
var _stones := 0
var _stones_shown := 0.0
var _stones_gained := 0
var _stone_tween: Tween
# Dòng báo đang chờ hiện: loại → chữ. Lên cấp hai lần liền thì chỉ báo cấp cuối
var _notices: Dictionary[StringName, String] = {}
var _notice_tween: Tween
var _refusal_tween: Tween
var _save_tween: Tween
var _dao_tam := 0
# Món đang chọn cho nút Pháp; null là ô trống
var _item: ItemData

@onready var _status: Control = %Status
@onready var _health_bar: ProgressBar = %HealthBar
@onready var _health_label: Label = %HealthLabel
@onready var _mana_bar: ProgressBar = %ManaBar
@onready var _mana_blink: ColorRect = %ManaBlink
@onready var _stamina_bar: ProgressBar = %StaminaBar
@onready var _stamina_blink: ColorRect = %StaminaBlink
@onready var _flask_slot: ActionSlot = %FlaskSlot
@onready var _item_slot: ActionSlot = %ItemSlot
@onready var _weapon_slot: ActionSlot = %WeaponSlot
@onready var _art_slot: ActionSlot = %ArtSlot
@onready var _art_2_slot: ActionSlot = %Art2Slot
@onready var _load_icon: TextureRect = %LoadIcon
@onready var _warning: Label = %Warning
@onready var _buffs: BuffRow = %Buffs
@onready var _gauges: StatusGauges = %Gauges
@onready var _refusal: Label = %Refusal
@onready var _pickups: PickupList = %Pickups
@onready var _radial_menu: RadialMenu = %RadialMenu
@onready var _guide: QuestGuide = %QuestGuide
@onready var _minimap: Minimap = %Minimap
@onready var _goal_marker: GoalMarker = %GoalMarker
@onready var _prompt: Label = %Prompt
@onready var _stone_count: Label = %StoneCount
@onready var _stone_gain: Label = %StoneGain
@onready var _vignette: TextureRect = %Vignette
@onready var _save_icon: TextureRect = %SaveIcon
@onready var _refused_sound: AudioStreamPlayer = %RefusedSound
@onready var _empty_sound: AudioStreamPlayer = %EmptySound
@onready var _stone_sound: AudioStreamPlayer = %StoneSound
@onready var _notice: Label = %Notice
@onready var _level_up_sound: AudioStreamPlayer = %LevelUpSound
@onready var _realm_sound: AudioStreamPlayer = %RealmSound


func _ready() -> void:
	if player == null:
		push_error("%s: chưa gán player" % get_path())
		return
	# Các component của Player chỉ có sau khi nó sẵn sàng
	if not player.is_node_ready():
		await player.ready
	player.health.changed.connect(_on_health_changed)
	player.health.damaged.connect(_on_damaged)
	player.stamina.changed.connect(_on_stamina_changed)
	player.stamina.refused.connect(_warn_stamina)
	player.stamina.depleted.connect(_warn_stamina)
	player.mana.changed.connect(_on_mana_changed)
	player.mana.refused.connect(_warn_mana)
	player.flask_refused.connect(_warn_flask)
	player.refused.connect(_on_refused)
	player.loadout.changed.connect(_show_loadout)
	player.interactor.target_changed.connect(_on_target_changed)
	player.rest_started.connect(_on_rest_started)
	player.rest_ended.connect(_on_rest_ended)
	player.talk_started.connect(_on_talk_started)
	player.talk_ended.connect(_on_talk_ended)
	EventBus.flask_changed.connect(_on_flask_changed)
	EventBus.linh_thach_changed.connect(_on_linh_thach_changed)
	EventBus.level_up.connect(_on_level_up)
	EventBus.realm_advanced.connect(_on_realm_advanced)
	EventBus.bestiary_advanced.connect(_on_bestiary_advanced)
	EventBus.input_device_changed.connect(func(_with_pad: bool) -> void: _name_keys())
	EventBus.settings_changed.connect(_on_settings_changed)
	EventBus.radial_changed.connect(_show_selected_item)
	EventBus.item_collected.connect(func(_id: StringName, _count: int) -> void: _show_selected_item())
	EventBus.item_removed.connect(func(_id: StringName, _count: int) -> void: _show_selected_item())
	EventBus.dao_tam_changed.connect(_on_dao_tam_changed)
	EventBus.quest_started.connect(_on_quest_started)
	EventBus.quest_completed.connect(_on_quest_completed)
	EventBus.reputation_changed.connect(_on_reputation_changed)
	EventBus.linh_dai_discovered.connect(_on_linh_dai_discovered)
	EventBus.book_read.connect(_on_book_read)
	EventBus.game_saved.connect(_on_game_saved)
	EventBus.save_failed.connect(func(_slot: int) -> void: _add_notice(&"save", tr("Không lưu được game")))
	player.stats.stats_changed.connect(_show_loadout)
	_name_keys()
	_buffs.setup(player.effects)
	_gauges.setup(player.statuses)
	_radial_menu.setup(player)
	_guide.player = player
	_minimap.player = player
	_minimap.guide = _guide
	_goal_marker.player = player
	_goal_marker.guide = _guide
	_show_loadout()
	_on_health_changed(player.health.current, player.health.max_health)
	_on_stamina_changed(player.stamina.current, player.stamina.max_stamina)
	_on_mana_changed(player.mana.current, player.mana.max_mana)
	_on_flask_changed(GameState.flask_charges, GameState.flask_max)
	_dao_tam = GameState.dao_tam
	_stones = GameState.linh_thach
	_show_stones(_stones)
	if SaveManager.message != "":
		_add_notice(&"save", SaveManager.message)
		SaveManager.message = ""


func _process(delta: float) -> void:
	_stamina_blink_left = _run_blink(_stamina_blink, _stamina_blink_left, delta)
	_mana_blink_left = _run_blink(_mana_blink, _mana_blink_left, delta)
	if _item is ToolData:
		var left := player.skills.cooldown_left(_item.id)
		_item_slot.show_cooldown(left / (_item as ToolData).cooldown, left)
	if _vignette_left > 0.0:
		_vignette_left = maxf(_vignette_left - delta, 0.0)
		_vignette.modulate.a = _vignette_left / VIGNETTE_TIME


func _on_settings_changed(section: String, key: String) -> void:
	if section == Settings.INPUT or key in ["button_prompts", "art_2_button"]:
		_name_keys()


## Viết lại tên phím: người chơi vừa đổi phím, hoặc vừa chuyển giữa tay cầm và bàn phím.
func _name_keys() -> void:
	for slot: ActionSlot in [_flask_slot, _item_slot, _weapon_slot, _art_slot]:
		slot.show_key()
	if ArtSelector.has_own_button():
		_art_2_slot.show_key()
	else:
		_art_2_slot.show_key(tr("Giữ"))
	_on_target_changed(player.interactor.target)


func _run_blink(rect: ColorRect, left: float, delta: float) -> float:
	if left <= 0.0:
		return 0.0
	rect.visible = left > delta and int((left - delta) / BLINK_STEP) % 2 == 0
	return left - delta


func _on_health_changed(current: float, maximum: float) -> void:
	_health_bar.max_value = maximum
	_health_bar.value = current
	# Làm tròn lên, để còn sống thì không bao giờ hiện số 0
	_health_label.text = "%d / %d" % [ceili(current), ceili(maximum)]


func _on_stamina_changed(current: float, maximum: float) -> void:
	_stamina_bar.max_value = maximum
	_stamina_bar.value = current


func _on_mana_changed(current: float, maximum: float) -> void:
	_mana_bar.max_value = maximum
	_mana_bar.value = current
	_mark_usable()


## Đồ, vũ khí đang cầm hoặc chỉ số vừa đổi. Thiên Phú làm Bí Kỹ rẻ đi, nên số trong ô cũng đổi theo.
func _show_loadout() -> void:
	var loadout := player.loadout
	_load_icon.texture = ItemText.LOAD_ICONS[loadout.load_kind()]
	_weapon_slot.show_icon(ItemText.BARE_HANDS_ICON if loadout.is_bare_handed() else loadout.weapon.icon)
	var lacking := ItemText.missing(loadout.weapon.requirements, player.stats)
	_weapon_slot.set_warning(lacking != "")
	var warnings: PackedStringArray = []
	if lacking != "":
		warnings.append("! " + lacking)
	if loadout.is_overloaded():
		warnings.append("! " + tr("Quá tải: không né, không chạy được"))
	_warning.text = "\n".join(warnings)
	_warning.visible = not warnings.is_empty()
	_art_slot.show_icon(player.art.icon if player.art != null else null)
	_art_slot.show_number("%d" % player.art_cost() if player.art != null else "")
	_art_2_slot.visible = loadout.art_2 != null
	if loadout.art_2 != null:
		_art_2_slot.show_icon(loadout.art_2.icon)
		_art_2_slot.show_number("%d" % player.art_cost(loadout.art_2))
	_show_selected_item()


## Món đang chọn trong vòng chọn: phép ghi Linh Lực phải tốn, đồ tiêu hao ghi số còn lại, pháp bảo thì
## _process() vẽ hồi chiêu.
func _show_selected_item() -> void:
	_item = GameState.selected_item()
	_item_slot.show_cooldown(0.0, 0.0)
	_item_slot.show_icon(_item.icon if _item != null else null)
	if _item is SkillData:
		_item_slot.show_number("%d" % (_item as SkillData).mana_cost)
	else:
		_item_slot.show_number(RadialRing.amount_text(_item) if _item != null else "")
	_mark_usable()


## Đủ Linh Lực, đủ điều kiện, còn đồ thì ô sáng; không thì xỉn.
func _mark_usable() -> void:
	var current := player.mana.current
	_art_slot.set_usable(player.art != null and current >= player.art_cost())
	_art_2_slot.set_usable(current >= player.art_cost(player.loadout.art_2))
	if _item is SkillData:
		var spell := _item as SkillData
		_item_slot.set_usable(
				current >= spell.mana_cost and player.loadout.spell_refusal(spell) == "")
	else:
		_item_slot.set_usable(_item != null and GameState.has_item(_item.id))


## Trước khi nhặt được hồ lô ở Mở đầu thì không có gì để hiện.
func _on_flask_changed(charges: int, _maximum: int) -> void:
	_flask_slot.visible = GameState.has_flask
	_flask_slot.show_number(str(charges))
	_flask_slot.set_usable(charges > 0)


func _on_linh_thach_changed(total: int) -> void:
	# Nhận nhiều lần sát nhau thì cộng vào một chữ "+N"; mất khi chết, khi tiêu thì không hiện
	var gained := total - _stones
	var still_showing := _stone_tween != null and _stone_tween.is_running()
	_stones_gained = maxi(gained, 0) + (_stones_gained if still_showing and gained > 0 else 0)
	_stones = total
	_stone_gain.text = "+%d" % _stones_gained if _stones_gained > 0 else ""
	_stone_gain.modulate.a = 1.0
	# Bán đồ thì cửa hàng đã kêu, mà game đang dừng nên tiếng này tới lúc đóng màn mới phát
	if gained > 0 and not get_tree().paused:
		_stone_sound.play()
	if _stone_tween != null:
		_stone_tween.kill()
	_stone_tween = create_tween()
	_stone_tween.tween_method(_show_stones, _stones_shown, float(total), STONE_COUNT_TIME)
	_stone_tween.tween_interval(STONE_GAIN_HOLD)
	_stone_tween.tween_property(_stone_gain, ^"modulate:a", 0.0, STONE_GAIN_FADE)


func _show_stones(amount: float) -> void:
	_stones_shown = amount
	_stone_count.text = str(roundi(amount))


func _on_damaged(_info: DamageInfo) -> void:
	_vignette_left = VIGNETTE_TIME


func _on_target_changed(target: Interactable) -> void:
	_prompt.visible = target != null
	if target != null:
		_prompt.text = "%s · %s" % [InputPrompt.name_of(&"interact"), tr(target.prompt)]


## Nghỉ ở Linh Đài: menu che màn hình, chỉ để lại số Linh Thạch.
func _on_rest_started(_place_name: String) -> void:
	_status.hide()


func _on_rest_ended() -> void:
	_status.show()
	_resume_notices()


## Khung thoại chiếm nửa dưới màn hình. Đồ được cho và các dòng báo trong lúc đó đợi nói xong mới hiện.
func _on_talk_started(_npc: Npc) -> void:
	_status.hide()
	_pickups.wait(true)


func _on_talk_ended() -> void:
	_status.show()
	_pickups.wait(false)
	_resume_notices()


func _on_quest_started(id: StringName) -> void:
	AudioManager.play_ui(QUEST_STARTED_SOUND)
	_add_notice(StringName("quest:" + id), tr("Nhiệm vụ mới: %s") % tr(QuestManager.quest(id).title))


func _on_quest_completed(id: StringName) -> void:
	AudioManager.play_ui(QUEST_COMPLETED_SOUND)
	_add_notice(StringName("quest:" + id), tr("Hoàn thành: %s") % tr(QuestManager.quest(id).title))


func _on_dao_tam_changed(value: int) -> void:
	_show_selected_item()
	if value != _dao_tam:
		_add_notice(&"dao_tam", tr("Đạo Tâm %s") % ("+%d" if value > _dao_tam else "−%d") % absi(value - _dao_tam))
	_dao_tam = value


func _on_reputation_changed(faction_id: StringName, _rank: int) -> void:
	_add_notice(StringName("reputation:" + faction_id), tr("%s: %s") % [
			tr((Database.get_data(faction_id) as FactionData).name), GameState.reputation_name(faction_id)])


func _on_linh_dai_discovered(id: StringName) -> void:
	_add_notice(&"linh_dai", tr("Đã thắp %s") % tr(GameState.discovered_linh_dai[id]["name"]))


func _on_book_read(id: StringName) -> void:
	var learned := GameState.lesson_of(Database.get_data(id) as BookData)
	_add_notice(StringName("book:" + id), tr("Đã học %s") % tr(learned.name))


func _on_game_saved(_slot: int) -> void:
	_save_icon.modulate.a = 1.0
	if _save_tween != null:
		_save_tween.kill()
	_save_tween = create_tween()
	_save_tween.tween_interval(SAVE_ICON_HOLD)
	_save_tween.tween_property(_save_icon, ^"modulate:a", 0.0, SAVE_ICON_FADE)


func _on_level_up(new_level: int) -> void:
	_level_up_sound.play()
	_add_notice(&"level", tr("Cấp %d") % new_level)


func _on_realm_advanced(realm_id: StringName) -> void:
	_realm_sound.play()
	_add_notice(&"realm", tr("Đột phá: %s") % tr((Database.get_data(realm_id) as RealmData).name))


## Vạn Thú Lục mở thêm một mốc.
func _on_bestiary_advanced(enemy_id: StringName, _rank: int) -> void:
	_add_notice(StringName("bestiary:" + enemy_id), tr("Vạn Thú Lục: %s") % tr((Database.get_data(enemy_id) as EnemyData).name))


func _add_notice(kind: StringName, text: String) -> void:
	_notices[kind] = text
	_resume_notices()


## Báo dòng kế, trừ khi còn dòng đang hiện: dòng đó tan xong thì tự gọi dòng kế.
func _resume_notices() -> void:
	if _notice_tween == null or not _notice_tween.is_running():
		_show_next_notice()


## Đang nghỉ ở Linh Đài hay đang nói chuyện thì đợi xong mới hiện.
func _show_next_notice() -> void:
	if _notices.is_empty() or not _status.visible:
		return
	var kind: StringName = _notices.keys()[0]
	_notice.text = _notices[kind]
	_notices.erase(kind)
	_notice.modulate.a = 1.0
	_notice_tween = create_tween()
	_notice_tween.tween_interval(NOTICE_HOLD)
	_notice_tween.tween_property(_notice, ^"modulate:a", 0.0, NOTICE_FADE)
	_notice_tween.tween_callback(_show_next_notice)


func _warn_stamina() -> void:
	_stamina_blink_left = BLINK_TIME
	_play_refused(_refused_sound)


func _warn_mana() -> void:
	_mana_blink_left = BLINK_TIME
	_play_refused(_refused_sound)


func _on_refused(text: String) -> void:
	_refusal.text = text
	_refusal.modulate.a = 1.0
	if _refusal_tween != null:
		_refusal_tween.kill()
	_refusal_tween = create_tween()
	_refusal_tween.tween_interval(REFUSAL_HOLD)
	_refusal_tween.tween_property(_refusal, ^"modulate:a", 0.0, REFUSAL_FADE)
	_play_refused(_refused_sound)


func _warn_flask() -> void:
	_flask_slot.blink()
	_play_refused(_empty_sound)


## Bấm liên tục thì không chồng tiếng.
func _play_refused(sound: AudioStreamPlayer) -> void:
	if not sound.playing:
		sound.play()
