# =============================================================================
# FILE   tools/resize-photo.ps1
# WHY    Produces the web-sized profile photo. The original from the phone is
#        2277x2830 and 607 KB, which is absurd for a 224 px avatar.
#        There is no ImageMagick or Node on this machine, so this uses
#        System.Drawing, which ships with Windows.
# RUN    powershell -NoProfile -ExecutionPolicy Bypass -File tools/resize-photo.ps1
# INPUT  assets/profile-source.jpg   (untouched original, kept for reuse)
# OUTPUT assets/profile.jpg          (720x720 square, cropped on the face,
#                                     quality 82, used as the circular avatar)
#
# THE CROP
#   The avatar is a circle, so the file is already square: the browser should
#   not have to guess which part of a tall photo matters. Three constants do
#   the framing, all as fractions of the original so a new photo only needs
#   these numbers nudged:
#     $faceX / $faceY  where the face sits in the original
#     $sideScale       crop width as a fraction of the original width
#   $sideScale is the zoom dial:
#     0.70  tight crop, face fills the disc, almost no surroundings
#     0.85  face plus shoulders, shirt and a little of the car  (current)
#     1.00  the whole scene, face gets small
#   Above about 0.71 the square runs out of width on the right, so the face
#   drifts right of centre. That reads fine here because the car and the
#   banner fill the left, but it is the first thing to check after a new
#   photo. Verified by eye after every run.
# =============================================================================

Add-Type -AssemblyName System.Drawing

$root      = Split-Path -Parent $PSScriptRoot
$source    = Join-Path $root 'assets\profile-source.jpg'
$out       = Join-Path $root 'assets\profile.jpg'

$faceX     = 0.646    # horizontal centre of the face, fraction of width
$faceY     = 0.263    # vertical centre of the face, fraction of height
$sideScale = 0.850    # crop width, fraction of the original width: 0.70 = tight on the face, 1.0 = the whole scene
$anchor    = 0.40     # where the face sits vertically inside the crop
$size      = 720      # output pixels, square
$quality   = 82

if (-not (Test-Path $source)) {
    throw "Missing source image: $source"
}

$img  = [System.Drawing.Image]::FromFile($source)
$side = [int]($img.Width * $sideScale)

# Clamp so the square can never run off the edge of the photo.
$x = [Math]::Max(0, [Math]::Min($img.Width  - $side, [int]($img.Width  * $faceX) - [int]($side / 2)))
$y = [Math]::Max(0, [Math]::Min($img.Height - $side, [int]($img.Height * $faceY) - [int]($side * $anchor)))

$bmp = New-Object System.Drawing.Bitmap($size, $size)
$g   = [System.Drawing.Graphics]::FromImage($bmp)

# High quality scaling: the defaults are nearest-neighbour and look terrible
# on a photo that is being shrunk by 3x.
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode   = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.DrawImage(
    $img,
    (New-Object System.Drawing.Rectangle(0, 0, $size, $size)),
    (New-Object System.Drawing.Rectangle($x, $y, $side, $side)),
    [System.Drawing.GraphicsUnit]::Pixel
)
$g.Dispose()

$codec  = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() |
          Where-Object { $_.MimeType -eq 'image/jpeg' }
$params = New-Object System.Drawing.Imaging.EncoderParameters(1)
$params.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter(
    [System.Drawing.Imaging.Encoder]::Quality, [long]$quality)

$bmp.Save($out, $codec, $params)
$bmp.Dispose()
$img.Dispose()

$written = (Get-Item $out).Length
Write-Output ("cropped {0}x{1} from ({2},{3}) -> {4} at {5}x{5}, {6:N0} KB" -f `
    $side, $side, $x, $y, $out, $size, ($written / 1KB))
