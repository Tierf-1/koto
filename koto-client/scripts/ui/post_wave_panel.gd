# 战后选择面板
# 每波结束后展示四选一选项
class_name PostWavePanel extends Control

@onready var _title_label: Label = Label.new()
@onready var _buttons_container: VBoxContainer = VBoxContainer.new()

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
    panel.offset_left = -300
    panel.offset_top = -220
    panel.offset_right = 300
    panel.offset_bottom = 220
    add_child(panel)

    _title_label.text = "战后选择"
    _title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _title_label.anchor_left = 0.5
    _title_label.anchor_right = 0.5
    _title_label.offset_left = -100
    _title_label.offset_top = 20
    _title_label.offset_right = 100
    _title_label.add_theme_font_size_override("font_size", 32)
    panel.add_child(_title_label)

    _buttons_container.anchor_left = 0.5
    _buttons_container.anchor_top = 0.5
    _buttons_container.anchor_right = 0.5
    _buttons_container.anchor_bottom = 0.5
    _buttons_container.offset_left = -250
    _buttons_container.offset_top = -80
    _buttons_container.offset_right = 250
    _buttons_container.offset_bottom = 160
    _buttons_container.add_theme_constant_override("separation", 16)
    panel.add_child(_buttons_container)

func _bind_model() -> void:
    var player_model: PlayerModel = Game.get_model("PlayerModel") as PlayerModel
    player_model.gold.register_with_init_value(func(_gold: int):
        _refresh_choices()
    ).un_register_when_node_exiting_tree(self)

func _refresh_choices() -> void:
    var player_model: PlayerModel = Game.get_model("PlayerModel") as PlayerModel

    # 清除旧按钮
    for child in _buttons_container.get_children():
        child.queue_free()

    if not player_model.post_wave_choice_pending:
        visible = false
        return

    visible = true
    for choice in player_model.current_choices:
        var button: Button = Button.new()
        button.text = choice["title"] + "\n" + choice["desc"]
        button.custom_minimum_size = Vector2(0, 64)
        button.pressed.connect(func():
            Game.send_command(ApplyPostWaveChoiceCommand.new(choice["type"], choice["extra"]))
            visible = false
        )
        _buttons_container.add_child(button)
