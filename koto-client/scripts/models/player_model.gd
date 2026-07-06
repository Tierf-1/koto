# 玩家数据模型
# 维护本局玩家的金币、战后选择状态等数据
class_name PlayerModel extends AbstractModel

const NAME: String = "PlayerModel"

# 本局金币（BindableProperty，UI 可订阅）
var gold: BindableProperty = BindableProperty.new(0)
# 当前战后选择是否已完成
var post_wave_choice_pending: bool = false
# 当前战后选择选项（由 BattleSystem 生成）
var current_choices: Array[Dictionary] = []
# 本局击杀数
var kill_count: int = 0
# 本局统计：造成的总伤害
var total_damage_dealt: float = 0.0

func get_model_name() -> String:
    return NAME

func init() -> void:
    pass

# 重置本局数据
func reset(starting_gold: int = 0) -> void:
    gold.value = starting_gold
    post_wave_choice_pending = false
    current_choices.clear()
    kill_count = 0
    total_damage_dealt = 0.0
