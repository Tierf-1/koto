# 主菜单场景
# 游戏入口，显示主菜单
class_name MainMenuScene extends Control

func _ready() -> void:
    name = "MainMenuScene"
    anchor_right = 1.0
    anchor_bottom = 1.0

    # 重置战斗状态
    var battle_model: BattleModel = Game.get_model("BattleModel") as BattleModel
    battle_model.state.value = BattleModel.BattleState.MENU

    var menu: MainMenu = MainMenu.new()
    menu.name = "MainMenu"
    add_child(menu)

    DisplayServer.window_set_size(Vector2i(1280, 720))
