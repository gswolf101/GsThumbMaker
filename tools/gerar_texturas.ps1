# Gera js/mc-textures.js com as texturas do Minecraft tiradas do jar do jogo instalado no PC,
# e a skin padrão. Uso pessoal: o arquivo gerado fica fora do git (.gitignore), não publique.
#   .\tools\gerar_texturas.ps1 [-Jar caminho\1.20.1.jar] [-Skin caminho\skin.png]
# Sem -Skin, usa skin.png na pasta do projeto (se existir).
param(
   [string]$Jar = "$env:USERPROFILE\curseforge\minecraft\Install\versions\1.20.1\1.20.1.jar",
   [string]$Skin = (Join-Path (Split-Path -Parent $PSScriptRoot) "skin.png")
)
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Drawing

$PASTA = Split-Path -Parent $PSScriptRoot
$SAIDA = Join-Path $PASTA "js\mc-textures.js"

# texturas cinzas que o jogo pinta com a cor do bioma (cores padrão de planície)
$TINTAS = @{
   "block/grass_block_top" = "79C05A"; "block/grass_block_side_overlay" = "79C05A"; "block/grass" = "79C05A"; "block/tall_grass_top" = "79C05A"
   "block/tall_grass_bottom" = "79C05A"; "block/fern" = "79C05A"; "block/large_fern_top" = "79C05A"; "block/large_fern_bottom" = "79C05A"
   "block/oak_leaves" = "48B518"; "block/jungle_leaves" = "48B518"; "block/acacia_leaves" = "48B518"; "block/dark_oak_leaves" = "48B518"
   "block/mangrove_leaves" = "92BD59"; "block/vine" = "48B518"; "block/spruce_leaves" = "619961"; "block/birch_leaves" = "80A755"
   "block/lily_pad" = "208030"; "block/sugar_cane" = "79C05A"; "block/water_still" = "3F76E4"; "block/water_flow" = "3F76E4"
}

