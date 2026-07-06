# QFramework（Godot 版）使用指南

> 插件位置：`koto-client/addons/qframework/framework/`  
> 版本：`v0.3.107`  
> 适用 Godot 版本：`4.x`

---

## 1. 概述

QFramework for Godot 是一套轻量化的 **MVC / CQRS 风格**代码框架，核心目标是：

- 将游戏状态、业务逻辑、通用工具、写操作、读操作分层管理。
- 通过 `Command/Query` 封装所有对游戏状态的变更与查询。
- 通过 `EasyEvent` / `BindableProperty` 实现响应式 UI 与模块通信。
- 提供 `EasyFSM`、`FluentUI` 等工具，支持代码驱动状态机和 UI。
- 提供编辑器代码生成工具，统一目录结构与命名规范。

---

## 2. 核心架构

### 2.1 六大抽象类

| 抽象类 | 类型 | 作用 | 生命周期 |
|---|---|---|---|
| `Architecture` | `Node` | 架构容器，统筹 Model/System/Utility，提供 `send_command` / `send_query` | 作为 Autoload 随场景启动 |
| `AbstractModel` | `Node` | 数据层，维护游戏状态、可绑定属性 | 被 Architecture 持有并 `init()` |
| `AbstractSystem` | `Node` | 系统层，处理单一职责业务逻辑（输入、存档、网络等） | 被 Architecture 持有并 `init()` |
| `AbstractUtility` | `Node` | 工具层，提供通用能力（UUID、HTTP 等） | 被 Architecture 持有并 `init()` |
| `AbstractCommand` | 普通类 | 命令，封装“写操作”/副作用 | 每次执行时 `new` 一个实例 |
| `AbstractQuery` | 普通类 | 查询，封装“读操作” | 每次执行时 `new` 一个实例 |

### 2.2 Architecture 作为中枢

自定义一个 Architecture 并注册模块：

```gdscript
# res://scripts/game_architecture.gd
class_name GameArchitecture extends Architecture

func init():
    register_model(PlayerModel.new())
    register_system(InputSystem.new())
    register_utility(UUIDUtility.new())
```

生成 Architecture 时，插件会自动将其注册为 Autoload：

```gdscript
ProjectSettings.set_setting("autoload/GameArchitecture", "*res://scripts/game_architecture.gd")
```

之后任意位置调用：

```gdscript
await GameArchitecture.send_command(AddCoinCommand.new(10))
var coins: int = await GameArchitecture.send_query(GetCoinQuery.new())
```

### 2.3 模块间访问

`Command/Query/Model/System/Utility` 内部可通过以下方式访问其他模块：

```gdscript
get_model("PlayerModel")      # -> AbstractModel
get_system("InputSystem")     # -> AbstractSystem
get_utility("UUIDUtility")    # -> AbstractUtility
```

---

## 3. 各层使用规范

### 3.1 Model（数据层）

```gdscript
class_name PlayerModel extends AbstractModel

const NAME: String = "PlayerModel"

var hp: BindableProperty = BindableProperty.new(100)
var coins: int = 0

func get_model_name() -> String:
    return NAME

func init():
    pass
```

规范：
- 必须实现 `get_model_name()` 并返回 `NAME` 常量。
- 可变状态优先使用 `BindableProperty` 包装，便于 UI/其他模块订阅。
- 不要在 Model 中写复杂的业务逻辑，业务逻辑交给 System 或 Command。

### 3.2 System（系统层）

```gdscript
class_name InputSystem extends AbstractSystem

const NAME: String = "InputSystem"

func get_system_name() -> String:
    return NAME

func init():
    pass

func _process(_delta: float) -> void:
    if Input.is_action_just_pressed("jump"):
        GameArchitecture.send_command(JumpCommand.new())
```

