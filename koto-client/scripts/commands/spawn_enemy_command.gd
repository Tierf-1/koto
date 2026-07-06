# 生成敌人命令
# 在指定位置生成一个敌人并加入战场
class_name SpawnEnemyCommand extends AbstractCommand

var enemy_data: EnemyData
var spawn_position: Vector2

func _init(_enemy_data: EnemyData, _spawn_position: Vector2) -> void:
    enemy_data = _enemy_data
    spawn_position = _spawn_position

func execute() -> void:
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    var enemy_system: EnemySystem = get_system("EnemySystem") as EnemySystem

    var enemy: EnemyShip = preload("res://scripts/entities/enemy_ship.gd").new() as EnemyShip
    enemy.enemy_data = enemy_data
    enemy.global_position = spawn_position
    enemy.name = enemy_data.enemy_name + "_" + str(enemy.get_instance_id())

    # 添加到战场根节点（由 EnemySystem 提供）
    if enemy_system.enemy_root != null:
        enemy_system.enemy_root.add_child(enemy)
        battle_model.enemies[enemy.get_instance_id()] = enemy
        battle_model.remaining_enemies.value = battle_model.enemies.size()
