# Gold Island 项目 AI 辅助开发规范

> 本规范结合项目已安装的 **QFramework（Godot 版）** 与 **Godot MCP Server**，用于指导 AI 在本项目中的代码生成、场景编辑、资源管理等工作。
> 
> 文档维护遵循 `doc/README.md` 中的规范：**删除旧有文档，只保留最新的**。

---

## 1. 项目技术栈

| 项 | 说明 |
|---|---|
| 引擎 | Godot 4.5.1（`koto-client/project.godot` 声明 `4.5` features） |
| 脚本语言 | GDScript |
| 代码框架 | QFramework v0.3.107（`koto-client/addons/qframework/framework/`） |
| AI 工具 | Godot MCP Server（`koto-client/addons/godot_mcp/`，监听 `127.0.0.1:3000`） |
| 文档目录 | `doc/` |
| 设计文档目录 | `design/` |

---

## 2. 开发原则

1. **分层清晰**：状态、逻辑、工具、命令、查询各司其职。
2. **代码优先**：能用代码完成的功能，优先用 QFramework 的代码方式实现（如 FluentUI、EasyFSM）。
3. **场景操作走 MCP**：需要修改场景、节点、资源时，使用 Godot MCP Server 暴露的工具。
4. **先查后改**：操作场景/节点前，先用 `scene_hierarchy.get_tree` 或 `node_query.tree_string` 了解结构。
5. **显式保存**：修改场景、脚本、资源后，必须显式调用 `scene_management.save` 或 `filesystem_file.write`。
6. **事件注销**：所有事件订阅必须链式添加生命周期注销，防止内存泄漏。
7. **最小修改**：修复 bug 或新增功能时，只做必要的改动，不要重写无关逻辑。

---

## 3. 与 QFramework 配合的编码规范

### 3.1 目录结构

```
res://
├── scripts/
│   ├── game_architecture.gd              # Architecture Autoload
│   ├── commands/                         # 所有写操作
│   ├── queries/                          # 所有读操作
│   ├── models/                           # 游戏状态
│   ├── systems/                          # 业务逻辑/系统服务
│   ├── utilities/                        # 通用工具
│   ├── entities/                         # 场景实体（EnemyShip、CannonTower、GoldIsland 等）
│   └── main_battle_scene.gd              # 主场景脚本
├── scenes/                               # 场景文件
├── addons/                               # 插件（不要手动修改）
└── design/                               # 策划设计文档
```

### 3.2 命名规范

| 类型 | 类名 | 文件名 | NAME 常量 |
|---|---|---|---|
| Architecture | `{Name}Architecture` | `{name}_architecture.gd` | 无 |
| Command | `{Name}Command` | `{name}_command.gd` | 无 |
| Query | `{Name}Query` | `{name}_query.gd` | 无 |
| Model | `{Name}Model` | `{name}_model.gd` | `const NAME = "{Name}Model"` |
| System | `{Name}System` | `{name}_system.gd` | `const NAME = "{Name}System"` |
| Utility | `{Name}Utility` | `{name}_utility.gd` | `const NAME = "{Name}Utility"` |
| Entity | `{Name}` | `{name}.gd` | 视需要 |

示例：`PlayerModel` → `player_model.gd`，`AddCoinCommand` → `add_coin_command.gd`，`EnemyShip` → `enemy_ship.gd`。

### 3.3 Autoload 访问

`project.godot` 中 Autoload 配置为：

```ini
[autoload]
Game="*res://scripts/game_architecture.gd"
```

- 外部节点统一使用全局变量 `Game` 调用：
  ```gdscript
  Game.send_command(AddCoinCommand.new(10))
  var result = await Game.send_query(GetCoinQuery.new())
  ```
- `game_architecture.gd` 内部声明 `class_name GameArchitecture extends Architecture`。
- 为避免 Autoload 编译阶段循环依赖，`game_architecture.gd` 中使用 `load()` 而非 `preload()` 加载模块。
- **注意**：不要出现 Autoload 名称与 `class_name` 同名的情况。当前 Autoload 名为 `Game`，类名为 `GameArchitecture`，互不冲突。

### 3.4 模块职责

- **Model**：只存状态，可包含 `BindableProperty`。
- **System**：处理输入、网络、存档、定时等单一职责逻辑；System 是 Node，`_process` 会自动驱动。
- **Utility**：无状态工具方法封装。
- **Command**：所有写操作的唯一入口。
- **Query**：所有读操作的唯一入口。
- **Architecture**：Autoload，全局访问入口。

### 3.5 标准调用方式

```gdscript
# 外部节点调用
await Game.send_command(AddCoinCommand.new(10))
var coins: int = await Game.send_query(GetCoinQuery.new())

# Command/Query 内部访问 Model
var player_model: PlayerModel = get_model("PlayerModel") as PlayerModel
```

### 3.6 事件订阅规范

```gdscript
func _ready() -> void:
    var model: PlayerModel = Game.get_model("PlayerModel") as PlayerModel
    model.hp.register_with_init_value(func(hp: int):
        hp_bar.value = hp
    ).un_register_when_node_exiting_tree(self)
```

⚠️ 必须链式调用 `.un_register_when_node_exiting_tree(self)`。

### 3.7 BindableProperty 使用规范

- 赋值触发事件：`model.hp.value = 80`
- 静默赋值（不触发事件）：`model.hp.set_value_without_event(80)`
- **不要**把事件对象当作普通属性直接赋值，例如：
  ```gdscript
  # 错误
  model.on_projectile_fired = projectile
  
  # 正确
  model.on_projectile_fired.trigger(projectile)
  ```

### 3.8 UI 主题覆盖

