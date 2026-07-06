# 应用战后选择命令
# 处理玩家选择的战后奖励
class_name ApplyPostWaveChoiceCommand extends AbstractCommand

enum ChoiceType { INSTALL_FACILITY, UPGRADE_FACILITY, REPAIR_SHIP, RECRUIT_CREW }

var choice_type: int
var extra_data: Dictionary

func _init(_choice_type: int, _extra_data: Dictionary = {}) -> void:
    choice_type = _choice_type
    extra_data = _extra_data

func execute() -> void:
    var ship_model: ShipModel = get_model("ShipModel") as ShipModel
    var player_model: PlayerModel = get_model("PlayerModel") as PlayerModel
    var damage_utility: DamageUtility = get_utility("DamageUtility") as DamageUtility

    match choice_type:
        ChoiceType.INSTALL_FACILITY:
            # 在指定空闲格子安装设施
            var part_type: int = extra_data.get("part_type", ShipTypeData.PartType.BOW)
            var slot_index: int = extra_data.get("slot_index", 0)
            var facility_type: int = extra_data.get("facility_type", FacilityData.FacilityType.SWIVEL_GUN)
            var slots: Array = ship_model.parts[part_type]["grid_slots"]
            if slot_index >= 0 and slot_index < slots.size() and slots[slot_index]["enabled"]:
                slots[slot_index]["facility_type"] = facility_type
                slots[slot_index]["facility_level"] = 1

        ChoiceType.UPGRADE_FACILITY:
            # 升级指定格子的设施等级
            var part_type: int = extra_data.get("part_type", ShipTypeData.PartType.BOW)
            var slot_index: int = extra_data.get("slot_index", 0)
            var slots: Array = ship_model.parts[part_type]["grid_slots"]
            if slot_index >= 0 and slot_index < slots.size() and slots[slot_index]["enabled"]:
                slots[slot_index]["facility_level"] += 1

        ChoiceType.REPAIR_SHIP:
            # 修复部位结构耐久并解禁一个格子
            var part_type: int = extra_data.get("part_type", ShipTypeData.PartType.BOW)
            if ship_model.parts.has(part_type):
                var part: Dictionary = ship_model.parts[part_type]
                part["current_integrity"] = minf(part["max_integrity"],
                    part["current_integrity"] + damage_utility.calculate_repair_amount(part["max_integrity"]))
                ship_model.repair_one_slot(part_type)

        ChoiceType.RECRUIT_CREW:
            # 简化版：直接获得金币奖励（船员系统 P2 再做）
            player_model.gold.value += 20

    # 关闭战后选择状态
    player_model.post_wave_choice_pending = false
    player_model.current_choices.clear()
