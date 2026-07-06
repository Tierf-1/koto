# 敌人船只实体
# 从屏幕外接近玩家船，进入攻击范围后开火
class_name EnemyShip extends CharacterBody2D

var enemy_data: EnemyData = null

var current_health: float = 0.0
var attack_timer: float = 0.0
var gold_reward: int = 0

@onready var _collision_shape: CollisionShape2D = CollisionShape2D.new()
@onready var _visual: Polygon2D = Polygon2D.new()
@onready var _health_bar: Polygon2D = Polygon2D.new()
@onready var _health_bg: Polygon2D = Polygon2D.new()

func _ready() -> void:
    if enemy_data != null:
        _setup()

func _setup() -> void:
    current_health = enemy_data.health
    gold_reward = enemy_data.gold_reward

    # 碰撞
    var shape: CircleShape2D = CircleShape2D.new()
    shape.radius = enemy_data.size_radius
    _collision_shape.shape = shape
    add_child(_collision_shape)

    # 船体视觉
    var radius: float = enemy_data.size_radius
    _visual.polygon = _create_ship_polygon(radius)
    _visual.color = enemy_data.color
    add_child(_visual)

    # 血条背景
    _health_bg.polygon = PackedVector2Array([
        Vector2(-radius, -radius - 10), Vector2(radius, -radius - 10),
        Vector2(radius, -radius - 4), Vector2(-radius, -radius - 4)
    ])
    _health_bg.color = Color.BLACK
    add_child(_health_bg)

    # 血条
    _health_bar.polygon = PackedVector2Array([
        Vector2(-radius, -radius - 10), Vector2(radius, -radius - 10),
        Vector2(radius, -radius - 4), Vector2(-radius, -radius - 4)
    ])
    _health_bar.color = Color.GREEN
    add_child(_health_bar)

# 根据类型创建不同形状
func _create_ship_polygon(radius: float) -> PackedVector2Array:
    if enemy_data != null and enemy_data.is_boss:
        return PackedVector2Array([
            Vector2(-radius, -radius), Vector2(radius, 0), Vector2(-radius, radius), Vector2(-radius * 0.5, 0)
        ])
    return PackedVector2Array([
        Vector2(-radius, -radius * 0.7), Vector2(radius, 0), Vector2(-radius, radius * 0.7)
    ])

func update_behavior(delta: float, target_pos: Vector2, ship_model: ShipModel) -> void:
    if enemy_data == null:
        return

    # 朝玩家船移动
    var dir: Vector2 = (target_pos - global_position).normalized()
    velocity = dir * enemy_data.speed
    rotation = dir.angle()
    move_and_slide()

    # 攻击
    attack_timer -= delta
    var dist: float = global_position.distance_to(target_pos)
    if dist <= enemy_data.attack_range and attack_timer <= 0.0:
        _fire_at_ship(ship_model)
        attack_timer = enemy_data.attack_cooldown

    _update_health_bar()

func _fire_at_ship(ship_model: ShipModel) -> void:
    var tower_system: TowerSystem = Game.get_system("TowerSystem") as TowerSystem
    var direction: Vector2 = (ship_model.ship_position - global_position).normalized()
    if tower_system != null and tower_system.projectile_root != null:
        Game.send_command(FireProjectileCommand.new(global_position, direction,
            enemy_data.damage, 300.0, Color.RED, false))

func take_damage(damage: float) -> void:
    current_health -= damage
    _update_health_bar()

func is_dead() -> bool:
    return current_health <= 0.0

func die() -> void:
    # 死亡视觉：简单缩小消失
    var tween: Tween = create_tween()
    tween.tween_property(self, "scale", Vector2.ZERO, 0.2)
    tween.tween_callback(queue_free)

func _update_health_bar() -> void:
    if enemy_data == null:
        return
    var ratio: float = clampf(current_health / enemy_data.health, 0.0, 1.0)
    var radius: float = enemy_data.size_radius
    var width: float = radius * 2.0 * ratio
    _health_bar.polygon = PackedVector2Array([
        Vector2(-radius, -radius - 10), Vector2(-radius + width, -radius - 10),
        Vector2(-radius + width, -radius - 4), Vector2(-radius, -radius - 4)
    ])
    _health_bar.color = Color.GREEN if ratio > 0.5 else Color.YELLOW if ratio > 0.25 else Color.RED
