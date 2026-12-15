---
name: cdhd2s-pn-rs
description: 高创（Servotronix）CDHD2S-PN-RS 伺服驱动器 PROFINET 应用知识库。覆盖 ServoStudio 2 参数配置与调试、PROFINET 报文（111/750/3/102/105/900/910/920）、S7-1200/S7-1500 通过 FB284 SinaPos、FB287 SinaParaS 或工艺对象（TO）控制该驱动器、EPOS 定位、回零与限位、增益调试、固件升级、第二编码器全闭环、龙门/模态轴/电子齿轮凸轮、闭环力控、力矩限幅、OFF1/2/3 停车、MeasuringInput/OutputCam、探针、位置比较输出、参数号与 PZD 映射。也包括用 TIA Portal V21 脚本新建带高创驱动的完整工程（S7-1200 G2、报文 111+SinaPos 或报文 105+位置轴工艺对象+MC 指令、KTP900 或 MTP Unified 触摸屏、按钮事件脚本、下载）、SinaPos 与 MC 指令注入、GSDML 默认报文（UsedInSubslots）改造、V90 改用 GSD 报文 111、105/IRT 与 RT 编译冲突。当用户询问 CDHD2S-PN-RS、高创驱动器、ServoStudio、S7 报文 111/105、SinaPos、EPOS、工艺对象、MC_Power/MC_MoveJog、PNUM、驱动器参数配置或新建博途工程时使用。
agent_created: true
---

# CDHD2S-PN-RS 应用知识库

本 skill 收录了：
- 01~04 四份手册专题笔记（对高创 S01 系列应用手册的整理摘要）；
- 06~10 五份 TIA Portal V21 实测笔记；
- `assets/` 下可直接使用的 PLC、HMI 模板与脚本。

本公开版不包含原厂应用手册全文（`manuals/`）和真实工程参数解析（05 号笔记），版权归原厂。笔记里出现的 `manuals/S01xxx.md` 和 05 号笔记引用，需使用者自备原厂 PDF 核对。

适用范围：S7-1200 / S7-1500（含 T 系列）通过 PROFINET 控制 CDHD2S-PN-RS，驱动器侧用 ServoStudio 2 配置，并配 Unified MTP1000 或 Basic KTP900 触摸屏。

## 使用流程

1. **先读 `references/00_总索引.md`**，按控制方案定位应细读哪份笔记。
2. 到对应笔记查细节（见下表）。笔记保留了参数号、报文地址、模式值、功能块引脚和操作步骤。
3. 需要逐字核对时，回查原厂 S01 系列应用手册 PDF（本仓库不含手册全文）。
4. 回答时标注来源，如 `[S01030]`、`[GSD]`、`[实测]`。笔记里写“原文未明确”的地方，原 PDF 中是截图、文本没有提取到，要如实告诉用户需要回看原 PDF，不要猜。

## 问题 → 资料

| 用户问题类型 | 首选资料 |
|---|---|
| 总体方案选型、报文怎么选 | `references/00_总索引.md` |
| ServoStudio 2 连接、电机参数配置（增量、绝对值、旋转、直流）、增益手调、固件升级、第二编码器全闭环 | `references/01_参数配置与调试.md` |
| S7-1200 报文 111(+750) EPOS 定位、FB284 SinaPos、回零、限位、扭矩监控、FB287 非周期读写 | `references/02_EPOS控制与报文111.md` |
| 报文 3/102/105/900/910/920 定义与 PZD、GSD 报文表、工艺对象组态、RT/IRT 差异、MeasuringInput、OutputCam | `references/03_报文与工艺对象.md` |
| 位置比较输出、探针、等价编码器、龙门、模态轴、电子齿轮/凸轮、两轴插补、闭环力控、力矩限幅、OFF1/2/3 停车 | `references/04_高级运动功能.md` |
| TIA V21 脚本化建工程的原理与坑：SinaPos 注入、接口 DB 与 OB1 模板、GSDML `UsedInSubslots`、V90 改 GSD、105/IRT 与 RT 冲突、报错速查 | `references/06_博途工程实现实测(V21).md` |
| 触摸屏组态与联调：MTP1000→KTP900 换型、HMI↔PLC 连接、Classic 标签/画面 XML、按钮事件限制、仿真连不上 PLC、显示 `#####`、DB 偏移核对 | `references/07_HMI组态与联调实测(V21).md` |
| **新建完整工程**：S7-1216 G2 + 报文 111 + SinaPos + KTP900 Basic + 下载 | `references/08_新建工程快速流程(S7-1216+KTP900).md`，模板在 `assets/plc/`、`assets/hmi/` |
| **新建完整工程**：S7-1216 G2 + 报文 105 IRT + 位置轴工艺对象 + MC_Power/MC_Reset/MC_MoveJog + KTP900 Basic + 下载 | `references/09_新建工程快速流程(S7-1216+报文105+TO+KTP900).md`，模板在 `assets/plc105/`、`assets/hmi105/` |
| **新建完整工程**：S7-1216 G2 + 报文 111 + SinaPos + MTP1000 Unified Basic + 下载（Unified 变量、画面、按钮事件全用工具做） | `references/10_新建工程快速流程(S7-1216+报文111+MTP1000 Unified).md`，PLC 模板用 `assets/plc/` |
| 手册原文逐字核对 | 原厂 S01 系列应用手册 PDF（本仓库不含） |

