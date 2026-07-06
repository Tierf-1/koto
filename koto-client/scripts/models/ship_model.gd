# 船只数据模型
# 维护当前船型、部位/格子状态、帆力、朝向等战斗状态
class_name ShipModel extends AbstractModel

const NAME: String = "ShipModel"

# 当前船型数据
var current_ship_type: ShipTypeData = null
# 核心区当前血量
var core_health: BindableProperty = BindableProperty.new(0.0)
# 帆力
var sail_power: BindableProperty = BindableProperty.new(0.0)
# 船只位置（供系统同步）
var ship_position: Vector2 = Vector2.ZERO
# 船只朝向（角度，度）
var ship_rotation: float = 0.0
# 船只速度向量（惯性）
var velocity: Vector2 = Vector2.ZERO

# 部位数据：part_type -> Dictionary
# 每个部位包含：max_integrity, current_integrity, grid_slots(Array[Dictionary])
# 每个格子包含：grid_index, part_type, enabled, facility_type, facility_level, scuffed
var parts: Dictionary = {}

# 战后修复计数（影响疤痕逻辑，Demo 中简化）
var repair_count: int = 0

func get_model_name() -> String:
    return NAME

func init() -> void:
    pass

# 初始化指定船型的部位与格子数据
func setup_ship(ship_type: ShipTypeData) -> void:
    current_ship_type = ship_type
    core_health.value = ship_type.base_health
    sail_power.value = ship_type.sail_power_max
    velocity = Vector2.ZERO
    ship_rotation = 0.0
    parts.clear()

    var part_names: Array = [ShipTypeData.PartType.BOW, ShipTypeData.PartType.PORT,
                             ShipTypeData.PartType.STARBOARD, ShipTypeData.PartType.CORE]
    for part_type in part_names:
        var slots: Array = []
        var layout: Array = ship_type.grid_layout.get(part_type, []) as Array
        for i in range(layout.size()):
            slots.append({
                "grid_index": i,
                "part_type": part_type,
                "enabled": true,
                "facility_type": FacilityData.FacilityType.SWIVEL_GUN if part_type != ShipTypeData.PartType.CORE else -1,
                "facility_level": 1,
                "scuffed": false,
                "position": layout[i]
            })
        parts[part_type] = {
            "max_integrity": ship_type.structural_integrity,
            "current_integrity": ship_type.structural_integrity,
            "grid_slots": slots
        }

# 获取所有可用格子
func get_all_enabled_slots() -> Array:
    var result: Array = []
    for part_type in parts.keys():
        var slots: Array = parts[part_type]["grid_slots"]
        for slot in slots:
            if slot["enabled"]:
                result.append(slot)
    return result

# 随机禁用一个格子（受损形变）
func disable_random_slot(part_type: int) -> bool:
    var slots: Array = parts[part_type]["grid_slots"]
    var available: Array = slots.filter(func(s): return s["enabled"])
    if available.is_empty():
        return false
    var target: Dictionary = available.pick_random()
    target["enabled"] = false
    return true

# 修复一个禁用格子
func repair_one_slot(part_type: int) -> bool:
    var slots: Array = parts[part_type]["grid_slots"]
    var disabled: Array = slots.filter(func(s): return not s["enabled"])
    if disabled.is_empty():
        return false
    var target: Dictionary = disabled.pick_random()
    target["enabled"] = true
    target["scuffed"] = true
    return true
