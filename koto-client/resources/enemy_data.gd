# 敌人数据资源
# 定义敌人的名称、血量、速度、伤害、尺寸、金币奖励等属性
class_name EnemyData extends Resource

@export var enemy_name: String = "敌船"   # 敌人名称
@export var enemy_type: int = EnemyType.SMALL  # 敌人类型
@export var health: float = 30.0             # 血量
@export var speed: float = 60.0              # 移动速度（像素/秒）
@export var damage: float = 8.0              # 对船体部位伤害
@export var attack_range: float = 60.0       # 攻击距离
@export var attack_cooldown: float = 1.5     # 攻击间隔（秒）
@export var size_radius: float = 16.0        # 碰撞半径
@export var gold_reward: int = 5             # 击杀金币奖励
@export var color: Color = Color.RED         # 视觉颜色
@export var is_boss: bool = false            # 是否为 Boss

# 敌人类型常量
enum EnemyType { SMALL, MEDIUM, LARGE, BOSS }
