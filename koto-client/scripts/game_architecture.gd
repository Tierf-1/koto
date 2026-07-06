# 游戏架构入口（Autoload：Game）
# 负责注册所有 Model / System / Utility，作为全局访问点
class_name GameArchitecture extends Architecture

func init() -> void:
    # 使用 load 延迟加载模块，避免 Autoload 编译阶段循环依赖
    # 工具层（无状态通用方法）
    register_utility(load("res://scripts/utilities/math_utility.gd").new())
    register_utility(load("res://scripts/utilities/damage_utility.gd").new())

    # 数据层
    register_model(load("res://scripts/models/player_model.gd").new())
    register_model(load("res://scripts/models/battle_model.gd").new())
    register_model(load("res://scripts/models/ship_model.gd").new())

    # 系统层（业务逻辑）
    register_system(load("res://scripts/systems/input_system.gd").new())
    register_system(load("res://scripts/systems/ship_system.gd").new())
    register_system(load("res://scripts/systems/enemy_system.gd").new())
    register_system(load("res://scripts/systems/tower_system.gd").new())
    register_system(load("res://scripts/systems/battle_system.gd").new())
    register_system(load("res://scripts/systems/ui_system.gd").new())
