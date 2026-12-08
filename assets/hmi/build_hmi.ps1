$ErrorActionPreference = 'Stop'
$src = $PSScriptRoot
$out = Join-Path $PSScriptRoot 'out'
New-Item -ItemType Directory -Force $out | Out-Null
$utf8 = New-Object System.Text.UTF8Encoding($false)
$conn = 'HMI_' + [char]0x8FDE + [char]0x63A5 + '_1'

function Save-Xml($doc, $path) {
    $ws = New-Object System.Xml.XmlWriterSettings
    $ws.Encoding = $utf8; $ws.Indent = $true
    $w = [System.Xml.XmlWriter]::Create($path, $ws); $doc.Save($w); $w.Close()
}

# ---------- tags ----------
$t = New-Object System.Xml.XmlDocument; $t.PreserveWhitespace = $false
$t.Load("$src\KTP900_Tags_Absolute.xml")
$tbl = $t.SelectSingleNode('//Hmi.Tag.TagTable')
$tbl.SelectSingleNode('AttributeList/Name').InnerText = 'HMI_Cmd'
$tags = @($tbl.SelectNodes('ObjectList/Hmi.Tag.Tag'))
$boolTpl = $tags[0]; $dintTpl = $tags[3]
$objList = $tbl.SelectSingleNode('ObjectList')
foreach ($n in $tags) { [void]$objList.RemoveChild($n) }
$defs = @(
  @('HMI_EnablePB',  '%DB10.DBX0.0', 'b'),
  @('HMI_ResetPB',   '%DB10.DBX1.0', 'b'),
  @('HMI_JogFwdPB',  '%DB10.DBX0.5', 'b'),
  @('HMI_JogRevPB',  '%DB10.DBX0.6', 'b'),
  @('HMI_ModePos',   '%DB10.DBD2',   'd'),
  @('HMI_ActPosition','%DB10.DBD30', 'd')
)
$id = 1
foreach ($d in $defs) {
  $tpl = if ($d[2] -eq 'b') { $boolTpl } else { $dintTpl }
  $n = $tpl.CloneNode($true)
  $n.SetAttribute('ID', [string]$id); $id++
  $n.SelectSingleNode('AttributeList/Name').InnerText = $d[0]
  $n.SelectSingleNode('AttributeList/LogicalAddress').InnerText = $d[1]
  $n.SelectSingleNode('LinkList/Connection/Name').InnerText = $conn
  [void]$objList.AppendChild($n)
}
Save-Xml $t "$out\Tags.xml"

# ---------- screen ----------
$s = New-Object System.Xml.XmlDocument; $s.PreserveWhitespace = $false
$s.Load("$src\KTP900_Screen_v3.xml")
$layerList = $s.SelectSingleNode('//Hmi.Screen.ScreenLayer/ObjectList')
$btnTpl  = $layerList.SelectSingleNode("Hmi.Screen.Button[AttributeList/ObjectName='BtnEnable']")
$lblTpl  = $layerList.SelectSingleNode("Hmi.Screen.TextField[AttributeList/ObjectName='TxtModeLabel']")
$ioModeTpl = $layerList.SelectSingleNode("Hmi.Screen.IOField[AttributeList/ObjectName='IO_ModePos']")
$ioPosTpl  = $layerList.SelectSingleNode("Hmi.Screen.IOField[AttributeList/ObjectName='IO_ActPosition']")
if (-not ($btnTpl -and $lblTpl -and $ioModeTpl -and $ioPosTpl)) { throw 'template missing' }
$btnTpl = $btnTpl.CloneNode($true); $lblTpl = $lblTpl.CloneNode($true)
$ioModeTpl = $ioModeTpl.CloneNode($true); $ioPosTpl = $ioPosTpl.CloneNode($true)
foreach ($n in @($layerList.ChildNodes)) { [void]$layerList.RemoveChild($n) }

