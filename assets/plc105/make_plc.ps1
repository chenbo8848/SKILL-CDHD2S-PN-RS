$ErrorActionPreference = 'Stop'
$dir = Join-Path $PSScriptRoot 'plc'
New-Item -ItemType Directory -Force $dir | Out-Null
$bom = New-Object System.Text.UTF8Encoding($true)
function W($name, $text) { [System.IO.File]::WriteAllText((Join-Path $dir $name), $text, $bom) }

# ---------- DB_HMI (standard layout, DB10) ----------
$members = @(
  @('Enable','Bool','FALSE','使能（HMI 取反位）'),
  @('Reset','Bool','FALSE','复位（HMI 按下置位/松开复位）'),
  @('JogFwd','Bool','FALSE','正向点动'),
  @('JogRev','Bool','FALSE','负向点动'),
  @('JogVelocity','Real','10.0','点动速度 °/s（HMI 输入框）'),
  @('ActPosition','Real','0.0','实际位置 °（HMI 显示框）'),
  @('Power_Status','Bool','FALSE','MC_Power.Status'),
  @('Power_Busy','Bool','FALSE','MC_Power.Busy'),
  @('Power_Error','Bool','FALSE','MC_Power.Error'),
  @('Power_ErrorID','Word','16#0','MC_Power.ErrorID'),
  @('Reset_Done','Bool','FALSE','MC_Reset.Done'),
  @('Reset_Busy','Bool','FALSE','MC_Reset.Busy'),
  @('Reset_Aborted','Bool','FALSE','MC_Reset.CommandAborted'),
  @('Reset_Error','Bool','FALSE','MC_Reset.Error'),
  @('Reset_ErrorID','Word','16#0','MC_Reset.ErrorID'),
  @('Jog_InVelocity','Bool','FALSE','MC_MoveJog.InVelocity'),
  @('Jog_Busy','Bool','FALSE','MC_MoveJog.Busy'),
  @('Jog_Aborted','Bool','FALSE','MC_MoveJog.CommandAborted'),
  @('Jog_Error','Bool','FALSE','MC_MoveJog.Error'),
  @('Jog_ErrorID','Word','16#0','MC_MoveJog.ErrorID')
)
$sb = New-Object System.Text.StringBuilder
foreach ($m in $members) {
  [void]$sb.AppendLine("            <Member Name=`"$($m[0])`" Datatype=`"$($m[1])`">")
  [void]$sb.AppendLine("              <Comment><MultiLanguageText Lang=`"zh-CN`">$($m[3])</MultiLanguageText></Comment>")
  [void]$sb.AppendLine("              <StartValue>$($m[2])</StartValue>")
  [void]$sb.AppendLine("            </Member>")
}
$db = @"
<?xml version="1.0" encoding="utf-8"?>
<Document>
  <Engineering version="V21" />
  <SW.Blocks.GlobalDB ID="0">
    <AttributeList>
      <Interface>
        <Sections xmlns="http://www.siemens.com/automation/Openness/SW/Interface/v5">
          <Section Name="Static">
$($sb.ToString())          </Section>
        </Sections>
      </Interface>
      <MemoryLayout>Standard</MemoryLayout>
      <Name>DB_HMI</Name>
      <Namespace />
      <Number>10</Number>
      <ProgrammingLanguage>DB</ProgrammingLanguage>
    </AttributeList>
  </SW.Blocks.GlobalDB>
</Document>
"@
W 'DB_HMI.xml' $db

# ---------- instance DBs ----------
foreach ($fb in 'MC_Power','MC_Reset','MC_MoveJog') {
  W "$($fb)_DB.s7dcl" @"
{
    S7_Optimized := "TRUE";
    S7_StandardRetain := "FALSE";
    S7_Version := "0.1"
}
DATA_BLOCK $($fb)_DB : $fb
END_DATA_BLOCK
"@
}

# ---------- OB1 ----------
W 'Main.s7dcl' @'
{
    S7_Optimized := "TRUE";
    S7_PreferredLanguage := "LAD";
    S7_Version := "0.1"
}
ORGANIZATION_BLOCK "Main"
    { S7_Language := "LAD" }
    NETWORK
        RUNG wire#powerrail
            "MC_Power_DB".MC_Power(
                Axis      := "PositioningAxis_1",
                Enable    := "DB_HMI".Enable,
                StartMode := 1,
                StopMode  := 0,
                Status    => "DB_HMI".Power_Status,
                Busy      => "DB_HMI".Power_Busy,
                Error     => "DB_HMI".Power_Error,
                ErrorID   => "DB_HMI".Power_ErrorID
            )
        END_RUNG
    END_NETWORK
    { S7_Language := "LAD" }
    NETWORK
        RUNG wire#powerrail
            "MC_Reset_DB".MC_Reset(
                Axis           := "PositioningAxis_1",
                Execute        := "DB_HMI".Reset,
                Restart        := FALSE,
                Done           => "DB_HMI".Reset_Done,
                Busy           => "DB_HMI".Reset_Busy,
                CommandAborted => "DB_HMI".Reset_Aborted,
                Error          => "DB_HMI".Reset_Error,
                ErrorID        => "DB_HMI".Reset_ErrorID
            )
        END_RUNG
    END_NETWORK
    { S7_Language := "LAD" }
    NETWORK
        RUNG wire#powerrail
            "MC_MoveJog_DB".MC_MoveJog(
                Axis               := "PositioningAxis_1",
                JogForward         := "DB_HMI".JogFwd,
                JogBackward        := "DB_HMI".JogRev,
                Velocity           := "DB_HMI".JogVelocity,
                Acceleration       := -1.0,
                Deceleration       := -1.0,
                Jerk               := -1.0,
                PositionControlled := TRUE,
                InVelocity         => "DB_HMI".Jog_InVelocity,
                Busy               => "DB_HMI".Jog_Busy,
                CommandAborted     => "DB_HMI".Jog_Aborted,
                Error              => "DB_HMI".Jog_Error,
                ErrorID            => "DB_HMI".Jog_ErrorID
            )
        END_RUNG
    END_NETWORK
    { S7_Language := "SCL" }
    NETWORK
        "DB_HMI".ActPosition := LREAL_TO_REAL("PositioningAxis_1".ActualPosition);
    END_NETWORK
END_ORGANIZATION_BLOCK
'@
Get-ChildItem $dir | Select-Object Name, Length | Format-Table -AutoSize | Out-String
