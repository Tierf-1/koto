# 输入系统
# 处理玩家键盘输入并转换为命令
class_name InputSystem extends AbstractSystem

const NAME: String = "InputSystem"

# 输入状态标志，供 ShipSystem 读取
var move_input: float = 0.0    # 1=前进，-1=后退
var turn_input: float = 0.0    # 1=右转，-1=左转
var brake_pressed: bool = false

func get_system_name() -> String:
    return NAME

func init() -> void:
    pass

func _process(_delta: float) -> void:
    # 只在战斗防御阶段响应移动输入
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    if battle_model.state.value != BattleModel.BattleState.DEFENSE:
        move_input = 0.0
        turn_input = 0.0
        brake_pressed = false
        return

    move_input = 0.0
    if Input.is_action_pressed("move_forward"):
        move_input += 1.0
    if Input.is_action_pressed("move_backward"):
        move_input -= 1.0

    turn_input = 0.0
    if Input.is_action_pressed("turn_right"):
        turn_input += 1.0
    if Input.is_action_pressed("turn_left"):
        turn_input -= 1.0

    brake_pressed = Input.is_action_pressed("brake")

    if Input.is_action_just_pressed("pause_game"):
        # Demo 中暂停直接切换为时间缩放 0（简化）
        Engine.time_scale = 0.0 if Engine.time_scale > 0.0 else 1.0
