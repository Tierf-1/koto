# 战斗系统
# 负责波次管理、敌人刷新、胜负判定、战后选择生成
class_name BattleSystem extends AbstractSystem

const NAME: String = "BattleSystem"

# 战场根节点（用于获取屏幕尺寸等）
var battle_root: Node2D = null

func get_system_name() -> String:
    return NAME

func init() -> void:
    pass

func _process(delta: float) -> void:
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    var player_model: PlayerModel = get_model("PlayerModel") as PlayerModel

    match battle_model.state.value:
        BattleModel.BattleState.PREPARING:
            _on_preparing(delta)
        BattleModel.BattleState.DEFENSE:
            _on_defense(delta)
        BattleModel.BattleState.POST_WAVE_CHOICE:
            _on_post_wave_choice()
        BattleModel.BattleState.VICTORY, BattleModel.BattleState.DEFEAT:
            pass

# 加载指定波次数据
func load_wave(wave_index: int) -> void:
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    battle_model.current_wave.value = wave_index
    battle_model.current_wave_data = _create_wave_data(wave_index)
    battle_model.spawn_group_index = 0
    battle_model.spawned_in_group = 0
    battle_model.group_spawn_timer = 0.0
    battle_model.choice_shown = false

    if wave_index == 1:
        battle_model.state.value = BattleModel.BattleState.PREPARING
        battle_model.spawn_timer = battle_model.current_wave_data.preparation_time
    else:
        battle_model.state.value = BattleModel.BattleState.DEFENSE
        battle_model.spawn_timer = 0.0

# 创建波次数据
func _create_wave_data(wave_index: int) -> WaveData:
    var wave: WaveData = WaveData.new()
    wave.wave_index = wave_index
    wave.preparation_time = 3.0

    if wave_index == 5:
        # Boss 波
        wave.is_boss_wave = true
        var boss_group: WaveData.EnemyGroup = WaveData.EnemyGroup.new()
        boss_group.enemy_data = _create_enemy_data(EnemyData.EnemyType.BOSS)
        boss_group.count = 1
        boss_group.spawn_interval = 0.0
        wave.enemy_groups.append(boss_group)
        return wave

    # 普通波：根据波次增加敌人数量与种类
    var small_count: int = 3 + wave_index
    var medium_count: int = maxi(0, wave_index - 1)
    var large_count: int = 1 if wave_index >= 3 else 0

    if small_count > 0:
        var group: WaveData.EnemyGroup = WaveData.EnemyGroup.new()
        group.enemy_data = _create_enemy_data(EnemyData.EnemyType.SMALL)
        group.count = small_count
        group.spawn_interval = 0.8
        wave.enemy_groups.append(group)
    if medium_count > 0:
        var group: WaveData.EnemyGroup = WaveData.EnemyGroup.new()
        group.enemy_data = _create_enemy_data(EnemyData.EnemyType.MEDIUM)
        group.count = medium_count
        group.spawn_interval = 1.2
        wave.enemy_groups.append(group)
    if large_count > 0:
        var group: WaveData.EnemyGroup = WaveData.EnemyGroup.new()
        group.enemy_data = _create_enemy_data(EnemyData.EnemyType.LARGE)
        group.count = large_count
        group.spawn_interval = 1.5
        wave.enemy_groups.append(group)

    return wave

# 创建敌人数据
func _create_enemy_data(enemy_type: int) -> EnemyData:
    var data: EnemyData = EnemyData.new()
    data.enemy_type = enemy_type
    match enemy_type:
        EnemyData.EnemyType.SMALL:
            data.enemy_name = "小型私掠船"
            data.health = 25.0
            data.speed = 90.0
            data.damage = 6.0
            data.attack_range = 55.0
            data.attack_cooldown = 1.2
            data.size_radius = 14.0
            data.gold_reward = 5
            data.color = Color.CORAL
        EnemyData.EnemyType.MEDIUM:
            data.enemy_name = "中型税务艇"
            data.health = 55.0
            data.speed = 65.0
            data.damage = 10.0
            data.attack_range = 65.0
            data.attack_cooldown = 1.5
            data.size_radius = 20.0
            data.gold_reward = 10
            data.color = Color.ORANGE_RED
        EnemyData.EnemyType.LARGE:
            data.enemy_name = "大型巡防舰"
            data.health = 120.0
            data.speed = 45.0
            data.damage = 18.0
            data.attack_range = 75.0
            data.attack_cooldown = 2.0
            data.size_radius = 28.0
            data.gold_reward = 20
            data.color = Color.DARK_RED
        EnemyData.EnemyType.BOSS:
            data.enemy_name = "铁面税务舰"
            data.health = 400.0
            data.speed = 35.0
            data.damage = 25.0
            data.attack_range = 90.0
            data.attack_cooldown = 1.8
            data.size_radius = 45.0
            data.gold_reward = 100
            data.color = Color.PURPLE
            data.is_boss = true
    return data

func _on_preparing(delta: float) -> void:
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    battle_model.spawn_timer -= delta
    if battle_model.spawn_timer <= 0.0:
        battle_model.state.value = BattleModel.BattleState.DEFENSE
        battle_model.spawn_timer = 0.0