function Read-Bitmap($zip, [string]$caminho) {
   $e = $zip.GetEntry("assets/minecraft/textures/$caminho.png")
   if ($null -eq $e) { return $null }
   $s = $e.Open(); $ms = New-Object IO.MemoryStream; $s.CopyTo($ms); $s.Close()
   $ms.Position = 0
   $tmp = [Drawing.Bitmap]::FromStream($ms)
   $bmp = New-Object Drawing.Bitmap($tmp.Width, $tmp.Height, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
   $g = [Drawing.Graphics]::FromImage($bmp); $g.DrawImage($tmp, 0, 0, $tmp.Width, $tmp.Height); $g.Dispose()
   $tmp.Dispose(); $ms.Dispose()
   return $bmp
}
function Get-Crop($bmp, [int]$x, [int]$y, [int]$w, [int]$h) {
   $out = New-Object Drawing.Bitmap($w, $h, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
   $g = [Drawing.Graphics]::FromImage($out)
   $g.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
   $g.PixelOffsetMode = [Drawing.Drawing2D.PixelOffsetMode]::Half
   $g.DrawImage($bmp, (New-Object Drawing.Rectangle(0, 0, $w, $h)), $x, $y, $w, $h, [Drawing.GraphicsUnit]::Pixel)
   $g.Dispose()
   return $out
}
function Set-Tint($bmp, [string]$hexCor) {
   $r = [Convert]::ToInt32($hexCor.Substring(0, 2), 16); $gg = [Convert]::ToInt32($hexCor.Substring(2, 2), 16); $b = [Convert]::ToInt32($hexCor.Substring(4, 2), 16)
   for ($y = 0; $y -lt $bmp.Height; $y++) { for ($x = 0; $x -lt $bmp.Width; $x++) {
      $c = $bmp.GetPixel($x, $y)
      if ($c.A -gt 0) { $bmp.SetPixel($x, $y, [Drawing.Color]::FromArgb($c.A, [int]($c.R * $r / 255), [int]($c.G * $gg / 255), [int]($c.B * $b / 255))) }
   } }
}
function Get-DataUrl($bmp) {
   $ms = New-Object IO.MemoryStream
   $bmp.Save($ms, [Drawing.Imaging.ImageFormat]::Png)
   $url = "data:image/png;base64," + [Convert]::ToBase64String($ms.ToArray())
   $ms.Dispose()
   return $url
}

if (-not (Test-Path $Jar)) { throw "Não achei o jar do Minecraft: $Jar" }
$zip = [IO.Compression.ZipFile]::OpenRead($Jar)
$sb = New-Object Text.StringBuilder
[void]$sb.Append("// Gerado por tools/gerar_texturas.ps1 a partir do jar do Minecraft instalado. Uso pessoal.`n")
[void]$sb.Append("window.MC_TEX = {`n")
$total = 0
try {
   foreach ($e in $zip.Entries) {
      $m = [regex]::Match($e.FullName, '^assets/minecraft/textures/((block|item)/[a-z0-9_]+)\.png$')
      if (-not $m.Success) { continue }
      $nome = $m.Groups[1].Value
      $bmp = Read-Bitmap $zip $nome
      if ($null -eq $bmp) { continue }
      # texturas animadas são uma tira vertical: fica só o primeiro quadro
      if ($bmp.Height -gt $bmp.Width) { $c = Get-Crop $bmp 0 0 $bmp.Width $bmp.Width; $bmp.Dispose(); $bmp = $c }
      if ($bmp.Width -gt 64) { $bmp.Dispose(); continue }
      if ($TINTAS.ContainsKey($nome)) { Set-Tint $bmp $TINTAS[$nome] }
      [void]$sb.Append("""$nome"":""$(Get-DataUrl $bmp)"",`n")
      $bmp.Dispose(); $total++
   }

   # coração e fome da interface (gui/icons.png)
   $icons = Read-Bitmap $zip "gui/icons"
   if ($null -ne $icons) {
      foreach ($p in @(@("gui/heart", 52, 0), @("gui/heart_half", 61, 0), @("gui/golden_heart", 52, 45), @("gui/hunger", 52, 27), @("gui/armor", 34, 9))) {
         $c = Get-Crop $icons $p[1] $p[2] 9 9
         [void]$sb.Append("""$($p[0])"":""$(Get-DataUrl $c)"",`n"); $c.Dispose(); $total++
      }
      $icons.Dispose()
   }
   # orbe de experiência (primeiro quadro)
   $orb = Read-Bitmap $zip "entity/experience_orb"
   if ($null -ne $orb) { $c = Get-Crop $orb 0 0 16 16; [void]$sb.Append("""misc/xp_orb"":""$(Get-DataUrl $c)"",`n"); $c.Dispose(); $orb.Dispose(); $total++ }

   # poções coloridas: líquido (potion_overlay pintado) + garrafa
   $garrafa = Read-Bitmap $zip "item/potion"; $liquido = Read-Bitmap $zip "item/potion_overlay"
   if ($null -ne $garrafa -and $null -ne $liquido) {
      foreach ($p in @(@("red", "F82423"), @("blue", "385DC6"), @("purple", "8932C8"), @("green", "4E9331"), @("pink", "CD5CAB"), @("orange", "E49A3A"), @("black", "1F1F23"), @("cyan", "2E9FB0"))) {
         $l = $liquido.Clone(); Set-Tint $l $p[1]
         $out = New-Object Drawing.Bitmap(16, 16, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
         $g = [Drawing.Graphics]::FromImage($out); $g.DrawImage($l, 0, 0, 16, 16); $g.DrawImage($garrafa, 0, 0, 16, 16); $g.Dispose()
         [void]$sb.Append("""misc/potion_$($p[0])"":""$(Get-DataUrl $out)"",`n"); $out.Dispose(); $l.Dispose(); $total++
      }
   }
}
finally { $zip.Dispose() }
[void]$sb.Append("};`n")

if (Test-Path $Skin) {
   $bytes = [IO.File]::ReadAllBytes($Skin)
   [void]$sb.Append("window.MC_SKIN = ""data:image/png;base64,$([Convert]::ToBase64String($bytes))"";`n")
   Write-Host "Skin padrão: $Skin"
} else { Write-Host "Skin não encontrada ($Skin): o site usa a skin desenhada por código." }

[IO.File]::WriteAllText($SAIDA, $sb.ToString(), (New-Object Text.UTF8Encoding($false)))
Write-Host "$total texturas -> $SAIDA ($([math]::Round((Get-Item $SAIDA).Length / 1KB)) KB)"
