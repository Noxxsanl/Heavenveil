extends SceneTree
## Tổng hợp SFX tạm bằng công thức (docs/am-thanh.md, mục 10 và 13): tự làm nên không vướng giấy
## phép. Ba lệnh theo thứ tự, từ thư mục gốc dự án (<godot> là bản console, docs/SETUP.md, mục 3):
##     <godot> --headless --path . --script tools/audio/build_sfx.gd -- wav
##     <godot> --headless --path . --import
##     <godot> --headless --path . --script tools/audio/build_sfx.gd -- gom
## Chỉ muốn dựng lại âm của S14 thì thay wav bằng wav-s14.
## Bước wav dựng lại vẫn ra đúng file cũ, vì hạt ngẫu nhiên cố định. Bước gom gom các biến thể
## thành AudioStreamRandomizer và dựng bố cục bus; file nào đã đủ thì giữ nguyên, muốn dựng lại thì
## xóa file đó trước. Đã thay một âm bằng bản thu thật thì xóa dòng của nó trong _write_all() trước
## khi chạy lại.

const SoundKit := preload("res://tools/audio/sound_kit.gd")

const FOLDER := "res://audio/sfx/"
const BUS_LAYOUT_PATH := "res://default_bus_layout.tres"
## Số biến thể của mỗi âm có nhiều file.
const VARIANTS: Dictionary[String, int] = {
	"sfx_kiem_vung": 3, "sfx_kiem_vung_nang": 2, "sfx_ne": 2, "sfx_buoc_chan_bun": 4,
	"sfx_nguoi_choi_trung": 3, "sfx_hit_thit": 3, "sfx_hit_kim_loai": 3, "sfx_hit_go": 3,
	"sfx_hit_da": 2, "sfx_hit_nuoc": 2,
	"sfx_dich_phat_hien": 2, "sfx_dich_vung": 2, "sfx_ten_ban": 2, "sfx_dich_chet": 2,
	"sfx_buoc_chan_co": 4, "sfx_buoc_chan_go": 4, "sfx_buoc_chan_da": 4, "sfx_buoc_chan_nuoc": 4,
	"sfx_ha_ba_gam": 2, "sfx_ha_ba_dap": 2, "sfx_ren": 2,
	"sfx_dai_dao_vung": 3, "sfx_con_vung": 3,
	"sfx_lau_lang_gam_gu": 2, "sfx_lau_lang_chet": 2, "sfx_doc_thiem_keu": 2, "sfx_doc_thiem_nhay": 3,
	"sfx_thuy_mang_khe": 2, "sfx_thuy_quy_ren": 2, "sfx_thuy_quy_cao": 2,
}

var _failed := false


func _initialize() -> void:
	match "".join(OS.get_cmdline_user_args()):
		"wav":
			_write_all()
			_write_beasts()
		"wav-s14":
			_write_beasts()
		"gom":
			_build_randomizers()
			_build_bus_layout()
		_:
			push_error("Thiếu tên bước: wav hoặc gom")
			_failed = true
	quit(1 if _failed else 0)


func _write_all() -> void:
	for i: int in 3:
		_save(_light_swing(i), "sfx_kiem_vung", i, 0.5)
		_save(_player_hit(i), "sfx_nguoi_choi_trung", i, 0.8, 1.4)
		_save(_flesh_hit(i), "sfx_hit_thit", i, 0.85, 1.6)
		_save(_metal_hit(i), "sfx_hit_kim_loai", i, 0.8, 1.2)
		_save(_wood_hit(i), "sfx_hit_go", i, 0.85, 1.5)
	for i: int in 2:
		_save(_heavy_swing(i), "sfx_kiem_vung_nang", i, 0.65)
		_save(_dodge(i), "sfx_ne", i, 0.45)
		_save(_stone_hit(i), "sfx_hit_da", i, 0.85, 1.4)
		_save(_water_hit(i), "sfx_hit_nuoc", i, 0.8, 1.2)
	for i: int in 4:
		_save(_mud_step(i), "sfx_buoc_chan_bun", i, 0.3)
	_report(_charge_hum().save(FOLDER + "sfx_tu_luc.wav", 0.35, 0.0, 0.0), "sfx_tu_luc")
	_report(_charge_full().save(FOLDER + "sfx_tu_luc_day.wav", 0.5), "sfx_tu_luc_day")
	_report(_out_of_stamina().save(FOLDER + "sfx_het_the_luc.wav", 0.5), "sfx_het_the_luc")
	# S4
	for i: int in 2:
		_save(_enemy_shout(i), "sfx_dich_phat_hien", i, 0.6, 1.2)
		_save(_enemy_swing(i), "sfx_dich_vung", i, 0.6)
		_save(_bow_shot(i), "sfx_ten_ban", i, 0.6)
		_save(_enemy_fall(i), "sfx_dich_chet", i, 0.75, 1.2)
	_report(_perfect_dodge().save(FOLDER + "sfx_ne_chuan.wav", 0.62, 0.0, 0.2), "sfx_ne_chuan")
	_report(_counter_hit().save(FOLDER + "sfx_phan_kich.wav", 0.85, 1.2), "sfx_phan_kich")
	_report(_red_warning().save(FOLDER + "sfx_bao_do.wav", 0.75, 1.3, 0.05), "sfx_bao_do")
	_report(_poise_break().save(FOLDER + "sfx_pha_the.wav", 0.85, 1.0, 0.3), "sfx_pha_the")
	_report(_execution().save(FOLDER + "sfx_doat_menh.wav", 0.9, 1.3, 0.1), "sfx_doat_menh")
	_report(_arrow_stuck().save(FOLDER + "sfx_ten_cam.wav", 0.6), "sfx_ten_cam")
	_report(_kick().save(FOLDER + "sfx_cu_da.wav", 0.55), "sfx_cu_da")
	# S5
	for i: int in 4:
		_save(_grass_step(i), "sfx_buoc_chan_co", i, 0.26)
		_save(_wood_step(i), "sfx_buoc_chan_go", i, 0.34)
		_save(_stone_step(i), "sfx_buoc_chan_da", i, 0.28)
		_save(_water_step(i), "sfx_buoc_chan_nuoc", i, 0.34)
	for i: int in 2:
		_save(_ha_ba_roar(i), "sfx_ha_ba_gam", i, 0.9, 1.8)
		_save(_ha_ba_slam(i), "sfx_ha_ba_dap", i, 0.85, 1.4)
	_report(_ha_ba_jet().save(FOLDER + "sfx_ha_ba_phun.wav", 0.6, 0.0, 0.15), "sfx_ha_ba_phun")
	_report(_ha_ba_wave().save(FOLDER + "sfx_ha_ba_song.wav", 0.75, 1.0, 0.3), "sfx_ha_ba_song")
	_report(_ha_ba_whirl().save(FOLDER + "sfx_ha_ba_xoay.wav", 0.6, 0.0, 0.0), "sfx_ha_ba_xoay")
	_report(_ha_ba_death().save(FOLDER + "sfx_ha_ba_chet.wav", 0.9, 1.6, 0.4), "sfx_ha_ba_chet")
	_report(_fog_gate().save(FOLDER + "sfx_cua_suong.wav", 0.6, 0.0, 0.2), "sfx_cua_suong")
	_report(_flask_drink().save(FOLDER + "sfx_ho_lo_uong.wav", 0.6), "sfx_ho_lo_uong")
	_report(_flask_empty().save(FOLDER + "sfx_ho_lo_can.wav", 0.5), "sfx_ho_lo_can")
	_report(_shrine().save(FOLDER + "sfx_linh_dai.wav", 0.6, 0.0, 0.3), "sfx_linh_dai")
	_report(_memory_back().save(FOLDER + "sfx_tan_niem_nhat.wav", 0.55, 0.0, 0.2), "sfx_tan_niem_nhat")
	_report(_spirit_stone().save(FOLDER + "sfx_linh_thach.wav", 0.35), "sfx_linh_thach")
	_report(_swift_flash().save(FOLDER + "sfx_nhat_thiem.wav", 0.7, 0.8, 0.05), "sfx_nhat_thiem")
	_report(_fire_cast().save(FOLDER + "sfx_hoa_phu_ban.wav", 0.6, 0.8, 0.05), "sfx_hoa_phu_ban")
	_report(_fire_burst().save(FOLDER + "sfx_hoa_phu_no.wav", 0.85, 1.4, 0.1), "sfx_hoa_phu_no")
	# S8
	_report(_star_lit().save(FOLDER + "sfx_thap_sao.wav", 0.55, 0.0, 0.2), "sfx_thap_sao")
	_report(_breakthrough().save(FOLDER + "sfx_dot_pha.wav", 0.8, 0.8, 0.3), "sfx_dot_pha")
	# S9
	_report(_chant().save(FOLDER + "sfx_niem_chu.wav", 0.5, 0.0, 0.2), "sfx_niem_chu")
	_report(_thunder().save(FOLDER + "sfx_set.wav", 0.85, 1.5, 0.1), "sfx_set")
	_report(_weapon_swap().save(FOLDER + "sfx_doi_vu_khi.wav", 0.5), "sfx_doi_vu_khi")
	_report(_use_item().save(FOLDER + "sfx_dung_mon.wav", 0.45), "sfx_dung_mon")
	_report(_equip_click().save(FOLDER + "ui_trang_bi.wav", 0.4), "ui_trang_bi")
	_report(_menu_tap(880.0, 0.05).save(FOLDER + "ui_vong_chon.wav", 0.24), "ui_vong_chon")
	# S10
	for i: int in 2:
		_save(_forge_blow(i), "sfx_ren", i, 0.6, 1.1)
	_report(_enhanced().save(FOLDER + "sfx_cuong_hoa.wav", 0.55, 0.0, 0.2), "sfx_cuong_hoa")
	_report(_brew().save(FOLDER + "sfx_luyen_dan.wav", 0.5, 0.0, 0.2), "sfx_luyen_dan")
	_report(_pick_up().save(FOLDER + "sfx_nhat_do.wav", 0.4), "sfx_nhat_do")
	_report(_gather().save(FOLDER + "sfx_thu_thap.wav", 0.5), "sfx_thu_thap")
	_report(_coins().save(FOLDER + "ui_mua_ban.wav", 0.4), "ui_mua_ban")
	# S11
	_report(_quest_notes(false).save(FOLDER + "ui_nhiem_vu_moi.wav", 0.42, 0.0, 0.1), "ui_nhiem_vu_moi")
	_report(_quest_notes(true).save(FOLDER + "ui_nhiem_vu_xong.wav", 0.5, 0.0, 0.2), "ui_nhiem_vu_xong")
	_report(_menu_tap(659.0, 0.02).save(FOLDER + "ui_chu_thoai.wav", 0.12), "ui_chu_thoai")
	_report(_travel().save(FOLDER + "sfx_truyen_tong.wav", 0.6, 0.0, 0.3), "sfx_truyen_tong")
	_report(_chest().save(FOLDER + "sfx_mo_ruong.wav", 0.6), "sfx_mo_ruong")
	_report(_gate().save(FOLDER + "sfx_mo_cua.wav", 0.65), "sfx_mo_cua")
	_report(_flag_up().save(FOLDER + "sfx_keo_co.wav", 0.6), "sfx_keo_co")
	# S12B
	_report(_read_book().save(FOLDER + "ui_doc_sach.wav", 0.42, 0.0, 0.15), "ui_doc_sach")
	_report(_parry().save(FOLDER + "sfx_do_don.wav", 0.8, 1.0, 0.1), "sfx_do_don")
	_report(_sword_qi().save(FOLDER + "sfx_kiem_khi.wav", 0.5, 0.0, 0.05), "sfx_kiem_khi")
	_report(_ground_split().save(FOLDER + "sfx_dat_nut.wav", 0.85, 1.4, 0.15), "sfx_dat_nut")
	_report(_flying_sword().save(FOLDER + "sfx_ngu_kiem.wav", 0.5, 0.0, 0.1), "sfx_ngu_kiem")
	_report(_burrow().save(FOLDER + "sfx_don_tho.wav", 0.6, 0.8, 0.1), "sfx_don_tho")
	# S13: hiệu ứng trạng thái phát tác
	_report(_armor_crack().save(FOLDER + "sfx_pha_giap.wav", 0.7, 1.0, 0.1), "sfx_pha_giap")
	_report(_venom().save(FOLDER + "sfx_trung_doc.wav", 0.55, 0.0, 0.1), "sfx_trung_doc")
	_report(_freeze().save(FOLDER + "sfx_han_bang.wav", 0.55, 0.0, 0.2), "sfx_han_bang")
	_report(_ignite().save(FOLDER + "sfx_thieu_dot.wav", 0.65, 0.9, 0.15), "sfx_thieu_dot")
	_report(_quake().save(FOLDER + "sfx_chan_dong.wav", 0.85, 1.4, 0.15), "sfx_chan_dong")
	_report(_bleed().save(FOLDER + "sfx_chay_mau.wav", 0.75, 1.3, 0.05), "sfx_chay_mau")
	# S6: giao diện
	_report(_menu_tap(1175.0, 0.03).save(FOLDER + "ui_di_chuyen.wav", 0.16), "ui_di_chuyen")
	_report(_menu_notes([587.0, 880.0], 0.05).save(FOLDER + "ui_chon.wav", 0.34), "ui_chon")
	_report(_menu_notes([587.0, 440.0], 0.05).save(FOLDER + "ui_tro_lai.wav", 0.3), "ui_tro_lai")
	_report(_menu_refused().save(FOLDER + "ui_khong_duoc.wav", 0.34), "ui_khong_duoc")
	_report(_menu_page(true).save(FOLDER + "ui_mo_menu.wav", 0.34), "ui_mo_menu")
	_report(_menu_page(false).save(FOLDER + "ui_dong_menu.wav", 0.3), "ui_dong_menu")


