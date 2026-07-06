# 发射弹丸命令
# 由炮台触发，生成弹丸并设置方向/伤害
class_name FireProjectileCommand extends AbstractCommand

var origin_position: Vector2
var direction: Vector2
var damage: float
var speed: float
var color: Color
var is_player_projectile: bool

func _init(_origin_position: Vector2, _direction: Vector2, _damage: float, _speed: float,
           _color: Color, _is_player_projectile: bool) -> void:
    origin_position = _origin_position
    direction = _direction
    damage = _damage
    speed = _speed
    color = _color
    is_player_projectile = _is_player_projectile

func execute() -> void:
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    var tower_system: TowerSystem = get_system("TowerSystem") as TowerSystem

    var projectile: Projectile = preload("res://scripts/entities/projectile.gd").new() as Projectile
    projectile.global_position = origin_position
    projectile.direction = direction.normalized()
    projectile.damage = damage
    projectile.speed = speed
    projectile.projectile_color = color
    projectile.is_player_projectile = is_player_projectile
    projectile.name = "Projectile_" + str(projectile.get_instance_id())

    if tower_system.projectile_root != null:
        tower_system.projectile_root.add_child(projectile)
        battle_model.projectiles[projectile.get_instance_id()] = projectile
