# 结束战斗命令
# 触发胜利或失败状态
class_name EndBattleCommand extends AbstractCommand

var is_victory: bool

func _init(_is_victory: bool) -> void:
    is_victory = _is_victory

func execute() -> void:
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    if is_victory:
        battle_model.state.value = BattleModel.BattleState.VICTORY
    else:
        battle_model.state.value = BattleModel.BattleState.DEFEAT