## S14: tiếng vung của đại đao, côn; tiếng kêu và đòn của bốn loài mới.
func _write_beasts() -> void:
	for i: int in 3:
		_save(_glaive_swing(i), "sfx_dai_dao_vung", i, 0.72, 0.9)
		_save(_staff_swing(i), "sfx_con_vung", i, 0.55)
		_save(_toad_hop(i), "sfx_doc_thiem_nhay", i, 0.4)
	for i: int in 2:
		_save(_wolf_growl(i), "sfx_lau_lang_gam_gu", i, 0.65, 1.2)
		_save(_wolf_death(i), "sfx_lau_lang_chet", i, 0.6)
		_save(_toad_croak(i), "sfx_doc_thiem_keu", i, 0.65, 0.8)
		_save(_serpent_hiss(i), "sfx_thuy_mang_khe", i, 0.5)
		_save(_ghoul_moan(i), "sfx_thuy_quy_ren", i, 0.5)
		_save(_ghoul_claw(i), "sfx_thuy_quy_cao", i, 0.55)
	_report(_wolf_bite().save(FOLDER + "sfx_lau_lang_can.wav", 0.6), "sfx_lau_lang_can")
	_report(_wolf_leap().save(FOLDER + "sfx_lau_lang_vo.wav", 0.6, 0.8), "sfx_lau_lang_vo")
	_report(_toad_swell().save(FOLDER + "sfx_doc_thiem_phong.wav", 0.45), "sfx_doc_thiem_phong")
	_report(_toad_spit().save(FOLDER + "sfx_doc_thiem_phun.wav", 0.65, 0.8), "sfx_doc_thiem_phun")
	_report(_toad_tongue().save(FOLDER + "sfx_doc_thiem_luoi.wav", 0.6), "sfx_doc_thiem_luoi")
	_report(_toad_burst().save(FOLDER + "sfx_doc_thiem_no.wav", 0.85, 1.3, 0.15), "sfx_doc_thiem_no")
	_report(_toad_death().save(FOLDER + "sfx_doc_thiem_chet.wav", 0.6, 0.8), "sfx_doc_thiem_chet")
	_report(_venom_splash().save(FOLDER + "sfx_noc_doc_no.wav", 0.6, 0.6, 0.1), "sfx_noc_doc_no")
	_report(_serpent_strike().save(FOLDER + "sfx_thuy_mang_mo.wav", 0.6), "sfx_thuy_mang_mo")
	_report(_serpent_tail().save(FOLDER + "sfx_thuy_mang_quat.wav", 0.75, 1.0), "sfx_thuy_mang_quat")
	_report(_serpent_spit().save(FOLDER + "sfx_thuy_mang_phun.wav", 0.6, 0.0, 0.1), "sfx_thuy_mang_phun")
	_report(_serpent_death().save(FOLDER + "sfx_thuy_mang_chet.wav", 0.7, 0.8, 0.1), "sfx_thuy_mang_chet")
	_report(_serpent_slide().save(FOLDER + "sfx_thuy_mang_truon.wav", 0.26), "sfx_thuy_mang_truon")
	_report(_ice_splash().save(FOLDER + "sfx_han_thuy_no.wav", 0.6, 0.0, 0.15), "sfx_han_thuy_no")
	_report(_ghoul_dive().save(FOLDER + "sfx_thuy_quy_nhao.wav", 0.65, 0.6), "sfx_thuy_quy_nhao")
	_report(_ghoul_flute().save(FOLDER + "sfx_thuy_quy_sao.wav", 0.55, 0.0, 0.1), "sfx_thuy_quy_sao")
	_report(_ghoul_scream().save(FOLDER + "sfx_thuy_quy_thet.wav", 0.8, 1.2, 0.3), "sfx_thuy_quy_thet")
	_report(_ghoul_death().save(FOLDER + "sfx_thuy_quy_chet.wav", 0.6, 0.0, 0.3), "sfx_thuy_quy_chet")


## Đại đao: bản thép to, gió trầm kéo dài, cuối nhát rung nhẹ một tiếng thép.
func _glaive_swing(i: int) -> SoundKit:
	var kit := SoundKit.new(0.56, 1400 + i)
	var tone: float = [1.0, 0.92, 1.07][i]
	kit.add_whoosh(0.0, 0.52, Vector3(190, 680, 230) * tone, 0.55, 0.42, 1.0)
	kit.add_whoosh(0.05, 0.36, Vector3(520, 1500, 560) * tone, 0.6, 0.45, 0.4)
	kit.add_thump(0.1, 130.0 * tone, 80.0, 0.09, 0.1)
	kit.add_partials(0.17, [Vector3(520.0 * tone, 0.09, 0.5), Vector3(1390.0 * tone, 0.07, 0.3)], 0.04)
	return kit


## Côn: gỗ tròn quay nhanh, hai tiếng vù rỗng liền nhau vì cả hai đầu gậy cùng quét qua.
func _staff_swing(i: int) -> SoundKit:
	var kit := SoundKit.new(0.32, 1410 + i)
	var tone: float = [1.0, 1.1, 0.93][i]
	kit.add_whoosh(0.0, 0.13, Vector3(620, 1250, 700) * tone, 0.22, 0.5, 0.8)
	kit.add_whoosh(0.15, 0.16, Vector3(760, 1650, 720) * tone, 0.2, 0.4, 1.0)
	return kit


## Lau Lang gầm gừ: giọng khàn, rung nhanh, rồi sủa một tiếng.
func _wolf_growl(i: int) -> SoundKit:
	var kit := SoundKit.new(0.62, 1420 + i)
	var tone: float = [1.0, 1.14][i]
	kit.add_roar(0.0, 0.4, Vector3(92, 120, 104) * tone, 0.55)
	kit.add_grunt(0.3, 0.26, Vector2(330, 190) * tone, 0.5)
	kit.add_whoosh(0.28, 0.2, Vector3(700, 1900, 900), 0.8, 0.2, 0.3)
	return kit


## Cắn: hơi thở rít qua răng rồi hai hàm đập vào nhau.
func _wolf_bite() -> SoundKit:
	var kit := SoundKit.new(0.26, 1425)
	kit.add_whoosh(0.0, 0.12, Vector3(500, 1700, 1200), 0.8, 0.6, 0.6)
	for snap: int in 2:
		kit.add_burst(0.085 + snap * 0.018, 0.005, 2300.0 - snap * 500.0, 0.7, 1.0)
	kit.add_partials(0.09, [Vector3(820, 0.014, 1.0), Vector3(1540, 0.01, 0.6)], 0.5)
	return kit


## Vồ: gằn một tiếng lúc bật lên, gió theo thân bay qua.
func _wolf_leap() -> SoundKit:
	var kit := SoundKit.new(0.5, 1426)
	kit.add_grunt(0.0, 0.3, Vector2(260, 150), 0.5)
	kit.add_roar(0.0, 0.3, Vector3(110, 150, 120), 0.3)
	kit.add_whoosh(0.02, 0.4, Vector3(300, 1200, 420), 0.7, 0.4, 0.8)
	return kit


