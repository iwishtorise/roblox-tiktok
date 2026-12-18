Add-Type -AssemblyName System.Drawing
$img = [System.Drawing.Image]::FromFile($args[0])
$rect = New-Object System.Drawing.Rectangle([int]$args[1], [int]$args[2], [int]$args[3], [int]$args[4])
$bmp = New-Object System.Drawing.Bitmap $rect.Width, $rect.Height
$g = [System.Drawing.Graphics]::FromImage($bmp)
$dest = New-Object System.Drawing.Rectangle(0, 0, $rect.Width, $rect.Height)
$g.DrawImage($img, $dest, $rect, [System.Drawing.GraphicsUnit]::Pixel)
$bmp.Save($args[5])
$g.Dispose()
$bmp.Dispose()
$img.Dispose()
Write-Output "cropped $($args[5])"