# Godot 版代码地图

[首页](../README.md) · [工程结构](ARCHITECTURE.md) · [模块开发](MODULE-DEVELOPMENT.md) · [维护手册](MAINTENANCE.md)

以下路径从 `Godot版/` 开始。游戏主入口是 [project.godot](../project.godot)，运行脚本使用 `res://` 指向本目录。测试名对应 [tests/](../tests) 下同名 `.gd` 文件。

## 先找入口

| 玩家现象 | 第一处检查 | 再往下看 |
| --- | --- | --- |
| 观招、技能、首领 | [action.gd](../systems/action.gd) | tools/action373.py 测量图集，arena、frost、cloud 调用。专项 action |
| 转身、镇民 | [direction.gd](../systems/direction.gd) | tools/direction372.py 测量图集，land、street_art、arena、frost 调用。专项 direction |
| 七式合击、开屏与落点 | [combo_film.gd](../systems/combo_film.gd) | [acting.gd](../systems/acting.gd) 管站位与人物，[arena.gd](../systems/arena.gd) 按层绘制。按技能 `duo` 号读 [开场图集](../assets/combo_cinema/)、[combo.json](../data/combo.json) 和 [战斗图集](../assets/combo/)。专项 [joint_cinema](../tests/joint_cinema.gd)、[nine_thunder](../tests/nine_thunder.gd) |
| 受击复起、合击、怪物、巡街 | [acting.gd](../systems/acting.gd) | clash 记录时刻，arena 与 street_art 绘制，tools/acting371.py 计算图集边界。专项 acting |
| 四人动作与章节声音 | [motion37.gd](../systems/motion37.gd)、[music.gd](../systems/music.gd) | land、arena 取帧，clash 发声。资源脚本见 tools 下的 anchors37、score37、voices37。专项 motion37、music37 |
| 野外同行、表情、五系与竹王 | land.gd 的 followers、drama.gd 与 echoes.gd、[strokes.gd](../systems/strokes.gd) | arena.gd 调用战场绘制。专项 strokes、cadence、story、echoes |
| 街坊十二事、水台和两处室内 | [bills.gd](../systems/bills.gd) 剧本与 [playhouse.gd](../systems/playhouse.gd) 流程 | town 接地点，neighbors 接应答，chapters 接线索，echoes 接章结。专项 playhouse |
| 第一章约定、夜宿、桥头回访 | [echoes.gd](../systems/echoes.gd) | drama 接主线，neighbors 接住宿，town 接桥头，cloud 写行记。专项 echoes、story |
| 破势、净化、转灵、代挡与竹王阶段 | [cadence.gd](../systems/cadence.gd) 的 cast、contact、bamboo、flourish | clash.gd 结算，arena.gd 绘制，outcome.gd 再战。专项 battle、cadence、tactics |
| 山路入口、拾取、近路和战斗 | [trail.gd](../systems/trail.gd) 的 `install`、`places`、`act`、`talk` 和 `scenery` | [town.gd](../systems/town.gd) 共用道路、键鼠、镜头与交互，跑 `trail` 和 `street_sound` |
| 游戏没进封面 | [启动器](../启动游戏.cmd)、[主场景](../valley.tscn)、[valley.gd](../valley.gd) 的 `_ready()` | [journey.gd](../journey.gd) 的 `init_game()` 读取表、构造模块、恢复自动档 |
| 鼠标点偏或按键无响应 | [valley.gd](../valley.gd) 的 `_input()`、`_draw()` | [album.gd](../album.gd) 的 `hit()` 与 [page.gd](../systems/page.gd) 的 `click()`、`key()`，跑 `desktop`、`controls` |
| 返回层级不对 | [journey.gd](../journey.gd) 的 `open_mode()`、`leave_mode()`、`resume_field()` | 仙册自有 `open_page()`、`back_page()`、`close_book()`，活动面板自有 `back()` |
| 人物未出现或活动未开启 | [journey.gd](../journey.gd) 的 `gate()`、`party_size()`、`recruit()` | [drama.gd](../systems/drama.gd) 的 `finish_scene()`，查 [gateTable](../data/heritage.json) |
| 旧卷显示空白 | [records.gd](../systems/records.gd) 的 `read_pack()`、`decode()`、`native()` | [journey.gd](../journey.gd) 的 `decode_html()`，核对普通或测试模式、存档键、文件位置，跑 `archive` |
| 换装预览的单位或折行 | [cloud.gd](../systems/cloud.gd) 的 `gear_preview()` 与 `gear()` | [cloud 测试](../tests/cloud.gd) 核验林月棠试用赤霞剑、已穿戴状态与 13 项同时变化 |
| 攻防或精、神变化不符 | [journey.gd](../journey.gd) 的 `stats()`、`gear_value()`、`equipped()` | [craft.gd](../systems/craft.gd) 的 `apply()`、`bonuses()`，跑 `artisan`、`cloud` |

