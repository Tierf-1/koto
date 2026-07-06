# 选择船型命令
# 用于主菜单选择船型后进入战斗
class_name SelectShipTypeCommand extends AbstractCommand

var ship_type: ShipTypeData

func _init(_ship_type: ShipTypeData) -> void:
    ship_type = _ship_type

func execute() -> void:
    var ship_model: ShipModel = get_model("ShipModel") as ShipModel
    ship_model.setup_ship(ship_type)
