# Godot 版工程结构

[首页](../README.md) · [代码地图](CODE-MAP.md) · [模块开发](MODULE-DEVELOPMENT.md) · [维护手册](MAINTENANCE.md)

## 从启动到画面

```mermaid
flowchart TD
  Start["启动游戏.cmd / 编辑器 F5"] --> Config["project.godot"]
  Config --> Scene["valley.tscn · ListeningValley"]
  Scene --> Root["valley.gd · 输入、更新和绘制"]
  Root --> World["land / town / drama · 行旅"]
  World --> River["river / village · 日程、街巷与候时"]
  River --> Visit["neighbors / street_dialogue · 街谈与支线"]
  River --> Art["street_art / music · 灯影与声场"]
  Root --> Book["album.gd / cloud · 七卷仙册"]
  Root --> Fight["duel.gd / clash / arena · 战斗"]
  Root --> Mode["systems/page.gd · 各玩法"]
  Data["catalog / heritage / layout"] --> Journey["journey.gd · 角色状态和模块注册"]
  Journey --> Root
  Journey <--> Records["records · user:// 独立进度"]
```

[主场景](../valley.tscn)只挂一个主脚本。继承顺序自底向上为 `journey.gd` → `duel.gd` → `album.gd` → `valley.gd`。四个脚本是同一个运行对象的不同职责。每个 `systems/` 模块由 `init_game()` 注册，持有主对象引用，读取同一份队伍状态。

- `_ready()` 设置系统中文字体，装入数据、模块与存档，挂接文件拖放和声音，最后进入封面。
- `_input()` 先处理输入框、按键释放、鼠标坐标与命中区，再按所处场景分派快捷键。绘制顺序越靠后，点击优先级越高。
- `_process(dt)` 驱动当前场景。地面移动、对白、战斗时序和玩法计时各自更新。退出后不能让原玩法继续计时或扣道具。
- `_draw()` 每帧重建点击区域，绘制当前场景及必要的提示层。游戏采用 1280×720 逻辑画布、`canvas_items` 拉伸与等比留边。控件绘制和命中共用同一组坐标。

## 画面和素材

[云海仙册](../systems/cloud.gd)用 [layout.json](../data/layout.json) 记录的区域和 `assets/skins/` 的透明装饰还原 28.0 的桌面构图。山水、人物、药食、装备、法阵、选中状态、数值、按钮命中与滚动由 Godot 组合。底部八个位置是七个页面及返回。人物数量决定队列底图，开局只有沈听澜。

原画在 `assets/`，音乐在 `music/`。静态游戏表来自 [catalog.json](../data/catalog.json) 和 [heritage.json](../data/heritage.json)。后者也保存各玩法的初始结构。进入游戏不会请求外层目录或启动网页。浏览器只在维护者主动执行源表提取或跨版对照时使用。

## 场景与返回

| 状态 | 数据和返回方式 |
| --- | --- |
| `title` | 封面、继续、教学、存档、手册与曲集。由封面打开存档时记住返回位置 |
| `field` | 野外与城镇共用。房间值为 -1 时在野外，0 是云桥长街，1–8 是原镇内地点，9 是东埠，10–13 是当铺、茶馆、书肆、水神庙 |
| `dialogue` | 对话字速、分支选择和剧情回调。快进不会自动替玩家决定选项 |
| `album` | 仙册翻卷。快捷键直接打开的页面可一次退出，翻入的子页先回队列 |
| `mode` | `open_mode()` 通过进度校验后进入具体模块。`current` 指向当前模块，`trail` 记录嵌套，`leave_mode()` 逐层退出 |
| `fight` | 普通遭遇、剧情战和临时挑战。临时挑战经过 `trial()` 和 `finish_trial()`，先恢复现场，再交由玩法决定结算 |

## 云桥的时间与街坊

`land.tick()` 让城内和野外使用同一个时钟。正常游历每秒前进两分钟，对话、候时选择和菜单停表。跨午夜递增 `ext.story.day`。`weather_at()` 同时驱动实景与候时预报。`river.period_at()` 管摊位与行人，`river.trading()` 单独判断店门。走近时再核对一次营业状态。

`town.populate()` 用地点、天色与经历重建交互点，行人按游戏时间计算位置。寻路使用同一张步行区域表。人物、门、旧物和主角按纵坐标前后绘制。交谈时保留场景，`street_dialogue` 接管答复，F3 赏景只隐藏地名与操作栏。读档或切换地点会退出赏景。

`s.quay` 记录两条可选支线、选择、家宴日期、愿笺、听书段落与街坊往来。任务信物由 `river.keepsakes()` 映射到材料页。食物编号 36–39 是实物库存，战斗和日常使用读同一份数量。新档模板在 `river.install()` 补表后创建。旧档只把完整的 36 项原生物品表补齐，校验交付物与支线阶段后再启用。详见[云桥灯火](notes/2026-12-14-yunqiao29.md)。

## 入队和解锁

看 [journey.gd](../journey.gd) 的 `party_size()`、`gate()` 和 `quality_limit()`，具体阈值在 [heritage.json](../data/heritage.json) 的 `gateTable`。下表为新档进度，序章使用 `phase`，正传使用已完成幕数 `step`。曾经全开的兼容档、教学和测试模式有各自的例外。

| 进度 | 本阶段可见内容 |
| --- | --- |
| 初到听泉谷 | 沈听澜、单人队列、行囊、装备、存读档和基础探索 |
| 序章 5 | 林月棠入队，队伍与仙术功能展开 |
| 序章 7 | 万物志、秘境、修行、章节 |
| 正传 10 | 洞府、垂钓、灵兽留影 |
| 正传 15 | 谢寒川入队，寒渊与十二心诀 |
| 正传 20 | 陆昭宁入队，归潮与潮生六屿。四人中三人上阵 |
| 正传 26 | 星阙、雨夜灯谜 |
| 正传 31 | 春宴、四时同游、灯影拾年 |
| 正传 35 | 结局记录、后续游历和归潮周目操作，特殊结局另有剧情条件 |

## 状态和存档

- `g.db` 是游戏目录表。开发者定制装备在进入、离开或切换进度时重新应用模板。
- `g.s` 保存常用角色和世界状态，`g.s.ext` 保存各系统扩展。页面内的 `s` 和 `x` 每次读取当前引用。读档、试战和测试档切换都会更换对象。
- `s.lead` 是实际领队，`g.hero` 是正在检视的角色。换装预览用一份候选装备列表算属性，确认后方可写入。行囊单体药食作用于领队。
- `store_slot()` 先同步故事、修行、收集等字段。手卷额外保存时间和可用的 240×135 留影。写入前使用同目录临时文件，成功后替换目标。
- `records.gd` 区分普通档、测试档、单卷与合卷。导入先校验再应用。旧版不带留影时可继续读取。正式记录、试战快照、教学和观星台不能共用可写进度。

迁移、失败处理及回归命令见[维护手册](MAINTENANCE.md)。