### 共用战场按地形选景

- [arena.gd](../systems/arena.gd) 在每次入战或剧情重试时调用 `terrain_key()`。仅地图遭遇（键为「区域号:物件号」）和剧情战（`plot`）使用共用景。竹王仍优先，整张或裁片式 `stage` 保留；观星台、演练、镜像、教学和临时挑战不套用地形图。
- `assets/arena_wild.webp` 对应听泉谷、丹枫渡、望月台和听竹涧；星髓洞和双龙地宫共用 `arena_cave.webp`，仅地宫底图稍偏暖；照雪峰用 `arena_snow.webp`。三图均以 1280×720 原比例绘制，沿用原有镜头、天气钩子、减动和前景层。资源不存在或尺寸不符时沿用 `stage.webp` 的原分段裁切。
- 验证入口：[terrain](../tests/terrain.gd)、[battle](../tests/battle.gd)。看同一地图的普通遭遇与剧情战，另核对海战等指定场景。

### 检查战斗特效透明边

- 共用 `motif8`、`motif8b`、`motif8c` 的 256×256 取帧格保留几何和顺序，每格四边有真正透明的留边。按每一侧实际碰边像素决定过渡宽度，并保留色芯。不应靠全层降低透明度隐藏硬框。个人绝招从同一套素材派生 `solo_feather`。
- `action.gd` 的地面水纹用独立的画格；不要从雨幕截出一条平铺为水纹。加法混合的旧图集允许黑色作为零光照，应沿原始暗缝切分，而非给它们统一套透明着色。
- [fx_alpha.gd](../tests/fx_alpha.gd) 校验引擎解码后的真实 alpha 与原尺寸；观察同一效果叠在深浅底与战场时的画格边缘。开场的画幅是构图元素，边缘过渡只在和战场交叠时生效。

### 个人绝招演出、合击音效与战斗提示

- [solo_film.gd](../systems/solo_film.gd) 按 `books` 后 `scrolls9` 的绝招顺序，选取 `assets/solo_cinema/a`（编号 0–9）或 `b`（10–19）。3600×1620 图集每格 720×324，共 25 格，从左到右、由上至下。题字已经在对应画面内，运行时不再叠一遍。每次仅装入当前图集，1.08 秒前接回战场；首击仍在 1.38 秒，不以样片帧驱动判定。缺资源或减少动态效果时不播放画卷，保留战场和招名。观招小窗不变。
- [solo_sound.gd](../systems/solo_sound.gd) 和 [combo_sound.gd](../systems/combo_sound.gd) 分别使用 `assets/solo_sound` 与 `assets/sfx/combo`。起势、释放、实际接触和余韵由 `clash`、`duel` 的时钟事件通知。不同时使用通用音效和完整专用音轨。素材合成入口是 [cinema_sound.py](../tools/cinema_sound.py)。
- `arena.gd` 区分普通技能和竹王的原择招流程；字和头像不会替换单位内部名字。竹王半血玉笺只接管「逆竹折腰」对应提示，其余剧情停顿照旧。回风舞、水系与传承招式由 `action.gd` 的逐帧图集绘制，`cadence.gd` 不另叠连向目标的攻击细线。音画只读取战斗状态，不写旧档。
- 验证入口：[solo_cinema](../tests/solo_cinema.gd)、[solo_sound](../tests/solo_sound.gd)、[joint_sound](../tests/joint_sound.gd)、[rebuild_hud](../tests/rebuild_hud.gd)、[bamboo_note](../tests/bamboo_note.gd)。

### 调整合击镜头与绘制帧

