# 船只系统
# 处理船只移动、转向、帆力消耗与恢复、惯性
class_name ShipSystem extends AbstractSystem

const NAME: String = "ShipSystem"

# 战场根节点引用（由主场景传入）
var battle_root: Node2D = null
# 玩家船实例
var player_ship: PlayerShip = null

func get_system_name() -> String:
    return NAME

func init() -> void:
    pass

func _physics_process(delta: float) -> void:
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    if battle_model.state.value != BattleModel.BattleState.DEFENSE:
        return

    var ship_model: ShipModel = get_model("ShipModel") as ShipModel
    var input_system: InputSystem = get_system("InputSystem") as InputSystem
    if ship_model.current_ship_type == null:
        return

    var ship_type: ShipTypeData = ship_model.current_ship_type
    var move_input: float = input_system.move_input
    var turn_input: float = input_system.turn_input
    var brake: bool = input_system.brake_pressed

    # 转向消耗帆力并改变朝向
    if turn_input != 0.0 and ship_model.sail_power.value > 0.0:
        var turn_cost: float = 8.0 * delta
        ship_model.sail_power.value = maxf(0.0, ship_model.sail_power.value - turn_cost)
        ship_model.ship_rotation += turn_input * ship_type.turn_speed * delta

    # 移动：根据朝向计算加速度
    var forward: Vector2 = Vector2.RIGHT.rotated(deg_to_rad(ship_model.ship_rotation))
    if move_input != 0.0 and ship_model.sail_power.value > 0.0:
        var sail_cost: float = 10.0 * delta
        ship_model.sail_power.value = maxf(0.0, ship_model.sail_power.value - sail_cost)
        var accel: Vector2 = forward * move_input * ship_type.base_speed * 1.5 * delta
        ship_model.velocity += accel

    # 刹车 / 阻力
    if brake:
        ship_model.velocity = ship_model.velocity.lerp(Vector2.ZERO, 3.0 * delta)
    else:
        ship_model.velocity = ship_model.velocity.lerp(Vector2.ZERO, 0.8 * delta)

    # 限制最大速度
    var max_speed: float = ship_type.base_speed
    if ship_model.velocity.length() > max_speed:
        ship_model.velocity = ship_model.velocity.normalized() * max_speed

    # 更新位置
    ship_model.ship_position += ship_model.velocity * delta

    # 边界限制（简单矩形）
    ship_model.ship_position.x = clampf(ship_model.ship_position.x, 100.0, 1180.0)
    ship_model.ship_position.y = clampf(ship_model.ship_position.y, 100.0, 620.0)

    # 帆力恢复
    if move_input == 0.0 and turn_input == 0.0:
        ship_model.sail_power.value = minf(ship_type.sail_power_max,
            ship_model.sail_power.value + ship_type.sail_regen * delta)

    # 同步到场景节点
    if player_ship != null:
        player_ship.global_position = ship_model.ship_position
        player_ship.rotation_degrees = ship_model.ship_rotation
