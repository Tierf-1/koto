# 对船体部位造成伤害命令
# 由敌人攻击或环境伤害触发
class_name DamageShipPartCommand extends AbstractCommand

var part_type: int
var damage: float

func _init(_part_type: int, _damage: float) -> void:
    part_type = _part_type
    damage = _damage

func execute() -> void:
    var ship_model: ShipModel = get_model("ShipModel") as ShipModel
    var damage_utility: DamageUtility = get_utility("DamageUtility") as DamageUtility

    damage_utility.apply_part_damage(ship_model, part_type, damage)

    # 核心区被击破则失败
    if part_type == ShipTypeData.PartType.CORE:
        ship_model.core_health.value = maxf(0.0, ship_model.core_health.value - damage)
        if ship_model.core_health.value <= 0.0:
            Game.send_command(EndBattleCommand.new(false))
