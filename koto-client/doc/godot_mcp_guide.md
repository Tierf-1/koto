# Godot MCP Server 使用指南

> 插件位置：`koto-client/addons/godot_mcp/`  
> 版本：`1.0.0`  
> 适用 Godot 版本：`4.x`

---

## 1. 概述

Godot MCP Server 是一个基于 **MCP（Model Context Protocol）**协议的 Godot 编辑器插件，通过 HTTP + JSON-RPC 2.0 暴露大量编辑器操作能力，使 AI 能够直接控制 Godot 编辑器进行场景管理、节点操作、脚本生成、资源管理等开发工作。

### 1.1 核心特性

- 协议：HTTP + JSON-RPC 2.0（MCP 2024-11-05）
- 默认端点：`http://127.0.0.1:3000/mcp`
- 工具数量：21 个工具类，49+ 个工具名
- 设置文件：`user://godot_mcp_settings.json`
- 支持自动启动、调试模式、多语言（i18n）

### 1.2 加载流程

1. `_enter_tree()` 读取 `godot_mcp_settings.json`。
2. 初始化 `MCPLocalization` 单例。
3. 创建 `MCPServer` 子节点并 `initialize(port, host, debug_mode)`。
4. 注册全部 21 个工具类。
5. 构建 Editor Dock（服务器、工具开关、配置三个 Tab）。
6. 若 `auto_start` 为 true，则自动启动 HTTP 服务。

### 1.3 MCP 端点

| 端点 | 说明 |
|---|---|
| `POST /mcp` | 标准 JSON-RPC，支持 `initialize`、`tools/list`、`tools/call`、`ping` |
| `GET /health` | 健康检查 |
| `GET /api/tools` | 返回完整工具列表 |
| `OPTIONS` | CORS 预检 |

---

## 2. 请求/响应格式

### 2.1 请求示例

```json
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "node_property",
    "arguments": {
      "action": "set",
      "path": "Player",
      "property": "position",
      "value": {"x": 100, "y": 200}
    }
  },
  "id": 1
}
```

### 2.2 响应示例

```json
{
  "jsonrpc": "2.0",
  "result": {
    "content": [
      {
        "type": "text",
        "text": "{\"success\": true, \"data\": {...}}"
      }
    ],
    "isError": false
  },
  "id": 1
}
```

注意：所有返回都包装在 `result.content[0].text` 中，`isError` 始终为 `false`；错误以 `{"success": false, "error": "..."}` 的形式出现在 `text` 内部。

### 2.3 工具命名规范

- 工具名统一为 **`<category>_<action>`**，例如：
  - `node_property`
  - `scene_management`
  - `script_manage`
- 每个工具的参数都是一个 JSON 对象，通常包含 `"action"` 字段来指定子操作。

---

## 3. 完整工具清单

### 3.1 `scene` 场景管理（`scene_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `scene_management` | `get_current`, `open`, `save`, `save_as`, `create`, `close`, `reload` |
| `scene_hierarchy` | `get_tree`, `get_selected`, `select` |
| `scene_run` | `play_main`, `play_current`, `play_custom`, `stop` |

### 3.2 `node` 节点操作（`node_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `node_query` | `find_by_name`, `find_by_type`, `find_children`, `get_info`, `get_children`, `get_path_to`, `tree_string` |
| `node_lifecycle` | `create`, `delete`, `duplicate`, `instantiate`, `replace`, `request_ready` |
| `node_transform` | `set_position`, `set_rotation`, `set_scale`, `move`, `rotate`, `look_at`, `reset` |
| `node_property` | `get`, `set`, `list`, `reset`, `revert` |
| `node_hierarchy` | `reparent`, `reorder`, `move_up`, `move_down`, `move_to_front`, `move_to_back`, `set_owner` |
| `node_signal` | `list`, `connect`, `disconnect`, `emit`, `add_user_signal`, `remove_user_signal` |
| `node_group` | `list`, `add`, `remove`, `is_in`, `get_nodes`, `call_group`, `set_group` |
| `node_process` | `set_process`, `set_physics_process`, `set_process_input`, `set_process_mode`, `set_process_priority` |
| `node_metadata` | `get`, `set`, `has`, `remove`, `list` |
| `node_call` | `call`, `call_deferred`, `propagate_call`, `has_method`, `get_method_list` |
| `node_visibility` | `show`, `hide`, `toggle`, `is_visible`, `set_z_index`, `set_y_sort`, `set_modulate`, `set_self_modulate`, `set_visibility_layer` |
| `node_physics` | `get_collision_info`, `set_collision_layer`, `set_collision_mask`, `set_collision_layer_value`, `set_collision_mask_value`, `apply_impulse`, `apply_force`, `apply_torque`, `set_linear_velocity`, `set_angular_velocity` |

