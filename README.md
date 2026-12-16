<div align="center">
  <img src="Godot版/assets/logo15.webp" alt="云岫寻踪" width="240">
  <h1>云岫寻踪</h1>
  <p><strong>37.3 · 风过青篁</strong>　原创单机仙侠 RPG　Windows 电脑端</p>
  <p><a href="Godot版/README.md">启动与操作</a> · <a href="Godot版/docs/shots/README.md">实机画面</a> · <a href="Godot版/CHANGELOG.md">版本记录</a> · <a href="Godot版/docs/notes/2026-12-14-yunqiao29.md">云桥开发笔记</a></p>
</div>

> **项目状态：冻结（2026-12-16）** · [接手与恢复说明](HANDOFF.md)。保留可玩版本；在项目所有者明确重启前不继续开发。

清晨，沈听澜又梦见了那座断桥。过桥买一碗豆花，河边洗衣的方嫂忽然问起昨夜的水声。她家孩子从山里回来，总会隔着河敲三下竹筒。昨晚，只有两下。

![云桥镇的夜雨与河灯](Godot版/docs/shots/2026-12-14/29_scenic.webp)

## 37.3 招式与首领

十秒动作对照（仅本地 `Godot版/docs/shots/2026-12-14/373_motion.mp4`） · 仙术页点「观招」可看起手和命中。逆生竹王、玄霜蛟龙各用 24 帧图集。

## 37.2 转身与招式

四人八向转身、正面眨眼，十二位镇民补动作。四人各六招独立演出，逆生竹王和玄霜蛟龙加入待机、扑击、施法、受击和倒地。六秒动作对照（仅本地 `Godot版/docs/shots/2026-12-14/372_motion.mp4`）

## 37.1 角色动作与街景

四名队员新增受击、倒地和合击动作，四类怪物与四位街坊补帧。动作预览（仅本地 `Godot版/docs/shots/2026-12-14/371_acting.mp4`） · [版本记录](Godot版/docs/notes/2026-12-14-acting371.md)

## 37.0 风过青篁

四人八方向移动和普攻补帧。按 I 翻到曲集第三页可试听新曲、关闭合成对白。动作预览（仅本地 `Godot版/docs/shots/2026-12-14/37_motion.mp4`） · [版本笔记](Godot版/docs/notes/2026-12-14-music37.md)

## 35.0 一路同行 · 36.0 竹影惊澜

组队走过野外弯道，回客栈与月棠定下约定。听竹涧的逆生竹王半血后，留意倒飞的竹叶。[人物与战斗演出](Godot版/docs/notes/2026-12-14-strokes36.md)

## 33.0 街坊十二事 · 34.0 回澜听戏

从东埠乘船到回澜水台，或从临水客栈桌底的小锣开始，听听阿满为什么不敢开锣。第一章结束后可以登台听戏。[十二条路线与场景说明](Godot版/docs/notes/2026-12-14-playhouse34.md)

## 32.0 伞下约

月棠入队后，夜里到临水客栈投宿。回镇时去桥头走一走。[第一章剧情笔记](Godot版/docs/notes/2026-12-14-echoes32.md)

## 31.0 竹下同心

敌人蓄力时可用流风诀破势，或留神防御、等月棠驱毒。战斗中按 S 略过当前演出，剧情战落败后按 R 直接再战。[战斗笔记](Godot版/docs/notes/2026-12-14-cadence31.md)

![流风诀](Godot版/docs/shots/2026-12-14/31_sword.webp)

## 30.0 出镇走一趟

进入云桥镇按 **M**，切到「东埠渡口」，点「上山 · 竹径」。沿听风竹径过栖雨荒祠，在流萤水洞找北面的天光。从那里回到东埠，就能反向走近路。沿途可采药、寻宝、歇脚或挑战潭主。详见[试玩笔记](Godot版/docs/notes/2026-12-14-trail30.md)。

![听风竹径](Godot版/docs/shots/2026-12-14/30_bamboo.webp)

## 去云桥走走

1. 双击 [Godot版/启动游戏.cmd](Godot版/启动游戏.cmd)。首次启动会导入资源。也可以用 Godot 4.7.2 打开 [project.godot](Godot版/project.godot)，按 F5 运行。
2. 在封面按回车，新档选「先在听泉谷游历」，进入野外后按 **C** 回镇。点击人或地名走过去，也能用 WASD 移动、空格交谈。
3. **Tab** 等天色或等雨，**M** 看长街与东埠，**N** 翻行记，**F3** 在镇里收起界面。夜里可从两处河岸放灯。

| 清晨的长街 | 东埠夜渡 |
| --- | --- |
| ![桥头豆花摊与洗衣人](Godot版/docs/shots/2026-12-14/29_sunrise.webp) | ![东埠夜色](Godot版/docs/shots/2026-12-14/29_quay_night.webp) |

## 带着旧进度启程

原生版沿用试行时的本机存档目录。读取 28.0 旧卷时保留原物品编号，新增食物初始数量为零。双击启动无需网页服务。

已有网页导出的单卷或合卷 JSON，可在 Godot 版按 P 选择「导入文件」，或将文件拖到封面。先核对预览，再确认读取。两套进度不会相互写入，请保留原始导出。详见[存档与迁移](Godot版/README.md#存档与迁移)。

## 工程与版本

Git 在最外层跟踪两个独立目录。**从 29.0 起，只开发和验收 [Godot 版](Godot版/README.md)。** [HTML 版](HTML版/README.md)冻结于 28.0，留作历史版本和美术参考。原网页基准见 [html-28.0](https://github.com/DearJIAN/yunxiu-adventure/tree/html-28.0)，原生工程并入记录见 [2691637](https://github.com/DearJIAN/yunxiu-adventure/commit/2691637d274d0a0a3f49aa48f0ed866247dc371c)。

| Godot 文档 | 用途 |
| --- | --- |
| [代码地图](Godot版/docs/CODE-MAP.md) · [工程结构](Godot版/docs/ARCHITECTURE.md) | 场景、数据与存档入口 |
| [模块开发](Godot版/docs/MODULE-DEVELOPMENT.md) · [维护手册](Godot版/docs/MAINTENANCE.md) | 接入新玩法、桌面窗口验收与回归 |
| [开发笔记](Godot版/docs/notes/README.md) · [分阶段方案](Godot版/docs/notes/2026-12-13-roadmap.md) | 版本实际完成范围与第一章后续方向 |

在外层目录用 PowerShell 运行全量原生回归。

```powershell
& '.\Godot版\tools\verify.ps1'
```

测试使用隔离进度。实机图归档在 [Godot 版图册](Godot版/docs/shots/README.md)，日常交付提供 Git 提交和工程路径。
