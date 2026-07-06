# 船体部位碰撞区
# 用于敌人炮弹命中不同部位
class_name ShipPartArea extends Area2D

var part_type: int = ShipTypeData.PartType.CORE
var part_color: Color = Color.WHITE

@onready var _collision_shape: CollisionShape2D = CollisionShape2D.new()
@onready var _visual: Polygon2D = Polygon2D.new()

func _ready() -> void:
    var shape: CircleShape2D = CircleShape2D.new()
    shape.radius = 20.0
    _collision_shape.shape = shape
    add_child(_collision_shape)

    _visual.polygon = PackedVector2Array([
        Vector2(-18, -18), Vector2(18, -18), Vector2(18, 18), Vector2(-18, 18)
    ])
    _visual.color = part_color
    _visual.modulate = Color(1, 1, 1, 0.3)
    add_child(_visual)

func setup(_part_type: int, _color: Color, _radius: float) -> void:
    part_type = _part_type
    part_color = _color
    if _collision_shape.shape != null:
        (_collision_shape.shape as CircleShape2D).radius = _radius
    _visual.color = part_color
