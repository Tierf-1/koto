# 查询战斗状态
class_name GetBattleStateQuery extends AbstractQuery

func do() -> Dictionary:
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    return {
        "state": battle_model.state.value,
        "current_wave": battle_model.current_wave.value,
        "total_waves": battle_model.total_waves,
        "remaining_enemies": battle_model.remaining_enemies.value,
        "enemies": battle_model.enemies,
        "projectiles": battle_model.projectiles
    }
