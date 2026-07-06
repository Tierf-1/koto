# 战斗数据模型
# 维护波次、计时器、敌人/弹丸字典、战斗状态机等
class_name BattleModel extends AbstractModel

const NAME: String = "BattleModel"

# 战斗状态枚举
enum BattleState { MENU, PREPARING, DEFENSE, POST_WAVE_CHOICE, VICTORY, DEFEAT }

# 当前战斗状态
var state: BindableProperty = BindableProperty.new(BattleState.MENU)
# 当前波次（1~5）
var current_wave: BindableProperty = BindableProperty.new(1)
# 总波数
var total_waves: int = 5
# 当前波剩余敌人数量（用于 UI）
var remaining_enemies: BindableProperty = BindableProperty.new(0)
# 战场中的敌人字典：instance_id -> EnemyShip
var enemies: Dictionary = {}
# 战场中的弹丸字典：instance_id -> Projectile
var projectiles: Dictionary = {}
# 当前波次数据
var current_wave_data: WaveData = null
# 波次内生成计时器
var spawn_timer: float = 0.0
# 当前生成组索引
var spawn_group_index: int = 0
# 组内已生成数量
var spawned_in_group: int = 0
# 组内生成计时器
var group_spawn_timer: float = 0.0
# 战后选择是否已展示
var choice_shown: bool = false

func get_model_name() -> String:
    return NAME

func init() -> void:
    pass

# 重置战斗数据
func reset_battle() -> void:
    state.value = BattleState.PREPARING
    current_wave.value = 1
    remaining_enemies.value = 0
    enemies.clear()
    projectiles.clear()
    current_wave_data = null
    spawn_timer = 0.0
    spawn_group_index = 0
    spawned_in_group = 0
    group_spawn_timer = 0.0
    choice_shown = false
