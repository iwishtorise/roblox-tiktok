Add-Type -AssemblyName System.Drawing
$img = [System.Drawing.Image]::FromFile($args[0])
$rect = New-Object System.Drawing.Rectangle([int]$args[1], [int]$args[2], [int]$args[3], [int]$args[4])
$scale = [int]$args[6]
$w = [int]($rect.Width * $scale)
$h = [int]($rect.Height * $scale)
$bmp = New-Object System.Drawing.Bitmap $w, $h
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
$dest = New-Object System.Drawing.Rectangle(0, 0, $w, $h)
$g.DrawImage($img, $dest, $rect, [System.Drawing.GraphicsUnit]::Pixel)
$bmp.Save($args[5])
$g.Dispose()
$bmp.Dispose()
$img.Dispose()
Write-Output "zoomed $($args[5])"