# Иконка аддона Zim Hide (128x128 PNG) — рисуется целиком кодом, без ИИ.
# Сюжет: пузырь чата + колонка сайдбара, перечёркнутые красной чертой.
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$outDir = Join-Path $root "src\main\resources\assets\zim-hide"
New-Item -ItemType Directory -Force $outDir | Out-Null
$outPath = Join-Path $outDir "icon.png"

$S = 512
$bmp = New-Object System.Drawing.Bitmap($S, $S, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.Clear([System.Drawing.Color]::Transparent)

function New-RoundRect([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}

# --- фон: тёмный графит -> сине-зелёный ---
$bgPath = New-RoundRect 6 6 500 500 104
$bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    (New-Object System.Drawing.Point(0, 0)),
    (New-Object System.Drawing.Point(512, 512)),
    [System.Drawing.Color]::FromArgb(255, 14, 22, 32),
    [System.Drawing.Color]::FromArgb(255, 24, 52, 62))
$g.FillPath($bgBrush, $bgPath)

$ringPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(90, 79, 209, 180), 6)
$g.DrawPath($ringPen, (New-RoundRect 16 16 480 480 96))

# --- пузырь чата ---
$bubbleBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 234, 242, 248))
$bubblePath = New-RoundRect 54 108 252 168 44
$g.FillPath($bubbleBrush, $bubblePath)
# хвостик
$tail = @(
    (New-Object System.Drawing.PointF(104, 258)),
    (New-Object System.Drawing.PointF(104, 322)),
    (New-Object System.Drawing.PointF(176, 258))
)
$g.FillPolygon($bubbleBrush, [System.Drawing.PointF[]]$tail)

# три точки внутри пузыря
$dotBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 22, 34, 46))
foreach ($dx in @(126, 180, 234)) {
    $g.FillEllipse($dotBrush, ($dx - 16), 176, 32, 32)
}

# --- колонка сайдбара справа ---
$barBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 79, 209, 180))
$bars = @(
    @(352, 132, 106, 30),
    @(352, 190, 86, 30),
    @(352, 248, 62, 30)
)
foreach ($b in $bars) {
    $g.FillPath($barBrush, (New-RoundRect $b[0] $b[1] $b[2] $b[3] 15))
}

# --- перечёркивание: тёмная подложка + красная черта ---
$underPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(190, 14, 22, 32), 52)
$underPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$underPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$g.DrawLine($underPen, 96, 430, 424, 96)

$slashPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 255, 77, 109), 32)
$slashPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$slashPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$g.DrawLine($slashPen, 96, 430, 424, 96)

$g.Dispose()

# --- ресайз до 128x128 ---
$icon = New-Object System.Drawing.Bitmap(128, 128, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g2 = [System.Drawing.Graphics]::FromImage($icon)
$g2.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g2.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g2.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g2.DrawImage($bmp, 0, 0, 128, 128)
$g2.Dispose()

$icon.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
$icon.Dispose()
$bmp.Dispose()

Write-Host "Icon: $outPath"