## 手册知识速查

### 文档编号与版本
- 编号末尾带 **R** 的是旋转电机版本，不带 R 的是直线电机版本，同编号内容框架一致。
- 基础篇 S01010~S01080R，选修篇 S01090~S01260，日期 2025/01~2026/11。
- 软件：ServoStudio 2 V2.41.6.x（停车功能手册用 “ServoStudio 2 for Rexel” V20.x），TIA Portal V19/V20。主流固件 `3.0.3P0.0.16 / .19`，总线 `PN_1.00.05`。固件会影响参数和功能，要与实际驱动器核对。
- 调试接口为 Mini-USB（建议带双磁环的线缆）；PLC 侧需安装高创 GSD。
- 常用型号：CDHD2S-0032APN2（手册测试型号）、CDHD2S-4D52APN2、CDHD2S-0062APND-RS（RS 型，支持停车功能）。
- 常见电机：德康威尔 DKW120 直线电机（增量 AB / BISS-C 绝对磁栅尺）、高创 PH2 旋转电机（17 位多摩川 / sensAR）、S200 旋转电机、航宇直流旋转电机。
- 恢复出厂设置：ServoStudio 2 “通用” → “备份&恢复” → “恢复出厂设置”。

### 单驱动调试（ServoStudio 2，S01010 / S01010R / S01020）
1. 恢复出厂设置。
2. “配置” → “电机” → “定义新电机”，选直线或旋转电机，填厂家参数。
3. 选反馈类型（示例：增量式 A/B，上电使能 PHASEFIND 初始化，每转线数 1 µm）。无温度传感器时选“忽略温度反馈输入”。
4. “写入驱动器” → “保存”。
5. 设运动单位（如 “运动” → “运动单位” → “3-mm”）和限值（到位误差、速度限值、电流限定、电流折返阈值）。
6. “配置” → “电机” → “校验”。**校验时电机会来回运动**。提示 mfbdir 变化时选“是”。
7. 用“运动记录并绘图”确认电流方向与速度一致；“控制” → “位置环”手调增益。
8. 数字 I/O：输入 1、2、3 设为正限位、负限位、回零开关；“运动” → “回零”执行回零。
9. 验证：“调谐” → “示波图” → “串行位置”，看 PCMD 与 PFB 是否基本重合。

