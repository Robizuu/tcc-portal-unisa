# Gera as imagens-fonte do ícone e da splash: um "U" geométrico (sem fonte,
# para não depender de licença de tipografia). Uso, na raiz do projeto:
#   powershell -File tool/gerar_icones.ps1 -Out assets/icon
# Depois: dart run flutter_launcher_icons && dart run flutter_native_splash:create
param([string]$Out)
Add-Type -AssemblyName System.Drawing

function Draw-U([int]$size, [string]$bgHex, [double]$scale, [string]$file) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  if ($bgHex) { $g.Clear([System.Drawing.ColorTranslator]::FromHtml($bgHex)) } else { $g.Clear([System.Drawing.Color]::Transparent) }

  # Proporções definidas numa tela de 1024 px e escaladas.
  $k = ($size / 1024.0) * $scale
  $c = $size / 2.0
  $t = 96 * $k        # espessura do traço
  $w = 122 * $k       # metade da largura (eixo do traço)
  $top = $c - 210 * $k
  $arcCy = $c + 210 * $k - $t / 2 - $w

  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $path.AddLine([float]($c - $w), [float]$top, [float]($c - $w), [float]$arcCy)
  $path.AddArc([float]($c - $w), [float]($arcCy - $w), [float](2 * $w), [float](2 * $w), 180, -180)
  $path.AddLine([float]($c + $w), [float]$arcCy, [float]($c + $w), [float]$top)

  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::White), ([float]$t)
  $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Flat
  $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Flat
  $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
  $g.DrawPath($pen, $path)

  $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose(); $pen.Dispose(); $path.Dispose()
}

New-Item -ItemType Directory -Force $Out | Out-Null
# Ícone completo (Android antigo e iOS): fundo azul + U maior.
Draw-U 1024 '#105194' 1.35 (Join-Path $Out 'icon.png')
# Ícone adaptativo (Android 8+): só o U; o fundo azul vem da cor configurada.
# Escala 1.35: o gerador ainda aplica 16% de margem; assim o U fica do mesmo
# tamanho do ícone completo e dentro da "zona segura" (66% central).
Draw-U 1024 $null 1.35 (Join-Path $Out 'icon_foreground.png')
# Splash do Android 12+: 1152 px, U dentro do círculo de 768 px.
Draw-U 1152 $null 1.0 (Join-Path $Out 'splash_android12.png')
# Splash do Android 8 a 11: imagem central.
Draw-U 768 $null 1.6 (Join-Path $Out 'splash.png')
Get-ChildItem $Out | Select-Object Name, Length
