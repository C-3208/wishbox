# make-icons.ps1 — generate PNG icons for the Wish Box PWA (Windows PowerShell 5.1+)
# Usage: double-click tools\make-icons.ps1 or run:  powershell -ExecutionPolicy Bypass -File tools\make-icons.ps1
# Output: ..\icons\icon-192.png, icon-512.png, maskable-512.png, apple-touch-icon.png

Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'

$outDir = Join-Path (Split-Path -Parent $PSScriptRoot) 'icons'
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir | Out-Null }

function New-RoundRectPath {
    param([double]$x, [double]$y, [double]$w, [double]$h, [double]$r)
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    if ($r -le 0.5) {
        $rect = New-Object System.Drawing.RectangleF -ArgumentList ([single]$x), ([single]$y), ([single]$w), ([single]$h)
        $p.AddRectangle($rect)
    } else {
        $d = [Math]::Min($r * 2, [Math]::Min($w, $h))
        $p.AddArc([single]$x, [single]$y, [single]$d, [single]$d, [single]180, [single]90)
        $p.AddArc([single]($x + $w - $d), [single]$y, [single]$d, [single]$d, [single]270, [single]90)
        $p.AddArc([single]($x + $w - $d), [single]($y + $h - $d), [single]$d, [single]$d, [single]0, [single]90)
        $p.AddArc([single]$x, [single]($y + $h - $d), [single]$d, [single]$d, [single]90, [single]90)
        $p.CloseFigure()
    }
    return $p
}

