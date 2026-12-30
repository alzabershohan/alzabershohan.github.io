# =============================================================================
# FILE   tools/make-favicon.ps1
# WHY    The tab icon is the profile photo, shrunk. Not a crop, not a face
#        zoom: the whole photograph, fitted into a square and padded with the
#        site's paper colour. At 16-32 px it reads as a small photo of a person,
#        which is the most an icon can honestly be.
# RUN    powershell -NoProfile -ExecutionPolicy Bypass -File tools/make-favicon.ps1
# INPUT  assets/profile-source.jpg   (the untouched original, same as the avatar)
# OUTPUT favicon.png                64x64  — browser tab, bookmark bar
#        apple-touch-icon.png       180x180 — iOS home screen
#
# WHY THERE ARE BARS
#   The photo is 2277x2830, taller than it is wide. An icon has to be square.
#   Cropping to fill the square throws away whatever is at the edges, so this
#   fits the whole frame and pads the sides with $background instead. Nothing is
#   lost; the icon looks like a photograph on paper.
#
# WHY THE STEPPED RESIZE
#   Shrinking 2277 px down to 64 in one pass with bicubic sampling aliases
#   badly: detail smears and edges ring. Halving repeatedly first keeps it
#   clean, and is what every image pipeline does internally.
# =============================================================================

Add-Type -AssemblyName System.Drawing

$root       = Split-Path -Parent $PSScriptRoot
$source     = Join-Path $root 'assets\profile-source.jpg'
$background = '#f6f4ee'      # --paper from assets/css/tokens.css

$outputs    = @(
    @{ Path = (Join-Path $root 'favicon.png');          Size = 64  },
    @{ Path = (Join-Path $root 'apple-touch-icon.png'); Size = 180 }
)

if (-not (Test-Path $source)) {
    throw "Missing source image: $source"
}

<#
    Shrink by halving until the image is close to the target, then hand back the
    result. Each pass uses high quality bicubic; the final draw does the last
    small step.
#>
function Resize-Stepped {
    param(
        [System.Drawing.Image]$Image,
        [int]$TargetWidth,
        [int]$TargetHeight
    )

    $current = $Image
    $ownsIt  = $false

    while (($current.Width -gt $TargetWidth * 2) -and ($current.Height -gt $TargetHeight * 2)) {
        $next = New-Object System.Drawing.Bitmap(
            [int][Math]::Max($TargetWidth,  $current.Width  / 2),
            [int][Math]::Max($TargetHeight, $current.Height / 2)
        )
        $g = [System.Drawing.Graphics]::FromImage($next)
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.PixelOffsetMode   = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $g.DrawImage($current, 0, 0, $next.Width, $next.Height)
        $g.Dispose()

        if ($ownsIt) { $current.Dispose() }
        $current = $next
        $ownsIt  = $true
    }

    return $current
}

$img = [System.Drawing.Image]::FromFile($source)

foreach ($item in $outputs) {
    $size = $item.Size

    # Fit the whole photo inside the square, keeping its shape.
    $scale = [Math]::Min($size / $img.Width, $size / $img.Height)
    $drawW = [int][Math]::Round($img.Width  * $scale)
    $drawH = [int][Math]::Round($img.Height * $scale)
    $offX  = [int](($size - $drawW) / 2)
    $offY  = [int](($size - $drawH) / 2)

    $scaled = Resize-Stepped -Image $img -TargetWidth $drawW -TargetHeight $drawH

    $canvas = New-Object System.Drawing.Bitmap($size, $size)
    $g = [System.Drawing.Graphics]::FromImage($canvas)

    # Paper first, so the bars are deliberate rather than transparent holes.
    $g.Clear([System.Drawing.ColorTranslator]::FromHtml($background))
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode   = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.DrawImage($scaled, $offX, $offY, $drawW, $drawH)
    $g.Dispose()

    # PNG, not JPEG: a small icon, so lossless costs little and avoids ringing
    # around the face at 64 px.
    $canvas.Save($item.Path, [System.Drawing.Imaging.ImageFormat]::Png)

    $written = (Get-Item $item.Path).Length
    Write-Output ("wrote {0} at {1}x{1}, {2:N0} KB (photo {3}x{4})" -f `
        (Split-Path -Leaf $item.Path), $size, ($written / 1KB), $drawW, $drawH)

    $canvas.Dispose()
    if ($scaled -ne $img) { $scaled.Dispose() }
}

$img.Dispose()
