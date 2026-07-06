# 战斗 HUD
# 显示波次、核心区血量、帆力、敌人数量、操作提示
class_name BattleHud extends Control

@onready var _wave_label: Label = Label.new()
@onready var _core_health_label: Label = Label.new()
@onready var _sail_label: Label = Label.new()
@onready var _enemy_label: Label = Label.new()
@onready var _gold_label: Label = Label.new()
@onready var _hint_label: Label = Label.new()
@onready var _state_label: Label = Label.new()

func _ready() -> void:
    _setup_ui()
    _bind_models()

func _setup_ui() -> void:
    anchor_right = 1.0
    anchor_bottom = 1.0
    mouse_filter = Control.MOUSE_FILTER_IGNORE

    var margin: MarginContainer = MarginContainer.new()
    margin.anchor_right = 1.0
    margin.anchor_bottom = 1.0
    margin.add_theme_constant_override("margin_left", 20)
    margin.add_theme_constant_override("margin_top", 20)
    margin.add_theme_constant_override("margin_right", 20)
    margin.add_theme_constant_override("margin_bottom", 20)
    add_child(margin)

    var vbox: VBoxContainer = VBoxContainer.new()
    vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
    vbox.add_theme_constant_override("separation", 8)
    margin.add_child(vbox)

    _wave_label.add_theme_font_size_override("font_size", 22)
    vbox.add_child(_wave_label)

    _core_health_label.add_theme_font_size_override("font_size", 18)
    vbox.add_child(_core_health_label)

    _sail_label.add_theme_font_size_override("font_size", 18)
    vbox.add_child(_sail_label)

    _enemy_label.add_theme_font_size_override("font_size", 18)
    vbox.add_child(_enemy_label)

    _gold_label.add_theme_font_size_override("font_size", 18)
    vbox.add_child(_gold_label)

    _state_label.add_theme_font_size_override("font_size", 20)
    _state_label.add_theme_color_override("font_color", Color.YELLOW)
    vbox.add_child(_state_label)

    _hint_label.text = "WASD 移动 | QE/AD 转向 | 空格刹车 | ESC 暂停"
    _hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _hint_label.anchor_left = 0.5
    _hint_label.anchor_top = 1.0
    _hint_label.anchor_right = 0.5
    _hint_label.anchor_bottom = 1.0
    _hint_label.position = Vector2(-240, -40)
    _hint_label.add_theme_font_size_override("font_size", 16)
    add_child(_hint_label)

func _bind_models() -> void:
    var battle_model: BattleModel = Game.get_model("BattleModel") as BattleModel
    var ship_model: ShipModel = Game.get_model("ShipModel") as ShipModel
    var player_model: PlayerModel = Game.get_model("PlayerModel") as PlayerModel

    battle_model.current_wave.register_with_init_value(func(wave: int):
        _wave_label.text = "波次：%d / %d" % [wave, battle_model.total_waves]
    ).un_register_when_node_exiting_tree(self)

    ship_model.core_health.register_with_init_value(func(hp: float):
        var max_hp: float = ship_model.current_ship_type.base_health if ship_model.current_ship_type else 100.0
        _core_health_label.text = "核心区血量：%.0f / %.0f" % [hp, max_hp]
    ).un_register_when_node_exiting_tree(self)

    ship_model.sail_power.register_with_init_value(func(sp: float):
        var max_sp: float = ship_model.current_ship_type.sail_power_max if ship_model.current_ship_type else 100.0
        _sail_label.text = "帆力：%.0f / %.0f" % [sp, max_sp]
    ).un_register_when_node_exiting_tree(self)

    battle_model.remaining_enemies.register_with_init_value(func(count: int):
        _enemy_label.text = "剩余敌人：%d" % count
    ).un_register_when_node_exiting_tree(self)

    player_model.gold.register_with_init_value(func(gold: int):
        _gold_label.text = "金币：%d" % gold
    ).un_register_when_node_exiting_tree(self)

    battle_model.state.register_with_init_value(func(state: int):
        match state:
            BattleModel.BattleState.PREPARING:
                _state_label.text = "准备阶段..."
            BattleModel.BattleState.DEFENSE:
                _state_label.text = ""
            BattleModel.BattleState.POST_WAVE_CHOICE:
                _state_label.text = "战后选择"
            BattleModel.BattleState.VICTORY:
                _state_label.text = "胜利！"
            BattleModel.BattleState.DEFEAT:
                _state_label.text = "失败..."
    ).un_register_when_node_exiting_tree(self)