规范：
- 必须实现 `get_system_name()` 并返回 `NAME` 常量。
- 适合处理输入、网络、定时器、存档、音频管理等单一职责。
- System 是 Node，会自动加入场景树，因此 `_process` / `_physics_process` / `_ready` 等生命周期函数会生效。

### 3.3 Utility（工具层）

```gdscript
class_name UUIDUtility extends AbstractUtility

const NAME: String = "UUIDUtility"

func get_utility_name() -> String:
    return NAME

func init():
    pass

func v4() -> String:
    return UUIDHelper.v4()
```

规范：
- 必须实现 `get_utility_name()` 并返回 `NAME` 常量。
- 适合封装无状态、可复用的通用工具方法。

### 3.4 Command（命令 / 写操作）

```gdscript
class_name AddCoinCommand extends AbstractCommand

var amount: int

func _init(_amount: int):
    amount = _amount

func execute():
    var player_model: PlayerModel = get_model("PlayerModel") as PlayerModel
    player_model.coins += amount
```

规范：
- 继承 `AbstractCommand`，实现 `execute()`。
- 内部通过 `get_model/get_system/get_utility` 访问其他模块。
- 支持 `await` 异步操作。
- 每次调用都 `new` 新实例，禁止复用。
- 所有写操作必须走 Command，禁止外部直接修改 Model。

### 3.5 Query（查询 / 读操作）

```gdscript
class_name GetCoinQuery extends AbstractQuery

func do() -> int:
    var player_model: PlayerModel = get_model("PlayerModel") as PlayerModel
    return player_model.coins
```

规范：
- 继承 `AbstractQuery`，实现 `do()`。
- 只读，不修改任何状态。
- 调用方式：`var result = await GameArchitecture.send_query(GetCoinQuery.new())`。

---

## 4. CoreKit 工具包

### 4.1 EasyEvent / BindableProperty（事件系统）

```gdscript
var on_click: EasyEvent = EasyEvent.new()

on_click.register(func():
    print("clicked")
).un_register_when_node_exiting_tree(self)
```

`BindableProperty` 是可绑定属性：

```gdscript
var hp: BindableProperty = BindableProperty.new(100)

hp.register_with_init_value(func(current_hp: int):
    hp_label.text = str(current_hp)
).un_register_when_node_exiting_tree(self)

hp.value = 80  # 自动触发 UI 更新
```

重要 API：
- `register(callable)`：只监听后续变化。
- `register_with_init_value(callable)`：立即用当前值回调一次，并监听后续变化。
- `register_with_a_call(callable)`：EasyEvent 特有，注册并立即触发一次。
- `un_register_when_node_exiting_tree(node)`：节点退出树时自动注销。
- `set_value_without_event(value)`：静默设置值，不触发事件。

⚠️ 注意：存在历史拼写错误方法 `un_regsiter_when_node_existing_tree`、`un_regsiter_when_node_destroyed`，已被废弃，避免使用。

### 4.2 OrEvent（组合事件）

```gdscript
event_a.or_event(event_b) \
    .or_event(bindable_property_a) \
    .register(func():
        print("A、B 或 bindable_property_a 触发了")
    ).un_register_when_node_exiting_tree(self)
```

### 4.3 EasyFSM（有限状态机）

```gdscript
enum States { IDLE, RUN, JUMP }
var fsm: EasyFSM = EasyFSM.new()

func _ready() -> void:
    fsm.state(States.IDLE) \
        .on_enter(func(): print("idle enter")) \
        .on_process(func(delta: float):
            if Input.is_key_pressed(KEY_SPACE):
                fsm.change_state(States.JUMP)
        )

    fsm.state(States.JUMP) \
        .on_enter(func(): print("jump enter")) \
        .on_physics_process(func(delta: float):
            if fsm.current_physics_seconds > 0.5:
                fsm.change_state(States.IDLE)
        )

    fsm.start_state(States.IDLE)

func _process(delta: float) -> void:
    fsm.process(delta)

func _physics_process(delta: float) -> void:
    fsm.physics_process(delta)

func _exit_tree() -> void:
    fsm.clear()
```

