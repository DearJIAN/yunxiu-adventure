# 代码地图

[工程结构](ARCHITECTURE.md) · [模块开发与解耦](MODULE-DEVELOPMENT.md) · [维护手册](MAINTENANCE.md)

## 运行路径

- 27.0 仙册的行记、用药预览、修行进度、观招与方向键操作见 `src/ui/album27.js`。全屏菜单由 `src/ui/cloud26.js` 和 `src/styles/cloud26.css` 负责。Esc、B、P 在 `main.js` 分发，存档沿用 `life.js` 的槽位及确认流程，旧档无缩略图时仍可读取。

| 从哪里进入 | 顺着哪里读 |
| --- | --- |
| 启动游戏 | [启动脚本](../启动游戏.cmd) → [start.cjs](../start.cjs)（端口已用时由 `sameClient()` 核对网页，见[启动回归](../tests/launcher.cjs)）→ [index.html](../index.html) → [main.js](../src/core/main.js) 的媒体加载、输入事件与 `loop()` |
| 鼠标与键盘 | [main.js](../src/core/main.js) 处理键盘与画布 → [ui.js](../src/ui/ui.js) 处理面板按钮 `data-do`、`modal()` 和 HUD → [pad.js](../src/ui/pad.js) 保留历史兼容层 |
| 系统入口与进度门 | [progress.js](../src/core/progress.js) 的 `gateOpen()` 按序章 `phase` 与正传 `step` 判定开启；百事抽屉、快捷键、面板按钮与 HUD 按钮在入口处拦截。老存档标记 `legacy` 全部开启 |
| 伙伴入队 | `joinedHeroes()` 按 `phase`/`step` 判定已入队伙伴，`syncParty()` 过滤出战队伍；章节高潮战用 `beginFight` 的 `guest` 客将助战，章后正式入队 |
| 从地图进战斗 | [levels.js](../src/world/levels.js) 的 `route()` 和地图定义 → [trail.js](../src/world/trail.js) 的 `setupField()`、`objects()` → [game.js](../src/core/game.js) 的 `interact()` → [combat.js](../src/combat/combat.js) 的 `beginFight()`、`battleTick()`、`cast()` |
| 战斗画面、输入和结束 | [arena.js](../src/combat/arena.js) 的 `fightUI()`、战斗输入和演出 → [battle.js](../src/combat/battle.js) 的 `endBattle()` 与退场恢复 |
| 启动或导入存档 | [game.js](../src/core/game.js) 的 `loadParty()`、`migrate()` → [forge.js](../src/progression/forge.js) 的 `prepareParty()`。导入由 [ward.js](../src/ui/ward.js) 的 `uploadSave()`、`check24()` 校验，再通过确认按钮应用 |
| 手卷、合卷、回退及上周目 | [life.js](../src/progression/life.js) 的 `slotsMenu()` 与 `readSlot()` → [safe.js](../src/core/safe.js) 的 `snap24()`、`backup24()`、`browse24()`。上周目由 [cycles.js](../src/progression/cycles.js) 管理 |
| F2 开发者控制台 | [game.js](../src/core/game.js) 的 `switchLab()` → [workshop.js](../src/developer/workshop.js) 的面板和编辑 → [lab.js](../src/developer/lab.js) 的 `startLabTrial()` 与 `labMapObjects()` |
| 野外按 5 打开纸影戏 | [main.js](../src/core/main.js) → [shadow.js](../src/story/shadow.js) 的 `key25()`、`foyer25()`、`action25()`。存档默认值由 `init25()` 初始化 |

## 按功能查看

下表中的路径相对于 `HTML版/`。选定目录后可用 `rg -n '函数名' src` 查看定义和调用方。

| 功能 | 目录 | 文件分工 |
| --- | --- | --- |
| 地图、秘境、采集交互 | [src/world](../src/world) | `levels.js` 地图与路网。 `mazes.js` 秘境布局和机关。 `trail.js` 场景物件、移动与接敌。 `journey.js` 秘境入口和引路 |
| 天气、实景效果 | [src/world](../src/world)、[src/render](../src/render) | `weather.js`、`environment.js` 管理环境。 `draw.js`、`scenery.js` 绘制画面。 `model.js` 提供装备图标与头像，`motion.js` 处理动作，`ward.js` 展示六个装备位与属性比较 |
| 常规战斗与编队 | [src/combat](../src/combat) | `party.js` 编队与队友规则。 `combat.js` 战斗规则。 `arena.js` 战斗交互和画面。 `battle.js` 退场及历史战斗相关逻辑 |
| 寒渊、归潮、星阙与心诀 | [src/combat](../src/combat) | `frost.js`、`frostfx.js`、`hall.js`、`resonance.js` 对应蛟龙、演练和五行。 `trials.js`、`tidehall.js` 对应归潮。 `spire.js`、`stars.js`、`summit.js` 对应远征。 `manuals.js` 对应十二心诀 |
| 人物、装备、经济和洞府 | [src/progression](../src/progression)、[src/ui/ward.js](../src/ui/ward.js) | `forge.js` 装备与存档整理。 `heirloom.js` 镶嵌与觉醒。 `growth.js`、`scrolls.js` 境界、经脉与仙术。 `life.js` 商贸、制备和委托。`folk.js` 处理散件领取、草药制备、吃食与奇门道具。 `pets.js`、`retreat.js` 灵兽与小筑 |
| 城镇、主线、二周目 | [src/story](../src/story) | `village.js` 城镇。 `story.js` 序章与对话。 `chapters.js` 章节内容。 `chronicle.js` 剧情推进。 `letters.js`、`swallows.js` 回忆和归潮信件 |
| 同游、探案与春宴 | [src/story](../src/story) | `seasons.js`、`outing.js`、`pastimes.js`、`friendship.js` 同游。 `mystery.js`、`inquest.js` 探案。 `lantern.js`、`loom.js`、`invitations.js` 春宴与机关 |
| 航海、垂钓与留影 | [src/activities](../src/activities)、[src/world](../src/world) | `ocean.js`、`ports.js`、`voyage.js`、`marine.js` 航海。 `pond.js`、`angler.js`、`shoal.js` 垂钓和鱼谱。 `wildlife.js`、`lens.js` 野外取景 |
| 玩家操作说明、封面、长卷 | [src/ui](../src/ui)、[src/story/mentor.js](../src/story/mentor.js) | `guide.js` 图解和热点，`opening.js` 封面与行囊百事，`mentor.js` 实景教学，`atlas.js` 地标、置顶与称号 |
| 音频、图片与样式 | [media.js](../src/core/media.js)、[audio.js](../src/render/audio.js)、[src/styles](../src/styles) | `media.js` 图片键与曲目资源映射。 `audio.js` 场景配乐、曲集与音效。 `style.css` 基础样式，其他 CSS 按功能覆盖 |
| 自动验收与样例 | [tests/desktop.py](../tests/desktop.py)、[tests/smoke.py](../tests/smoke.py)、[examples](../examples) | 启动临时 HTTP 服务，验收资源、普通和测试档、桌面仙册、药食散件和音频。示例文件走正式存档导入 |

## 常见排查入口

- 页面停在加载画面，先检查浏览器控制台的第一条错误、`index.html` 的注册位置和媒体资源是否成功。
- 进度看起来丢失，先确认浏览器配置文件、HTTP 地址和端口，再检查普通档、测试档和合卷选择。
- 测试怪没出现，先确认处于测试档、位于记录场景，并查看 `labMapObjects()` 的返回内容。
- 技能显示与结果不同，分别检查 `arena.js` 中按钮和目标限制、`combat.js` 的结算以及装备和状态的加成来源。
