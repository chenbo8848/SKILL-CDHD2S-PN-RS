# SKILL-CDHD2S-PN

AI agent 技能（skill）：高创（Servotronix）CDHD2S-PN 伺服驱动器的 PROFINET 应用知识，以及用 TIA Portal V21 + MCP 脚本新建带高创驱动的完整博途工程的实测流程。

技能入口是 [SKILL.md](SKILL.md)（含 `name` / `description` 头），兼容 Kiro、Claude Code 等支持 Agent Skills 格式的客户端。

## 内容

| 路径 | 内容 |
|---|---|
| `SKILL.md` | 技能入口：使用流程、问题→资料映射、手册知识速查、TIA V21 实测要点 |
| `references/00_总索引.md` | 资料地图与按控制方案速查 |
| `references/01~04` | 对高创 S01 系列应用手册的整理笔记：参数配置与调试、报文 111 EPOS、报文与工艺对象、高级运动功能 |
| `references/06~07` | TIA Portal V21 实测：脚本化建工程（SinaPos 注入、GSDML 默认报文、V90 改 GSD）、HMI 组态与仿真联调 |
| `references/08~10` | 按序新建完整工程的流程：报文 111 + SinaPos + KTP900；报文 105 + 工艺对象 + MC 指令 + KTP900；报文 111 + SinaPos + MTP1000 Unified |
| `assets/plc`、`assets/hmi` | 报文 111 方案的 SCL / S7DCL / DB XML 模板和 HMI 生成脚本 |
| `assets/plc105`、`assets/hmi105` | 报文 105 + 工艺对象方案的模板和生成脚本 |

## 不包含的内容

- 原厂应用手册全文（笔记中引用的 `references/manuals/S01xxx.md`）和真实工程参数解析（05 号笔记）不在本仓库内，版权归原厂。需要逐字核对时请使用原厂 S01 系列 PDF。
- TIA Portal、Openness、高创 GSD 文件需使用者自行安装并取得授权。
- 实测笔记中的 MCP 调用基于 [tia-mcp](https://github.com/chenbo8848/tia-mcp)（TIA_MCP_Delivery 3.3.0 引擎）。

## 安装

技能是一个文件夹：`SKILL.md` 是入口，`references/`、`assets/` 是按需读取的笔记和模板。支持“技能文件夹”的客户端，把整个目录复制进技能目录即可，目录名保持 `cdhd2s-pn`，并且要直接放在技能根目录下（不要再套一层）。

| 客户端 | 位置 |
|---|---|
| Kiro（用户级） | `%USERPROFILE%\.kiro\skills\cdhd2s-pn\` |
| Kiro（工作区级） | `<工作区>\.kiro\skills\cdhd2s-pn\` |
| Claude Code | `%USERPROFILE%\.claude\skills\cdhd2s-pn\` |
| WorkBuddy（用户级） | `%USERPROFILE%\.workbuddy\skills\cdhd2s-pn\` |
| WorkBuddy（项目级） | `<项目>\.workbuddy\skills\cdhd2s-pn\` |
| DeepSeek Harness（dsh，用户级） | `%USERPROFILE%\.agents\skills\cdhd2s-pn\` |
| DeepSeek Harness（dsh，项目级） | `<项目>\.agents\skills\cdhd2s-pn\` |
| 豆包 | 没有文件夹安装方式，见下文 |

```powershell
# 示例：装到 Kiro；装到其他客户端时把目标路径换成上表中的位置
git clone https://github.com/chenbo8848/SKILL-CDHD2S-PN.git "$env:USERPROFILE\.kiro\skills\cdhd2s-pn"
```

### WorkBuddy

1. 按上表把整个目录放到 `%USERPROFILE%\.workbuddy\skills\cdhd2s-pn\`（只给某个项目用就放到项目下的 `.workbuddy\skills\`）。WorkBuddy 也会读取共享目录 `%USERPROFILE%\.agents\skills\`，已经给 dsh 装过的话不用再装一次。
2. 重启 WorkBuddy，在左侧“技能”里能看到 `cdhd2s-pn`。
3. 也可以把 `SKILL.md` 直接拖进 WorkBuddy 的输入框导入，但这种方式只导入入口文件，`references/` 和 `assets/` 不会一起进来，查不到细节笔记和模板，所以推荐用文件夹方式。
4. 要让它真正操作 TIA Portal，还需要配置 [tia-mcp](https://github.com/chenbo8848/tia-mcp)：把 `mcpServers` 配置写进 `%USERPROFILE%\.workbuddy\mcp.json`。

### DeepSeek

- DeepSeek 网页版和 App 不支持安装技能。
- 要用技能，需要 DeepSeek 开源的 Agent 框架 **DeepSeek Harness**（命令行 `dsh`）。它读取的是标准 SKILL.md 格式，本技能不用改：
  1. 把整个目录放到 `%USERPROFILE%\.agents\skills\cdhd2s-pn\`（只给某个项目用就放到项目下的 `.agents\skills\`）。dsh 只识别技能根目录下的直接子目录，不要多套一层。
  2. 重启 dsh，在命令面板输入 `/`，技能列表里出现 `cdhd2s-pn` 即安装成功。
  3. Claude Code 也读取 `%USERPROFILE%\.agents\skills\`，两边可以共用这一份。
- 要让 dsh 操作 TIA Portal，同样需要另外配置 tia-mcp。

### 豆包

- 豆包没有公开的技能文件夹路径，只能在**豆包电脑版**里手动创建技能，网页版不能可靠地创建。
  1. 下载并登录豆包电脑版：https://www.doubao.com/download/desktop
  2. 打开左侧“技能”（部分版本在 头像 → 设置 → 技能中心），点“创建技能”，名称填 `cdhd2s-pn`。
  3. 把本仓库 `SKILL.md` 的**全部内容**粘贴为技能正文，保存。自定义技能可能需要豆包的付费版本。
- 限制：豆包只收入口文件，读不到 `references/` 下的笔记和 `assets/` 下的模板。需要细节时，在对话里把对应的 `references/xx_*.md` 作为附件上传。
- 豆包不能连接本机的 tia-mcp，所以只能用来问答，不能自动建博途工程。

`assets` 下的 `.s7dcl`、`.scl`、`.xml` 和含中文的 `.ps1` 都带 UTF-8 BOM，TIA 导入和 Windows PowerShell 5.1 需要它，编辑时请保留。

## 注意

- 笔记中的参数值、地址、步骤来自特定固件、机型和 TIA V21 环境，换型号或版本前要复核。
- 下载、使能、点动等操作会让设备动作，先确认机械安全。
- 08~10 号笔记里标为“未验证”“未闭环”的结论，使用前请自行验证。

## 许可

MIT，见 [LICENSE](LICENSE)。许可只覆盖本仓库中的笔记、模板和脚本；手册内容摘要的原始版权归原厂。