⚠️ 注意：
- EasyFSM 不会自动驱动，需要外部 Node 手动调用 `fsm.process(delta)` / `fsm.physics_process(delta)`。
- 状态机内置计时器：`fsm.current_seconds`、`fsm.current_physics_seconds`、`fsm.current_frames`。

### 4.4 FluentUI（代码构建 UI）

```gdscript
var root: PanelContainer = (FluentUI.panel()
    .name("MainPanel")
    .child(FluentUI.vbox()
        .child(FluentUI.label()
            .text("Hello QFramework")
            .h_aligh_center()
            .font_size(36)
        )
        .child(FluentUI.button()
            .text("Click Me")
            .pressed(func(): print("clicked"))
        )
    )
).build()
```

常用入口：
- `FluentUI.panel()`、`FluentUI.vbox()`、`FluentUI.hbox()`、`FluentUI.grid()`
- `FluentUI.label()`、`FluentUI.button()`、`FluentUI.line_edit()`、`FluentUI.text_edit()`
- `FluentUI.check_box()`、`FluentUI.h_separator()`、`FluentUI.v_separator()`

⚠️ 注意：`h_aligh_center()` 拼写缺少 `n`（是框架现有 API），不要写成 `h_align_center`。

### 4.5 QF 辅助类

```gdscript
await QF.wait_seconds(1.0)
await QF.wait_frames(3)
await QF.wait_one_frame
```

### 4.6 UUIDHelper

```gdscript
var uuid: String = UUIDHelper.v4()
```

---

## 5. 编辑器代码生成

插件底部 Dock 提供代码生成面板：

| 生成项 | 输出目录 | 文件名规则 | 是否 Autoload |
|---|---|---|---|
| Command | `res://scripts/commands/` | `{camel_to_lower}_command.gd` | 否 |
| Query | `res://scripts/queries/` | `{camel_to_lower}_query.gd` | 否 |
| System | `res://scripts/systems/` | `{camel_to_lower}_system.gd` | 否 |
| Model | `res://scripts/models/` | `{camel_to_lower}_model.gd` | 否 |
| Utility | `res://scripts/utilities/` | `{camel_to_lower}_utility.gd` | 否 |
| Architecture | `res://scripts/` | `{camel_to_lower}.gd` | **是** |

命名转换规则（`CodeGenHelper.split_camel_to_lower`）：
- `Player` → `player`
- `PlayerModel` → `player_model`
- `GameArchitecture` → `game_architecture`
- `HTTPServer` → `h_t_t_p_server`（连续大写会被逐字母拆分，注意命名）

System / Model / Utility 支持“独立文件夹”模式：
- `res://scripts/systems/{name}_system/{name}_system.gd`
- `res://scripts/models/{name}_model/{name}_model.gd`
- `res://scripts/utilities/{name}_utility/{name}_utility.gd`

---

## 6. 项目目录与命名规范

### 6.1 推荐目录结构

```
res://
├── scripts/
│   ├── game_architecture.gd       # Architecture Autoload
│   ├── commands/
│   │   └── add_coin_command.gd
│   ├── queries/
│   │   └── get_coin_query.gd
│   ├── models/
│   │   └── player_model.gd
│   ├── systems/
│   │   └── input_system.gd
│   └── utilities/
│       └── uuid_utility.gd
```

### 6.2 命名约定

| 类型 | 类名 | 文件名 | NAME 常量 |
|---|---|---|---|
| Architecture | `{Name}Architecture` | `{name}_architecture.gd` | 无 |
| Command | `{Name}Command` | `{name}_command.gd` | 无 |
| Query | `{Name}Query` | `{name}_query.gd` | 无 |
| Model | `{Name}Model` | `{name}_model.gd` | `const NAME = "{Name}Model"` |
| System | `{Name}System` | `{name}_system.gd` | `const NAME = "{Name}System"` |
| Utility | `{Name}Utility` | `{name}_utility.gd` | `const NAME = "{Name}Utility"` |

