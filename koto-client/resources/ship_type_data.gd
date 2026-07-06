# 船型数据资源
# 定义不同船型的名称、部位布局、速度、血量、帆力上限等基础属性
class_name ShipTypeData extends Resource

@export var ship_name: String = "轻型快船"      # 船型名称
@export var description: String = ""             # 简短描述
@export var grid_layout: Dictionary = {}         # 部位 -> 格子坐标列表
@export var base_speed: float = 120.0            # 基础移动速度（像素/秒）
@export var base_health: float = 100.0           # 核心区基础血量
@export var structural_integrity: float = 100.0  # 各部位结构耐久上限
@export var sail_power_max: float = 100.0        # 帆力上限
@export var sail_regen: float = 15.0             # 帆力恢复速度（点/秒）
@export var turn_speed: float = 90.0             # 转向速度（度/秒）
@export var size_radius: float = 40.0            # 船只碰撞半径
@export var starting_gold: int = 0               # 开局金币

# 部位类型常量
enum PartType { BOW, PORT, STARBOARD, CORE }
