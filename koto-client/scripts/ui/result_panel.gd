# 结算面板
# 胜利或失败时显示本局统计
class_name ResultPanel extends Control

@onready var _title_label: Label = Label.new()
@onready var _stats_label: Label = Label.new()
@onready var _restart_button: Button = Button.new()
@onready var _menu_button: Button = Button.new()

func _ready() -> void:
    _setup_ui()
    _bind_model()
    visible = false

func _setup_ui() -> void:
    anchor_right = 1.0
    anchor_bottom = 1.0

    var panel: Panel = Panel.new()
    panel.anchor_left = 0.5
    panel.anchor_top = 0.5
    panel.anchor_right = 0.5
    panel.anchor_bottom = 0.5
    panel.offset_left = -250
    panel.offset_top = -180
    panel.offset_right = 250
    panel.offset_bottom = 180
    add_child(panel)

    _title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _title_label.anchor_left = 0.5
    _title_label.anchor_right = 0.5
    _title_label.offset_left = -200
    _title_label.offset_top = 30
    _title_label.offset_right = 200
    _title_label.add_theme_font_size_override("font_size", 40)
    panel.add_child(_title_label)

    _stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _stats_label.anchor_left = 0.5
    _stats_label.anchor_top = 0.5
    _stats_label.anchor_right = 0.5
    _stats_label.anchor_bottom = 0.5
    _stats_label.offset_left = -200
    _stats_label.offset_top = -60
    _stats_label.offset_right = 200
    _stats_label.offset_bottom = 40
    _stats_label.add_theme_font_size_override("font_size", 20)
    panel.add_child(_stats_label)

    var hbox: HBoxContainer = HBoxContainer.new()
    hbox.alignment = BoxContainer.ALIGNMENT_CENTER
    hbox.anchor_left = 0.5
    hbox.anchor_top = 1.0
    hbox.anchor_right = 0.5
    hbox.anchor_bottom = 1.0
    hbox.offset_left = -200
    hbox.offset_top = -80
    hbox.offset_right = 200
    hbox.offset_bottom = -30
    hbox.add_theme_constant_override("separation", 40)
    panel.add_child(hbox)

    _restart_button.text = "再来一局"
    _restart_button.custom_minimum_size = Vector2(120, 48)
    _restart_button.pressed.connect(_on_restart)
    hbox.add_child(_restart_button)

    _menu_button.text = "返回主菜单"
    _menu_button.custom_minimum_size = Vector2(120, 48)
    _menu_button.pressed.connect(_on_menu)
    hbox.add_child(_menu_button)

func _bind_model() -> void:
    var battle_model: BattleModel = Game.get_model("BattleModel") as BattleModel
    battle_model.state.register_with_init_value(func(state: int):
        if state == BattleModel.BattleState.VICTORY or state == BattleModel.BattleState.DEFEAT:
            _show_result(state)
        else:
            visible = false
    ).un_register_when_node_exiting_tree(self)

func _show_result(state: int) -> void:
    var player_model: PlayerModel = Game.get_model("PlayerModel") as PlayerModel
    var battle_model: BattleModel = Game.get_model("BattleModel") as BattleModel

    visible = true
    if state == BattleModel.BattleState.VICTORY:
        _title_label.text = "胜利！"
        _title_label.add_theme_color_override("font_color", Color.GOLD)
    else:
        _title_label.text = "船只沉没..."
        _title_label.add_theme_color_override("font_color", Color.CRIMSON)

    _stats_label.text = "波次：%d / %d\n击杀：%d\n金币：%d\n总伤害：%.0f" % [
        battle_model.current_wave.value, battle_model.total_waves,
        player_model.kill_count, player_model.gold.value, player_model.total_damage_dealt
    ]

func _on_restart() -> void:
    get_tree().reload_current_scene()

func _on_menu() -> void:
    get_tree().change_scene_to_file("res://scenes/main_menu_scene.tscn")