- 按 `duo` 原编号 0–6 找 `assets/combo_cinema/<编号>/`。`m0.webp`、`m1.webp`、`m2.webp` 依原三镜顺序播放，每张 2160×972，三列三行、单格 720×324，从左到右、从上到下读满 9 帧。同一镜的起止裁切偏移和倍率仍用 `LENS`。整场播放 1.08 秒，沿原 `CUTS` 比例分镜，交界各做 0.08 秒叠化。
- `title.png` 是 600×130 透明底单行题字，改名须与 `data/heritage.json` 的 `joint10` 同步。题字基于 [Ma Shan Zheng](https://github.com/googlefonts/mashanzheng)（SIL OFL 1.1）渲染，工程仅使用成品图，不捆绑字体。参考录屏不入工程。
- 若题字或任一动态镜头缺失、尺寸不符，回退至 `assets/combo/<编号>/` 原三镜 `c0.webp`、`c1.webp`、`c2.webp`。三镜不全或开启「减少动态效果」，用战场内短招名，不妨碍命中和回合交接。
- `actors.png` 和 `fx.png` 共用 `data/combo.json` 对应条目。每格是左上角、宽高、相对格子宽高的锚点，人物另带参考身高。`actors` 和 `poses` 的键是角色编号而非队列位置，五灵阵从本次 `skill.party` 取人。动作轨按「样片帧号、格号」取帧；`impacts` 将原画节奏映射到首击、逐段接触与收势，不能用样片帧号触发伤害。
- 结算和略过仍由 `duel.tick_fight`、`clash.impact` 负责。切换倍速、顿帧和暂停都读同一战斗时钟。开屏时鼠标仅保留「略过 S」；战诀和剧情停顿优先。测试入口用 V 打开合击，再按 1–7；检查本场限次、消耗、伤害或复苏、退场与回合交接。

## 画面与旅程

| 代码 | 负责内容和关键函数 | 回归 |
| --- | --- | --- |
| [valley.gd](../valley.gd) | 主循环、触发物、采集、接敌、快捷键，`prepare()`、`interact()` | play、land |
| [land.gd](../systems/land.gd) | 七境道路、寻路、雷达、天气、迷雾、怪物追击，`prepare()`、`route()`、`reveal()`、`tick()` | land、verify |
| [town.gd](../systems/town.gd) 与 [village.gd](../systems/village.gd) | 两条街、室内行走、可点门牌、寻路与候时，`populate()`、`find()`、`activate()`、`motion()` | town、town_desktop、street_edges |
| [riverside.gd](../systems/riverside.gd) → `river` | 29.0 地点与食物注册、时段和营业、摆放、信物与追踪，`install()`、`arrange()`、`seek()`、`logs()`、`valid()` | river、quay、river_saves、tastes |
| [neighbors.gd](../systems/neighbors.gd) 与 [street_dialogue.gd](../systems/street_dialogue.gd) | 街谈、选项键鼠、邱三插话、药铺、饮食、寻人、两处挂铃，`enter()`、`advance()`、`give_bell()`、`speak()` | street、street_edges、river、quay、tastes |
| [street_art.gd](../systems/street_art.gd) | 晴雨昼夜底图、水纹、河灯、伞面、食物、居民及其前后遮挡，`street()`、`water()`、`occupants()` | street、quay、town_desktop |
| [drama.gd](../systems/drama.gd) | 封面、序章、对白、支线、入队、35 幕选择与结局，`start()`、`chat()`、`perform()`、`guide()` | story、play、verify |
| [chapters.gd](../systems/chapters.gd) | 行记、追踪、往事和终章，`follow()`、`recap()` | screens、play |
| [cartography.gd](../systems/cartography.gd) | 地图和秘境共用此脚本，注册为两个实例 `map` 与 `realm` | land、screens |
| [hub.gd](../systems/hub.gd) | 百事一览、山河长卷、推荐和称号，`recount()`、`pin()`、`go()` | hub |
| [guide.gd](../systems/guide.gd) 与 [manual.gd](../systems/manual.gd) | 实景教学的临时进度与操作手册，`demo()`、`end()`、`practice()` | manual |
| [music.gd](../systems/music.gd) | 场景曲、试听、音量、环境声、叫卖和动作音，`scene_track()`、`sync()`、`street_sound()`、`shutdown()` | screens、desktop、street_sound |

## 天下游历

- [travel.gd](../systems/travel.gd) 管旧驿道、丹枫关、芦湾渡路和白鹭汀的行走、出口与见闻。旅行位置独立于七境和云桥房间编号；`can_go()` 核对直达资格，`arrive()` 落地记到访，`valid()` 校验读档状态。
- [worldmap.gd](../systems/worldmap.gd) 负责五站预览与确认，不直接写入到访。[manual.gd](../systems/manual.gd) 的 `show_route()` 只展开图解，标题也可读；在游历中可从图解转入天下图。
- [gate_shop.gd](../systems/gate_shop.gd) 管丹枫关铁铺、客栈和白鹭汀纸灯坊。云桥仍使用原商铺。[tides.gd](../systems/tides.gd) 的 `new_cycle()` 区分随身旅具和本轮见闻。见[双城试玩](notes/2026-12-16-world-travel.md)与[白鹭汀回访](notes/2026-12-16-egret.md)。

## 仙册、城镇服务与成长

| 代码 | 负责内容和关键函数 | 回归 |
| --- | --- | --- |
| [album.gd](../album.gd) 与 [cloud.gd](../systems/cloud.gd) | 七卷、人物切换、列表选择、预览、物品与档案。实际绘制在 `team()`、`browse()`、`notes()` 和 `archives()` | cloud、screens、desktop、controls |
| [records.gd](../systems/records.gd) | 个人偏好、读写、覆盖确认、合卷和回退，`request_slot()`、`commit_slot()`、`replace_journey()` | archive、screens |
| [shop.gd](../systems/shop.gd) | 城镇服务、买卖、委托入口、散件与宝箱，`describe()`、`brew()`、`folk()`、`loot()` | market |
| [craft.gd](../systems/craft.gd) 与 [forge.gd](../systems/forge.gd) | 收取装备、词条、洗练、镶嵌、觉醒、回收、属性比较与琢玉阁 | artisan |
| [practice.gd](../systems/practice.gd) | 境界、心魔、经脉、流派、委托，`rise()`、`learn()`、`board()` | practice |
| [journal.gd](../systems/journal.gd) | 妖物、装备图鉴与成就领奖 | verify |
| [lab.gd](../systems/lab.gd) | F2 观星台、测试档和定制模板，`enter()`、`bind_templates()`、`finish_lab()` | lab、archive |

注意根目录的 `album.gd` 管理菜单。下表中的 `systems/album.gd` 专门负责灵兽留影。

## 战斗与活动

| 代码 | 负责内容和关键函数 | 回归 |
| --- | --- | --- |
| [duel.gd](../duel.gd) | 遭遇、时间轴、胜负、试战快照。查 `begin()`、`next_actor()`、`tick_fight()`、`victory()`、`finish_trial()` | battle、play、challenges |
| [clash.gd](../systems/clash.gd) | 选招、目标、消耗、五行连锁、治疗、合击与自动战斗，`blocked()`、`cast()`、`impact()`、`ai()` | tactics |
| [arena.gd](../systems/arena.gd) 与 [outcome.gd](../systems/outcome.gd) | 战斗舞台、轮盘、技能与物品选择、镜头特效、结算 | battle |
| [frost.gd](../systems/frost.gd) 与 [manuals.gd](../systems/manuals.gd) | 寒渊分阶段战斗、合击谱与十二心诀演武 | frost、manuals、challenges |
| [house.gd](../systems/house.gd) | 栖云小筑、陈设、栽种、来信、邀茶与灵宠 | house |
| [fish.gd](../systems/fish.gd) | 选钓场、鱼讯、起竿、图鉴、鱼池和委托 | fish |
| [sail.gd](../systems/sail.gd) | 航路、停靠、买卖、船只、漂瓶、海战与分支回放 | sail |
| [tides.gd](../systems/tides.gd) | 归潮双难度、七燕、前尘卷、新周目和归来结局 | tides、challenges |
| [spire.gd](../systems/spire.gd) | 三难度九层、星印、商店、层间保存与继续 | spire、challenges |
| [seasons.gd](../systems/seasons.gd) | 四人同游、小游戏、专属战斗和招式 | seasons |
| [case.gd](../systems/case.gd) | 雨夜探案、调查、证词、推理和提示 | case |
| [feast.gd](../systems/feast.gd) | 春宴请帖、访客选择、桌席与落款 | feast |
| [album.gd](../systems/album.gd) | 取景、镜头、评分、相册和 PNG，`shoot()`、`export_picture()` | photos |
| [theatre.gd](../systems/theatre.gd) | 四折皮影戏、摆影、助演、尾声和称号 | theatre |

## 数据与工具

- 原生 29.0 的新表在 [riverside.gd](../systems/riverside.gd) 的 `install()` 里追加，时机早于新档模板构造。房间 9 为东埠、10–13 为东埠四间铺舍，物品 36–39 为四种小吃。跟踪用的四件信物从任务进度计算。详见[29.0 开发笔记](notes/2026-12-14-yunqiao29.md)。
- [tests/support/street.gd](../tests/support/street.gd) 提供按道路步进、对话和读档复查。[town_desktop.gd](../tests/town_desktop.gd) 从标题开始，以实窗坐标驱动游戏。`street_sound` 实际启用播放器，只静音测试进程的总线。
- [catalog.json](../data/catalog.json) 保存装备、战技、物产、地图线段和剧情表。[heritage.json](../data/heritage.json) 保存玩法用表、模块初值和门槛。[layout.json](../data/layout.json) 保存桌面仙册各区域尺寸。
- [catalog.py](../tools/catalog.py)、[heritage.py](../tools/heritage.py)、[skin.py](../tools/skin.py) 是从基准版重新提取表与装饰的维护工具。它们会更新正式文件。日常启动与回归不需要执行。
- [reference.py](../tools/reference.py) 生成临时桌面对照图。[compare_html.py](../tools/compare_html.py) 与 [compare_html.gd](../tools/compare_html.gd) 比较同一批条件下两套运行时的结果。
- [verify.ps1](../tools/verify.ps1) 负责导入、运行、判错和选择性归档。[suite.gd](../tests/suite.gd) 为每组生成独立存档区域。普通回归不会改写已发布的[图册](shots/README.md)。
