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

把整个目录复制到客户端的技能目录，目录名保持 `cdhd2s-pn`：

| 客户端 | 位置 |
|---|---|
| Kiro（用户级） | `%USERPROFILE%\.kiro\skills\cdhd2s-pn\` |
| Kiro（工作区级） | `<工作区>\.kiro\skills\cdhd2s-pn\` |
| Claude Code | `%USERPROFILE%\.claude\skills\cdhd2s-pn\` |

```powershell
git clone https://github.com/chenbo8848/SKILL-CDHD2S-PN.git "$env:USERPROFILE\.kiro\skills\cdhd2s-pn"
```

`assets` 下的 `.s7dcl`、`.scl`、`.xml` 和含中文的 `.ps1` 都带 UTF-8 BOM，TIA 导入和 Windows PowerShell 5.1 需要它，编辑时请保留。

## 注意

- 笔记中的参数值、地址、步骤来自特定固件、机型和 TIA V21 环境，换型号或版本前要复核。
- 下载、使能、点动等操作会让设备动作，先确认机械安全。
- 08~10 号笔记里标为“未验证”“未闭环”的结论，使用前请自行验证。

## 许可

MIT，见 [LICENSE](LICENSE)。许可只覆盖本仓库中的笔记、模板和脚本；手册内容摘要的原始版权归原厂。