### 报文 111 + SinaPos（S7-1200，S01030 / S01030R / S01040 / S01040R）
1. ServoStudio 2 “驱动器信息”里选 PROFINET 接口模式并保存。
2. TIA 里加 PLC、装 GSD、加 CDHD2S，选报文 111（可附加 750）。
3. 设驱动名称和 IP，分配设备名称。
4. 调用 FB284 SinaPos，`HWIDSTW/HWIDZSW` 填报文 111 的硬件标识符；下载。
- ModePos：**1=绝对定位、2=相对定位、4=主动回零**。回零时 ExecuteMode 要一直保持 1，完成后 ActPosition=0、AxisRef=TRUE。
- 相对定位示例：ModePos=1、Position=10000、Velocity=10000；PNUM=20000、分辨率 0.001 时为 10 mm、10 mm/s。
- **PNUM**：直线电机 `PNUM = C × MPITCH`（示例 1000 × 20 mm = 20000）；旋转电机通常 1:1。填到“运动” → “运动单位” → “单位转换分子”。PLC 与 ServoStudio 的位置反馈要 1:1。
- **报文 750 扭矩监控**：IW90 实际扭矩，QW90 上限（0~16#4000 对应 ilimpos），QW92 下限（0~16#C000 对应 ilimneg）。上限设 16#0001 手推动子会报故障 16#8611。
- **限位接驱动**：接 C2 口针脚 3/20/31，数字输入 1/2/3 配置为限位和回零开关，回零类型 **27**。
- **限位接 PLC（PZD12）**：驱动参数 `PNPZDUSERR=4`；原点接 PLC I0.1（ConfigEPos.%X6），ConfigEPos.%X3 激活硬件限位；正负限位经 PZD12 发送，且要放在 SinaPos 之后；回零类型 **8**（EPOS 下只能选 1~14）。

### 报文 105 IRT + 工艺对象（S7-1500，S01080 / S01080R / S01070）
1. 驱动接口模式设为 PROFINET 并保存。
2. 加 CPU（如 1515T-2 PN）、装 GSD、加驱动；删掉默认的 111，在子模块里加 105。
3. 设 IP；同步设置里 RT 等级选 IRT。
4. 分配设备名称。
5. 新建 TO_PositioningAxis：设轴类型和单位，驱动装置和编码器都选报文 105，测量系统选直线或旋转。编码器参数（每转增量、XIST1/XIST2 精细分辨率、圈数）要与驱动侧一致。
6. 程序：MC_Power → MC_Reset → MC_Home（绝对值编码器 Mode=7 设零点）→ MC_MoveAbsolute。
- 报文 102 为 RT 版本（S01070），报文 3 RT 用于 S7-1200（S01060）。S7-1200 G2 跑 105 的做法见下文“报文 105 + 工艺对象方案要点”和 09 笔记。

### FB287 SinaParaS 非周期读写（S01050）
- 输入：Start（上升沿）、ReadWrite（0=读，1=写）、Parameter、Index、ValueWrite1（REAL）、ValueWrite2（DINT）、AxisNo、hardwareId（报文 111 的硬件标识符）。
- 输出：Ready、Busy、Done、ValueRead1、ValueRead2、Format、ErrOrNo、Error、ErrorId、DiagId。
- 示例：读 P10768，ReadWrite=0、Parameter=10768、Index=0，给 Start 上升沿，Done=1 后结果在 ValueRead2（ServoStudio 显示 100）。

### 双编码器全闭环（S01140）
1. 配置第一编码器（增量 A/B）。
2. 速度模式（opmode 0）调 kvp、kvi（直线电机初值 kvp=0.1、kvi=5）。
3. kpvfr=1，调 kpp；串行位置模式（opmode 8）下使 PE 最小。
4. 第二反馈：SFBTYPE=BISS-C；SFBRES 按 `1mm × 1000 ÷ 分辨率 ÷ 4`（0.1 µm 算得 2500，手册示例实际为 250）；LMUNITSNUM/DEN 为传动比（示例 1:20）。
5. SFBMODE=2，手推负载确认 MFB 与 SFB 同向，不同向时取反 SFBDIR 或电机方向。
6. poscontrolmode=5，Encoutmode=0 或 2，SFBMODE=1 开全闭环；KNLDUALLOOPKP = kpp / 6.28，KNLDUALLOOPVFF 先设 1。
7. 验证：目标 200 mm、速度 500 mm/s，反馈 200.000 mm，无过冲。

### 停车功能（S01260，CDHD2S-PN-RS）
- **OFF1**：DISMODE=5，减速度由 DEC 设定；运动单位分子 360000；ModePos=3 运行时把 EnableAxis 置 FALSE。1000 rpm 约 3 s 停住。
- **OFF2 自由停车**：ConfigEPos.%X0 触发，约 0.4 s。
- **OFF3 快速停车**：ConfigEPos.%X1 触发，DISMODE=5，减速度由 DECSTOP 设定，3000 rpm 约 1 s。
- **硬接线急停**：数字 I/O 配急停输入，减速度由 DECSTOP 设定，经 PZD12 读按钮状态。
- 因此新建接口 DB 时 `ConfigEPos` 起始值写 **16#3**（OFF2、OFF3 两位放行，用户实测确认，06 §3.1）。

