# SKILL-CDHD2S-PN-RS

给 AI agent 用的技能（skill），内容分两部分：

1. **高创（Servotronix）CDHD2S-PN-RS 伺服驱动器的 PROFINET 应用知识**：ServoStudio 2 调试、报文 111/105/102/3/750/900/910/920、FB284 SinaPos、FB287 SinaParaS、工艺对象（TO）、回零与限位、停车功能等，整理自高创 S01 系列应用手册。
2. **用 TIA Portal V21 + MCP 自动新建博途工程的实测流程**：从建工程、加设备、组网、写 PLC 程序、做触摸屏画面，到编译和下载，每一步的调用参数、已知的坑和必须手动做的项。

技能入口是 [SKILL.md](SKILL.md)，采用通用的 Agent Skills 格式（文件头有 `name` 和 `description`），可用于 Kiro、Claude Code、WorkBuddy、DeepSeek Harness 等客户端。

---

## 目录

- [能做什么](#能做什么)
- [两种用法与前提条件](#两种用法与前提条件)
- [安装](#安装)
- [确认安装成功](#确认安装成功)
- [配合 tia-mcp 自动建工程](#配合-tia-mcp-自动建工程)
- [使用示例](#使用示例)
- [更新与卸载](#更新与卸载)
- [仓库结构](#仓库结构)
- [常见问题](#常见问题)
- [不包含的内容](#不包含的内容)
- [注意](#注意)
- [许可](#许可)

---

## 能做什么

**问答（只需要装技能）**

- 报文怎么选：111 + SinaPos（驱动器侧定位）还是 105 + 工艺对象（PLC 侧定位）。
- SinaPos 的 ModePos 各值、回零步骤、限位接驱动和接 PLC 两种接法、PNUM 怎么算。
- FB287 读写驱动参数的引脚和示例。
- 双编码器全闭环、OFF1/OFF2/OFF3 停车、扭矩监控等功能的参数和步骤。
- 博途脚本化建工程时的报错原因和解决办法。

**自动建工程（还需要 tia-mcp，见后文）**

实测跑通过的组合（TIA Portal V21）：

| 方案 | PLC | 驱动报文 | PLC 程序 | 触摸屏 | 笔记 |
|---|---|---|---|---|---|
| A | S7-1216 G2（6ES7 216-1ML50-0XB0，V4.1） | 111 | 系统自带 SinaPos（FB284） | KTP900 Basic | 08 |
| B | S7-1216 G2 | 105（IRT） | 位置轴工艺对象 + MC_Power / MC_Reset / MC_MoveJog | KTP900 Basic | 09 |
| C | S7-1216 G2 | 111 | 系统自带 SinaPos | MTP1000 Unified Basic | 10 |

技能能让 agent 自动完成：建工程、加 PLC / 驱动 / 触摸屏、**自动更换驱动主报文（如 111 → 102/105）**、PLC 安全设置、子网和 IO 系统、端口拓扑、HMI 连接、工艺对象及其参数、导入 PLC 程序（含系统块注入）、HMI 变量和画面、Unified 面板的按钮事件及脚本按下高亮、编译、下载 PLC。

以下几项 Openness 没有接口，技能会让 agent 停下来请你在 TIA 界面里做：

- 首次配置时分配 PROFINET 设备名称（驱动器已有同名时可跳过）。
- Basic 面板（如 KTP900）的按钮事件、起始画面与按下高亮。
- Unified 面板取消“激活加密传送”（否则编译报运行系统密码错误）。
- 触摸屏程序下载。

---

## 两种用法与前提条件

| 用法 | 需要什么 |
|---|---|
| 只问答 | 一个支持技能的 AI 客户端（见下节）。不需要装 TIA。 |
| 自动建工程 | 以上，再加：Windows x64；已授权的 TIA Portal V21 并安装 TIA Openness；当前 Windows 用户已加入本机用户组 **Siemens TIA Openness**（加入后注销重新登录）；已在 TIA 里安装高创 GSD `GSDML-V2.35-SERVOTRONIX-CDHD2S-20260124.xml`；[tia-mcp](https://github.com/chenbo8848/tia-mcp) 已配置到客户端。要下载到真机时，电脑网卡要和 PLC 在同一网段（实测用 192.168.0.x）。 |

驱动器侧的准备（ServoStudio 2 里把接口模式设成 PROFINET、电机和编码器参数配好）不在自动化范围内，按手册先做好。

---

## 安装

技能就是一个文件夹：`SKILL.md` 是入口，`references/` 和 `assets/` 是 agent 按需读取的笔记和模板。**要整个文件夹一起装**，只拷 SKILL.md 会缺笔记和模板。

### 第 1 步：下载

任选一种：

**方式 1：用 git（以后好更新）**

```powershell
git clone https://github.com/chenbo8848/SKILL-CDHD2S-PN-RS.git "$env:USERPROFILE\.kiro\skills\cdhd2s-pn-rs"
```

把引号里的目标路径换成你用的客户端对应的位置（见第 2 步的表）。

**方式 2：不用 git，下载压缩包**

```powershell
$dst = "$env:USERPROFILE\.kiro\skills\cdhd2s-pn-rs"   # 换成你的客户端对应的位置
$zip = "$env:TEMP\skill-cdhd2s-pn-rs.zip"
Invoke-WebRequest https://github.com/chenbo8848/SKILL-CDHD2S-PN-RS/archive/refs/heads/main.zip -OutFile $zip
Expand-Archive $zip "$env:TEMP\skill-cdhd2s-pn-rs" -Force
New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
Move-Item "$env:TEMP\skill-cdhd2s-pn-rs\SKILL-CDHD2S-PN-RS-main" $dst
```

也可以在网页上点 Code → Download ZIP，或从 [Releases](https://github.com/chenbo8848/SKILL-CDHD2S-PN-RS/releases) 下载指定版本。解压出来的文件夹叫 `SKILL-CDHD2S-PN-RS-main` 或 `SKILL-CDHD2S-PN-RS-1.0.x`，**要改名为 `cdhd2s-pn-rs`**。

### 第 2 步：放到客户端的技能目录

最终结构必须是 `<技能根目录>\cdhd2s-pn-rs\SKILL.md`，中间不要再多一层文件夹。

| 客户端 | 技能目录 | 作用范围 |
|---|---|---|
| Kiro | `%USERPROFILE%\.kiro\skills\cdhd2s-pn-rs\` | 所有工作区 |
| Kiro | `<工作区>\.kiro\skills\cdhd2s-pn-rs\` | 只在该工作区 |
| Claude Code | `%USERPROFILE%\.claude\skills\cdhd2s-pn-rs\` | 所有项目 |
| WorkBuddy | `%USERPROFILE%\.workbuddy\skills\cdhd2s-pn-rs\` | 所有项目 |
| WorkBuddy | `<项目>\.workbuddy\skills\cdhd2s-pn-rs\` | 只在该项目 |
| DeepSeek Harness（dsh） | `%USERPROFILE%\.agents\skills\cdhd2s-pn-rs\` | 所有项目 |
| DeepSeek Harness（dsh） | `<项目>\.agents\skills\cdhd2s-pn-rs\` | 只在该项目 |
| 豆包电脑版 | 没有技能目录，见下文 | — |

`%USERPROFILE%\.agents\skills\` 是多个客户端共用的目录，dsh 和 WorkBuddy 都会读取它，装在这里可以几个客户端共用一份。

### 各客户端的补充说明

**Kiro**

- 用户级和工作区级目录里如果有同名技能，工作区级的优先。
- 装好后新开一个会话才会加载。

**Claude Code**

- 装好后重启 Claude Code，或新开会话。

**WorkBuddy**

1. 把整个文件夹放到上表的位置。
2. 重启 WorkBuddy，在左侧“技能”里能看到 `cdhd2s-pn-rs`。
3. WorkBuddy 也支持把 `SKILL.md` 拖进输入框导入，但这种方式只导入入口文件，读不到 `references/` 和 `assets/`，所以推荐用文件夹方式。

**DeepSeek**

- DeepSeek 网页版和 App 不支持安装技能。要用 DeepSeek 开源的 Agent 框架 **DeepSeek Harness**（命令行 `dsh`），它直接读取标准 SKILL.md 格式，本技能不用改。
- dsh 只识别技能根目录下的直接子目录，嵌套两层的不会被发现。
- 装好后重启 dsh，在命令面板输入 `/`，技能列表里出现 `cdhd2s-pn-rs` 就说明装好了。

**豆包**

豆包没有公开的技能目录，只能在**豆包电脑版**里手动创建（网页版不能可靠地创建）：

1. 下载并登录豆包电脑版：https://www.doubao.com/download/desktop
2. 打开左侧“技能”（部分版本在 头像 → 设置 → 技能中心），点“创建技能”，名称填 `cdhd2s-pn-rs`。
3. 打开本仓库的 [SKILL.md](SKILL.md)，把**全部内容**复制粘贴为技能正文，保存。自定义技能可能需要豆包的付费版本。

限制：

- 豆包只收入口文件，读不到 `references/` 和 `assets/`。需要细节时，在对话里把对应的笔记（例如 `references/02_EPOS控制与报文111.md`）作为附件上传。
- 豆包能否连接本机的 MCP 服务未验证，目前只建议用来问答。

> 上面 WorkBuddy、DeepSeek Harness、豆包的安装方式来自各自的公开资料，维护者只在 Kiro 上实际使用过本技能。客户端更新后入口位置可能变化，以客户端自己的文档为准。

---

## 确认安装成功

新开一个会话，问一个只有本技能能答好的问题，例如：

> CDHD2S-PN-RS 用报文 111 和 SinaPos 时，ModePos 的 1、2、4 分别是什么意思？回零时 ExecuteMode 要怎么给？

回答里应该提到“1=绝对定位、2=相对定位、4=主动回零，回零时 ExecuteMode 要保持 1”，并引用 `[S01030]` 这类手册编号。如果 agent 没有用到技能，在问题里直接点名：“用 cdhd2s-pn-rs 技能回答……”。

---

## 配合 tia-mcp 自动建工程

本技能本身不能操作 TIA Portal，自动建工程靠 MCP 服务 [tia-mcp](https://github.com/chenbo8848/tia-mcp)。

1. 按 tia-mcp 的 README 下载解压，例如解压到 `C:\tools\tia-mcp-v1.0.0`。
2. **V20 / V21 先还原西门子程序集**（tia-mcp 包里不分发这 6 个 DLL）：
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File C:\tools\tia-mcp-v1.0.0\config\Restore-SiemensDeps.ps1
   ```
3. 生成客户端配置：
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File C:\tools\tia-mcp-v1.0.0\config\Install-TiaMcp.ps1 -TiaVersion 21
   ```
4. 把输出的 `tia-portal` 段合并进客户端的 MCP 配置：

   | 客户端 | MCP 配置位置 |
   |---|---|
   | Kiro | `%USERPROFILE%\.kiro\settings\mcp.json`（或工作区 `.kiro\settings\mcp.json`） |
   | Claude Code | 运行 `claude mcp add tia-portal -- C:\tools\tia-mcp-v1.0.0\runtime\v21\TiaMcpServer.exe --tia-major-version 21` |
   | WorkBuddy | `%USERPROFILE%\.workbuddy\mcp.json` |
   | DeepSeek Harness | 参考 dsh 的官方文档（未实测） |

   Kiro 的配置示例：
   ```json
   {
     "mcpServers": {
       "tia-portal": {
         "command": "C:\\tools\\tia-mcp-v1.0.0\\runtime\\v21\\TiaMcpServer.exe",
         "args": ["--tia-major-version", "21"],
         "disabled": false
       }
     }
   }
   ```
5. 重启客户端。连上后 agent 第一步通常调用 `Bootstrap`，会返回 TIA 版本、Openness 用户组状态等。

---

## 使用示例

**问答**

- “CDHD2S-PN-RS 的限位接驱动器和接 PLC 两种接法，回零类型分别选几？”
- “FB287 SinaParaS 读 P10768 要怎么给引脚？”
- “S7-1200 G2 能不能用报文 105 加工艺对象控制高创驱动？要注意什么？”
- “导入 SinaPos 背景 DB 时报 Dependent object 'SinaPos' not found，怎么办？”

**自动建工程**（把需求写完整，agent 会先列出要你确认的点）

> 新建一个博途项目。CPU 选 1216，订货号 6ES7 216-1ML50-0XB0，IP 192.168.0.1。一个高创驱动，报文选 111，PN 设备名 cdhd2s，IP 192.168.0.2。触摸屏选 KTP900 Basic，IP 192.168.0.3，做好 HMI 连接。PLC 程序编在 OB1，用 SinaPos 块，引脚都填好。画面放使能、复位、正向点动、负向点动四个按钮，一个绑定 ModePos 的输入框（文字“模式”），一个绑定 ActPosition 的显示框（文字“位置”）。编完后下载硬件配置和 PLC 程序。遇到搞不定或很耗 token 的地方先问我。

按技能里的流程，agent 会：

1. 先指出需求里的冲突或缺项（例如固件版本目录里没有、某型号面板不存在），等你确认。
2. 自动完成能自动的部分，每做完一大步保存一次。
3. 把必须手动的项一次性列给你，并先关闭工程，让你可以在 TIA 里打开修改。
4. 你改完后，接着编译、下载，并读回关键数据确认。

**下载会覆盖 PLC 里原有的程序**，agent 下载前会先征求你同意。

---

## 更新与卸载

- **更新**：用 git 装的，进入技能目录运行 `git pull`；用压缩包装的，删掉旧文件夹，按“安装”重新下载。更新后新开会话生效。
- **卸载**：直接删除 `cdhd2s-pn-rs` 文件夹。豆包里在技能中心删除对应技能。
- **从 V1.0.2 及更早版本升级**：从 V1.0.3 起，仓库改名为 `SKILL-CDHD2S-PN-RS`，技能名改为 `cdhd2s-pn-rs`。请把原来的 `cdhd2s-pn` 文件夹改名为 `cdhd2s-pn-rs` 再更新，或者删掉旧文件夹重新安装。用 git 装的，旧的远程地址会被 GitHub 自动跳转，也可以运行 `git remote set-url origin https://github.com/chenbo8848/SKILL-CDHD2S-PN-RS.git` 改成新地址。豆包里需要删掉旧技能，再按新名称重新创建。

---

## 仓库结构

```
cdhd2s-pn-rs/
├── SKILL.md                     技能入口：使用流程、问题→资料映射、手册速查、TIA V21 实测要点
├── references/
│   ├── 00_总索引.md              资料地图、按控制方案速查
│   ├── 01_参数配置与调试.md       ServoStudio 2、电机配置、增益、固件升级、全闭环
│   ├── 02_EPOS控制与报文111.md    报文 111、SinaPos、回零、限位、扭矩监控、FB287
│   ├── 03_报文与工艺对象.md       报文 3/102/105/900/910/920、工艺对象、RT/IRT
│   ├── 04_高级运动功能.md         比较输出、探针、龙门、模态轴、凸轮、力控、停车
│   ├── 06_博途工程实现实测(V21).md SinaPos 注入、OB1 模板、GSDML 默认报文、V90、报错速查
│   ├── 07_HMI组态与联调实测(V21).md Unified/Basic 面板、连接、标签、画面、仿真联调
│   ├── 08_新建工程快速流程(S7-1216+KTP900).md                 方案 A
│   ├── 09_新建工程快速流程(S7-1216+报文105+TO+KTP900).md       方案 B
│   └── 10_新建工程快速流程(S7-1216+报文111+MTP1000 Unified).md 方案 C
└── assets/
    ├── plc/      方案 A/C：FB_SinaProbe.scl（注入 SinaPos）、DB_SinaPos_Io.xml（DB10）、SinaPos_DB.s7dcl、Main.s7dcl（OB1）
    ├── hmi/      KTP900 画面和标签模板、build_hmi.ps1
    ├── plc105/   方案 B：make_plc.ps1、DB_HMI.xml、FB_MCProbe.scl（注入 MC 指令）、三个背景 DB、Main.s7dcl
    └── hmi105/   方案 B 的 build_hmi.ps1（读取 hmi/ 下的模板）
```

---

## 常见问题

**agent 没有用到技能**
- 检查结构是不是 `<技能根目录>\cdhd2s-pn-rs\SKILL.md`，常见错误是多套了一层 `SKILL-CDHD2S-PN-RS-main`。
- 新开会话再试；在问题里点名“用 cdhd2s-pn-rs 技能”。

**运行 assets 里的 .ps1 报“禁止运行脚本”**
- 用 `powershell -NoProfile -ExecutionPolicy Bypass -File <脚本>` 运行，只对这一次生效，不改系统策略。

**改了 assets 里的文件后 TIA 导入失败或中文乱码**
- `.s7dcl`、`.scl`、`.xml` 和含中文的 `.ps1` 都要带 UTF-8 BOM。用记事本另存时选“UTF-8 带 BOM”。仓库里的 `.gitattributes` 已设置为不改动文件内容。

**自动建工程时 TIA 突然退出**
- 部分 Openness 调用（例如给 Unified 按钮建颜色映射）会让 TIA 进程崩溃，技能笔记里已经列出要避开的调用。恢复方法：依次调用 `Disconnect` → `Connect` → `OpenProject`，再补做没保存的部分。

**下载前 ping 不通驱动器**
- 正常。驱动器在 PLC 下载硬件配置后才会按设备名称拿到 IP；下载后能 ping 通，说明设备名称分配对了。

**Unified 面板 HMI 编译报两个密码错误**
- 在触摸屏设备配置里取消勾选“激活加密传送”即可。

---

## 不包含的内容

- 原厂应用手册全文（笔记中引用的 `references/manuals/S01xxx.md`）和真实工程参数解析（05 号笔记），版权归原厂。需要逐字核对时请使用原厂 S01 系列 PDF。
- TIA Portal、TIA Openness、高创 GSD 文件，需要使用者自行安装并取得授权。
- MCP 服务本身，见 [tia-mcp](https://github.com/chenbo8848/tia-mcp)。

---

## 注意

- 笔记里的参数值、地址和步骤来自特定的驱动器固件、PLC 型号和 TIA V21 环境，换型号或版本前要复核。
- 下载、使能、点动等操作会让设备动作，操作前确认机械安全、限位和急停可用。
- 08~10 号笔记里标为“未验证”“未闭环”的结论，使用前请自行验证。

---

## 许可

MIT，见 [LICENSE](LICENSE)。许可只覆盖本仓库中的笔记、模板和脚本；手册内容摘要的原始版权归原厂。
