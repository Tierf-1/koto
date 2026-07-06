# 玩家船只实体
# 负责根据 ShipModel 绘制船体、部位、格子与炮台
class_name PlayerShip extends Node2D

# 部位颜色配置
const PART_COLORS: Dictionary = {
    ShipTypeData.PartType.BOW: Color.SKY_BLUE,
    ShipTypeData.PartType.PORT: Color.SEA_GREEN,
    ShipTypeData.PartType.STARBOARD: Color.SEA_GREEN,
    ShipTypeData.PartType.CORE: Color.GOLD
}

# 部位碰撞区字典：part_type -> ShipPartArea
var part_areas: Dictionary = {}
# 格子可视化节点字典：slot_key -> Polygon2D
var slot_visuals: Dictionary = {}
# 炮台可视化节点字典：slot_key -> Polygon2D
var facility_visuals: Dictionary = {}

@onready var _ship_body: Polygon2D = Polygon2D.new()

func _ready() -> void:
    # 初始化船体外观
    add_child(_ship_body)
    _ship_body.color = Color(0.2, 0.35, 0.5, 0.8)
    _ship_body.z_index = 1

    # 订阅 ShipModel 变化，刷新外观
    var ship_model: ShipModel = Game.get_model("ShipModel") as ShipModel
    ship_model.core_health.register_with_init_value(func(_hp: float):
        _refresh_ship_visuals()
    ).un_register_when_node_exiting_tree(self)

    # 延迟初始化，等待 ShipModel setup_ship 完成
    call_deferred("_initialize_ship")

func _process(_delta: float) -> void:
    # 每帧同步船体外观（格子受损、炮台安装等）
    _refresh_ship_visuals()

# 初始化船体部位与格子
func _initialize_ship() -> void:
    var ship_model: ShipModel = Game.get_model("ShipModel") as ShipModel
    if ship_model.current_ship_type == null:
        return

    # 清除旧节点
    for area in part_areas.values():
        area.queue_free()
    part_areas.clear()
    for visual in slot_visuals.values():
        visual.queue_free()
    slot_visuals.clear()
    for visual in facility_visuals.values():
        visual.queue_free()
    facility_visuals.clear()

    var ship_type: ShipTypeData = ship_model.current_ship_type

    # 创建部位碰撞区（简化：核心区一个碰撞区覆盖整船）
    for part_type in ship_model.parts.keys():
        var area: ShipPartArea = ShipPartArea.new()
        area.name = "PartArea_" + str(part_type)
        area.part_type = part_type
        area.part_color = PART_COLORS.get(part_type, Color.WHITE)
        area.setup(part_type, area.part_color, ship_type.size_radius)
        add_child(area)
        part_areas[part_type] = area

    # 创建格子可视化
    for part_type in ship_model.parts.keys():
        var slots: Array = ship_model.parts[part_type]["grid_slots"]
        for i in range(slots.size()):
            var slot: Dictionary = slots[i]
            var visual: Polygon2D = Polygon2D.new()
            visual.name = "Slot_%d_%d" % [part_type, i]
            visual.polygon = PackedVector2Array([
                Vector2(-10, -10), Vector2(10, -10), Vector2(10, 10), Vector2(-10, 10)
            ])
            visual.color = PART_COLORS.get(part_type, Color.WHITE)
            visual.position = slot["position"]
            visual.z_index = 2
            add_child(visual)
            slot_visuals[_slot_key(part_type, i)] = visual

            # 炮台可视化
            var facility_visual: Polygon2D = Polygon2D.new()
            facility_visual.name = "Facility_%d_%d" % [part_type, i]
            facility_visual.polygon = PackedVector2Array([
                Vector2(-6, -6), Vector2(6, -6), Vector2(6, 6), Vector2(-6, 6)
            ])
            facility_visual.color = Color.WHITE
            facility_visual.position = slot["position"]
            facility_visual.z_index = 3
            facility_visual.visible = false
            add_child(facility_visual)
            facility_visuals[_slot_key(part_type, i)] = facility_visual

    _refresh_ship_visuals()

# 刷新整船视觉
func _refresh_ship_visuals() -> void:
    var ship_model: ShipModel = Game.get_model("ShipModel") as ShipModel
    if ship_model.current_ship_type == null:
        return

    var ship_type: ShipTypeData = ship_model.current_ship_type

    # 绘制船体外轮廓
    var polygon_points: PackedVector2Array = []
    var radius: float = ship_type.size_radius
    for i in range(12):
        var angle: float = i * TAU / 12.0
        polygon_points.append(Vector2(cos(angle), sin(angle)) * radius)
    _ship_body.polygon = polygon_points

    # 更新部位与格子视觉
    for part_type in ship_model.parts.keys():
        var part: Dictionary = ship_model.parts[part_type]
        var integrity_ratio: float = part["current_integrity"] / part["max_integrity"]
        var slots: Array = part["grid_slots"]

        for i in range(slots.size()):
            var slot: Dictionary = slots[i]
            var key: String = _slot_key(part_type, i)

            if slot_visuals.has(key):
                var visual: Polygon2D = slot_visuals[key]
                visual.position = slot["position"]
                if not slot["enabled"]:
                    visual.color = Color.DARK_RED  # 受损禁用
                elif integrity_ratio < 0.4:
                    visual.color = PART_COLORS[part_type].darkened(0.5)
                elif integrity_ratio < 0.7:
                    visual.color = PART_COLORS[part_type].darkened(0.25)
                else:
                    visual.color = PART_COLORS[part_type]

            if facility_visuals.has(key):
                var facility_visual: Polygon2D = facility_visuals[key]
                facility_visual.position = slot["position"]
                if slot["enabled"] and slot["facility_type"] >= 0:
                    facility_visual.visible = true
                    match slot["facility_type"]:
                        FacilityData.FacilityType.SWIVEL_GUN:
                            facility_visual.color = Color.YELLOW
                        FacilityData.FacilityType.HEAVY_CANNON:
                            facility_visual.color = Color.ORANGE
                        _:
                            facility_visual.color = Color.WHITE
                else:
                    facility_visual.visible = false

# 被敌人炮弹命中（作为兜底）
func take_hit(damage: float) -> void:
    var ship_model: ShipModel = Game.get_model("ShipModel") as ShipModel
    # 随机命中一个非核心部位或核心
    var candidates: Array = []
    for part_type in ship_model.parts.keys():
        candidates.append(part_type)
    if not candidates.is_empty():
        var hit_part: int = candidates.pick_random()
        Game.send_command(DamageShipPartCommand.new(hit_part, damage))

func _slot_key(part_type: int, index: int) -> String:
    return "%d_%d" % [part_type, index]