---

## 7. 常见错误与注意事项

1. **Architecture 未 Autoload 导致 null**：生成 Architecture 后确认 `project.godot` 的 `[autoload]` 已包含对应配置。
2. **Command/Query 里 `get_model` 名字写错**：返回 `null`，建议用 `as` 后判空。
3. **事件未注销导致内存泄漏**：所有 `register` 必须链式添加 `.un_register_when_node_exiting_tree(self)` 或手动 `un_register()`。
4. **`register_with_init_value` 与 `register` 混淆**：前者会立即回调当前值。
5. **BindableProperty 直接赋值 `_value` 不会触发事件**：应使用 `.value = new_value`。
6. **EasyFSM 不会自动驱动**：需外部 Node 手动调用 `process` / `physics_process`。
7. **FluentUI 拼写注意**：`h_aligh_center()` 不是 `h_align_center`。
8. **Command/Query 每次 new 实例**：禁止复用，因为执行后 `architecture` 引用会被清空。
9. **生成器路径写死为 `res://scripts/`**：如需自定义目录，需手动调整文件位置。

---

## 8. AI 编码提示词（可直接加入 System Prompt）

```text
你正在为一个 Godot 4.x 项目编写 QFramework 风格的 GDScript 代码。QFramework 核心规则如下：

1. 架构分层：
   - 所有游戏状态放在 Model（继承 AbstractModel），必须实现 get_model_name() 返回 NAME 常量。
   - 所有业务逻辑放在 System（继承 AbstractSystem），必须实现 get_system_name() 返回 NAME 常量。
   - 通用工具放在 Utility（继承 AbstractUtility），必须实现 get_utility_name() 返回 NAME 常量。
   - 所有写操作封装为 Command（继承 AbstractCommand），实现 execute()，内部用 get_model/get_system/get_utility 访问其他层。
   - 所有读操作封装为 Query（继承 AbstractQuery），实现 do()，返回需要的数据。

2. 调用方式：
   - 外部节点统一通过 Autoload Architecture 调用：await GameArchitecture.send_command(XxxCommand.new(...)) 与 var result = await GameArchitecture.send_query(XxxQuery.new())。
   - Command/Query 每次 new 新实例，禁止复用。
   - Model 内部可用 BindableProperty 包装可变状态，UI 通过 register_with_init_value 订阅并在节点退出时调用 .un_register_when_node_exiting_tree(self) 注销。

3. 命名约定：
   - 类名：{Name}Command / {Name}Query / {Name}Model / {Name}System / {Name}Utility / {Name}Architecture。
   - 文件路径：res://scripts/commands/、queries/、models/、systems/、utilities/、res://scripts/{name}_architecture.gd。
   - 文件名：驼峰转下划线，如 PlayerModel → player_model.gd。

4. 事件与生命周期：
   - 使用 EasyEvent / BindableProperty 做事件和绑定属性。
   - 所有事件注册必须链式添加生命周期注销：.un_register_when_node_exiting_tree(self)。
   - EasyFSM 需外部手动调用 fsm.process(delta) / fsm.physics_process(delta)，并在 _exit_tree 中 fsm.clear()。

5. 异步与等待：
   - Command/Query 允许使用 await 实现异步；QF.wait_seconds / QF.wait_frames 可用于延时。

6. 禁止事项：
   - 不要直接在外部修改 Model 数据，必须走 Command。
   - 不要把业务逻辑写在 Node 的 _process 里，优先放到 System。
   - 不要使用已废弃的 UnRegister 拼写错误方法。
   - 不要把 FluentUI 的 h_aligh_center 拼成 h_align_center。

请按照以上约定，生成符合 QFramework 风格的 GDScript 代码。
```
