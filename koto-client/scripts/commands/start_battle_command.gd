# 开始战斗命令
# 初始化玩家、船只、战斗状态，进入准备阶段
class_name StartBattleCommand extends AbstractCommand

var ship_type: ShipTypeData

func _init(_ship_type: ShipTypeData) -> void:
    ship_type = _ship_type

func execute() -> void:
    var player_model: PlayerModel = get_model("PlayerModel") as PlayerModel
    var ship_model: ShipModel = get_model("ShipModel") as ShipModel
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel

    player_model.reset(ship_type.starting_gold)
    ship_model.setup_ship(ship_type)
    battle_model.reset_battle()

    # 通知 BattleSystem 加载第 1 波数据
    var battle_system: BattleSystem = get_system("BattleSystem") as BattleSystem
    battle_system.load_wave(1)
