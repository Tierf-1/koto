# 伤害计算工具
# 处理部位结构耐久阈值判定、格子禁用触发等
class_name DamageUtility extends AbstractUtility

const NAME: String = "DamageUtility"

func get_utility_name() -> String:
    return NAME

func init() -> void:
    pass

# 结构耐久阈值配置： healthy -> damaged -> critical -> destroyed
const THRESHOLD_DAMAGED: float = 0.7
const THRESHOLD_CRITICAL: float = 0.4
const THRESHOLD_DESTROYED: float = 0.0

# 对部位造成伤害，返回是否触发了格子禁用
func apply_part_damage(ship_model: ShipModel, part_type: int, damage: float) -> bool:
    if not ship_model.parts.has(part_type):
        return false
    var part: Dictionary = ship_model.parts[part_type]
    var old_integrity: float = part["current_integrity"]
    part["current_integrity"] = maxf(0.0, old_integrity - damage)

    var max_integrity: float = part["max_integrity"]
    var old_ratio: float = old_integrity / max_integrity
    var new_ratio: float = part["current_integrity"] / max_integrity

    var triggered: bool = false
    # 跨越阈值时触发格子禁用
    if old_ratio > THRESHOLD_DAMAGED and new_ratio <= THRESHOLD_DAMAGED:
        triggered = ship_model.disable_random_slot(part_type) or triggered
    if old_ratio > THRESHOLD_CRITICAL and new_ratio <= THRESHOLD_CRITICAL:
        triggered = ship_model.disable_random_slot(part_type) or triggered
    if old_ratio > THRESHOLD_DESTROYED and new_ratio <= THRESHOLD_DESTROYED:
        # 部位崩溃：禁用全部格子
        for slot in part["grid_slots"]:
            slot["enabled"] = false
        triggered = true
    return triggered

# 计算修复量
func calculate_repair_amount(max_integrity: float) -> float:
    return max_integrity * 0.35
