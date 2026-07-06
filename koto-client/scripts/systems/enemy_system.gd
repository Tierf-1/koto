# 敌人系统
# 管理敌人根节点、敌人 AI 更新（移动、攻击）
class_name EnemySystem extends AbstractSystem

const NAME: String = "EnemySystem"

# 敌人容器节点
var enemy_root: Node2D = null

func get_system_name() -> String:
    return NAME

func init() -> void:
    pass

func _physics_process(delta: float) -> void:
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    if battle_model.state.value != BattleModel.BattleState.DEFENSE:
        return

    var ship_model: ShipModel = get_model("ShipModel") as ShipModel
    var ship_pos: Vector2 = ship_model.ship_position

    # 遍历所有敌人更新行为
    for enemy in battle_model.enemies.values():
        var enemy_ship: EnemyShip = enemy as EnemyShip
        enemy_ship.update_behavior(delta, ship_pos, ship_model)
