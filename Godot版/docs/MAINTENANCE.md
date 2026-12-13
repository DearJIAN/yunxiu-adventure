# Godot 版维护手册

[项目首页](../README.md) · [代码地图](CODE-MAP.md) · [版本记录](../CHANGELOG.md) · [开发笔记](notes/README.md)

以下命令在 Windows PowerShell 或 PowerShell 7 的 `Godot版/` 内运行。

## 启动与导入

```powershell
$env:GODOT_EXE = 'D:\TOOLS\Godat\Godot_v4.7.2-stable_win64.exe'
.\启动游戏.cmd --check
.\启动游戏.cmd
```

第一条启动器命令只检查和导入资源。第二条会打开窗口。编辑器中直接导入 [project.godot](../project.godot) 即可。第一次导入时 Godot 会在本目录产生 `.godot/`。日志在 `.godot/acceptance/startup.log`。如果同一目录正在编辑器里重导入，先等其完成，避免同时写入缓存。

Godot MCP Toolkit 在 [addons/godot_mcp_toolkit](../addons/godot_mcp_toolkit) 内，遵循[插件许可证](../addons/godot_mcp_toolkit/LICENSE)。维护时先确认编辑器打开的是本目录的项目。已安装 `godot-mcp-server` 的本机可用 [mcp-local.cmd](../mcp-local.cmd) 把子进程指向当前目录。普通启动无需运行该命令，也无需改动全局 MCP 设置。

## 电脑端验收

```powershell
# 全部原生测试，包含导入和真实渲染
.\tools\verify.ps1

# 缩小排查范围，读取已导入的资源
.\tools\verify.ps1 -SkipImport -Only desktop,controls,screens,archive

# 云桥灯火的八组专项，使用已导入的资源
.\tools\verify.ps1 -SkipImport -Only street,street_edges,town_desktop,street_sound,river,quay,tastes,river_saves

# 需要保留本次的截图时再使用
.\tools\verify.ps1 -Only cloud,screens -UpdateShots
```

- [verify.ps1](../tools/verify.ps1) 先用 headless 模式导入，再按文件启动独立的桌面渲染进程。检查退出码、错误日志与最终检查数。默认结果和图片进入 `.godot/acceptance/`。只有显式指定 `-UpdateShots` 且本次测试全通过，才将本次新图写到 `docs/shots/日期/`。
- [tests/suite.gd](../tests/suite.gd) 使用随机种子和每次独立的 `user://acceptance-…/` 临时目录。成功后清理本次数据。失败时可根据对应日志复查。测试不应读取或写入玩家的正式档和普通浏览器配置。
- 29.0 起只跑原生工程。历史采样工具 `-CompareHtml` 保留供追溯 28.0 迁移，日常验证无需启动网页、浏览器、Node.js 或 Python。旧版 JSON 导入回归使用原生工程自带样例。
- `town_desktop` 用实际视口坐标从标题进入长街，检查候时、地图、键鼠交替、赏景、打烊、快存与出镇，再按正常步速依次完成「隔水三声」「双鱼铃」，核对两个结局都写进同一份手卷。`street_edges` 另测跨日、到店关门和同一人物同时涉及两段故事。
- 通常在主场景进入树之前关闭测试音频输出，仍检查资源。`street_sound` 单独启用播放器，并且只静音当前 Godot 进程的总线，检查声道切换。退出时发现对象泄漏、残留资源或任何标准错误均视为失败。
- `desktop` 测 1280×720、1920×1080、1600×1200 和 3840×1906。画面留边不应改变点选区域。测试时依次悬停队列、切仙术、回行囊。再人工检查同一存档下的长说明、候补人物和底部图标。
- `play` 从新档连续走主线。对白快进、自动战斗和同伴代解会缩短耗时。其它用例可预置进度、控制种子或直接触发回调以检查边界。不要将自动化耗时当作人工游玩时长。

## 旧档与恢复

Windows 用户目录为 `%APPDATA%\Godot\app_userdata\云岫寻踪 · 听泉谷试行\`。编辑器显示名称与数据目录独立，修改 `config/name` 时核对 `config/custom_user_dir_name`，防止新目录看起来像空档。

| 文件 | 用途 |
| --- | --- |
| `journey-0.json` | 当前自动进度 |
| `journey-1.json` 至 `journey-3.json` | 三份手卷，可包含时间与缩略图 |
| `journey-past.json`、`journey-history.json` | 前尘卷与最近四次回退记录 |
| `journey-lab-*.json` | 观星台测试进度、手卷与回退，和普通档分开 |
| `journey-prefs.json`、`journey-eco.json` | 阅读、镜头、声音、动效与帧率偏好 |
| `行旅-*.json`、`留影/` | 手动导出和无取景框的留影 PNG |

1. 在 HTML 版用 P 导出当前或合卷。选择相同模式，在 Godot 存档页导入一个 JSON，文件上限 8 MB。也可以用 [示例](../examples/灯影拾年-散场后.json) 演练。单卷优先写到第一份空手卷。没有空位时，按预览流程操作。
2. 先检查领队、地点、任务和物品，再确认载入。HTML 的旧场景截图与浏览器偏好不随进度迁入。历史存档缺少字段时补初值，无法映射到有效道路的位置退回该区域入口。旧档不带缩略图时仍可读。
3. 载入有误时先看「回退记录」，不要反复重开。损坏的自动档不会被周期保存覆盖。确认从其它进度恢复时，程序先在原处保留一份带 `.unreadable-时间` 后缀的原文件。无法备份时取消载入。无法辨认的手卷保留原样，另选空卷。
4. 从浏览器迁入后，两版不共享存盘。Godot JSON 使用原生结构，建议保留迁入前的浏览器导出。测试档操作结束要点「退出并恢复普通档」，单按 Esc 只退到测试场景。

### 29.0 原生旧卷

28.0 归档继续使用 version 1。旧卷缺少 `quay` 且物品数恰好为 36 时，补上四个零和城镇初值。读取手卷不会自动改写源文件。新卷需有 40 项非负整数库存、有效房间和自洽的街坊进度。用 `river_saves` 核对扩容、旧手卷哈希、覆盖回退、信物、合卷、无效数据和导出再导入。个人存档目录保持原名。

## 维护素材与提交

- 新版数据与资源直接放在原生目录。28.0 提取工具会覆盖目录表和装饰，29.0 日常开发无需运行。修改新地点、小吃与交互时检查 `systems/riverside.gd`、`systems/street_art.gd`、`assets/` 和配套导入描述。
- 游戏代码、资源与文档随本目录维护。更新 README、CHANGELOG、代码地图和相关笔记。截图写入本版的 `docs/shots/`。检查文件链接、`git diff --check` 和 `git status`，排除个人存档、编辑器缓存、工具连接信息和临时产物。
- 在外层仓库选择本次改动，提交并按授权推送。复核本地与远端 `main` 的提交 ID、Godot 启动入口以及冻结目录无改动。日常给出工程路径和验证结果，默认不打包。
