# 设施（炮台）数据资源
# 定义炮台的伤害、射程、射速、射击模式等属性
class_name FacilityData extends Resource

@export var facility_name: String = "设施"   # 设施名称
@export var facility_type: int = FacilityType.SWIVEL_GUN  # 设施类型
@export var damage: float = 10.0              # 单次伤害
@export var fire_rate: float = 1.0            # 射速（发/秒）
@export var range: float = 250.0              # 射程（像素）
@export var projectile_speed: float = 400.0   # 弹丸飞行速度
@export var can_rotate: bool = true           # 是否可自动转向目标
@export var fire_angle_deg: float = 360.0     # 可射击角度范围（以朝前为0°）
@export var color: Color = Color.WHITE        # 视觉颜色
@export var projectile_color: Color = Color.YELLOW  # 弹丸颜色

# 设施类型常量
enum FacilityType { SWIVEL_GUN, HEAVY_CANNON, REPAIR_STATION }
