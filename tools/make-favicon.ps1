# =============================================================================
# FILE   tools/make-favicon.ps1
# WHY    The tab icon is the profile photo, cropped tighter than the avatar on
#        the page: at 16-32 px only the head survives, so the frame has to be
#        almost all face. Separate from resize-photo.ps1 because it is a
#        different job with different numbers, not because it is different code.
# RUN    powershell -NoProfile -ExecutionPolicy Bypass -File tools/make-favicon.ps1
# INPUT  assets/profile-source.jpg   (the untouched original, same as the avatar)
# OUTPUT favicon.png                64x64  — browser tab, bookmark bar
#        apple-touch-icon.png       180x180 — iOS home screen
#
# THE CROP
#   $faceX / $faceY locate the face in the original; $sideScale decides how much
#   of the photo survives. 0.40 keeps the head and a little shoulder, which is
#   the most a 16 px square can carry. Raise it and the face shrinks into a
#   smudge; lower it and the crop starts cutting hair.
#   No circle is drawn: a rounded icon wastes the corners at this size, and the
#   background behind a favicon is not ours to know (light or dark tabs).
# =============================================================================

Add-Type -AssemblyName System.Drawing

$root      = Split-Path -Parent $PSScriptRoot
$source    = Join-Path $root 'assets\profile-source.jpg'

$faceX     = 0.646    # horizontal centre of the face, fraction of width
$faceY     = 0.263    # vertical centre of the face, fraction of height
$sideScale = 0.400    # crop width, fraction of the original width

$outputs   = @(
    @{ Path = (Join-Path $root 'favicon.png');           Size = 64  },
    @{ Path = (Join-Path $root 'apple-touch-icon.png');  Size = 180 }
)

if (-not (Test-Path $source)) {
    throw "Missing source image: $source"
}

$img  = [System.Drawing.Image]::FromFile($source)
$side = [int]($img.Width * $sideScale)

# Clamp so the square can never run off the edge of the photo.
$x = [Math]::Max(0, [Math]::Min($img.Width  - $side, [int]($img.Width  * $faceX) - [int]($side / 2)))
$y = [Math]::Max(0, [Math]::Min($img.Height - $side, [int]($img.Height * $faceY) - [int]($side / 2)))

$srcRect = New-Object System.Drawing.Rectangle($x, $y, $side, $side)

foreach ($item in $outputs) {
    $size = $item.Size
    $bmp  = New-Object System.Drawing.Bitmap($size, $size)
    $g    = [System.Drawing.Graphics]::FromImage($bmp)

    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode   = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

    $destRect = New-Object System.Drawing.Rectangle(0, 0, $size, $size)
    $g.DrawImage($img, $destRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)
    $g.Dispose()

    # PNG, not JPEG: an icon is small enough that a lossless file costs little
    # and avoids ringing artefacts around the face at 64 px.
    $bmp.Save($item.Path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()

    $written = (Get-Item $item.Path).Length
    Write-Output ("wrote {0} at {1}x{1}, {2:N0} KB" -f $item.Path, $size, ($written / 1KB))
}

$img.Dispose()
Write-Output ("cropped {0}x{0} from ({1},{2})" -f $side, $x, $y)
