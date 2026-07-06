# 主战斗场景
# 负责战场节点组装、系统节点引用注入、初始 camera 设置
class_name MainBattleScene extends Node2D

@onready var _battle_root: Node2D = Node2D.new()
@onready var _enemy_root: Node2D = Node2D.new()
@onready var _projectile_root: Node2D = Node2D.new()
@onready var _ui_layer: CanvasLayer = CanvasLayer.new()

var _player_ship: PlayerShip = null

func _ready() -> void:
    name = "MainBattleScene"
    print("[MainBattleScene] _ready started")

    # 初始化战场根节点
    _battle_root.name = "BattleRoot"
    add_child(_battle_root)

    _enemy_root.name = "EnemyRoot"
    _battle_root.add_child(_enemy_root)

    _projectile_root.name = "ProjectileRoot"
    _battle_root.add_child(_projectile_root)

    _ui_layer.name = "UILayer"
    add_child(_ui_layer)

    # 注入系统引用
    var ship_system: ShipSystem = Game.get_system("ShipSystem") as ShipSystem
    var enemy_system: EnemySystem = Game.get_system("EnemySystem") as EnemySystem
    var tower_system: TowerSystem = Game.get_system("TowerSystem") as TowerSystem
    var ui_system: UISystem = Game.get_system("UISystem") as UISystem
    var battle_system: BattleSystem = Game.get_system("BattleSystem") as BattleSystem

    ship_system.battle_root = _battle_root
    enemy_system.enemy_root = _enemy_root
    tower_system.projectile_root = _projectile_root
    ui_system.ui_root = _ui_layer
    battle_system.battle_root = _battle_root

    # 创建玩家船
    _create_player_ship()

    # 创建 UI
    _create_ui()

    # 相机跟随玩家船
    var camera: Camera2D = Camera2D.new()
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 8.0
    _player_ship.add_child(camera)
    camera.make_current()

    # 窗口尺寸
    DisplayServer.window_set_size(Vector2i(1280, 720))

func _create_player_ship() -> void:
    _player_ship = PlayerShip.new()
    _player_ship.name = "PlayerShip"
    _battle_root.add_child(_player_ship)

    var ship_system: ShipSystem = Game.get_system("ShipSystem") as ShipSystem
    var tower_system: TowerSystem = Game.get_system("TowerSystem") as TowerSystem
    ship_system.player_ship = _player_ship
    tower_system.player_ship = _player_ship

    # 初始化位置到屏幕中心
    var ship_model: ShipModel = Game.get_model("ShipModel") as ShipModel
    ship_model.ship_position = Vector2(640, 360)
    _player_ship.global_position = ship_model.ship_position

func _create_ui() -> void:
    var hud: BattleHud = BattleHud.new()
    hud.name = "BattleHud"
    _ui_layer.add_child(hud)

    var post_wave_panel: PostWavePanel = PostWavePanel.new()
    post_wave_panel.name = "PostWavePanel"
    _ui_layer.add_child(post_wave_panel)

    var result_panel: ResultPanel = ResultPanel.new()
    result_panel.name = "ResultPanel"
    _ui_layer.add_child(result_panel)

func _process(_delta: float) -> void:
    if _player_ship != null:
        _player_ship.global_position = (Game.get_model("ShipModel") as ShipModel).ship_position
        _player_ship.rotation_degrees = (Game.get_model("ShipModel") as ShipModel).ship_rotation