## Ăng ẳng rồi đổ xuống bụi lau.
func _wolf_death(i: int) -> SoundKit:
	var kit := SoundKit.new(0.75, 1427 + i)
	var tone: float = [1.0, 0.9][i]
	kit.add_grunt(0.0, 0.2, Vector2(620, 420) * tone, 0.4)
	kit.add_grunt(0.15, 0.26, Vector2(480, 250) * tone, 0.35)
	kit.add_thump(0.36, 130.0, 48.0, 0.07, 0.9)
	kit.add_whoosh(0.34, 0.34, Vector3(1800, 3200, 1400), 0.9, 0.2, 0.45)
	return kit


## Cóc kêu: hai tiếng "ộp" trầm, rỗng như gõ chum.
func _toad_croak(i: int) -> SoundKit:
	var kit := SoundKit.new(0.56, 1430 + i)
	var tone: float = [1.0, 0.88][i]
	for beat: int in 2:
		var start := beat * 0.24
		kit.add_roar(start, 0.2, Vector3(70, 96, 64) * tone, 0.7)
		kit.add_partials(start, [Vector3(182.0 * tone, 0.05, 1.0), Vector3(365.0 * tone, 0.03, 0.5)], 0.55)
	return kit


func _toad_hop(i: int) -> SoundKit:
	var kit := SoundKit.new(0.24, 1434 + i)
	var tone: float = [1.0, 1.1, 0.9][i]
	kit.add_thump(0.0, 130.0 * tone, 52.0, 0.045, 1.0)
	kit.add_burst(0.0, 0.022, 480.0 * tone, 1.0, 0.8)
	kit.add_whoosh(0.03, 0.14, Vector3(700, 380, 260) * tone, 0.5, 0.2, 0.4)
	return kit


## Họng phồng lên: tiếng da căng, cao dần.
func _toad_swell() -> SoundKit:
	var kit := SoundKit.new(0.62, 1437)
	kit.add_whoosh(0.0, 0.6, Vector3(180, 420, 760), 0.35, 0.8, 0.9)
	for creak: int in 7:
		kit.add_partials(creak * 0.078, [Vector3(150.0 + creak * 26.0, 0.022, 1.0)], 0.4)
	return kit


## Nhổ: bật hơi, kèm nước nhớt.
func _toad_spit() -> SoundKit:
	var kit := SoundKit.new(0.36, 1438)
	kit.add_thump(0.0, 260.0, 90.0, 0.035, 1.0)
	kit.add_burst(0.0, 0.03, 900.0, 0.8, 0.9)
	kit.add_whoosh(0.02, 0.3, Vector3(1500, 800, 420), 0.5, 0.12, 0.7)
	for drop: int in 4:
		kit.add_partials(0.05 + drop * 0.03, [Vector3(420.0 + drop * 130.0, 0.012, 0.4)], 0.5)
	return kit


## Lưỡi phóng ra kêu như roi ướt, cuối đường quất một tiếng đét.
func _toad_tongue() -> SoundKit:
	var kit := SoundKit.new(0.34, 1439)
	kit.add_whoosh(0.0, 0.14, Vector3(500, 2600, 3400), 0.3, 0.8, 0.9)
	kit.add_burst(0.1, 0.009, 2800.0, 0.8, 1.0)
	kit.add_burst(0.1, 0.03, 700.0, 0.8, 0.7)
	kit.add_whoosh(0.15, 0.18, Vector3(900, 600, 380), 0.4, 0.2, 0.35)
	return kit


## Nổ Độc: bục một tiếng trầm rồi khí độc xì ra.
func _toad_burst() -> SoundKit:
	var kit := SoundKit.new(1.0, 1440)
	kit.add_thump(0.0, 150.0, 36.0, 0.16, 1.2)
	kit.add_burst(0.0, 0.06, 520.0, 1.0, 1.0)
	kit.add_whoosh(0.03, 0.9, Vector3(2400, 1500, 700), 0.9, 0.12, 0.7)
	for drop: int in 9:
		kit.add_partials(0.1 + drop * 0.06, [Vector3(300.0 + ((drop * 5) % 7) * 110.0, 0.02, 0.4)], 0.5)
	return kit


func _toad_death() -> SoundKit:
	var kit := SoundKit.new(0.8, 1441)
	kit.add_roar(0.0, 0.5, Vector3(98, 74, 42), 0.8)
	kit.add_whoosh(0.1, 0.5, Vector3(900, 600, 240), 0.5, 0.2, 0.5)
	kit.add_thump(0.38, 110.0, 42.0, 0.08, 1.0)
	return kit


func _venom_splash() -> SoundKit:
	var kit := SoundKit.new(0.6, 1442)
	kit.add_burst(0.0, 0.03, 1100.0, 0.9, 1.0)
	kit.add_thump(0.0, 180.0, 70.0, 0.04, 0.6)
	# Nọc sôi lèo xèo trên đất
	kit.add_whoosh(0.03, 0.55, Vector3(5200, 4200, 2800), 0.7, 0.15, 0.4)
	return kit


## Thủy Mãng khè: hơi rít dài, đuôi rung lách cách.
func _serpent_hiss(i: int) -> SoundKit:
	var kit := SoundKit.new(0.8, 1450 + i)
	var tone: float = [1.0, 0.9][i]
	kit.add_whoosh(0.0, 0.78, Vector3(3200, 5600, 3000) * tone, 0.6, 0.3, 1.0)
	kit.add_whoosh(0.0, 0.5, Vector3(900, 1500, 800) * tone, 0.5, 0.3, 0.35)
	for tick: int in 9:
		kit.add_burst(0.12 + tick * 0.042, 0.004, 3600.0, 0.6, 0.3)
	return kit


func _serpent_strike() -> SoundKit:
	var kit := SoundKit.new(0.34, 1452)
	kit.add_whoosh(0.0, 0.2, Vector3(1400, 4600, 2600), 0.5, 0.5, 1.0)
	kit.add_burst(0.13, 0.008, 1900.0, 0.8, 0.9)
	kit.add_thump(0.13, 160.0, 70.0, 0.03, 0.5)
	return kit


## Quất đuôi: khối thịt nặng quét ngang mặt bùn.
func _serpent_tail() -> SoundKit:
	var kit := SoundKit.new(0.66, 1453)
	kit.add_whoosh(0.0, 0.5, Vector3(140, 620, 200), 0.8, 0.4, 1.0)
	kit.add_whoosh(0.05, 0.45, Vector3(900, 1900, 700), 0.9, 0.4, 0.45)
	kit.add_thump(0.16, 105.0, 40.0, 0.12, 0.6)
	return kit


func _serpent_spit() -> SoundKit:
	var kit := SoundKit.new(0.6, 1454)
	kit.add_whoosh(0.0, 0.55, Vector3(2600, 4800, 1800), 0.5, 0.18, 0.8)
	kit.add_burst(0.0, 0.04, 1300.0, 0.8, 0.8)
	kit.add_partials(0.03, [Vector3(1860, 0.12, 0.5), Vector3(2790, 0.09, 0.35)], 0.2)
	return kit


func _serpent_death() -> SoundKit:
	var kit := SoundKit.new(1.0, 1455)
	kit.add_whoosh(0.0, 0.7, Vector3(4200, 2600, 700), 0.6, 0.12, 0.8)
	kit.add_thump(0.3, 120.0, 42.0, 0.11, 1.1)
	kit.add_burst(0.3, 0.05, 420.0, 1.0, 0.9)
	kit.add_thump(0.52, 95.0, 44.0, 0.06, 0.6)
	return kit


## Vảy cạ trên cỏ và bùn.
func _serpent_slide() -> SoundKit:
	var kit := SoundKit.new(0.5, 1456)
	kit.add_whoosh(0.0, 0.48, Vector3(1100, 1700, 900), 0.9, 0.45, 1.0)
	kit.add_whoosh(0.1, 0.3, Vector3(300, 420, 260), 0.7, 0.4, 0.5)
	return kit


func _ice_splash() -> SoundKit:
	var kit := SoundKit.new(0.7, 1457)
	kit.add_whoosh(0.0, 0.4, Vector3(1500, 2900, 1000), 0.9, 0.1, 0.8)
	kit.add_partials(0.0, [Vector3(2350, 0.1, 0.6), Vector3(3170, 0.08, 0.5), Vector3(4480, 0.05, 0.3)], 0.35)
	kit.add_thump(0.0, 150.0, 70.0, 0.04, 0.5)
	return kit


## Thủy quỷ rên: hơi thở ướt, giọng người ở rất xa dưới nước.
func _ghoul_moan(i: int) -> SoundKit:
	var kit := SoundKit.new(1.0, 1460 + i)
	var tone: float = [1.0, 1.12][i]
	kit.add_tone(0.0, 233.0 * tone, 0.9, [1.0, 0.5, 0.3, 0.12] as Array[float], 0.03, 0.45)
	kit.add_tone(0.06, 247.0 * tone, 0.8, [1.0, 0.4, 0.2] as Array[float], 0.045, 0.35)
	kit.add_whoosh(0.0, 0.9, Vector3(480, 820, 360), 0.4, 0.4, 0.6)
	kit.add_room(0.7, 0.5)
	return kit


## Năm móng tay xé gió, rít hơn tiếng đao.
func _ghoul_claw(i: int) -> SoundKit:
	var kit := SoundKit.new(0.32, 1462 + i)
	var tone: float = [1.0, 0.91][i]
	for nail: int in 4:
		kit.add_whoosh(nail * 0.016, 0.22, Vector3(1500, 3900, 1900) * tone * (1.0 + nail * 0.12), 0.25, 0.35, 0.5)
	kit.add_whoosh(0.0, 0.28, Vector3(420, 980, 420) * tone, 0.7, 0.35, 0.6)
	return kit


## Nhào tới: nước trào lên rồi cả thân lao theo.
func _ghoul_dive() -> SoundKit:
	var kit := SoundKit.new(0.7, 1464)
	kit.add_whoosh(0.0, 0.5, Vector3(420, 1500, 520), 0.9, 0.3, 1.0)
	kit.add_tone(0.0, 311.0, 0.45, [1.0, 0.6, 0.4, 0.3] as Array[float], 0.02, 0.35)
	for drop: int in 5:
		kit.add_partials(0.22 + drop * 0.06, [Vector3(460.0 + ((drop * 3) % 5) * 150.0, 0.016, 0.4)], 0.5)
	return kit