### 附加报文与故障码
- 900=OutputCam，910=位置比较输出，920=闭环力控。
- 扭矩超限故障码 16#8611（直线电机，[S01030]）。

## TIA V21 实测要点

### PLC 默认安全设置（用户固定要求）
加完 PLC 后立刻设：不保护机密组态数据（`ManagePlcProtection action=unprotectMasterSecret`）、禁用访问控制（`SetDeviceItemAttribute PLC_1/PLC_1 PlcAccessControlConfiguration Disabled`）、开启 PUT/GET（`SetDeviceItemAttribute PLC_1/PLC_1 ProtectionEnablePutGetCommunication True`）。禁用访问控制后不用建用户。S7-1200 G2 上已验证从默认值改到目标值的完整过程（08 §1.4 步骤 9、09 §1）。

### 程序与硬件（06 笔记）
- **注入系统块**：SinaPos、MC 指令都不能直接被背景 DB 引用，否则报 `Dependent object '…' not found`。先导入一个 SCL 外部源，在 VAR 里声明一次实例并调用（如 `VAR Inst : SinaPos; END_VAR BEGIN #Inst();`），生成块后 TIA 会把系统块加到“程序资源”，之后 `DATA_BLOCK x : SinaPos` 才能导入。
- **SinaPos 调用**：17 个输出引脚一个都不能省；`HWIDSTW/HWIDZSW` 填数字常量。接口 DB 的 `CancelTraversing`、`IntermediateStop` 起始值 TRUE，`OverV/OverAcc/OverDec` 为 100，`ConfigEPos` 为 16#3。
- **SD 文档**：起始值不能写在 VAR 声明里；文本源都要带 UTF-8 BOM。
- **GSD 默认报文**：GSDML 里 `SubmoduleItemRef` 加 `UsedInSubslots` 可让设备一加进来就带该报文（高创 DAP 8 的 111 即 `UsedInSubslots="2"`）。GSD 仍要在界面安装。
- **V90 要用 SinaPos 必须用 GSD**：HSP 版 V90 固定 105/IRT，和 RT IO 系统冲突。

### 报文 105 + 工艺对象方案要点（09 笔记，2026-12-08，编译 0/0 并已下载，电机在线运行未验证）
- **需求冲突先问**：这个方案没有 SinaPos。用户要显示“SinaPos 的 ActPosition”时，改为在 OB1 用 `LREAL_TO_REAL("PositioningAxis_1".ActualPosition)` 写到 HMI 用的 DB。
- **报文 111 自动换 102/105 等主报文（2026-12-15 实测已打通）**：
  1. 删除旧报文：用数组路径的 `ManageHardwareObject {devicePathJson:["cdhd2s"], itemPathJson:["cdhd2s","PROFIdrive Module_1","SIEMENS telegram 111, PZD-12/12"], action:"deleteItem", dryRun:false}`（数组路径保留名称中的 `/`），`verifiedAbsent:true`。
  2. 插入新报文：用 `InvokeObject {objectKind:"DeviceItem", objectPath:"cdhd2s/cdhd2s/PROFIdrive Module_1", methodName:"PlugNew", args:["GSD:GSDML-V2.35-SERVOTRONIX-CDHD2S-20260124.XML/SM/ID_PROFIdrive_ST102","SIEMENS telegram 102, PZD-6/10",1], allowWrite:true}`（换 105 改为 `ID_PROFIdrive_ST105`）。注意不要用 `PlugDeviceItem` 传 GSD 标识符（可能触发全目录搜索卡超时）；`InvokeObject` 返回对象序列化会报 cycle 错误，属于无害报错，实际已插好，随后用 `GetDeviceItemTree` / `ReadDeviceAddressing` 读回确认即可。