### 3.3 `script` 脚本管理（`script_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `script_manage` | `create`, `read`, `write`, `get_info`, `delete` |
| `script_attach` | `attach`, `detach`, `get_attached`, `create_and_attach` |
| `script_edit` | `add_function`, `remove_function`, `add_variable`, `add_signal`, `add_export`, `get_functions`, `get_variables` |
| `script_open` | `open`, `open_at_line`, `get_open_scripts` |

### 3.4 `filesystem` 文件系统（`filesystem_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `filesystem_directory` | `list`, `create`, `delete`, `exists`, `get_files` |
| `filesystem_file` | `read`, `write`, `append`, `delete`, `exists`, `copy`, `move`, `get_info` |
| `filesystem_json` | `read`, `write`, `get_value`, `set_value` |
| `filesystem_search` | `find_files`, `grep`, `find_and_replace` |

### 3.5 `project` 项目设置（`project_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `project_info` | `get_info`, `get_settings`, `get_features`, `get_export_presets` |
| `project_settings` | `set`, `reset`, `list_category` |
| `project_input` | `list_actions`, `get_action`, `add_action`, `remove_action`, `add_binding`, `remove_binding` |
| `project_autoload` | `list`, `add`, `remove` |

### 3.6 `editor` 编辑器控制（`editor_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `editor_status` | `get_info`, `set_main_screen`, `set_distraction_free` |
| `editor_settings` | `get`, `set`, `list_category` |
| `editor_undo_redo` | `create_action`, `commit`, `add_do_property`, `add_undo_property`, `add_do_method`, `add_undo_method` |
| `editor_notification` | `toast`, `popup`, `confirm`（大多 fallback 到 `print`/`push_warning`） |
| `editor_inspector` | `edit_object`, `get_edited`, `inspect_resource` |
| `editor_filesystem` | `select_file`, `get_selected`, `get_current_path`, `scan`, `reimport` |
| `editor_plugin` | `list`, `is_enabled`, `enable`, `disable` |

### 3.7 `debug` 调试（`debug_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `debug_log` | `print`, `warning`, `error`, `rich` |
| `debug_performance` | `get_fps`, `get_memory`, `get_monitors`, `get_render_info` |
| `debug_profiler` | `start`, `stop`, `is_active`（占位实现） |
| `debug_class_db` | `get_class_list`, `get_class_info`, `get_class_methods`, `get_class_properties`, `get_class_signals`, `get_inheriters`, `class_exists` |

### 3.8 `resource` 资源管理（`resource_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `resource_query` | `list`, `search`, `get_info`, `get_dependencies` |
| `resource_manage` | `create`, `copy`, `move`, `delete`, `reload` |
| `resource_texture` | `get_info`, `list_all`, `assign_to_node` |

### 3.9 `ui` UI/主题（`ui_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `ui_theme` | `create`, `set_color`, `set_constant`, `set_font`, `set_font_size`, `set_stylebox`, `clear`, `copy_default`, `assign_to_node` |
| `ui_control` | `get_layout`, `set_anchor`, `set_anchor_preset`, `set_margins`, `set_size_flags`, `set_min_size`, `set_focus_mode`, `set_mouse_filter` |

### 3.10 `animation` 动画系统（`animation_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `animation_player` | `list`, `play`, `stop`, `pause`, `seek`, `get_current`, `set_speed` |
| `animation_animation` | `create`, `delete`, `duplicate`, `rename`, `get_info`, `set_length`, `set_loop` |
| `animation_track` | `list`, `add_property_track`, `add_method_track`, `remove_track`, `add_key`, `remove_key` |
| `animation_tween` | `info`, `property` |
| `animation_tree` | `create`, `get`, `set_active`, `set_root`, `set_player`, `set_parameter`, `get_parameters` |
| `animation_state_machine` | `add_state`, `remove_state`, `add_transition`, `remove_transition`, `set_start`, `set_end`, `list_states`, `list_transitions`, `travel`, `get_current` |
| `animation_blend_space` | `add_point`, `remove_point`, `set_blend_mode`, `get_points`, `set_min_max`, `set_snap`, `triangulate` |
| `animation_blend_tree` | `add_node`, `remove_node`, `connect`, `disconnect`, `set_position`, `list_nodes`, `set_node_parameter` |