## Ba nốt sáo lạc điệu, dài đúng khoảng báo đòn của Tiếng Sáo Gọi Hồn.
func _ghoul_flute() -> SoundKit:
	var kit := SoundKit.new(1.15, 1465)
	var notes: Array[float] = [587.0, 698.0, 554.0]
	for i: int in notes.size():
		kit.add_tone(i * 0.33, notes[i], 0.46, [1.0, 0.28, 0.12, 0.05] as Array[float], 0.02, 0.8)
		kit.add_whoosh(i * 0.33, 0.4, Vector3(2200, 3000, 2200), 0.5, 0.3, 0.12)
	kit.add_room(0.8, 0.5)
	return kit


## Tiếng thét đẩy nước ra thành vòng.
func _ghoul_scream() -> SoundKit:
	var kit := SoundKit.new(1.1, 1466)
	kit.add_tone(0.0, 740.0, 0.7, [1.0, 0.8, 0.6, 0.45, 0.3] as Array[float], 0.05, 0.5)
	kit.add_tone(0.0, 783.0, 0.6, [0.8, 0.7, 0.5] as Array[float], 0.07, 0.4)
	kit.add_thump(0.0, 140.0, 40.0, 0.14, 1.0)
	kit.add_whoosh(0.0, 0.8, Vector3(900, 2100, 500), 0.9, 0.12, 0.9)
	kit.add_room(0.8, 0.45)
	return kit


func _ghoul_death() -> SoundKit:
	var kit := SoundKit.new(1.2, 1467)
	kit.add_tone(0.0, 294.0, 0.8, [1.0, 0.4, 0.2] as Array[float], 0.03, 0.5)
	kit.add_whoosh(0.1, 0.9, Vector3(1300, 700, 260), 0.8, 0.25, 0.8)
	for drop: int in 7:
		kit.add_partials(0.3 + drop * 0.09, [Vector3(760.0 - drop * 70.0, 0.02, 0.4)], 0.5)
	kit.add_room(0.7, 0.4)
	return kit


## Gõ nhẹ lên gỗ, cho con trỏ đi qua từng dòng của menu.
func _menu_tap(freq: float, decay: float) -> SoundKit:
	var kit := SoundKit.new(0.12, 700)
	kit.add_partials(0.0, [Vector3(freq, decay, 1.0), Vector3(freq * 2.7, decay * 0.4, 0.3)], 1.0)
	kit.add_burst(0.0, 0.004, 2600.0, 1.0, 0.25)
	return kit


## Vài nốt đàn gảy nối nhau: đi lên là đồng ý, đi xuống là quay lại.
func _menu_notes(notes: Array[float], gap: float) -> SoundKit:
	var kit := SoundKit.new(0.42, 710)
	for i: int in notes.size():
		kit.add_pluck(i * gap, notes[i], 0.32, 0.55, 1.0)
	return kit


## Hai tiếng gõ đục: không làm được.
func _menu_refused() -> SoundKit:
	var kit := SoundKit.new(0.24, 720)
	for i: int in 2:
		kit.add_partials(i * 0.08, [Vector3(196, 0.035, 1.0), Vector3(392, 0.02, 0.3)], 1.0)
		kit.add_burst(i * 0.08, 0.006, 420.0, 1.0, 0.5)
	return kit


## Mở, đóng menu: tiếng lật giấy, kèm một nốt đàn.
func _menu_page(opening: bool) -> SoundKit:
	var kit := SoundKit.new(0.5, 730 if opening else 731)
	var sweep := Vector3(1200, 3400, 2200) if opening else Vector3(2600, 1900, 900)
	kit.add_whoosh(0.0, 0.2, sweep, 0.8, 0.35, 0.7)
	kit.add_pluck(0.04, 440.0 if opening else 330.0, 0.4, 0.4, 0.8)
	return kit


func _light_swing(i: int) -> SoundKit:
	var kit := SoundKit.new(0.24, 100 + i)
	var tone: float = [1.0, 1.12, 0.9][i]
	kit.add_whoosh(0.0, 0.24, Vector3(700, 2600, 1100) * tone, 0.55, 0.32, 1.0)
	kit.add_whoosh(0.01, 0.18, Vector3(2600, 5600, 3200) * tone, 0.4, 0.35, 0.3)
	return kit


func _heavy_swing(i: int) -> SoundKit:
	var kit := SoundKit.new(0.4, 120 + i)
	var tone: float = [1.0, 0.9][i]
	kit.add_whoosh(0.0, 0.4, Vector3(260, 1300, 380) * tone, 0.6, 0.28, 1.0)
	kit.add_whoosh(0.02, 0.26, Vector3(1200, 3400, 1500) * tone, 0.5, 0.3, 0.4)
	kit.add_thump(0.05, 120.0 * tone, 60.0, 0.07, 0.18)
	return kit


func _dodge(i: int) -> SoundKit:
	var kit := SoundKit.new(0.4, 140 + i)
	var tone: float = [1.0, 1.1][i]
	kit.add_whoosh(0.0, 0.3, Vector3(380, 1150, 420) * tone, 0.8, 0.3, 1.0)
	# Vạt áo phần phật: mấy tiếng ồn ngắn liền nhau
	for flap: int in 4:
		kit.add_burst(0.03 + flap * 0.042, 0.012, 900.0 * tone + flap * 120.0, 0.9, 0.5)
	kit.add_thump(0.2, 130.0, 70.0, 0.035, 0.3)
	return kit


func _mud_step(i: int) -> SoundKit:
	var kit := SoundKit.new(0.16, 160 + i)
	var tone: float = [1.0, 1.15, 0.88, 1.06][i]
	kit.add_thump(0.0, 170.0 * tone, 75.0, 0.028, 0.9)
	kit.add_burst(0.0, 0.016, 650.0 * tone, 1.0, 0.7)
	# Bùn nhả gót chân
	kit.add_whoosh(0.05, 0.09, Vector3(900, 420, 300) * tone, 0.5, 0.25, 0.35)
	return kit


func _player_hit(i: int) -> SoundKit:
	var kit := SoundKit.new(0.42, 180 + i)
	kit.add_thump(0.0, 190.0, 62.0, 0.07, 1.0)
	kit.add_burst(0.0, 0.02, 1100.0, 1.1, 0.8)
	var pitch: Vector2 = [Vector2(215, 150), Vector2(235, 165), Vector2(200, 135)][i]
	kit.add_grunt(0.035, 0.2, pitch, 0.32)
	return kit


func _flesh_hit(i: int) -> SoundKit:
	var kit := SoundKit.new(0.34, 200 + i)
	var tone: float = [1.0, 0.9, 1.1][i]
	kit.add_burst(0.0, 0.006, 3400.0, 0.9, 0.9)
	kit.add_thump(0.0, 210.0 * tone, 58.0, 0.06, 1.0)
	kit.add_burst(0.004, 0.032, 620.0 * tone, 0.9, 0.9)
	return kit


func _metal_hit(i: int) -> SoundKit:
	var kit := SoundKit.new(0.75, 220 + i)
	var base: float = [1180.0, 1330.0, 1040.0][i]
	# Tỉ lệ lệch nhau không chẵn thì nghe ra kim loại
	kit.add_partials(0.0, [
		Vector3(base, 0.16, 0.8), Vector3(base * 1.506, 0.12, 0.65), Vector3(base * 2.31, 0.09, 0.5),
		Vector3(base * 3.17, 0.06, 0.42), Vector3(base * 4.52, 0.04, 0.35),
		Vector3(base * 0.52, 0.07, 0.4),
	], 0.6)
	kit.add_burst(0.0, 0.006, 5200.0, 0.8, 1.0)
	kit.add_thump(0.0, 180.0, 70.0, 0.045, 0.9)
	return kit


func _wood_hit(i: int) -> SoundKit:
	var kit := SoundKit.new(0.32, 240 + i)
	var base: float = [265.0, 300.0, 238.0][i]
	kit.add_partials(0.0, [
		Vector3(base, 0.05, 1.0), Vector3(base * 2.24, 0.035, 0.7), Vector3(base * 3.9, 0.022, 0.5),
		Vector3(base * 6.1, 0.012, 0.35),
	], 0.8)
	kit.add_thump(0.0, 170.0, 66.0, 0.045, 0.8)
	kit.add_burst(0.0, 0.005, 2600.0, 0.9, 0.9)
	# Rơm sột soạt
	for crackle: int in 5:
		kit.add_burst(0.012 + crackle * 0.017, 0.006, 3600.0 + crackle * 350.0, 0.8, 0.28)
	return kit


func _stone_hit(i: int) -> SoundKit:
	var kit := SoundKit.new(0.3, 260 + i)
	var base: float = [1650.0, 1900.0][i]
	kit.add_partials(0.0, [
		Vector3(base, 0.018, 1.0), Vector3(base * 1.63, 0.013, 0.8), Vector3(base * 2.4, 0.009, 0.6),
	], 0.8)
	kit.add_thump(0.0, 150.0, 60.0, 0.04, 0.9)
	kit.add_burst(0.0, 0.01, 4200.0, 1.0, 0.8)
	for chip: int in 4:
		kit.add_burst(0.045 + chip * 0.03, 0.004, 3000.0 + chip * 500.0, 0.7, 0.3)
	return kit


func _water_hit(i: int) -> SoundKit:
	var kit := SoundKit.new(0.5, 280 + i)
	kit.add_whoosh(0.0, 0.36, Vector3(900, 2100, 800), 0.9, 0.12, 1.0)
	kit.add_thump(0.0, 140.0, 60.0, 0.06, 0.8)
	# Bọt nước: mấy tiếng "tóc" cao thấp khác nhau
	for bubble: int in 5:
		var pitch := 520.0 + ((bubble * 3 + i) % 5) * 170.0
		kit.add_partials(0.06 + bubble * 0.055, [Vector3(pitch, 0.014, 0.5)], 0.6)
	return kit


func _charge_hum() -> SoundKit:
	# Độ dài lặp đúng 1 giây và tần số là số nguyên, nên các dao động tự khớp ở chỗ nối
	var kit := SoundKit.new(1.2, 300)
	for i: int in kit.samples.size():
		var time := float(i) / SoundKit.RATE
		var beat := 0.75 + 0.25 * sin(TAU * 7.0 * time)
		kit.samples[i] = beat * (
				0.6 * sin(TAU * 110.0 * time) + 0.35 * sin(TAU * 166.0 * time)
				+ 0.16 * sin(TAU * 331.0 * time) + 0.08 * sin(TAU * 662.0 * time))
	for layer: int in 6:
		kit.add_whoosh(layer * 0.2, 0.2, Vector3(1500, 2100, 1500), 0.25, 0.5, 0.12)
	kit.make_loop(0.2)
	return kit


