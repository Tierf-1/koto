# 对敌人造成伤害命令
# 由弹丸命中敌人触发
class_name DamageEnemyCommand extends AbstractCommand

var enemy_id: int
var damage: float

func _init(_enemy_id: int, _damage: float) -> void:
    enemy_id = _enemy_id
    damage = _damage

func execute() -> void:
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    var player_model: PlayerModel = get_model("PlayerModel") as PlayerModel

    if not battle_model.enemies.has(enemy_id):
        return

    var enemy: EnemyShip = battle_model.enemies[enemy_id] as EnemyShip
    enemy.take_damage(damage)
    player_model.total_damage_dealt += damage

    if enemy.is_dead():
        player_model.gold.value += enemy.gold_reward
        player_model.kill_count += 1
        battle_model.enemies.erase(enemy_id)
        battle_model.remaining_enemies.value = battle_model.enemies.size()
        enemy.die()