func _on_defense(delta: float) -> void:
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    var wave: WaveData = battle_model.current_wave_data
    if wave == null:
        return

    # 按组生成敌人
    if battle_model.spawn_group_index < wave.enemy_groups.size():
        var group: WaveData.EnemyGroup = wave.enemy_groups[battle_model.spawn_group_index]
        battle_model.group_spawn_timer -= delta
        if battle_model.group_spawn_timer <= 0.0:
            if battle_model.spawned_in_group < group.count:
                _spawn_one_enemy(group.enemy_data)
                battle_model.spawned_in_group += 1
                battle_model.group_spawn_timer = group.spawn_interval
            else:
                battle_model.spawn_group_index += 1
                battle_model.spawned_in_group = 0
                battle_model.group_spawn_timer = 0.0

    # 检查本波是否结束
    if battle_model.spawn_group_index >= wave.enemy_groups.size() and battle_model.enemies.is_empty():
        if battle_model.current_wave.value >= battle_model.total_waves:
            Game.send_command(EndBattleCommand.new(true))
        else:
            battle_model.state.value = BattleModel.BattleState.POST_WAVE_CHOICE

func _on_post_wave_choice() -> void:
    var battle_model: BattleModel = get_model("BattleModel") as BattleModel
    var player_model: PlayerModel = get_model("PlayerModel") as PlayerModel

    if not battle_model.choice_shown:
        battle_model.choice_shown = true
        player_model.post_wave_choice_pending = true
        _generate_post_wave_choices()

    # 如果玩家已做出选择，进入下一波
    if not player_model.post_wave_choice_pending and battle_model.state.value == BattleModel.BattleState.POST_WAVE_CHOICE:
        load_wave(battle_model.current_wave.value + 1)

# 生成战后四选一选项
func _generate_post_wave_choices() -> void:
    var player_model: PlayerModel = get_model("PlayerModel") as PlayerModel
    var ship_model: ShipModel = get_model("ShipModel") as ShipModel

    var choices: Array[Dictionary] = []

    # 选项1：安装设施
    var empty_slots: Array = []
    for part_type in ship_model.parts.keys():
        var slots: Array = ship_model.parts[part_type]["grid_slots"]
        for i in range(slots.size()):
            if slots[i]["enabled"] and slots[i]["facility_type"] < 0:
                empty_slots.append({"part_type": part_type, "slot_index": i})
    if not empty_slots.is_empty():
        var target_slot: Dictionary = empty_slots.pick_random()
        choices.append({
            "type": ApplyPostWaveChoiceCommand.ChoiceType.INSTALL_FACILITY,
            "title": "安装回旋炮",
            "desc": "在空闲格子安装一门回旋炮",
            "extra": {
                "part_type": target_slot["part_type"],
                "slot_index": target_slot["slot_index"],
                "facility_type": FacilityData.FacilityType.SWIVEL_GUN
            }
        })

    # 选项2：升级设施
    var upgradable_slots: Array = []
    for part_type in ship_model.parts.keys():
        var slots: Array = ship_model.parts[part_type]["grid_slots"]
        for i in range(slots.size()):
            if slots[i]["enabled"] and slots[i]["facility_type"] >= 0:
                upgradable_slots.append({"part_type": part_type, "slot_index": i})
    if not upgradable_slots.is_empty():
        var target_slot: Dictionary = upgradable_slots.pick_random()
        choices.append({
            "type": ApplyPostWaveChoiceCommand.ChoiceType.UPGRADE_FACILITY,
            "title": "升级设施",
            "desc": "提升一门炮台的伤害与射速",
            "extra": {
                "part_type": target_slot["part_type"],
                "slot_index": target_slot["slot_index"]
            }
        })

    # 选项3：修复船体
    var damaged_parts: Array = []
    for part_type in ship_model.parts.keys():
        var part: Dictionary = ship_model.parts[part_type]
        if part["current_integrity"] < part["max_integrity"]:
            damaged_parts.append(part_type)
    if not damaged_parts.is_empty():
        var target_part: int = damaged_parts.pick_random()
        choices.append({
            "type": ApplyPostWaveChoiceCommand.ChoiceType.REPAIR_SHIP,
            "title": "紧急维修",
            "desc": "恢复一个部位的结构耐久并修复一格",
            "extra": {"part_type": target_part}
        })

    # 选项4：招募船员（保底选项）
    choices.append({
        "type": ApplyPostWaveChoiceCommand.ChoiceType.RECRUIT_CREW,
        "title": "招募水手",
        "desc": "获得 20 金币补助",
        "extra": {}
    })

    player_model.current_choices = choices

# 在屏幕外生成一个敌人
func _spawn_one_enemy(enemy_data: EnemyData) -> void:
    var ship_model: ShipModel = get_model("ShipModel") as ShipModel
    var spawn_pos: Vector2 = _random_spawn_position(ship_model.ship_position)
    Game.send_command(SpawnEnemyCommand.new(enemy_data, spawn_pos))

func _random_spawn_position(center: Vector2) -> Vector2:
    var angle: float = randf() * TAU
    var radius: float = 500.0
    return center + Vector2(cos(angle), sin(angle)) * radius