- **IRT**：用户换成 105 后读回已是 IRT、同步从站、1 ms，硬件编译 0/0。是否由 TIA 自动设置未确认。1200 G2 不支持 `HighPerformanceActive`，也没有写 RtClass、SyncRole 的工具。
- **TO 版本**：S7-1200 G2 V4.1 用 `TO_PositioningAxis` **9.0**，MC 指令也是 9.0。create 前先保存，版本不对会让 TIA 退出。
- **TO 参数**：`_Properties.MotionType`=1 为旋转（单位自动变成 1005=°），`Sensor[1].Type`=1 为绝对值，`Sensor[1].Parameter.StepsPerRevolution`、`FineResolutionXist1/2`、`DeterminableRevolutions`。读单个参数时带 `parameter`，否则返回 32000 字符。
- **绑定报文**：`ConfigureMotionHardwareConnection interfaceKind=actor action=connect inputBitAddress=0 outputBitAddress=0`（地址单位为位），编码器会自动一起绑定。
- **MC 指令注入**：用 `assets/plc105/FB_MCProbe.scl` 生成一次，导入背景 DB 和 OB1 后删掉这个 FB。

### 工程流程通用要点（08、09 笔记）
- **让用户改工程前**：`SaveProject` → `CloseProject` → `Disconnect` 依次调用，不要并行。用户改完后，`Connect` 再 `OpenProject {path}`。
- **手动项一次交给用户**：Basic 面板的起始画面、按钮事件、按下高亮、HMI 下载；Unified 面板的取消勾选“激活加密传送”；以及首次配置驱动时的分配设备名称（若驱动已有同名则可跳过）。主报文更换（111→102/105）已可全自动完成。
- **下载**：CPU 已有系统数据时传 `promptAnswersJson:{"OverwriteSystemData":"Overwrite"}`（需用户授权覆盖）。下载后能 ping 通驱动 IP，说明设备名称分配正确。
- **省 token**：不要调用 `SearchInstalledGsdDevices`；`AddGsdDeviceWithProbe` 用完整 GSD 文件名 `GSDML-V2.35-SERVOTRONIX-CDHD2S-20260124` 作关键字，只看开头的 `"Ok":true`；硬件和软件一起编译用 `CompileDevice`；查签名用 `FindTools(limit=1)`，少用 `GetToolUsage`。
- **本机 PowerShell**：运行 .ps1 用 `powershell -NoProfile -ExecutionPolicy Bypass -File`；含中文的 .ps1 要带 BOM；输出被回显淹没时写到文件再读；ping 用 `cmd /c "ping … > file"`。

### Unified 面板方案要点（10 笔记，2026-12-08，PLC 0/0 并已下载，HMI 剩运行系统密码 2 个错误）
- **硬件目录没有 MTP900**。Unified Basic 只有 MTP400/700/1000/1200（订货号 6AV2 123-3xB32-0AW0，版本 21.0.0.0），Comfort 有 MTP700/1000 等。用户说 MTP900 时先让他选。
- **MTP1000 Unified Basic 接口名是 `PROFINET Interface_GBit`**，HMI 连接的本地接口路径要用它。
- **变量**：`EnsureUnifiedHmiTag` 同时传 `plcTag`、`address`（DB10 绝对地址）、`connectionName:"HMI_连接_1"`。
- **画面**：`EnsureUnifiedHmiScreen`（1280×800，第一个画面自动成为起始画面）→ `EnsureUnifiedHmiScreenItem` 建控件 → `ApplyUnifiedHmiScreenDesignJson` 批量写文字 → `BindUnifiedHmiTagDynamization` 绑 IO 域 `ProcessValue`。
- **按钮事件可以用工具做**：`SetUnifiedHmiButtonEventScriptCode`，事件 `Tapped`（单击）、`Down`（按下）、`Up`（松开）。脚本用 `Tags("x").Write(true/false)`，取反用 `let t=Tags("x"); t.Write(t.Read()?false:true);`。**不要用 `HMIRuntime.Tags.SysFct.SetBit/ResetBit/InvertBit`**，编译报错。写完必须编译检查。
- **按下高亮不要用 `ManageUnifiedDynamization` 建 Tag 映射表**（会让 TIA 崩溃）。**替代方案（2026-12-15 实测编译 0 脚本错误）**：直接在按钮的 `Tapped` / `Down` / `Up` 事件脚本里改 `item.BackColor = 0xFF00C853`（高亮绿）/ `0xFFE0E0E0`（恢复灰）；如仍需 Tag 绑定外观动画再交用户在界面配。
- **每类 HMI 修改后立刻 `SaveProject`**。崩溃后 `Disconnect` → `Connect` → `OpenProject` 即可恢复。
- **运行系统密码错误**：HMI 编译固定报 2 个密码错误时，在触摸屏设备配置里**取消勾选“激活加密传送”**即可，不用设密码（用户实测）。2026-12-15 实测 `DumpDeviceAttributes(HMI_1)` 无加密/传送相关属性、`UpdateUnifiedRuntimeSettings` 仅支持 `StartScreen`/`ScreenResolution`，确认此项仍需在界面改，新建 Unified 工程时列为手动项。
- 驱动器若已有同名设备名称（之前分配过 `cdhd2s`），可以不重新分配；下载后 ping 通驱动即可确认。

