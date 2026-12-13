<div align="center">
  <img src="Godot版/assets/logo15.webp" alt="云岫寻踪" width="260">
  <h1>云岫寻踪</h1>
  <p><strong>万物有灵 · 28.0</strong>　原创单机仙侠 RPG　Windows 电脑端</p>
  <p><a href="Godot版/README.md">Godot 版</a> · <a href="HTML版/README.md">HTML 版</a> · <a href="Godot版/docs/shots/README.md">游戏画面</a> · <a href="#双版本维护">维护方式</a></p>
</div>

清晨的听泉谷里，沈听澜又梦见了那座断桥。循着记忆回到临水客栈，结识同行人，走过丹枫渡、望月台和四象秘境。正传之外，可以在云桥镇寻访散件、开炉制药，或出海、垂钓、为灵兽留影。

## 从这里开始

| | [Godot 版](Godot版/) | [HTML 版](HTML版/) |
| --- | --- | --- |
| 用途 | 正式原生桌面工程 | 独立维护的浏览器游戏，保留 28.0 画面与设计基线 |
| Windows 启动 | 双击 [Godot版/启动游戏.cmd](Godot版/启动游戏.cmd)，或导入 [project.godot](Godot版/project.godot) 按 F5 | 双击 [HTML版/启动游戏.cmd](HTML版/启动游戏.cmd)，或在该目录运行 `node start.cjs` |
| 环境 | Godot 4.7.2 标准版 | Node.js 22+，桌面 Chrome 或 Edge |
| 游玩 | [操作与存档](Godot版/README.md) | [操作与存档](HTML版/README.md) |
| 版本 | [变更记录](Godot版/CHANGELOG.md) · [开发笔记](Godot版/docs/notes/README.md) | [变更记录](HTML版/CHANGELOG.md) · [开发笔记](HTML版/docs/notes/README.md) |
| 开发 | [代码地图](Godot版/docs/CODE-MAP.md) · [工程结构](Godot版/docs/ARCHITECTURE.md) · [模块开发](Godot版/docs/MODULE-DEVELOPMENT.md) | [代码地图](HTML版/docs/CODE-MAP.md) · [工程结构](HTML版/docs/ARCHITECTURE.md) · [模块开发](HTML版/docs/MODULE-DEVELOPMENT.md) |
| 验收 | [维护手册](Godot版/docs/MAINTENANCE.md) · [同档对照](Godot版/docs/notes/2026-12-13-html28-parity.md) | [维护手册](HTML版/docs/MAINTENANCE.md) · [浏览器回归](HTML版/tests/desktop.py) |

每个版本都可以单独复制整个文件夹运行。Godot 初次启动需要等待本地资源导入。HTML 默认地址为 <http://127.0.0.1:25325/>。如果旧目录中的服务还占用该端口，先关闭旧服务窗口，再从新版目录启动。保持浏览器配置与地址相同可以沿用网页进度。

## 两版画面

| Godot 版 | HTML 版 |
| --- | --- |
| ![Godot 版队列](Godot版/docs/shots/2026-12-13/party.webp) | ![HTML 版队列](HTML版/docs/shots/2026-12-13/album27/party.jpg) |
| ![Godot 版装备](Godot版/docs/shots/2026-12-13/gear.webp) | ![HTML 版装备](HTML版/docs/shots/2026-12-13/album27/gear.jpg) |

两列为各自窗口的验收画面，采用不同分辨率与预置进度。物品和角色数值的核验另用同一批存档完成。

## 带着旧进度启程

在 HTML 版按 **P** 导出当前或合卷 JSON。在 Godot 版按 **P** 选择「导入文件」，也可以把文件拖到封面。单卷优先写入空手卷，选中后读取。合卷先选记录再确认。普通档和开发者测试档分开。

两版各自保存，此后的进度不会自动同步。请保留浏览器导出的原文件。Godot 版延续原生试行时的本机存档位置，改名或移动工程无需搬动用户存档。

## 双版本维护

`main` 跟踪最外层目录。两个项目均为普通文件夹，包含自己的源码、素材、音乐、示例、启动器、回归测试和文档。克隆一次即可取得两版。原 HTML 基准保留在 [html-28.0](https://github.com/DearJIAN/yunxiu-adventure/tree/html-28.0)，原生分支在 [2691637](https://github.com/DearJIAN/yunxiu-adventure/commit/2691637d274d0a0a3f49aa48f0ed866247dc371c) 并入，后续在 `main` 的对应目录继续维护。

- 改动一个版本时，在相应目录更新变更记录、代码地图和笔记。两版玩法、数值或旧档有联系时，复查另一版并记录必要差异。
- 两版只按电脑键盘、鼠标和桌面窗口验收。保留原作画面与手感，优先逐段打磨第一章。新内容的规模和顺序见[分阶段方案](Godot版/docs/notes/2026-12-13-roadmap.md)。
- 开发回归在工程内生成临时结果。选定的实机截图归档到对应版的 `docs/shots/`。日常交付提供工程目录和 Git 提交。

在外层目录验证两版时可使用以下本机命令。

```powershell
$yunxiuPython = 'D:\TOOLS\miniconda_envs\newyolo\python.exe'
& $yunxiuPython -X utf8 '.\HTML版\tests\desktop.py'
& '.\Godot版\tools\verify.ps1' -CompareHtml -Python $yunxiuPython
```

测试依赖与可选参数见各版维护手册。普通游玩无需 Python。
