# 弹丸实体
# 玩家炮台与敌人发射的炮弹，直线飞行，命中后造成伤害
class_name Projectile extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 400.0
var damage: float = 10.0
var projectile_color: Color = Color.YELLOW
var is_player_projectile: bool = true

var should_remove: bool = false

@onready var _collision_shape: CollisionShape2D = CollisionShape2D.new()
@onready var _visual: Polygon2D = Polygon2D.new()

func _ready() -> void:
    # 配置碰撞
    var shape: CircleShape2D = CircleShape2D.new()
    shape.radius = 4.0
    _collision_shape.shape = shape
    add_child(_collision_shape)

    # 视觉表现
    _visual.polygon = PackedVector2Array([
        Vector2(-4, -3), Vector2(4, 0), Vector2(-4, 3)
    ])
    _visual.color = projectile_color
    add_child(_visual)

    # 连接命中信号
    body_entered.connect(_on_body_entered)
    area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
    if should_remove:
        return
    position += direction * speed * delta

    # 超出战场范围则移除
    if position.x < -100 or position.x > 1380 or position.y < -100 or position.y > 820:
        should_remove = true

func update_projectile(delta: float) -> void:
    _physics_process(delta)

func _on_body_entered(body: Node2D) -> void:
    if should_remove:
        return
    if is_player_projectile:
        if body is EnemyShip:
            Game.send_command(DamageEnemyCommand.new(body.get_instance_id(), damage))
            should_remove = true
    else:
        if body is PlayerShip:
            # 敌人炮弹命中玩家船整体，由 PlayerShip 分配到部位
            body.take_hit(damage)
            should_remove = true

func _on_area_entered(area: Area2D) -> void:
    if should_remove:
        return
    # 敌人炮弹命中玩家船的特定部位碰撞区
    if not is_player_projectile and area is ShipPartArea:
        var part_area: ShipPartArea = area as ShipPartArea
        Game.send_command(DamageShipPartCommand.new(part_area.part_type, damage))
        should_remove = true