function Draw-Icon {
    param(
        [int]$Size,
        [string]$OutFile,
        [double]$Scale = 0.92,
        [int]$CornerPct = 22,
        [switch]$FullBleed
    )

    $bmp = New-Object System.Drawing.Bitmap -ArgumentList $Size, $Size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.Clear([System.Drawing.Color]::FromArgb(0, 0, 0, 0))

    # ---- background ----
    $radius = 0.0
    if (-not $FullBleed) { $radius = $Size * $CornerPct / 100.0 }
    $bgPath = New-RoundRectPath 0 0 $Size $Size $radius
    $bgRect = New-Object System.Drawing.RectangleF -ArgumentList ([single]0), ([single]0), ([single]$Size), ([single]$Size)
    $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush -ArgumentList $bgRect, ([System.Drawing.ColorTranslator]::FromHtml('#4b2f86')), ([System.Drawing.ColorTranslator]::FromHtml('#1b1136')), ([single]90)
    $g.FillPath($bgBrush, $bgPath)

    # ---- glow ----
    $glowPath = New-Object System.Drawing.Drawing2D.GraphicsPath
    $gr = $Size * 0.46
    $glowPath.AddEllipse([single]($Size * 0.5 - $gr), [single]($Size * 0.36 - $gr), [single]($gr * 2), [single]($gr * 2))
    $glowBrush = New-Object System.Drawing.Drawing2D.PathGradientBrush -ArgumentList $glowPath
    $glowBrush.CenterColor = [System.Drawing.Color]::FromArgb(140, 167, 139, 250)
    $glowBrush.SurroundColors = [System.Drawing.Color[]]@([System.Drawing.Color]::FromArgb(0, 167, 139, 250))
    $g.FillPath($glowBrush, $glowPath)

    # ---- unit -> pixel mapping ----
    $cx = $Size * 0.5
    $cy = $Size * 0.5
    $su = $Size * $Scale
    function PX([double]$u) { return $cx + ($u - 0.5) * $su }
    function PY([double]$v) { return $cy + ($v - 0.5) * $su }
    function SW([double]$w) { return $w * $su }

    # ---- box body ----
    $bx = PX 0.26; $by = PY 0.42; $bw = SW 0.48; $bh = SW 0.36
    $bodyPath = New-RoundRectPath $bx $by $bw $bh (SW 0.06)
    $bodyRect = New-Object System.Drawing.RectangleF -ArgumentList ([single]$bx), ([single]$by), ([single]$bw), ([single]$bh)
    $bodyBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush -ArgumentList $bodyRect, ([System.Drawing.ColorTranslator]::FromHtml('#8b5cf6')), ([System.Drawing.ColorTranslator]::FromHtml('#4c2d92')), ([single]90)
    $g.FillPath($bodyBrush, $bodyPath)

    # ---- ribbon on body ----
    $ribBrush = New-Object System.Drawing.SolidBrush -ArgumentList ([System.Drawing.ColorTranslator]::FromHtml('#ff9ecb'))
    $ribPath = New-RoundRectPath (PX 0.465) $by (SW 0.07) $bh (SW 0.008)
    $g.FillPath($ribBrush, $ribPath)

    # ---- lid ----
    $lx = PX 0.22; $ly = PY 0.30; $lw = SW 0.56; $lh = SW 0.15
    $lidPath = New-RoundRectPath $lx $ly $lw $lh (SW 0.05)
    $lidRect = New-Object System.Drawing.RectangleF -ArgumentList ([single]$lx), ([single]$ly), ([single]$lw), ([single]$lh)
    $lidBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush -ArgumentList $lidRect, ([System.Drawing.ColorTranslator]::FromHtml('#ffe08a')), ([System.Drawing.ColorTranslator]::FromHtml('#f0a93b')), ([single]90)
    $g.FillPath($lidBrush, $lidPath)

    # ---- ribbon on lid ----
    $ribLidPath = New-RoundRectPath (PX 0.465) $ly (SW 0.07) $lh (SW 0.008)
    $g.FillPath($ribBrush, $ribLidPath)

    # ---- bow ----
    $goldBrush = New-Object System.Drawing.SolidBrush -ArgumentList ([System.Drawing.ColorTranslator]::FromHtml('#ffd166'))
    $bowW = SW 0.19; $bowH = SW 0.13
    $g.FillEllipse($goldBrush, [single]((PX 0.415) - $bowW / 2), [single]((PY 0.245) - $bowH / 2), [single]$bowW, [single]$bowH)
    $g.FillEllipse($goldBrush, [single]((PX 0.585) - $bowW / 2), [single]((PY 0.245) - $bowH / 2), [single]$bowW, [single]$bowH)

    $knotBrush = New-Object System.Drawing.SolidBrush -ArgumentList ([System.Drawing.ColorTranslator]::FromHtml('#ffe9b0'))
    $kr = SW 0.045
    $g.FillEllipse($knotBrush, [single]((PX 0.5) - $kr), [single]((PY 0.245) - $kr), [single]($kr * 2), [single]($kr * 2))

    # ---- save ----
    $bmp.Save($OutFile, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()
    $bmp.Dispose()
    $bgBrush.Dispose(); $glowBrush.Dispose(); $bodyBrush.Dispose(); $lidBrush.Dispose()
    $ribBrush.Dispose(); $goldBrush.Dispose(); $knotBrush.Dispose()
    $bgPath.Dispose(); $glowPath.Dispose(); $bodyPath.Dispose(); $lidPath.Dispose()
    $ribPath.Dispose(); $ribLidPath.Dispose()
}

$jobs = @(
    @{ Size = 512; File = 'icon-512.png';          Scale = 0.92; Corner = 22; Full = $false },
    @{ Size = 192; File = 'icon-192.png';          Scale = 0.92; Corner = 22; Full = $false },
    @{ Size = 512; File = 'maskable-512.png';      Scale = 0.72; Corner = 0;  Full = $true  },
    @{ Size = 180; File = 'apple-touch-icon.png';  Scale = 0.86; Corner = 0;  Full = $true  }
)

Write-Host ""
Write-Host "Generating Wish Box icons..." -ForegroundColor Cyan
foreach ($j in $jobs) {
    $path = Join-Path $outDir $j.File
    Draw-Icon -Size $j.Size -OutFile $path -Scale $j.Scale -CornerPct $j.Corner -FullBleed:$j.Full
    Write-Host ("  [ok] " + $j.File + "  (" + $j.Size + "x" + $j.Size + ")") -ForegroundColor Green
}
Write-Host ""
Write-Host ("Done. Icons saved to: " + $outDir) -ForegroundColor Cyan
Write-Host ""
