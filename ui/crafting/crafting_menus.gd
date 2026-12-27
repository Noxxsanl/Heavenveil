class_name CraftingMenus
extends Node
## Các màn của Lò Rèn, Đan Phòng, cửa hàng: người chơi tương tác với một trạm thì mở màn của nó và dừng game,
## đóng màn thì chơi tiếp.

const HOLD_ID := &"crafting"

@export var player: Player

@onready var _forge: ForgeMenu = %ForgeMenu
@onready var _alchemy: AlchemyMenu = %AlchemyMenu
@onready var _shop: ShopMenu = %ShopMenu


func _ready() -> void:
	if player == null:
		push_error("%s: chưa gán player" % get_path())
		return
	for menu: ListMenu in [_forge, _alchemy, _shop]:
		menu.player = player
		menu.closed.connect(_hold.bind(false))
	player.station_opened.connect(_on_station_opened)


func _exit_tree() -> void:
	for menu: ListMenu in [_forge, _alchemy, _shop]:
		if menu.visible:
			# Cảnh bị thay trong lúc màn đang mở thì cảnh sau vẫn phải chạy
			_hold(false)


func _on_station_opened(station: Station) -> void:
	var menu: ListMenu = _forge
	match station.kind:
		Station.ALCHEMY:
			menu = _alchemy
		Station.SHOP:
			_shop.vendor = Database.get_data(station.vendor_id) as VendorData
			menu = _shop
	menu.show_title(tr(station.display_name))
	_hold(true)
	menu.open()


func _hold(on: bool) -> void:
	TimeScale.hold_pause(HOLD_ID, on)
	AudioManager.muffle(HOLD_ID, on)