func _charge_full() -> SoundKit:
	var kit := SoundKit.new(0.9, 310)
	kit.add_partials(0.0, [
		Vector3(1568, 0.2, 1.0), Vector3(1568 * 2.01, 0.14, 0.5), Vector3(1568 * 2.98, 0.08, 0.3),
		Vector3(784, 0.12, 0.35),
	], 1.0)
	return kit


func _out_of_stamina() -> SoundKit:
	var kit := SoundKit.new(0.34, 320)
	# Hai tiếng trầm đi xuống
	kit.add_partials(0.0, [Vector3(330, 0.045, 1.0), Vector3(660, 0.03, 0.35)], 1.0)
	kit.add_partials(0.11, [Vector3(247, 0.06, 1.0), Vector3(494, 0.035, 0.35)], 1.0)
	kit.add_burst(0.0, 0.008, 500.0, 1.0, 0.4)
	return kit


## Né Chuẩn: tiếng chuông ngân, và một luồng gió chậm lại dần.
func _perfect_dodge() -> SoundKit:
	var kit := SoundKit.new(1.3, 340)
	var base := 987.0
	kit.add_partials(0.0, [
		Vector3(base * 0.5, 0.42, 0.45), Vector3(base, 0.34, 1.0), Vector3(base * 1.19, 0.26, 0.4),
		Vector3(base * 1.56, 0.2, 0.3), Vector3(base * 2.0, 0.18, 0.45), Vector3(base * 2.74, 0.1, 0.25),
		Vector3(base * 4.07, 0.05, 0.2),
	], 0.8)
	kit.add_whoosh(0.0, 0.6, Vector3(3800, 1500, 420), 0.5, 0.12, 0.55)
	return kit


## Phản kích trúng: tiếng thép sáng trên nền một cú đập trầm.
func _counter_hit() -> SoundKit:
	var kit := SoundKit.new(0.7, 350)
	var base := 1480.0
	kit.add_partials(0.0, [
		Vector3(base, 0.13, 0.9), Vector3(base * 1.41, 0.1, 0.6), Vector3(base * 2.09, 0.07, 0.5),
		Vector3(base * 2.96, 0.04, 0.4), Vector3(base * 0.5, 0.09, 0.5),
	], 0.55)
	kit.add_thump(0.0, 230.0, 48.0, 0.1, 1.0)
	kit.add_burst(0.0, 0.01, 4800.0, 0.8, 0.9)
	kit.add_burst(0.006, 0.05, 520.0, 1.0, 0.7)
	return kit


## Báo đòn đỏ: tiếng tù và trầm gằn lên hai nhịp, có họa âm cao để loa laptop vẫn nghe ra.
func _red_warning() -> SoundKit:
	var kit := SoundKit.new(0.62, 360)
	var phase := 0.0
	for i: int in kit.samples.size():
		var time := float(i) / SoundKit.RATE
		phase += TAU * lerpf(104.0, 92.0, time / 0.62) / SoundKit.RATE
		var beat := 0.62 + 0.38 * cos(TAU * time / 0.2)
		var shape := minf(time / 0.012, 1.0) * exp(-time / 0.42) * beat
		var value := 0.0
		for h: int in range(1, 9):
			value += sin(phase * h + h * 0.7) / pow(h, 0.75)
		kit.samples[i] = value * shape
	kit.add_thump(0.0, 150.0, 55.0, 0.09, 1.6)
	return kit


## Phá Thế: tiếng cồng, đập một cái rồi ngân dài.
func _poise_break() -> SoundKit:
	var kit := SoundKit.new(1.9, 370)
	var base := 138.0
	kit.add_partials(0.0, [
		Vector3(base, 0.6, 1.0), Vector3(base * 1.52, 0.5, 0.75), Vector3(base * 2.03, 0.42, 0.8),
		Vector3(base * 2.61, 0.36, 0.6), Vector3(base * 3.37, 0.3, 0.55), Vector3(base * 4.29, 0.24, 0.45),
		Vector3(base * 5.48, 0.18, 0.35), Vector3(base * 7.13, 0.12, 0.3), Vector3(base * 9.4, 0.08, 0.2),
	], 0.6)
	# Mặt cồng rung lên sau cú đập
	kit.add_whoosh(0.0, 0.9, Vector3(900, 1900, 600), 0.45, 0.14, 0.5)
	kit.add_thump(0.0, 200.0, 52.0, 0.12, 1.2)
	kit.add_burst(0.0, 0.012, 2600.0, 1.0, 0.8)
	return kit


## Đoạt Mệnh: thép xuyên qua, dư âm trầm.
func _execution() -> SoundKit:
	var kit := SoundKit.new(1.1, 380)
	kit.add_burst(0.0, 0.007, 4200.0, 0.8, 1.0)
	kit.add_thump(0.0, 260.0, 42.0, 0.16, 1.4)
	kit.add_burst(0.004, 0.06, 480.0, 0.9, 1.0)
	kit.add_partials(0.0, [
		Vector3(1240, 0.18, 0.5), Vector3(1861, 0.13, 0.35), Vector3(2790, 0.08, 0.25), Vector3(620, 0.2, 0.3),
	], 0.5)
	kit.add_whoosh(0.02, 0.8, Vector3(1300, 520, 180), 0.6, 0.1, 0.5)
	return kit


## Địch quát lên khi thấy người chơi: giọng vút cao, có lẫn hơi.
func _enemy_shout(i: int) -> SoundKit:
	var kit := SoundKit.new(0.42, 390 + i)
	var pitch: Vector2 = [Vector2(148, 232), Vector2(176, 262)][i]
	kit.add_grunt(0.0, 0.36, pitch, 0.5)
	kit.add_whoosh(0.0, 0.2, Vector3(700, 1500, 900), 0.8, 0.3, 0.3)
	return kit


## Đao bản to của Thủy tặc: gió trầm và dày hơn kiếm của người chơi.
func _enemy_swing(i: int) -> SoundKit:
	var kit := SoundKit.new(0.34, 400 + i)
	var tone: float = [1.0, 0.88][i]
	kit.add_whoosh(0.0, 0.34, Vector3(300, 1050, 340) * tone, 0.7, 0.34, 1.0)
	kit.add_whoosh(0.03, 0.2, Vector3(900, 2300, 1000) * tone, 0.6, 0.35, 0.3)
	kit.add_grunt(0.0, 0.15, Vector2(165, 128) * tone, 0.12)
	return kit


## Bắn tên: dây cung bật, rồi mũi tên xé gió bay đi.
func _bow_shot(i: int) -> SoundKit:
	var kit := SoundKit.new(0.4, 410 + i)
	var base: float = [196.0, 175.0][i]
	kit.add_partials(0.0, [
		Vector3(base, 0.07, 1.0), Vector3(base * 2.02, 0.05, 0.6), Vector3(base * 3.05, 0.035, 0.45),
		Vector3(base * 5.1, 0.018, 0.3),
	], 0.7)
	kit.add_burst(0.0, 0.006, 3000.0, 0.9, 0.8)
	kit.add_whoosh(0.01, 0.34, Vector3(3400, 2400, 1300), 0.35, 0.16, 0.7)
	return kit


## Tên cắm: tiếng "phập", rồi cán tên còn rung.
func _arrow_stuck() -> SoundKit:
	var kit := SoundKit.new(0.36, 420)
	kit.add_thump(0.0, 260.0, 95.0, 0.03, 1.0)
	kit.add_burst(0.0, 0.008, 1900.0, 0.9, 0.9)
	kit.add_partials(0.004, [Vector3(118, 0.05, 0.5), Vector3(243, 0.035, 0.35)], 0.8)
	return kit


## Cú đá: ống quần quạt gió, trầm và ngắn.
func _kick() -> SoundKit:
	var kit := SoundKit.new(0.26, 430)
	kit.add_whoosh(0.0, 0.24, Vector3(260, 820, 300), 0.85, 0.36, 1.0)
	for flap: int in 3:
		kit.add_burst(0.03 + flap * 0.03, 0.01, 1000.0 + flap * 150.0, 0.9, 0.35)
	kit.add_grunt(0.02, 0.12, Vector2(172, 140), 0.14)
	return kit


## Địch ngã xuống bùn, nước. Animation phát đúng lúc thân chạm đất.
func _enemy_fall(i: int) -> SoundKit:
	var kit := SoundKit.new(0.6, 440 + i)
	var tone: float = [1.0, 0.9][i]
	kit.add_thump(0.0, 150.0 * tone, 46.0, 0.08, 1.2)
	kit.add_burst(0.0, 0.04, 420.0 * tone, 1.0, 0.9)
	kit.add_whoosh(0.0, 0.38, Vector3(1100, 1700, 600) * tone, 0.95, 0.1, 0.6)
	kit.add_thump(0.16, 130.0 * tone, 60.0, 0.04, 0.5)
	for drop: int in 4:
		kit.add_partials(0.12 + drop * 0.07, [Vector3(480.0 + ((drop * 3 + i) % 4) * 190.0, 0.013, 0.3)], 0.6)
	return kit


func _grass_step(i: int) -> SoundKit:
	var kit := SoundKit.new(0.2, 460 + i)
	var tone: float = [1.0, 1.12, 0.9, 1.05][i]
	kit.add_thump(0.0, 140.0 * tone, 70.0, 0.022, 0.45)
	for blade: int in 4:
		kit.add_burst(0.004 + blade * 0.024, 0.012, (3000.0 + blade * 480.0) * tone, 1.2, 0.6)
	kit.add_whoosh(0.03, 0.15, Vector3(2600, 4200, 2400) * tone, 1.1, 0.3, 0.3)
	return kit


func _wood_step(i: int) -> SoundKit:
	var kit := SoundKit.new(0.22, 470 + i)
	var base: float = [176.0, 198.0, 160.0, 187.0][i]
	kit.add_partials(0.0, [
		Vector3(base, 0.045, 1.0), Vector3(base * 2.3, 0.028, 0.6), Vector3(base * 4.1, 0.014, 0.4),
	], 0.8)
	kit.add_burst(0.0, 0.006, 1500.0, 1.0, 0.7)
	return kit


func _stone_step(i: int) -> SoundKit:
	var kit := SoundKit.new(0.14, 480 + i)
	var tone: float = [1.0, 1.1, 0.92, 1.05][i]
	kit.add_thump(0.0, 180.0 * tone, 90.0, 0.02, 0.8)
	kit.add_burst(0.0, 0.006, 2600.0 * tone, 1.1, 1.0)
	kit.add_burst(0.035, 0.008, 3400.0 * tone, 1.1, 0.35)
	return kit


