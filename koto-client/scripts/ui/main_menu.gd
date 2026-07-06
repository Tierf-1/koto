# 主菜单 UI
# 提供开始游戏、选择船型、退出功能
class_name MainMenu extends Control

@onready var _title_label: Label = Label.new()
@onready var _ship_selector: OptionButton = OptionButton.new()
@onready var _start_button: Button = Button.new()
@onready var _quit_button: Button = Button.new()

# 船型数据缓存
var ship_types: Array[ShipTypeData] = []

func _ready() -> void:
    _setup_ui()
    _load_ship_types()

func _setup_ui() -> void:
    anchor_right = 1.0
    anchor_bottom = 1.0

    var vbox: VBoxContainer = VBoxContainer.new()
    vbox.alignment = BoxContainer.ALIGNMENT_CENTER
    vbox.add_theme_constant_override("separation", 20)
    vbox.anchor_right = 1.0
    vbox.anchor_bottom = 1.0
    add_child(vbox)

    _title_label.text = "黄金岛防线"
    _title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _title_label.add_theme_font_size_override("font_size", 48)
    vbox.add_child(_title_label)

    var desc: Label = Label.new()
    desc.text = "船型差异 × 弹道差异 × 受损形变 × 空间定位"
    desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    desc.add_theme_font_size_override("font_size", 20)
    vbox.add_child(desc)

    var selector_hbox: HBoxContainer = HBoxContainer.new()
    selector_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
    selector_hbox.add_theme_constant_override("separation", 12)
    vbox.add_child(selector_hbox)

    var selector_label: Label = Label.new()
    selector_label.text = "选择船型："
    selector_hbox.add_child(selector_label)

    _ship_selector.custom_minimum_size = Vector2(200, 36)
    selector_hbox.add_child(_ship_selector)

    _start_button.text = "开始战斗"
    _start_button.custom_minimum_size = Vector2(160, 48)
    _start_button.pressed.connect(_on_start_pressed)
    vbox.add_child(_start_button)

    _quit_button.text = "退出游戏"
    _quit_button.custom_minimum_size = Vector2(160, 48)
    _quit_button.pressed.connect(_on_quit_pressed)
    vbox.add_child(_quit_button)

func _load_ship_types() -> void:
    ship_types.clear()
    _ship_selector.clear()

    # 轻型快船
    var sloop: ShipTypeData = ShipTypeData.new()
    sloop.ship_name = "轻型快船"
    sloop.description = "移速快，格子少，适合风筝"
    sloop.grid_layout = {
        ShipTypeData.PartType.BOW: [Vector2(0, -35)],
        ShipTypeData.PartType.PORT: [Vector2(-25, 0)],
        ShipTypeData.PartType.STARBOARD: [Vector2(25, 0)],
        ShipTypeData.PartType.CORE: [Vector2(0, 0), Vector2(0, 25)]
    }
    sloop.base_speed = 150.0
    sloop.base_health = 80.0
    sloop.structural_integrity = 80.0
    sloop.sail_power_max = 120.0
    sloop.sail_regen = 20.0
    sloop.turn_speed = 120.0
    sloop.size_radius = 35.0
    ship_types.append(sloop)

    # 重型战舰
    var galleon: ShipTypeData = ShipTypeData.new()
    galleon.ship_name = "重型战舰"
    galleon.description = "耐打，格子多，适合阵地"
    galleon.grid_layout = {
        ShipTypeData.PartType.BOW: [Vector2(0, -50), Vector2(0, -25)],
        ShipTypeData.PartType.PORT: [Vector2(-35, -15), Vector2(-35, 15)],
        ShipTypeData.PartType.STARBOARD: [Vector2(35, -15), Vector2(35, 15)],
        ShipTypeData.PartType.CORE: [Vector2(0, -10), Vector2(0, 15), Vector2(0, 40)]
    }
    galleon.base_speed = 90.0
    galleon.base_health = 160.0
    galleon.structural_integrity = 140.0
    galleon.sail_power_max = 100.0
    galleon.sail_regen = 12.0
    galleon.turn_speed = 70.0
    galleon.size_radius = 55.0
    ship_types.append(galleon)

    for i in range(ship_types.size()):
        _ship_selector.add_item(ship_types[i].ship_name, i)

func _on_start_pressed() -> void:
    var index: int = _ship_selector.selected
    if index < 0 or index >= ship_types.size():
        index = 0
    var selected_ship: ShipTypeData = ship_types[index]
    Game.send_command(StartBattleCommand.new(selected_ship))
    get_tree().change_scene_to_file("res://scenes/main_battle_scene.tscn")

func _on_quit_pressed() -> void:
    get_tree().quit()