### 3.11 `material` 材质与网格（`material_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `material_material` | `create`, `get_info`, `set_property`, `get_property`, `list_properties`, `assign_to_node`, `duplicate`, `save` |
| `material_mesh` | `get_info`, `list_surfaces`, `get_surface_material`, `set_surface_material`, `create_primitive`, `get_aabb` |

### 3.12 `shader` 着色器（`shader_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `shader_shader` | `create`, `read`, `write`, `get_info`, `get_uniforms`, `set_default` |
| `shader_shader_material` | `create`, `get_info`, `set_shader`, `get_param`, `set_param`, `list_params`, `assign_to_node` |

### 3.13 `lighting` 灯光与环境（`lighting_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `lighting_light` | `create`, `get_info`, `set_color`, `set_energy`, `set_shadow`, `set_range`, `set_angle`, `set_bake_mode`, `list` |
| `lighting_environment` | `create`, `get_info`, `set_background`, `set_background_color`, `set_ambient`, `set_fog`, `set_glow`, `set_ssao`, `set_ssr`, `set_sdfgi`, `set_tonemap`, `set_adjustments` |
| `lighting_sky` | `create`, `get_info`, `set_procedural`, `set_physical`, `set_panorama`, `set_radiance_size`, `set_process_mode` |

### 3.14 `particle` 粒子（`particle_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `particle_particles` | `create`, `get_info`, `set_emitting`, `restart`, `set_amount`, `set_lifetime`, `set_one_shot`, `set_explosiveness`, `set_randomness`, `set_speed_scale`, `set_draw_order`, `convert_to_cpu` |
| `particle_particle_material` | `create`, `get_info`, `set_direction`, `set_spread`, `set_gravity`, `set_velocity`, `set_angular_velocity`, `set_orbit_velocity`, `set_linear_accel`, `set_radial_accel`, `set_tangential_accel`, `set_damping`, `set_scale`, `set_color`, `set_emission_shape`, `set_emission_sphere`, `set_emission_box` |

### 3.15 `geometry` 3D 几何体（`geometry_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `geometry_csg` | `create`, `get_info`, `set_operation`, `set_material`, `set_size`, `set_use_collision`, `bake_mesh`, `list` |
| `geometry_gridmap` | `create`, `get_info`, `set_mesh_library`, `get_cell`, `set_cell`, `erase_cell`, `clear`, `get_used_cells`, `get_used_cells_by_item`, `set_cell_size` |
| `geometry_multimesh` | `create`, `get_info`, `set_mesh`, `set_instance_count`, `set_transform`, `set_color`, `set_custom_data`, `set_visible_count`, `populate_random`, `clear` |

### 3.16 `tilemap` 瓦片地图（`tilemap_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `tilemap_tileset` | `get_info`, `list_sources`, `get_source`, `list_tiles`, `get_tile_data` |
| `tilemap_tilemap` | `get_info`, `get_cell`, `set_cell`, `erase_cell`, `fill_rect`, `clear_layer`, `get_used_cells`, `get_used_rect` |

### 3.17 `physics` 物理（`physics_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `physics_physics_body` | `create`, `get_info`, `set_mode`, `set_mass`, `set_gravity_scale`, `set_linear_velocity`, `set_angular_velocity`, `apply_force`, `apply_impulse`, `set_layers`, `set_mask`, `freeze` |
| `physics_collision_shape` | `create`, `get_info`, `set_shape`, `set_disabled`, `create_box`, `create_sphere`, `create_capsule`, `create_cylinder`, `create_polygon`, `set_size`, `make_convex_from_siblings` |
| `physics_physics_joint` | `create`, `get_info`, `set_nodes`, `set_param`, `get_param` |
| `physics_physics_query` | `raycast`, `shape_cast`, `point_check`, `intersect_shape`, `get_rest_info`, `list_bodies_in_area` |

### 3.18 `navigation` 导航（`navigation_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `navigation_navigation` | `get_map_info`, `list_regions`, `list_agents`, `bake_mesh`, `get_path`, `set_agent_target`, `get_agent_info`, `set_region_enabled`, `set_agent_enabled` |

### 3.19 `audio` 音频（`audio_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `audio_bus` | `list`, `get_info`, `add`, `remove`, `set_volume`, `set_mute`, `set_solo`, `set_bypass`, `add_effect`, `remove_effect`, `get_effect`, `set_effect_enabled` |
| `audio_player` | `list`, `get_info`, `play`, `stop`, `pause`, `seek`, `set_volume`, `set_pitch`, `set_bus`, `set_stream` |

