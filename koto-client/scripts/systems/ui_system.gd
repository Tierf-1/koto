# UI 系统
# 管理 UI 根节点与面板切换（主菜单、HUD、战后选择、结算）
class_name UISystem extends AbstractSystem

const NAME: String = "UISystem"

# UI 容器节点
var ui_root: CanvasLayer = null

func get_system_name() -> String:
    return NAME

func init() -> void:
    pass

# 显示指定 UI 面板
func show_panel(panel_name: String) -> void:
    if ui_root == null:
        return
    for child in ui_root.get_children():
        child.visible = (child.name == panel_name)