GDScript 中修改 Control 主题常量应使用 `add_theme_constant_override`：

```gdscript
vbox.add_theme_constant_override("separation", 12)
```

不要直接赋值 `theme_override_constants/separation`。

### 3.9 禁止事项

- 禁止外部节点直接修改 Model 数据。
- 禁止在 Node 的 `_process` 中写复杂业务逻辑（放到 System）。
- 禁止复用 Command/Query 实例。
- 禁止使用已废弃的 `un_regsiter_when_node_existing_tree` 等拼写错误方法。
- 禁止把 `EasyEvent` 当普通变量直接赋值。

---

## 4. 与 Godot MCP 配合的规范

### 4.1 工具调用流程

```
Inspect（查询场景/节点） → Plan（规划操作） → Modify（调用工具修改） → Save（保存） → Verify（验证）
```

### 4.2 路径规范

- **节点路径**：相对于当前编辑场景根节点，例如 `Player`、`Player/Sprite2D`。
- **文件路径**：统一使用 `res://` 开头，例如 `res://scripts/player_model.gd`。

### 4.3 类型传递规范

- `Vector2`：`{"x": 100, "y": 200}`
- `Vector3`：`{"x": 0, "y": 0, "z": 0}`
- `Color`：`{"r": 1, "g": 1, "b": 1, "a": 1}`
- `Resource`：直接传 `res://path/to/file.ext`

### 4.4 常用工具组合

| 任务 | 推荐工具 |
|---|---|
| 查看场景结构 | `scene_hierarchy.get_tree` / `node_query.tree_string` |
| 查看节点属性 | `node_property.list` |
| 修改节点属性 | `node_property.set` |
| 创建脚本并挂载 | `script_attach.create_and_attach` |
| 读取脚本内容 | `script_manage.read` |
| 写入脚本内容 | `script_manage.write` |
| 保存场景 | `scene_management.save` |
| 运行场景 | `scene_run.play_current` / `scene_run.play_main` |
| 添加 Autoload | `project_autoload.add` |

### 4.5 注意事项

- 修改后必须显式保存。
- `scene_management.close` 未实现，不要调用。
- `debug_profiler` 是占位实现。
- 部分 `physics_query` 动作未实现。

---

## 5. AI 综合提示词（System Prompt 模板）

```text
你正在为 Gold Island（黄金岛防守）项目工作。这是一个 Godot 4.x 独立游戏项目，使用 GDScript 编写，并集成了 QFramework（Godot 版）和 Godot MCP Server。

== 通用原则 ==
1. 优先使用 QFramework 的分层架构：Model 存状态、System 处理逻辑、Utility 封装工具、Command 处理写操作、Query 处理读操作。
2. 外部节点通过 Autoload 变量 Game 调用 Command/Query：Game.send_command(...) / Game.send_query(...)。
3. 操作 Godot 编辑器场景、节点、资源时，使用 Godot MCP Server 工具。
4. 修改场景/脚本/资源后，必须显式保存。
5. 所有事件订阅必须链式添加 .un_register_when_node_exiting_tree(self)。
6. 只做最小修改，不要重写无关逻辑或测试代码。

== QFramework 编码规范 ==
- Architecture 文件 res://scripts/game_architecture.gd，class_name GameArchitecture，Autoload 名称为 Game。
- Command 类名：{Name}Command，文件 res://scripts/commands/{name}_command.gd，实现 execute()。
- Query 类名：{Name}Query，文件 res://scripts/queries/{name}_query.gd，实现 do()。
- Model 类名：{Name}Model，文件 res://scripts/models/{name}_model.gd，必须 const NAME = "{Name}Model" 并实现 get_model_name()。
- System 类名：{Name}System，文件 res://scripts/systems/{name}_system.gd，必须 const NAME = "{Name}System" 并实现 get_system_name()。
- Utility 类名：{Name}Utility，文件 res://scripts/utilities/{name}_utility.gd，必须 const NAME = "{Name}Utility" 并实现 get_utility_name()。
- 实体类放在 res://scripts/entities/，例如 EnemyShip、CannonTower、GoldIsland。
- 可变状态使用 BindableProperty；UI 使用 register_with_init_value 订阅并在节点退出时注销。
- Command/Query 每次 new 新实例，禁止复用。
- 不要把事件对象（EasyEvent / BindableProperty 的 register 对象）当普通变量直接赋值；触发事件用 .trigger(...)。

== Godot MCP 使用规范 ==
- 工具名格式：<category>_<action>，如 node_property、scene_management、script_manage。
- 参数中必须包含 "action" 字段指定子操作。
- 节点路径相对于当前编辑场景根节点；文件路径使用 res:// 开头。
- Vector2/3 传 {"x":0,"y":0}；Color 传 {"r":1,"g":1,"b":1,"a":1}。
- 工作流程：Inspect → Plan → Modify → Save → Verify。

== 禁止事项 ==
- 不要直接在外部修改 Model 数据。
- 不要把复杂业务逻辑写在 Node 的 _process 里。
- 不要复用 Command/Query 实例。
- 不要调用未实现的 MCP 动作（如 scene_management.close、debug_profiler 等）。
- 不要使用已废弃的 UnRegister 拼写错误方法。
- 不要把 EasyEvent 当普通属性赋值。
```

---

## 6. 文档维护

- 当 QFramework 或 Godot MCP 版本升级时，重新分析并更新本文档。
- 当项目形成新的编码约定时，追加到本文档。
- 当发现 MCP 工具新的限制或最佳实践时，记录到本文档。
- 旧版本文档通过 GitHub 历史管理，`doc/` 目录只保留当前最新版本。