### 3.20 `signal` 信号（`signal_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `signal_signal` | `list`, `get_info`, `list_connections`, `connect`, `disconnect`, `disconnect_all`, `emit`, `is_connected`, `list_all_connections` |

### 3.21 `group` 分组（`group_tools.gd`）

| 工具名 | 主要 actions |
|---|---|
| `group_group` | `list`, `add`, `remove`, `is_in`, `get_nodes`, `call_group`, `set_group` |

---

## 4. 通用类型转换与路径规则

### 4.1 自动类型转换

`base_tools.gd` 会自动将 JSON 转换为 Godot 类型：

| JSON | Godot 类型 |
|---|---|
| `{"x": ..., "y": ...}` | `Vector2` / `Vector2i` |
| `{"x": ..., "y": ..., "z": ...}` | `Vector3` / `Vector3i` |
| `{"x": ..., "y": ..., "z": ..., "w": ...}` | `Vector4` |
| `{"r": ..., "g": ..., "b": ..., "a": ...}` | `Color` |
| `{"position": {...}, "size": {...}}` | `Rect2` / `Rect2i` |
| `res://...` 字符串 | 自动 `load()` 为 `Resource` |

枚举属性可用字符串名称或整数值设置；JSON 字符串若看起来像 JSON 对象/数组，会先被解析。

### 4.2 路径规则

- **节点路径**：相对于当前编辑场景根节点，例如 `Player`、`Player/Sprite2D`。
- **文件/资源路径**：统一使用 `res://` 开头；若省略，多数工具会自动补全。
- **保存路径**：材质/网格/着色器等会默认追加 `.tres`。

---

## 5. 已知限制与注意事项

| 限制点 | 说明 |
|---|---|
| 必须打开 Godot 项目 | 很多节点操作依赖当前编辑场景根节点。 |
| `scene_management.close` | 直接返回 `not supported`。 |
| `debug_profiler` | 占位实现，仅返回提示信息。 |
| `editor_notification` 的 toast/popup/confirm | 大多 fallback 到 `print` 或 `push_warning`。 |
| `project_autoload.reorder` | 描述存在，未实现。 |
| `physics_query` 部分动作 | `shape_cast`、`intersect_shape`、`get_rest_info` 未实现。 |
| `animation_state_machine.set_start/set_end` | `set_start` 实际设置 graph offset；`set_end` 仅做标记说明。 |
| 保存不自动触发 | 修改场景/脚本/资源后，需显式调用 `scene_management.save` 或 `filesystem_file.write`。 |
| 工具禁用机制 | `disabled_tools` 数组中的工具不会被 `tools/list` 暴露，调用会返回错误。 |
| Undo/Redo 跨工具状态 | `editor_undo_redo` 使用单例临时变量记录当前 action name，未做并发保护。 |

---

## 6. MCP 客户端配置示例

### 6.1 Trae / Cursor / Windsurf（`mcp.json`）

```json
{
  "mcpServers": {
    "godot-mcp": {
      "url": "http://127.0.0.1:3000/mcp"
    }
  }
}
```

### 6.2 Claude / Codex / Gemini CLI

```bash
claude mcp add godot-mcp http://127.0.0.1:3000/mcp
```

---

## 7. AI 使用提示词（可直接加入 System Prompt）

```text
You are an AI assistant controlling a Godot 4 project through the Godot MCP Server.

CRITICAL RULES:
1. Tool names follow the pattern <category>_<action>, e.g. node_property, scene_management, script_manage.
2. Always provide an "action" key in the arguments object to select the sub-operation.
3. Use scene_hierarchy.get_tree or node_query.tree_string first to understand the scene before modifying nodes.
4. Before changing a node's property, call node_property.list to inspect available properties and their types.
5. All file/resource paths must use res:// format. If a path is omitted, many tools will auto-prefix res://.
6. Node paths are relative to the current edited scene root. Examples: Player, Player/Sprite2D.
7. After creating a script, attach it with script_attach.attach or script_attach.create_and_attach.
8. Vector2/3/4 and Color values are passed as JSON objects: {"x":0,"y":0}, {"r":1,"g":1,"b":1,"a":1}.
9. Save scenes explicitly with scene_management.save after making changes.
10. If a tool returns success: false, read the error and hints fields and adjust your next call.

WORKFLOW:
- Inspect → Plan → Modify → Save → Verify.

When asked to create/edit content, prefer calling tools instead of describing the code.
```
