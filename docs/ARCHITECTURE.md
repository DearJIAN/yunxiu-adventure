# 工程结构与维护

## 启动与数据流

```mermaid
flowchart LR
    A["启动游戏.cmd / node start.cjs"] --> B["本机 HTTP 服务"]
    B --> C["index.html"]
    C --> D["按入口声明顺序执行脚本"]
    C --> E["加载样式"]
    D --> F["core/main.js 加载媒体并启动主循环"]
    F --> G["Canvas 地图与战斗"]
    F --> H["面板与键盘、触屏、手柄"]
    F --> I["浏览器本地存档"]
    B --> J["assets/ · music/"]
    J --> F
```

旧单文件以同一脚本作用域按顺序拼装各系统。工程版把这些系统拆成独立的经典脚本，仍共享同一全局运行时。入口使用带 `defer` 的脚本标签来保留原有初始化顺序。跨文件的事件回调尽量延迟到用户实际触发时再查找依赖。新增脚本时需在 `index.html` 登记，并保证它在首个使用其顶层状态的脚本之前加载。主入口 `src/core/main.js` 最后加载。

## 从哪里改

| 事项 | 相关文件 |
| --- | --- |
| 浏览器入口、循环、输入分发 | `index.html`、`src/core/main.js` |
| 队伍状态和基础存档 | `src/core/game.js`、`src/progression/forge.js` |
| 存档校验、手卷和合卷 | `src/ui/ward.js`、`src/progression/life.js`、`src/core/safe.js` |
| 开发者面板、测试怪和编队 | `src/developer/workshop.js`、`src/developer/lab.js` |
| 战斗初始化、行动与结算 | `src/combat/combat.js`、`src/combat/battle.js`、`src/combat/party.js` |
| 装备、词条、境界与修行 | `src/progression/forge.js`、`src/progression/heirloom.js`、`src/progression/growth.js` |
| 地图物件、关卡和寻路 | `src/world/levels.js`、`src/world/mazes.js`、`src/world/trail.js` |
| 云桥镇、章节和纸影戏 | `src/story/village.js`、`src/story/chronicle.js`、`src/story/shadow.js` |
| Canvas、动态画面和声音 | `src/render/draw.js`、`src/render/motion.js`、`src/render/audio.js` |
| 素材地址和曲目顺序 | `src/core/media.js`、`assets/`、`music/` |

素材清单以游戏入口为基准。图片在启动时解码，乐曲在首次播放时从本机服务的 `/tracks/编号` 读取，对应 `music/编号.mp3`。图片键和曲目编号被游戏系统直接引用，替换素材时请保留对应关系。

## 存档隔离

普通进度继续使用 `yunxiu-adventure-v25`，测试进度用同一键加 `-lab`。现有导入入口会先校验 `lab` 标记和游戏数据结构。开发者新增记录归入 `state.workshop.lineup` 和 `state.workshop.placed`，旧存档由初始化逻辑补入默认值。

场景测试怪通过测试档的物件列表注入。它们不会加入原关卡的怪物和复活表，交战通过试战入口，撤退或结算后恢复战前状态。装备定制保留模板编号，按测试档中保存的改动临时替换模板显示和数值，切回普通档时恢复原模板。

## 本地验证

手工验收可从新档进入游戏，一次走完开发者模式的等级、装备、试战和退出流程。已有存档可先导出备份，再用 `examples/` 的示例文件验证导入。

浏览器冒烟测试依赖 Python 3、Playwright 和已安装的 Chrome。启动游戏本身无需这些测试依赖。

```bash
python -m pip install playwright
python tests/smoke.py
```

测试在随机端口启动服务，并使用独立浏览器会话。覆盖分离资源、音频、25.0 纸影戏入口、开发者功能、测试存档导出和导入、普通档隔离以及移动端面板。