func _water_step(i: int) -> SoundKit:
	var kit := SoundKit.new(0.34, 490 + i)
	var tone: float = [1.0, 1.14, 0.88, 1.06][i]
	kit.add_thump(0.0, 150.0 * tone, 65.0, 0.03, 0.7)
	kit.add_whoosh(0.0, 0.24, Vector3(700, 1700, 900) * tone, 1.0, 0.16, 1.0)
	for drop: int in 3:
		var pitch := 560.0 + ((drop * 2 + i) % 4) * 210.0
		kit.add_partials(0.07 + drop * 0.06, [Vector3(pitch * tone, 0.012, 0.3)], 0.6)
	return kit


## Hà Bá gầm: mở trận và đổi phase.
func _ha_ba_roar(i: int) -> SoundKit:
	var kit := SoundKit.new(1.9, 500 + i)
	var tone: float = [1.0, 0.88][i]
	kit.add_roar(0.0, 1.8, Vector3(66, 104, 52) * tone, 0.5)
	kit.add_roar(0.05, 1.5, Vector3(99, 158, 80) * tone, 0.22)
	kit.add_whoosh(0.0, 1.6, Vector3(420, 1300, 300) * tone, 0.9, 0.3, 0.9)
	return kit


## Vồ, quật đuôi xuống nước: đập nặng, nước tóe lên rồi rơi lại.
func _ha_ba_slam(i: int) -> SoundKit:
	var kit := SoundKit.new(1.0, 510 + i)
	var tone: float = [1.0, 0.88][i]
	kit.add_thump(0.0, 190.0 * tone, 40.0, 0.13, 1.5)
	kit.add_burst(0.0, 0.03, 700.0 * tone, 1.0, 1.0)
	kit.add_whoosh(0.0, 0.7, Vector3(700, 2300, 700) * tone, 1.1, 0.14, 1.1)
	for drop: int in 8:
		var pitch := 420.0 + ((drop * 5 + i * 3) % 8) * 130.0
		kit.add_partials(0.24 + drop * 0.075, [Vector3(pitch, 0.014, 0.35)], 0.6)
	return kit


## Phun nước: tia nước mạnh kéo dài hết 72 khung hình của đòn.
func _ha_ba_jet() -> SoundKit:
	var kit := SoundKit.new(1.4, 520)
	kit.add_whoosh(0.0, 1.38, Vector3(900, 2200, 1200), 0.9, 0.18, 1.0)
	kit.add_whoosh(0.0, 1.3, Vector3(300, 620, 380), 0.8, 0.2, 0.8)
	for i: int in 26:
		kit.add_burst(0.06 + i * 0.045, 0.014, 1500.0 + (i % 5) * 320.0, 1.2, 0.35)
	return kit


## Sóng lan: dâng lên từ trầm, rồi đổ qua.
func _ha_ba_wave() -> SoundKit:
	var kit := SoundKit.new(3.2, 530)
	kit.add_whoosh(0.0, 3.1, Vector3(180, 900, 320), 1.2, 0.35, 1.2)
	kit.add_whoosh(0.2, 2.6, Vector3(900, 2800, 1000), 1.2, 0.4, 0.5)
	kit.add_thump(0.0, 120.0, 38.0, 0.3, 0.9)
	return kit


## Xoáy nước, lặp: hai luồng nước quay lệch nhau nửa vòng.
func _ha_ba_whirl() -> SoundKit:
	var kit := SoundKit.new(2.3, 540)
	kit.add_bed(300.0, 0.9, 1, 0.3, 0.9)
	for turn: int in 6:
		kit.add_whoosh(turn * 0.36, 0.48, Vector3(500, 1500, 520), 0.8, 0.5, 0.8)
	kit.make_loop(0.3)
	return kit


func _ha_ba_death() -> SoundKit:
	var kit := SoundKit.new(3.0, 550)
	kit.add_roar(0.0, 2.1, Vector3(96, 112, 34), 0.5)
	kit.add_whoosh(0.0, 1.8, Vector3(900, 1200, 220), 0.9, 0.12, 0.8)
	kit.add_thump(1.72, 170.0, 36.0, 0.16, 1.7)
	kit.add_whoosh(1.7, 1.1, Vector3(800, 2000, 500), 1.1, 0.12, 1.2)
	for drop: int in 7:
		kit.add_partials(2.0 + drop * 0.11, [Vector3(430.0 + ((drop * 3) % 7) * 120.0, 0.016, 0.35)], 0.6)
	return kit


## Bước qua cửa sương: gió ù qua tai, lạnh dần.
func _fog_gate() -> SoundKit:
	var kit := SoundKit.new(1.5, 560)
	kit.add_whoosh(0.0, 1.4, Vector3(380, 1500, 260), 0.6, 0.35, 1.0)
	kit.add_whoosh(0.1, 1.1, Vector3(2400, 4200, 1800), 0.35, 0.4, 0.35)
	kit.add_partials(0.25, [Vector3(392, 0.24, 0.3), Vector3(587, 0.2, 0.2)], 0.5)
	return kit


## Uống hồ lô: bật nút, ba ngụm. Ngụm đầu trùng lúc bắt đầu hồi máu.
func _flask_drink() -> SoundKit:
	var kit := SoundKit.new(0.85, 570)
	kit.add_thump(0.02, 620.0, 260.0, 0.02, 0.9)
	kit.add_burst(0.02, 0.006, 1800.0, 0.9, 0.5)
	for gulp: int in 3:
		var at := 0.28 + gulp * 0.17
		kit.add_thump(at, 210.0 + gulp * 26.0, 330.0 + gulp * 30.0, 0.035, 0.9)
		kit.add_burst(at + 0.03, 0.012, 900.0 + gulp * 120.0, 0.6, 0.3)
	return kit


## Hồ lô đã cạn: gõ vào vỏ rỗng, một cao một thấp.
func _flask_empty() -> SoundKit:
	var kit := SoundKit.new(0.32, 580)
	kit.add_partials(0.0, [Vector3(512, 0.03, 1.0), Vector3(1190, 0.016, 0.45)], 1.0)
	kit.add_partials(0.12, [Vector3(406, 0.04, 1.0), Vector3(950, 0.02, 0.4)], 0.9)
	kit.add_burst(0.0, 0.004, 1900.0, 0.8, 0.4)
	return kit


## Linh Đài: lửa xanh bùng lên, chuông đồng ngân.
func _shrine() -> SoundKit:
	var kit := SoundKit.new(2.8, 590)
	kit.add_whoosh(0.0, 0.8, Vector3(260, 1100, 420), 0.8, 0.25, 0.8)
	var base := 523.0
	kit.add_partials(0.12, [
		Vector3(base * 0.5, 0.6, 0.4), Vector3(base, 0.55, 0.8), Vector3(base * 1.5, 0.42, 0.5),
		Vector3(base * 2.0, 0.34, 0.35), Vector3(base * 2.76, 0.2, 0.2),
	], 0.6)
	kit.add_partials(0.5, [Vector3(base * 2.25, 0.4, 0.4), Vector3(base * 4.5, 0.14, 0.12)], 0.6)
	return kit


## Nhặt lại Tàn Niệm: bốn tiếng ngân đi lên, có hơi thở ngược lại.
func _memory_back() -> SoundKit:
	var kit := SoundKit.new(1.7, 600)
	kit.add_whoosh(0.0, 0.7, Vector3(500, 2600, 3000), 0.5, 0.75, 0.6)
	var notes: Array[float] = [440.0, 523.3, 659.3, 880.0]
	for i: int in notes.size():
		kit.add_partials(0.12 + i * 0.11, [
			Vector3(notes[i], 0.22, 0.7), Vector3(notes[i] * 2.01, 0.12, 0.25),
		], 0.6)
	return kit


## Thắp sao: hai nốt đàn gảy rồi một tiếng ngân trong, như sao vừa sáng.
func _star_lit() -> SoundKit:
	var kit := SoundKit.new(1.6, 601)
	kit.add_pluck(0.0, 587.0, 0.4, 0.5, 0.8)
	kit.add_pluck(0.09, 880.0, 0.45, 0.5, 0.8)
	kit.add_partials(0.2, [
		Vector3(1174.7, 0.34, 0.6), Vector3(2349.3, 0.2, 0.3), Vector3(3520.0, 0.12, 0.15),
	], 0.6)
	return kit


## Đột phá: khí dồn lên, chuông lớn vỡ ra, năm tiếng ngân đi lên.
func _breakthrough() -> SoundKit:
	var kit := SoundKit.new(3.4, 602)
	kit.add_whoosh(0.0, 0.75, Vector3(180, 900, 2600), 1.0, 0.85, 0.9)
	kit.add_thump(0.7, 170.0, 46.0, 0.2, 1.3)
	var bell := 293.7
	kit.add_partials(0.7, [
		Vector3(bell, 0.75, 0.9), Vector3(bell * 1.5, 0.6, 0.5), Vector3(bell * 2.0, 0.5, 0.45),
		Vector3(bell * 2.76, 0.3, 0.25), Vector3(bell * 5.4, 0.12, 0.12),
	], 0.8)
	var notes: Array[float] = [587.3, 698.5, 880.0, 1174.7, 1396.9]
	for i: int in notes.size():
		kit.add_partials(0.85 + i * 0.1, [
			Vector3(notes[i], 0.3, 0.5), Vector3(notes[i] * 2.01, 0.16, 0.2),
		], 0.6)
	return kit


func _spirit_stone() -> SoundKit:
	var kit := SoundKit.new(0.5, 610)
	kit.add_partials(0.0, [Vector3(1975, 0.05, 0.8), Vector3(3960, 0.03, 0.4)], 0.8)
	kit.add_partials(0.06, [Vector3(2637, 0.07, 0.8), Vector3(5290, 0.03, 0.3)], 0.8)
	return kit


## Niệm chú: hơi thở dâng lên, chuông nhỏ ngân theo.
func _chant() -> SoundKit:
	var kit := SoundKit.new(1.1, 650)
	kit.add_whoosh(0.0, 0.6, Vector3(420, 1500, 900), 0.7, 0.4, 0.8)
	kit.add_partials(0.08, [
		Vector3(659.3, 0.3, 0.7), Vector3(988.0, 0.24, 0.4), Vector3(1976.0, 0.12, 0.2),
	], 0.6)
	return kit


