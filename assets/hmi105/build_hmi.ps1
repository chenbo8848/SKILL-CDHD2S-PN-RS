$ErrorActionPreference = 'Stop'
$tplDir = Join-Path $PSScriptRoot '..\hmi'
$out = Join-Path $PSScriptRoot 'out'
New-Item -ItemType Directory -Force $out | Out-Null
$utf8 = New-Object System.Text.UTF8Encoding($false)
$conn = 'HMI_' + [char]0x8FDE + [char]0x63A5 + '_1'

function Save-Xml($doc, $path) {
    $ws = New-Object System.Xml.XmlWriterSettings
    $ws.Encoding = $utf8; $ws.Indent = $true
    $w = [System.Xml.XmlWriter]::Create($path, $ws); $doc.Save($w); $w.Close()
}

# ---------- tags (DB_HMI = DB10, standard layout) ----------
$t = New-Object System.Xml.XmlDocument; $t.PreserveWhitespace = $false
$t.Load("$tplDir\KTP900_Tags_Absolute.xml")
$tbl = $t.SelectSingleNode('//Hmi.Tag.TagTable')
$tbl.SelectSingleNode('AttributeList/Name').InnerText = 'HMI_Axis'
$tags = @($tbl.SelectNodes('ObjectList/Hmi.Tag.Tag'))
$boolTpl = $tags[0]; $numTpl = $tags[3]
$objList = $tbl.SelectSingleNode('ObjectList')
foreach ($n in $tags) { [void]$objList.RemoveChild($n) }
$defs = @(
  @('HMI_Enable',      '%DB10.DBX0.0', 'Bool'),
  @('HMI_Reset',       '%DB10.DBX0.1', 'Bool'),
  @('HMI_JogFwd',      '%DB10.DBX0.2', 'Bool'),
  @('HMI_JogRev',      '%DB10.DBX0.3', 'Bool'),
  @('HMI_JogVelocity', '%DB10.DBD2',   'Real'),
  @('HMI_ActPosition', '%DB10.DBD6',   'Real')
)
$id = 1
foreach ($d in $defs) {
  $tpl = if ($d[2] -eq 'Bool') { $boolTpl } else { $numTpl }
  $n = $tpl.CloneNode($true)
  $n.SetAttribute('ID', [string]$id); $id++
  $n.SelectSingleNode('AttributeList/Name').InnerText = $d[0]
  $n.SelectSingleNode('AttributeList/LogicalAddress').InnerText = $d[1]
  $n.SelectSingleNode('LinkList/Connection/Name').InnerText = $conn
  $n.SelectSingleNode('LinkList/AcquisitionCycle/Name').InnerText = '100 ms'
  if ($d[2] -ne 'Bool') {
    $n.SelectSingleNode('LinkList/DataType/Name').InnerText = $d[2]
    $n.SelectSingleNode('LinkList/HmiDataType/Name').InnerText = $d[2]
  }
  [void]$objList.AppendChild($n)
}
Save-Xml $t "$out\Tags.xml"

# ---------- screen ----------
$s = New-Object System.Xml.XmlDocument; $s.PreserveWhitespace = $false
$s.Load("$tplDir\KTP900_Screen_v3.xml")
$layerList = $s.SelectSingleNode('//Hmi.Screen.ScreenLayer/ObjectList')
$btnTpl  = $layerList.SelectSingleNode("Hmi.Screen.Button[AttributeList/ObjectName='BtnEnable']").CloneNode($true)
$lblTpl  = $layerList.SelectSingleNode("Hmi.Screen.TextField[AttributeList/ObjectName='TxtModeLabel']").CloneNode($true)
$ioInTpl = $layerList.SelectSingleNode("Hmi.Screen.IOField[AttributeList/ObjectName='IO_ModePos']").CloneNode($true)
$ioOutTpl= $layerList.SelectSingleNode("Hmi.Screen.IOField[AttributeList/ObjectName='IO_ActPosition']").CloneNode($true)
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
  @('BtnEnable', '使能',     'HMI_Enable', 40),
  @('BtnReset',  '复位',     'HMI_Reset',  230),
  @('BtnJogFwd', '正向点动', 'HMI_JogFwd', 420),
  @('BtnJogRev', '负向点动', 'HMI_JogRev', 610)
)
foreach ($b in $btns) {
  $n = $btnTpl.CloneNode($true)
  Set-Attr $n 'ObjectName' $b[0]; Set-Attr $n 'Left' $b[3]; Set-Attr $n 'Top' 90
  Set-Attr $n 'Width' 150; Set-Attr $n 'Height' 70
  Set-Texts $n 'TextOff' $b[1]
  Set-Texts $n 'TextOn' ('● ' + $b[1])
  Set-TagName $n $b[2]
  [void]$layerList.AppendChild($n)
}
$l1 = $lblTpl.CloneNode($true)
Set-Attr $l1 'ObjectName' 'TxtJogVelLabel'; Set-Attr $l1 'Left' 40; Set-Attr $l1 'Top' 220; Set-Attr $l1 'Width' 110; Set-Attr $l1 'Height' 40
Set-Texts $l1 'Text' '点动速度'
[void]$layerList.AppendChild($l1)
$i1 = $ioInTpl.CloneNode($true)
Set-Attr $i1 'ObjectName' 'IO_JogVelocity'; Set-Attr $i1 'Left' 160; Set-Attr $i1 'Top' 215; Set-Attr $i1 'Width' 200; Set-Attr $i1 'Height' 50
Set-Attr $i1 'Mode' 'InOutput'; Set-Attr $i1 'FormatPattern' '9999.9'
Set-TagName $i1 'HMI_JogVelocity'
[void]$layerList.AppendChild($i1)
$l2 = $lblTpl.CloneNode($true)
Set-Attr $l2 'ObjectName' 'TxtPosLabel'; Set-Attr $l2 'Left' 420; Set-Attr $l2 'Top' 220; Set-Attr $l2 'Width' 100; Set-Attr $l2 'Height' 40
Set-Texts $l2 'Text' '位置'
[void]$layerList.AppendChild($l2)
$i2 = $ioOutTpl.CloneNode($true)
Set-Attr $i2 'ObjectName' 'IO_ActPosition'; Set-Attr $i2 'Left' 530; Set-Attr $i2 'Top' 215; Set-Attr $i2 'Width' 220; Set-Attr $i2 'Height' 50
Set-Attr $i2 'Mode' 'Output'; Set-Attr $i2 'FormatPattern' 's999999.999'
Set-TagName $i2 'HMI_ActPosition'
[void]$layerList.AppendChild($i2)

$counter = 0
foreach ($e in $s.SelectNodes('//*[@ID]')) { $e.SetAttribute('ID', ('{0:X}' -f $counter)); $counter++ }
Save-Xml $s "$out\Screen.xml"
"tags=$($defs.Count) ids=$counter"
