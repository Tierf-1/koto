# Gold Island / 黄金岛防线 项目概览

> 项目中文名：**黄金岛防线**  
> 类型：Godot 4.x 海盗船题材塔防 + 放置 + 肉鸽 Build Demo  
> 当前阶段：MVP Demo（P0 核心循环已实现）

## 1. 技术栈

| 项 | 说明 |
|---|---|
| 引擎 | Godot 4.5.1（`project.godot` 声明 `4.5` features） |
| 脚本语言 | GDScript |
| 代码框架 | QFramework v0.3.107（`koto-client/addons/qframework/framework/`） |
| AI 工具 | Godot MCP Server（`koto-client/addons/godot_mcp/`，监听 `127.0.0.1:3000`） |
| 资源策略 | Demo 阶段不使用外部美术资源，全部用 Godot 内置几何体绘制 |

## 2. 目录结构

```
koto-client/                       # Godot 工程根目录
├── project.godot                  # 项目配置
├── scenes/
│   ├── main_menu_scene.tscn       # 主菜单场景
│   └── main_battle_scene.tscn     # 主战斗场景（运行时入口）
├── scripts/
│   ├── game_architecture.gd       # Architecture Autoload，class_name GameArchitecture
│   ├── commands/                  # 所有写操作命令
│   ├── queries/                   # 所有读操作查询
│   ├── models/                    # 游戏状态（BindableProperty）
│   ├── systems/                   # 业务逻辑系统
│   ├── utilities/                 # 通用工具
│   ├── entities/                  # 场景实体（玩家船、敌人、弹丸等）
│   ├── ui/                        # UI 脚本
│   ├── main_battle_scene.gd       # 主战斗场景脚本
│   └── main_menu_scene.gd         # 主菜单场景脚本
├── resources/                     # 数据资源（船型、炮台、敌人配置）
└── doc/                           # 工程技术文档（与本目录同步）
```

## 3. 运行方式

### 3.1 通过 Godot 编辑器运行

1. 使用 Godot 4.5.1 打开 `koto-client/project.godot`。
2. 主场景已配置为 `res://scenes/main_menu_scene.tscn`。
3. 按 **F5** 或点击编辑器右上角播放按钮运行。

### 3.2 通过命令行运行

```bash
"C:/Users/Windows11/Downloads/Godot_v4.5.1-stable_win64.exe/Godot_v4.5.1-stable_win64_console.exe" \
  --path "e:/KOTO/koto-client" \
  --scene "res://scenes/main_menu_scene.tscn"
```

### 3.3 窗口设置

- 项目 viewport 尺寸：`1280 × 720`
- stretch mode：`canvas_items`，aspect：`expand`

## 4. 核心架构

### 4.1 Autoload

```ini
[autoload]
Game="*res://scripts/game_architecture.gd"
```

- 外部节点通过全局变量 `Game` 访问 Architecture。
- `game_architecture.gd` 内部使用 `class_name GameArchitecture extends Architecture`。
- 为避免 Autoload 编译阶段循环依赖，`game_architecture.gd` 中使用 `load()` 而非 `preload()` 加载模块。

### 4.2 已注册模块

| 类型 | 名称 | 职责 |
|---|---|---|
| Model | `PlayerModel` | 玩家本局金币、战后选择状态、本局统计 |
| Model | `BattleModel` | 波次、计时器、敌人/弹丸字典、战斗状态机 |
| Model | `ShipModel` | 当前船型、帆力、朝向、部位/格子状态 |
| System | `InputSystem` | 输入处理 |
| System | `ShipSystem` | 船只移动、转向、帆力与惯性 |
| System | `EnemySystem` | 敌人 AI 更新 |
| System | `TowerSystem` | 炮台冷却、索敌、开火、弹丸更新 |
| System | `BattleSystem` | 波次管理、敌人刷新、战后选择、胜负判定 |
| System | `UISystem` | UI 根节点管理 |
| Utility | `MathUtility` | 角度、扇形检测等计算 |
| Utility | `DamageUtility` | 结构耐久阈值判定、修复计算 |

## 5. 当前已实现功能

### 5.1 船体基础

- 4 部位网格系统（舰首 / 左舷 / 右舷 / 核心区）。
- 核心区血量归零 = 战斗失败。

### 5.2 受损形变

- 部位受击降低结构耐久。
- 结构耐久低于 70% / 40% 阈值时，随机禁用 1 个格子（视觉变红）。
- 结构耐久归零则整个部位崩溃，所有格子禁用。

### 5.3 炮台系统

- **回旋炮**：360° 自动索敌，射速快，伤害较低。
- **重加农炮**：前方 90° 扇形，不能转向，伤害高。

### 5.4 船型系统

- **轻型快船**：格子少、移速快、血量低、转向快。
- **重型战舰**：格子多、移速慢、血量高、转向慢。

### 5.5 船只移动

- WASD 移动，QE/AD 转向，空格刹车。
- 移动/转向消耗帆力，停止后自动恢复。
- 惯性移动。

### 5.6 敌人与波次

- 5 波敌人，第 5 波为 Boss "铁面税务舰"。
- 3 种基础敌船：小型私掠船、中型税务艇、大型巡防舰。
- 敌人从屏幕外圆周接近，进入射程后攻击船体部位。

### 5.7 战后选择

每波结束后 4 选 1：
- 安装设施（在空闲格子安装回旋炮）
- 升级设施（提升炮台等级）
- 紧急维修（恢复部位结构耐久并修复一格）
- 招募水手（获得金币补助）

### 5.8 UI

- 主菜单：船型选择、开始战斗、退出。
- 战斗 HUD：波次、核心区血量、帆力、剩余敌人、金币。
- 战后选择面板。
- 结算面板：显示波次、击杀、金币、总伤害。

## 6. 设计文档对应关系

| 设计文档 | 路径 |
|---|---|
| 核心设计文档 | `design/main/黄金岛防线_设计框架文档_综合开发版.md` |

## 7. 已知限制与注意事项

- **Demo 范围**：仅实现 P0 内容，侧舷齐射、火药桶、洋流、船员威信、诅咒宝藏、海盗湾建设等 P1/P2 系统未实现。
- **资源策略**：全部使用 Godot 内置几何体绘制，无外部美术资源。
- **音效音乐**：未实现。
- **存档系统**：未实现，每局独立。

## 8. 新窗口快速上下文

如果你是新启动的 AI 会话，请按以下顺序阅读：

1. `doc/README.md` —— 了解文档管理规范。
2. `doc/project_overview.md`（本文档）—— 了解项目当前状态。
3. `doc/ai_coding_spec.md` —— 了解编码规范与 AI 提示词。
4. 如需操作 Godot 编辑器，参考 `doc/godot_mcp_guide.md`。