## Sét đánh: tiếng nứt rất gắt, rồi rền xuống.
func _thunder() -> SoundKit:
	var kit := SoundKit.new(1.3, 660)
	kit.add_burst(0.0, 0.03, 3200.0, 0.8, 1.2)
	kit.add_burst(0.04, 0.05, 1500.0, 0.9, 0.8)
	kit.add_thump(0.02, 180.0, 38.0, 0.18, 1.3)
	kit.add_whoosh(0.05, 1.0, Vector3(900, 420, 140), 1.2, 0.05, 0.9)
	return kit


## Đổi vũ khí: tra kiếm vào vỏ rồi rút món khác ra.
func _weapon_swap() -> SoundKit:
	var kit := SoundKit.new(0.45, 670)
	kit.add_whoosh(0.0, 0.14, Vector3(700, 1800, 900), 0.6, 0.6, 0.5)
	kit.add_partials(0.2, [Vector3(1480, 0.06, 0.5), Vector3(2960, 0.04, 0.3)], 0.6)
	kit.add_whoosh(0.2, 0.18, Vector3(1200, 3600, 2200), 0.6, 0.3, 0.6)
	return kit


## Dùng đan, pháp bảo: nuốt hoặc bóp vỡ, một tiếng ngân ngắn.
func _use_item() -> SoundKit:
	var kit := SoundKit.new(0.6, 680)
	kit.add_burst(0.0, 0.02, 900.0, 1.0, 0.6)
	kit.add_partials(0.05, [Vector3(784.0, 0.14, 0.7), Vector3(1568.0, 0.08, 0.3)], 0.6)
	return kit


## Mặc đồ: khóa đai, vải cọ.
func _equip_click() -> SoundKit:
	var kit := SoundKit.new(0.3, 690)
	kit.add_whoosh(0.0, 0.14, Vector3(900, 2200, 1300), 0.8, 0.4, 0.5)
	kit.add_partials(0.07, [Vector3(523.0, 0.05, 1.0), Vector3(1310.0, 0.03, 0.4)], 0.8)
	kit.add_burst(0.07, 0.005, 1800.0, 1.0, 0.4)
	return kit


## Búa nện xuống đe: tiếng thép dày, ngân trầm hơn kiếm chạm giáp.
func _forge_blow(i: int) -> SoundKit:
	var kit := SoundKit.new(0.9, 740 + i)
	var base: float = [742.0, 690.0][i]
	kit.add_partials(0.0, [
		Vector3(base, 0.22, 0.9), Vector3(base * 1.47, 0.17, 0.7), Vector3(base * 2.09, 0.13, 0.5),
		Vector3(base * 3.36, 0.07, 0.4), Vector3(base * 5.4, 0.04, 0.3),
	], 0.6)
	kit.add_burst(0.0, 0.005, 4200.0, 0.8, 0.8)
	kit.add_thump(0.0, 150.0, 58.0, 0.06, 1.1)
	return kit


## Cường hóa, thăng phẩm xong: thép đỏ nhúng nước xèo lên, hai nốt chuông đi lên. Mở đầu bằng một quãng
## lặng để kêu sau tiếng búa.
func _enhanced() -> SoundKit:
	var kit := SoundKit.new(1.5, 750)
	kit.add_whoosh(0.18, 0.6, Vector3(5200, 3800, 1800), 1.2, 0.1, 0.5)
	for note: int in 2:
		var freq: float = [880.0, 1318.5][note]
		kit.add_partials(0.3 + note * 0.14, [
			Vector3(freq, 0.26, 0.8), Vector3(freq * 2.0, 0.16, 0.35), Vector3(freq * 3.01, 0.08, 0.2),
		], 0.6)
	return kit


## Luyện đan: lò sôi lục bục, lửa phụt, nắp đồng kêu một tiếng.
func _brew() -> SoundKit:
	var kit := SoundKit.new(1.5, 760)
	kit.add_whoosh(0.0, 0.8, Vector3(240, 900, 320), 1.1, 0.35, 0.9)
	for bubble: int in 7:
		var at := 0.1 + bubble * 0.085
		kit.add_thump(at, 260.0 + (bubble % 3) * 70.0, 420.0 + (bubble % 4) * 60.0, 0.022, 0.6)
	kit.add_partials(0.78, [
		Vector3(587.3, 0.24, 0.8), Vector3(1244.0, 0.15, 0.4), Vector3(1870.0, 0.08, 0.25),
	], 0.7)
	return kit


## Nhặt đồ rơi: hai nốt gảy nhanh đi lên, nhẹ, vì nghe rất nhiều lần.
func _pick_up() -> SoundKit:
	var kit := SoundKit.new(0.45, 770)
	kit.add_burst(0.0, 0.008, 2400.0, 1.0, 0.25)
	kit.add_pluck(0.0, 784.0, 0.26, 0.6, 0.9)
	kit.add_pluck(0.06, 1174.7, 0.3, 0.6, 0.9)
	return kit


## Hái ở điểm thu thập: gạt lá sột soạt rồi bứt lên.
func _gather() -> SoundKit:
	var kit := SoundKit.new(0.6, 780)
	kit.add_whoosh(0.0, 0.2, Vector3(2200, 4200, 2600), 1.2, 0.4, 0.5)
	for leaf: int in 6:
		kit.add_burst(0.02 + leaf * 0.028, 0.01, 2800.0 + (leaf % 3) * 700.0, 1.1, 0.4)
	kit.add_thump(0.24, 320.0, 120.0, 0.025, 0.9)
	kit.add_burst(0.24, 0.012, 1700.0, 1.0, 0.6)
	return kit


## Mua, bán: vài viên Linh Thạch chạm nhau trên mặt gỗ.
func _coins() -> SoundKit:
	var kit := SoundKit.new(0.5, 790)
	for coin: int in 4:
		var freq: float = [1760.0, 2093.0, 1865.0, 2349.0][coin]
		kit.add_partials([0.0, 0.05, 0.12, 0.17][coin] as float, [
			Vector3(freq, 0.05, 0.8), Vector3(freq * 2.4, 0.03, 0.4),
		], 0.6)
	kit.add_thump(0.0, 220.0, 120.0, 0.02, 0.5)
	return kit


## Nhiệm vụ mới: hai nốt đàn tranh để ngỏ. Xong nhiệm vụ: đi trọn năm nốt rồi chuông ngân.
func _quest_notes(finished: bool) -> SoundKit:
	var kit := SoundKit.new(2.0 if finished else 1.0, 800)
	var notes: Array[float] = [440.0, 659.3]
	if finished:
		notes = [440.0, 523.3, 587.3, 659.3, 880.0]
	for i: int in notes.size():
		kit.add_pluck(i * 0.1, notes[i], 0.6, 0.5, 0.9)
	if finished:
		kit.add_partials(0.5, [
			Vector3(880.0, 0.36, 0.5), Vector3(1760.0, 0.24, 0.3), Vector3(2428.8, 0.14, 0.15),
		], 0.6)
	return kit


## Truyền tống: gió hút vào, sương khép lại, chuông Linh Đài ngân xa dần.
func _travel() -> SoundKit:
	var kit := SoundKit.new(2.2, 810)
	kit.add_whoosh(0.0, 0.7, Vector3(300, 2200, 3400), 0.6, 0.85, 1.0)
	kit.add_whoosh(0.5, 1.1, Vector3(1800, 700, 240), 0.7, 0.15, 0.8)
	kit.add_partials(0.55, [
		Vector3(523.0, 0.4, 0.6), Vector3(784.5, 0.32, 0.4), Vector3(1443.5, 0.18, 0.2),
	], 0.6)
	return kit


## Mở rương: chốt bật, bản lề cọt kẹt, nắp gỗ dừng lại.
func _chest() -> SoundKit:
	var kit := SoundKit.new(1.0, 820)
	kit.add_partials(0.0, [Vector3(1320.0, 0.03, 0.8), Vector3(2870.0, 0.02, 0.4)], 0.7)
	kit.add_burst(0.0, 0.006, 2200.0, 0.9, 0.5)
	for creak: int in 9:
		kit.add_burst(0.12 + creak * 0.045, 0.012, 520.0 + creak * 45.0, 0.25, 0.7)
	kit.add_thump(0.58, 190.0, 85.0, 0.05, 1.2)
	kit.add_burst(0.58, 0.02, 480.0, 0.9, 0.7)
	return kit


## Rút then, đẩy cánh cổng gỗ nặng.
func _gate() -> SoundKit:
	var kit := SoundKit.new(1.7, 830)
	kit.add_whoosh(0.0, 0.3, Vector3(500, 900, 600), 0.9, 0.5, 0.7)
	kit.add_thump(0.3, 240.0, 90.0, 0.05, 1.2)
	kit.add_burst(0.3, 0.025, 620.0, 0.8, 0.9)
	for creak: int in 16:
		kit.add_burst(0.45 + creak * 0.055, 0.016, 260.0 + (creak % 5) * 38.0, 0.2, 0.8)
	kit.add_thump(1.4, 120.0, 55.0, 0.09, 1.3)
	return kit


## Kéo cờ: dây chạy qua ròng rọc, rồi vải bung ra phần phật trong gió.
func _flag_up() -> SoundKit:
	var kit := SoundKit.new(1.9, 840)
	for pull: int in 6:
		kit.add_whoosh(pull * 0.13, 0.12, Vector3(900, 1700, 1100), 0.6, 0.5, 0.6)
		kit.add_burst(pull * 0.13, 0.008, 1500.0, 0.6, 0.4)
	for flap: int in 8:
		kit.add_burst(0.85 + flap * 0.095, 0.026, 620.0 + (flap % 3) * 160.0, 0.9, 1.0 - flap * 0.09)
	return kit


## Nhất Thiểm: vụt qua rất nhanh, thép ngân theo sau.
func _swift_flash() -> SoundKit:
	var kit := SoundKit.new(0.7, 620)
	kit.add_whoosh(0.0, 0.26, Vector3(900, 5200, 1500), 0.45, 0.4, 1.2)
	kit.add_whoosh(0.02, 0.34, Vector3(260, 1100, 300), 0.7, 0.35, 0.8)
	kit.add_partials(0.1, [
		Vector3(2093, 0.14, 0.4), Vector3(3140, 0.1, 0.3), Vector3(4700, 0.06, 0.2),
	], 0.6)
	return kit


## Ném Hỏa Phù: bùa bén lửa rồi bay đi.
func _fire_cast() -> SoundKit:
	var kit := SoundKit.new(0.75, 630)
	kit.add_whoosh(0.0, 0.7, Vector3(300, 1500, 420), 1.1, 0.2, 1.2)
	for crackle: int in 9:
		kit.add_burst(0.03 + crackle * 0.055, 0.004, 2200.0 + (crackle % 4) * 700.0, 0.9, 0.4)
	kit.add_thump(0.0, 160.0, 70.0, 0.05, 0.5)
	return kit


