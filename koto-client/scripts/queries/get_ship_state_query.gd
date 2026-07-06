# 查询船只状态
class_name GetShipStateQuery extends AbstractQuery

func do() -> Dictionary:
    var ship_model: ShipModel = get_model("ShipModel") as ShipModel
    return {
        "ship_type": ship_model.current_ship_type,
        "core_health": ship_model.core_health.value,
        "sail_power": ship_model.sail_power.value,
        "parts": ship_model.parts,
        "position": ship_model.ship_position,
        "rotation": ship_model.ship_rotation
    }
