# 波次数据资源
# 定义每一波的敌人配置与是否包含 Boss
class_name WaveData extends Resource

# 单组敌人配置
class EnemyGroup extends Resource:
    @export var enemy_data: EnemyData          # 敌人数据
    @export var count: int = 1                 # 生成数量
    @export var spawn_interval: float = 1.0    # 同组内生成间隔（秒）

@export var wave_index: int = 1                # 波次编号
@export var enemy_groups: Array[EnemyGroup] = []  # 本波敌人组
@export var is_boss_wave: bool = false         # 是否为 Boss 波
@export var preparation_time: float = 3.0      # 开局准备时间
