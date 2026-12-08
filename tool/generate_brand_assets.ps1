# Regenerates the TripCircle launcher and splash images from one vector drawing.
# Run from any directory with: pwsh -File tool/generate_brand_assets.ps1
Add-Type -AssemblyName System.Drawing

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$imageFormat = [System.Drawing.Imaging.ImageFormat]::Png
$pixelFormat = [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
$blueLight = [System.Drawing.ColorTranslator]::FromHtml('#8B9AF8')
$blueDark = [System.Drawing.ColorTranslator]::FromHtml('#546CEB')
$gold = [System.Drawing.ColorTranslator]::FromHtml('#FFD48B')
$white = [System.Drawing.Color]::White

function New-Canvas {
    $bitmap = [System.Drawing.Bitmap]::new(1024, 1024, $pixelFormat)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    return @{ Bitmap = $bitmap; Graphics = $graphics }
}

function Add-RoundedSquare([System.Drawing.Drawing2D.GraphicsPath] $path) {
    $path.AddArc(80, 80, 380, 380, 180, 90)
    $path.AddArc(564, 80, 380, 380, 270, 90)
    $path.AddArc(564, 564, 380, 380, 0, 90)
    $path.AddArc(80, 564, 380, 380, 90, 90)
    $path.CloseFigure()
}

function Draw-Mark([System.Drawing.Graphics] $graphics, [bool] $monochrome) {
    $route = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $route.AddBezier(271, 705, 195, 530, 425, 590, 455, 474)
    $route.AddBezier(455, 474, 490, 335, 650, 374, 713, 264)
    $pen = [System.Drawing.Pen]::new($white, 74)
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $graphics.DrawPath($pen, $route)

    $startBrush = [System.Drawing.SolidBrush]::new($(if ($monochrome) { $white } else { $gold }))
    $graphics.FillEllipse($startBrush, 204, 638, 134, 134)
    $graphics.FillEllipse([System.Drawing.Brushes]::White, 650, 201, 126, 126)
    if (-not $monochrome) {
        $centerBrush = [System.Drawing.SolidBrush]::new($blueDark)
        $graphics.FillEllipse($centerBrush, 688, 239, 50, 50)
        $centerBrush.Dispose()
    }

    $startBrush.Dispose()
    $pen.Dispose()
    $route.Dispose()
}

function New-Icon([bool] $rounded, [bool] $monochrome, [bool] $transparent) {
    $canvas = New-Canvas
    $bitmap = $canvas.Bitmap
    $graphics = $canvas.Graphics
    $graphics.Clear([System.Drawing.Color]::Transparent)

    if (-not $monochrome -and -not $transparent) {
        $rectangle = [System.Drawing.Rectangle]::new(0, 0, 1024, 1024)
        $gradient = [System.Drawing.Drawing2D.LinearGradientBrush]::new($rectangle, $blueLight, $blueDark, 45.0)
        if ($rounded) {
            $shape = [System.Drawing.Drawing2D.GraphicsPath]::new()
            Add-RoundedSquare $shape
            $graphics.FillPath($gradient, $shape)
            $shape.Dispose()
        } else {
            $graphics.FillRectangle($gradient, $rectangle)
        }
        $gradient.Dispose()
    }

    Draw-Mark $graphics $monochrome
    $graphics.Dispose()
    return $bitmap
}

function Save-Scaled([System.Drawing.Bitmap] $source, [int] $size, [string] $relativePath) {
    $destination = Join-Path $projectRoot $relativePath
    $directory = Split-Path $destination
    [System.IO.Directory]::CreateDirectory($directory) | Out-Null
    $bitmap = [System.Drawing.Bitmap]::new($size, $size, $pixelFormat)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $graphics.DrawImage($source, [System.Drawing.Rectangle]::new(0, 0, $size, $size), 0, 0, 1024, 1024, [System.Drawing.GraphicsUnit]::Pixel)
    $bitmap.Save($destination, $imageFormat)
    $graphics.Dispose()
    $bitmap.Dispose()
}

$icon = New-Icon $false $false $false
$splash = New-Icon $true $false $false
$foreground = New-Icon $false $false $true
$monochrome = New-Icon $false $true $true

Save-Scaled $icon 1024 'assets/branding/tripcircle_icon.png'
Save-Scaled $splash 512 'assets/branding/splash_logo.png'
Save-Scaled $splash 432 'android/app/src/main/res/drawable-nodpi/splash_logo.png'
Save-Scaled $monochrome 432 'android/app/src/main/res/drawable-nodpi/ic_launcher_monochrome.png'
Save-Scaled $foreground 432 'android/app/src/main/res/drawable-nodpi/ic_launcher_foreground.png'

$androidSizes = @{
    'mdpi' = 48
    'hdpi' = 72
    'xhdpi' = 96
    'xxhdpi' = 144
    'xxxhdpi' = 192
}
foreach ($density in $androidSizes.Keys) {
    Save-Scaled $icon $androidSizes[$density] "android/app/src/main/res/mipmap-$density/ic_launcher.png"
}

$appIconDirectory = Join-Path $projectRoot 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
$appIconManifest = Get-Content (Join-Path $appIconDirectory 'Contents.json') -Raw | ConvertFrom-Json
foreach ($entry in $appIconManifest.images) {
    if (-not $entry.filename) { continue }
    $points = [double]($entry.size.Split('x')[0])
    $scale = [int]($entry.scale.TrimEnd('x'))
    Save-Scaled $icon ([int]($points * $scale)) "ios/Runner/Assets.xcassets/AppIcon.appiconset/$($entry.filename)"
}

Save-Scaled $splash 168 'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png'
Save-Scaled $splash 336 'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@2x.png'
Save-Scaled $splash 504 'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@3x.png'

$icon.Dispose()
$splash.Dispose()
$foreground.Dispose()
$monochrome.Dispose()
Write-Output 'TripCircle brand assets generated.'