func _fire_burst() -> SoundKit:
	var kit := SoundKit.new(0.95, 640)
	kit.add_thump(0.0, 210.0, 42.0, 0.12, 1.4)
	kit.add_burst(0.0, 0.05, 800.0, 1.1, 1.0)
	kit.add_whoosh(0.0, 0.8, Vector3(1300, 900, 240), 1.1, 0.06, 1.0)
	for crackle: int in 10:
		kit.add_burst(0.08 + crackle * 0.06, 0.005, 1800.0 + (crackle % 5) * 600.0, 0.9, 0.35)
	return kit


## Đọc sách: lật hai trang giấy rồi ngân một nốt đàn.
func _read_book() -> SoundKit:
	var kit := SoundKit.new(1.0, 760)
	for page: int in 2:
		kit.add_whoosh(page * 0.17, 0.16, Vector3(1700, 4200, 2600), 0.9, 0.4, 0.8)
		kit.add_burst(0.13 + page * 0.17, 0.006, 3600.0, 1.0, 0.35)
	kit.add_pluck(0.36, 587.0, 0.6, 0.45, 0.6)
	kit.add_pluck(0.44, 880.0, 0.55, 0.4, 0.5)
	return kit


## Thế đỡ của Nghịch Triều Kiếm bắt được đòn: hai lưỡi thép chạm nhau, ngân cao hơn tiếng chém trúng giáp.
func _parry() -> SoundKit:
	var kit := SoundKit.new(0.9, 761)
	var base := 1760.0
	kit.add_partials(0.0, [
		Vector3(base, 0.24, 1.0), Vector3(base * 1.48, 0.18, 0.7), Vector3(base * 2.17, 0.12, 0.5),
		Vector3(base * 3.3, 0.07, 0.35), Vector3(base * 0.5, 0.14, 0.4),
	], 0.7)
	kit.add_burst(0.0, 0.005, 6000.0, 0.8, 1.0)
	kit.add_thump(0.0, 210.0, 80.0, 0.05, 0.7)
	return kit


## Một luồng kiếm khí: gió mỏng vút đi, có ánh thép.
func _sword_qi() -> SoundKit:
	var kit := SoundKit.new(0.45, 762)
	kit.add_whoosh(0.0, 0.34, Vector3(1800, 5200, 2400), 0.35, 0.22, 1.0)
	kit.add_partials(0.02, [Vector3(2637, 0.09, 0.4), Vector3(3951, 0.06, 0.25)], 0.5)
	return kit


## Liệt Địa Trảm: nện một cú rồi đất nứt chạy ra xa.
func _ground_split() -> SoundKit:
	var kit := SoundKit.new(1.0, 763)
	kit.add_thump(0.0, 190.0, 38.0, 0.16, 1.5)
	kit.add_burst(0.0, 0.05, 420.0, 1.0, 1.0)
	kit.add_whoosh(0.04, 0.75, Vector3(240, 520, 160), 1.0, 0.25, 1.0)
	for chip: int in 11:
		kit.add_burst(0.05 + chip * 0.05, 0.008, 1100.0 + (chip % 4) * 620.0, 1.0, 0.5 - chip * 0.03)
	return kit


## Ngự Kiếm Thuật: kiếm rời vỏ bay lên, cũng dùng lúc từng thanh lao đi.
func _flying_sword() -> SoundKit:
	var kit := SoundKit.new(0.7, 764)
	kit.add_whoosh(0.0, 0.3, Vector3(1400, 4600, 3000), 0.4, 0.45, 0.8)
	kit.add_partials(0.05, [
		Vector3(1975, 0.2, 0.6), Vector3(2960, 0.14, 0.4), Vector3(4430, 0.08, 0.25),
	], 0.6)
	return kit


## Độn Thổ: đất sụt xuống, sỏi rơi theo. Chôn bùa cũng dùng tiếng này.
func _burrow() -> SoundKit:
	var kit := SoundKit.new(0.6, 765)
	kit.add_thump(0.0, 140.0, 46.0, 0.12, 1.1)
	kit.add_whoosh(0.0, 0.45, Vector3(700, 380, 180), 1.1, 0.15, 1.0)
	for pebble: int in 7:
		kit.add_burst(0.08 + pebble * 0.05, 0.005, 1700.0 + (pebble % 3) * 700.0, 1.0, 0.3)
	return kit


## Phá giáp: tấm sắt nứt toác, mảnh vỡ rơi.
func _armor_crack() -> SoundKit:
	var kit := SoundKit.new(0.7, 770)
	kit.add_burst(0.0, 0.02, 3200.0, 1.2, 1.1)
	kit.add_partials(0.0, [
		Vector3(740, 0.12, 0.8), Vector3(1130, 0.1, 0.6), Vector3(1870, 0.07, 0.5),
	], 0.8)
	for shard: int in 5:
		kit.add_partials(0.12 + shard * 0.07, [Vector3(2300.0 + (shard * 3 % 5) * 420.0, 0.05, 0.4)], 0.5 - shard * 0.07)
	return kit


## Trúng độc: bọt sủi lên trong thứ gì đặc quánh.
func _venom() -> SoundKit:
	var kit := SoundKit.new(0.9, 771)
	kit.add_tone(0.0, 110.0, 0.7, [0.5, 0.3, 0.2, 0.15], 0.02, 0.35)
	for bubble: int in 9:
		var pitch := 260.0 + (bubble * 4 % 7) * 70.0
		kit.add_thump(0.04 + bubble * 0.075, pitch, pitch * 1.9, 0.03, 0.55)
	return kit


## Hàn băng: nước kêu răng rắc rồi đông lại, ngân lên như thủy tinh.
func _freeze() -> SoundKit:
	var kit := SoundKit.new(1.0, 772)
	for crack: int in 8:
		kit.add_burst(crack * 0.035, 0.004, 4200.0 + (crack * 3 % 5) * 700.0, 0.8, 0.7)
	kit.add_partials(0.2, [
		Vector3(2793, 0.3, 0.5), Vector3(3729, 0.22, 0.35), Vector3(5274, 0.14, 0.25),
	], 0.6)
	kit.add_whoosh(0.0, 0.6, Vector3(5200, 3000, 1600), 0.8, 0.15, 0.4)
	return kit


## Thiêu đốt: lửa bùng lên rồi cháy lách tách.
func _ignite() -> SoundKit:
	var kit := SoundKit.new(1.0, 773)
	kit.add_whoosh(0.0, 0.6, Vector3(260, 1200, 500), 1.2, 0.12, 1.3)
	kit.add_thump(0.0, 130.0, 60.0, 0.07, 0.6)
	for crackle: int in 14:
		kit.add_burst(0.1 + crackle * 0.055, 0.004, 1900.0 + (crackle * 5 % 6) * 560.0, 0.9, 0.45 - crackle * 0.02)
	return kit


## Chấn động: cú rung trầm chạy qua người, đá vụn nảy theo.
func _quake() -> SoundKit:
	var kit := SoundKit.new(0.9, 774)
	for beat: int in 3:
		kit.add_thump(beat * 0.11, 120.0 - beat * 14.0, 34.0, 0.14, 1.4 - beat * 0.35)
	kit.add_burst(0.0, 0.05, 260.0, 1.0, 1.0)
	for pebble: int in 6:
		kit.add_burst(0.16 + pebble * 0.07, 0.006, 1400.0 + (pebble % 3) * 520.0, 1.0, 0.3)
	return kit


## Chảy máu: nhát rạch sắc, máu bắn ra.
func _bleed() -> SoundKit:
	var kit := SoundKit.new(0.6, 775)
	kit.add_whoosh(0.0, 0.12, Vector3(2600, 5200, 3400), 0.6, 0.3, 1.0)
	kit.add_burst(0.05, 0.03, 900.0, 1.2, 1.1)
	kit.add_thump(0.05, 240.0, 70.0, 0.05, 0.9)
	for drop: int in 6:
		kit.add_burst(0.14 + drop * 0.05, 0.008, 1200.0 + (drop * 2 % 5) * 380.0, 1.0, 0.4 - drop * 0.05)
	return kit


func _save(kit: SoundKit, sound: String, index: int, peak: float, drive := 0.0) -> void:
	var file := "%s_%02d.wav" % [sound, index + 1]
	_report(kit.save(FOLDER + file, peak, drive), file)


func _build_randomizers() -> void:
	for sound: String in VARIANTS:
		if ResourceLoader.exists(FOLDER + sound + ".tres"):
			var made := load(FOLDER + sound + ".tres") as AudioStreamRandomizer
			if made != null and made.streams_count == VARIANTS[sound]:
				continue
		var randomizer := AudioStreamRandomizer.new()
		randomizer.random_pitch = 1.07
		randomizer.random_volume_offset_db = 1.5
		randomizer.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS
		for i: int in VARIANTS[sound]:
			var path := "%s%s_%02d.wav" % [FOLDER, sound, i + 1]
			var stream := load(path) as AudioStream
			if stream == null:
				push_error("Chưa nhập %s: chạy bước wav rồi --import" % path)
				_failed = true
				return
			randomizer.add_stream(i, stream)
		_report(ResourceSaver.save(randomizer, FOLDER + sound + ".tres"), sound + ".tres")


## Năm bus theo docs/am-thanh.md, mục 2. Âm lượng do AudioManager đặt (S5).
func _build_bus_layout() -> void:
	if ResourceLoader.exists(BUS_LAYOUT_PATH):
		return
	AudioServer.bus_count = 5
	var names: Array[String] = ["Master", "Music", "SFX", "Ambient", "UI"]
	for i: int in range(1, names.size()):
		AudioServer.set_bus_name(i, names[i])
		AudioServer.set_bus_send(i, &"Master")
	AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	for bus_name: String in ["Music", "Ambient"]:
		var muffle := AudioEffectLowPassFilter.new()
		muffle.cutoff_hz = 800.0
		var bus := AudioServer.get_bus_index(bus_name)
		AudioServer.add_bus_effect(bus, muffle)
		AudioServer.set_bus_effect_enabled(bus, 0, false)
	_report(ResourceSaver.save(AudioServer.generate_bus_layout(), BUS_LAYOUT_PATH), BUS_LAYOUT_PATH)


func _report(error: Error, what: String) -> void:
	if error != OK:
		push_error("Không lưu được %s: %s" % [what, error_string(error)])
		_failed = true
		return
	print("Đã lưu ", what)