### HMI 要点（07 笔记）
- **两套平台不通用**：Unified（MTP1000）用 `ManageUnified*`；Basic/Classic（KTP900）标签只能用绝对地址。按钮事件、按下高亮、起始画面都没有接口，只能在界面配。事件已试过 9 种写法，最后一次是 `Hmi.Event.EventHandler`，都报“不支持”，不要再试。
- **先建连接再导标签**：没有 HMI↔PLC 连接时导入 Classic 标签表会让 TIA 崩溃。`ManageCommunicationConnection` 会误报失败，但连接 `HMI_连接_1` 已建成，不要重复创建。
- **标准 DB 偏移按 2 字节对齐**：布尔量按位连续，非布尔成员从下一个偶数字节开始。DB_SinaPos_Io 里 `ModePos=DBD2`、`ActPosition=DBD30`；DB_HMI（09 方案）里 `JogVelocity=DBD2`、`ActPosition=DBD6`。
- **换型会让句柄失效**：删、加 HMI 设备后要重连；导入前先 `SaveProject`。画面必须 800×480。
- **仿真连不上**：先查 PUT/GET 是否开启并已重新下载硬件；再查 S7ONLINE 访问点是否被指到 PLCSIM。显示 `#####` 是格式串装不下，不是通讯问题。

## 排查提示
- 报文或参数读写失败：先核对 hardwareId 和 Parameter 号，再看 ErrorId、ErrOrNo。
- 电机方向不对：查 mfbdir；双反馈时查 SFBDIR。
- 扭矩超限（如 16#8611）：核对 ilimpos/ilimneg 与 QW90/QW92 的换算。
- 位置偏差大：PNUM 与运动单位分子要匹配，两端位置反馈 1:1；用 TO 时核对编码器每转增量和精细分辨率。

## 使用注意
- 校验电机、调增益、在线使能和点动时电机会动，先确认机械安全、限位和急停可用。
- 手册参数值来自特定固件和机型，换型号或固件前要复核；步骤和地址是示例，以实际 PLC 型号、GSD 版本和驱动固件为准。
- 截图里的数值、PZD 位序有原文差异时，笔记里并列记录了多个版本，回答时一并说明。
- 01~05 是手册提取，06~10 是 V21 实测。两者适用场景不同，结论不要互相覆盖：手册示例多为 S7-1200/V19，06 为 S7-1500，07~10 为 S7-1216 G2。
- 二进制 TIA 工程、GSD XML、.ssv 原文件和原厂手册不在本仓库内，关键结论已写进 03、06~10 号笔记。

## Resources

### references/
- `00_总索引.md`：入口，资料地图与方案速查。
- `01_`~`04_`：手册专题笔记。
- `06_博途工程实现实测(V21).md`：脚本化建工程的原理与坑。
- `07_HMI组态与联调实测(V21).md`：触摸屏组态与仿真联调。
- `08_新建工程快速流程(S7-1216+KTP900).md`：报文 111 + SinaPos 方案的按序流程。
- `09_新建工程快速流程(S7-1216+报文105+TO+KTP900).md`：报文 105 + 工艺对象 + MC 指令方案的按序流程。
- `10_新建工程快速流程(S7-1216+报文111+MTP1000 Unified).md`：报文 111 + SinaPos + Unified 面板方案的按序流程，含按钮事件脚本、崩溃恢复。

### assets/
- `plc/`、`hmi/`：报文 111 + SinaPos 方案的 SCL、S7DCL、DB XML、HMI 模板与 `build_hmi.ps1`。
- `plc105/`、`hmi105/`：报文 105 + 工艺对象方案的 `make_plc.ps1`、DB_HMI、FB_MCProbe、背景 DB、OB1 与 `build_hmi.ps1`（会读取 `hmi/` 下的模板）。
