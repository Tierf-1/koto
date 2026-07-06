# 炮台系统
# 处理所有炮台的冷却、索敌、开火，以及弹丸更新
class_name TowerSystem extends AbstractSystem

const NAME: String = "TowerSystem"

# 弹丸容器节点
var projectile_root: Node2D = null
# 玩家船引用
var player_ship: PlayerShip = null

func get_system_name() -> String:
    return NAME

func init() -> void:
    pass

func _physics_process(delta: float) -> void:
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    if battle_model.state.value != BattleModel.BattleState.DEFENSE:
        return

    if player_ship == null:
        return

    # 更新炮台
    var ship_model: ShipModel = get_model("ShipModel") as ShipModel
    for part_type in ship_model.parts.keys():
        var slots: Array = ship_model.parts[part_type]["grid_slots"]
        for slot in slots:
            if not slot["enabled"]:
                continue
            if slot["facility_type"] < 0:
                continue
            _update_facility(delta, slot)

    # 更新弹丸位置与生命周期
    var to_remove: Array = []
    for projectile_id in battle_model.projectiles.keys():
        var projectile: Projectile = battle_model.projectiles[projectile_id] as Projectile
        projectile.update_projectile(delta)
        if projectile.should_remove:
            to_remove.append(projectile_id)

    for projectile_id in to_remove:
        if battle_model.projectiles.has(projectile_id):
            var projectile: Projectile = battle_model.projectiles[projectile_id]
            battle_model.projectiles.erase(projectile_id)
            if projectile != null and is_instance_valid(projectile):
                projectile.queue_free()

# 更新单个设施（炮台）
func _update_facility(delta: float, slot: Dictionary) -> void:
    var facility_type: int = slot["facility_type"]
    var level: int = slot["facility_level"]

    # 冷却计时器不存在则初始化
    if not slot.has("cooldown_timer"):
        slot["cooldown_timer"] = 0.0
    slot["cooldown_timer"] -= delta
    if slot["cooldown_timer"] > 0.0:
        return

    # 获取炮台数据
    var facility_data: FacilityData = _get_facility_data(facility_type)
    if facility_data == null:
        return

    # 查找目标
    var target: EnemyShip = _find_target(facility_data, slot)
    if target == null:
        return

    # 开火
    var ship_model: ShipModel = get_model("ShipModel") as ShipModel
    var slot_world_pos: Vector2 = _get_slot_world_position(slot)
    var direction: Vector2 = (target.global_position - slot_world_pos).normalized()

    # 重加农炮不能转向，按船头方向发射
    if facility_type == FacilityData.FacilityType.HEAVY_CANNON:
        direction = Vector2.RIGHT.rotated(deg_to_rad(ship_model.ship_rotation))

    var damage: float = facility_data.damage * (1.0 + 0.2 * (level - 1))
    Game.send_command(FireProjectileCommand.new(slot_world_pos, direction, damage,
        facility_data.projectile_speed, facility_data.projectile_color, true))

    slot["cooldown_timer"] = 1.0 / facility_data.fire_rate

# 获取炮台配置数据（硬编码两种 P0 炮台）
func _get_facility_data(facility_type: int) -> FacilityData:
    match facility_type:
        FacilityData.FacilityType.SWIVEL_GUN:
            var data: FacilityData = FacilityData.new()
            data.facility_name = "回旋炮"
            data.facility_type = FacilityData.FacilityType.SWIVEL_GUN
            data.damage = 8.0
            data.fire_rate = 1.5
            data.range = 260.0
            data.projectile_speed = 420.0
            data.can_rotate = true
            data.fire_angle_deg = 360.0
            data.color = Color.YELLOW
            data.projectile_color = Color.YELLOW
            return data
        FacilityData.FacilityType.HEAVY_CANNON:
            var data: FacilityData = FacilityData.new()
            data.facility_name = "重加农炮"
            data.facility_type = FacilityData.FacilityType.HEAVY_CANNON
            data.damage = 25.0
            data.fire_rate = 0.6
            data.range = 320.0
            data.projectile_speed = 500.0
            data.can_rotate = false
            data.fire_angle_deg = 90.0
            data.color = Color.ORANGE
            data.projectile_color = Color.ORANGE
            return data
    return null

# 查找最近的有效目标
func _find_target(facility_data: FacilityData, slot: Dictionary) -> EnemyShip:
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    var ship_model: ShipModel = get_model("ShipModel") as ShipModel
    var slot_world_pos: Vector2 = _get_slot_world_position(slot)
    var forward: Vector2 = Vector2.RIGHT.rotated(deg_to_rad(ship_model.ship_rotation))

    var nearest: EnemyShip = null
    var nearest_dist: float = facility_data.range

    for enemy in battle_model.enemies.values():
        var enemy_ship: EnemyShip = enemy as EnemyShip
        var dist: float = slot_world_pos.distance_to(enemy_ship.global_position)
        if dist > facility_data.range:
            continue
        if not facility_data.can_rotate:
            var dir_to_target: Vector2 = (enemy_ship.global_position - slot_world_pos).normalized()
            var math_utility: MathUtility = get_utility("MathUtility") as MathUtility
            if not math_utility.is_in_sector(forward, dir_to_target, facility_data.fire_angle_deg * 0.5):
                continue
        if dist < nearest_dist:
            nearest_dist = dist
            nearest = enemy_ship

    return nearest

# 计算格子在世界空间中的位置
func _get_slot_world_position(slot: Dictionary) -> Vector2:
    var ship_model: ShipModel = get_model("ShipModel") as ShipModel
    var local_pos: Vector2 = slot["position"]
    var rotated: Vector2 = local_pos.rotated(deg_to_rad(ship_model.ship_rotation))
    return ship_model.ship_position + rotated