function Set-Attr($node, $name, $val) {
  $x = $node.SelectSingleNode("AttributeList/$name")
  if ($x) { $x.InnerText = [string]$val } else { throw "attr $name missing in $($node.Name)" }
}
function Set-Texts($node, $comp, $text) {
  foreach ($p in $node.SelectNodes(".//MultilingualText[@CompositionName='$comp']//p")) { $p.InnerText = $text }
}
function Set-TagName($node, $tag) {
  $x = $node.SelectSingleNode('.//LinkList/Tag/Name'); if ($x) { $x.InnerText = '"' + $tag + '"' }
}

$btns = @(
  @('BtnEnable', ([string][char]0x4F7F + [char]0x80FD), 'HMI_EnablePB', 40),
  @('BtnReset',  ([string][char]0x590D + [char]0x4F4D), 'HMI_ResetPB', 230),
  @('BtnJogFwd', ([string][char]0x6B63 + [char]0x5411 + [char]0x70B9 + [char]0x52A8), 'HMI_JogFwdPB', 420),
  @('BtnJogRev', ([string][char]0x8D1F + [char]0x5411 + [char]0x70B9 + [char]0x52A8), 'HMI_JogRevPB', 610)
)
foreach ($b in $btns) {
  $n = $btnTpl.CloneNode($true)
  Set-Attr $n 'ObjectName' $b[0]; Set-Attr $n 'Left' $b[3]; Set-Attr $n 'Top' 90
  Set-Attr $n 'Width' 150; Set-Attr $n 'Height' 70
  Set-Texts $n 'TextOff' $b[1]
  Set-Texts $n 'TextOn' ([string][char]0x25CF + ' ' + $b[1])
  Set-TagName $n $b[2]
  [void]$layerList.AppendChild($n)
}
$modeLbl = ([string][char]0x6A21 + [char]0x5F0F)
$posLbl  = ([string][char]0x4F4D + [char]0x7F6E)
$l1 = $lblTpl.CloneNode($true)
Set-Attr $l1 'ObjectName' 'TxtModeLabel'; Set-Attr $l1 'Left' 40; Set-Attr $l1 'Top' 220; Set-Attr $l1 'Width' 100; Set-Attr $l1 'Height' 40
Set-Texts $l1 'Text' $modeLbl
[void]$layerList.AppendChild($l1)
$i1 = $ioModeTpl.CloneNode($true)
Set-Attr $i1 'ObjectName' 'IO_ModePos'; Set-Attr $i1 'Left' 150; Set-Attr $i1 'Top' 215; Set-Attr $i1 'Width' 200; Set-Attr $i1 'Height' 50
Set-Attr $i1 'Mode' 'InOutput'; Set-Attr $i1 'FormatPattern' '9999'
Set-TagName $i1 'HMI_ModePos'
[void]$layerList.AppendChild($i1)
$l2 = $lblTpl.CloneNode($true)
Set-Attr $l2 'ObjectName' 'TxtPosLabel'; Set-Attr $l2 'Left' 420; Set-Attr $l2 'Top' 220; Set-Attr $l2 'Width' 100; Set-Attr $l2 'Height' 40
Set-Texts $l2 'Text' $posLbl
[void]$layerList.AppendChild($l2)
$i2 = $ioPosTpl.CloneNode($true)
Set-Attr $i2 'ObjectName' 'IO_ActPosition'; Set-Attr $i2 'Left' 530; Set-Attr $i2 'Top' 215; Set-Attr $i2 'Width' 200; Set-Attr $i2 'Height' 50
Set-Attr $i2 'Mode' 'Output'; Set-Attr $i2 'FormatPattern' 's9999999999'
Set-TagName $i2 'HMI_ActPosition'
[void]$layerList.AppendChild($i2)

# renumber IDs
$counter = 0
foreach ($e in $s.SelectNodes('//*[@ID]')) { $e.SetAttribute('ID', ('{0:X}' -f $counter)); $counter++ }
Save-Xml $s "$out\Screen.xml"
"tags=$($defs.Count) ids=$counter"
