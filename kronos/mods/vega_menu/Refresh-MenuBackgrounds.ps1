param([string]$KronosPath = '')
$ErrorActionPreference = 'Stop'
$modName = 'vega_menu'
$mod = $PSScriptRoot
if (-not $mod) {
    $cwd = (Get-Location).Path
    $mod = @($cwd, (Join-Path $cwd "mods\$modName"), (Join-Path $cwd "kronos\mods\$modName")) |
        Where-Object { (Split-Path $_ -Leaf) -eq $modName -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
}
if (-not $mod) {
    throw "Can't find kronos\mods\$modName from $((Get-Location).Path). Double-click 'Refresh Backgrounds.bat' inside it."
}
if (-not $KronosPath) { $KronosPath = Split-Path (Split-Path $mod -Parent) -Parent }
$here = Join-Path $mod 'backgrounds'
New-Item -ItemType Directory -Force -Path $here | Out-Null
Write-Output "Backgrounds folder: $here"
Add-Type -AssemblyName System.Drawing

$images = Join-Path $mod 'images'
$luaOut = Join-Path $mod 'lua\bo7_menu_backgrounds_post.lua'
New-Item -ItemType Directory -Force -Path $images, (Split-Path $luaOut) | Out-Null
$modsJson = Join-Path $KronosPath 'mods.json'
if (Test-Path -LiteralPath $modsJson) {
    $raw = [IO.File]::ReadAllText($modsJson)
    $cfg = $raw | ConvertFrom-Json
    if ($cfg.enabled.$modName -ne $true) {
        if ($null -ne $cfg.enabled.$modName) { $new = $raw -replace """$modName""\s*:\s*false", """$modName"": true" }
        else { $new = $raw -replace '("enabled"\s*:\s*\{)', "`$1`r`n        ""$modName"": true," }
        if ((($new | ConvertFrom-Json).enabled.$modName) -ne $true) { throw "Could not switch on $modName in $modsJson - enable it in the Kronos launcher" }
        [IO.File]::WriteAllText($modsJson, $new, (New-Object Text.UTF8Encoding $false))
        Write-Output "  switched on the '$modName' mod in mods.json"
    }
} else { Write-Warning "No kronos\mods.json found - make sure the '$modName' mod is enabled in the Kronos launcher" }
$imgExt = '.png', '.jpg', '.jpeg', '.bmp'
$vidExt = '.mp4', '.webm', '.mov', '.mkv', '.avi', '.gif'
$ffmpeg = Get-Command ffmpeg -ErrorAction SilentlyContinue

function Save-Png([string]$from, [string]$to, [int]$maxWidth) {
    $img = [Drawing.Image]::FromFile($from)
    try {
        if ($img.Width -le $maxWidth -and [IO.Path]::GetExtension($from) -eq '.png') { Copy-Item -LiteralPath $from -Destination $to; return }
        $w = [Math]::Min($img.Width, $maxWidth); $h = [int][Math]::Round($img.Height * $w / $img.Width)
        $bmp = New-Object Drawing.Bitmap $w, $h
        $g = [Drawing.Graphics]::FromImage($bmp)
        $g.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.DrawImage($img, 0, 0, $w, $h)
        $g.Dispose()
        $bmp.Save($to, [Drawing.Imaging.ImageFormat]::Png)
        $bmp.Dispose()
    } finally { $img.Dispose() }
}

$mapFolder = 'map images'
$mapBgFolder = 'map backgrounds'

function Get-Frames([string]$prefix) {
    $pattern = '^' + [regex]::Escape($prefix) + '\d{4}\.png$'
    return @(Get-ChildItem -LiteralPath $images -Filter "$prefix*.png" | Where-Object { $_.Name -match $pattern })
}

function Install-Backgrounds([string]$root, [string]$prefixBase) {
    $entries = @()
    $slugs = @{}
    $sources = @()
    $natural = @{ Expression = { ([regex]'\d+').Replace($_.Name, [Text.RegularExpressions.MatchEvaluator]{ param($m) $m.Value.PadLeft(10, '0') }) } }
    foreach ($dir in Get-ChildItem -LiteralPath $root -Directory | Where-Object { $_.Name -ne $mapFolder -and $_.Name -ne $mapBgFolder }) {
        $sources += [pscustomobject]@{ Name = $dir.Name; Folder = $dir.FullName; Files = @(Get-ChildItem -LiteralPath $dir.FullName -File | Sort-Object $natural) }
    }
    foreach ($file in Get-ChildItem -LiteralPath $root -File | Where-Object { ($imgExt + $vidExt) -contains $_.Extension.ToLower() }) {
        $sources += [pscustomobject]@{ Name = $file.BaseName.Trim().TrimEnd('.'); Folder = $null; Files = @($file) }
    }
    foreach ($dir in $sources | Sort-Object Name) {
        $slug = ($dir.Name.ToLower() -replace '[^a-z0-9]+', '_').Trim('_')
        if ($slug -eq '') { Write-Warning "Skipped '$($dir.Name)': the name needs a letter or number"; continue }
        $base = $slug; $n = 2
        while ($slugs.ContainsKey($slug)) { $slug = "${base}_$n"; $n++ }
        $slugs[$slug] = $true
        $prefix = "${prefixBase}${slug}_"
        $temp = "${prefixBase}${slug}__new_"
        $have = @(Get-Frames $prefix)
        $label = $dir.Name
        $fps = 12
        $mode = if ($have.Count -gt 1) { 'flipbook' } else { 'still' }
        try {
            $settings = @{}
            $cfgFile = if ($dir.Folder) { Join-Path $dir.Folder 'background.txt' } else { $null }
            if ($cfgFile -and (Test-Path -LiteralPath $cfgFile)) {
                foreach ($line in Get-Content -LiteralPath $cfgFile) { if ($line -match '^\s*(\w+)\s*=\s*(.+?)\s*$') { $settings[$Matches[1].ToLower()] = $Matches[2] } }
            }
            $files = $dir.Files
            $imgs = @($files | Where-Object { $imgExt -contains $_.Extension.ToLower() })
            $vids = @($files | Where-Object { $vidExt -contains $_.Extension.ToLower() })
            if ($imgs.Count -eq 0 -and $vids.Count -eq 0) { Write-Warning "Skipped '$($dir.Name)': no image or video in it"; continue }

            $mode = if ($settings.mode) { $settings.mode.ToLower() } elseif ($imgs.Count -eq 1 -and $vids.Count -eq 0) { 'still' } else { 'flipbook' }
            if ($mode -ne 'still' -and $mode -ne 'flipbook') { Write-Warning "'$($dir.Name)': mode must be still or flipbook, using flipbook"; $mode = 'flipbook' }
            $nameFps = $null
            if ($dir.Name -match '^(.+?)_(\d{1,3})$' -and [int]$Matches[2] -ge 1 -and [int]$Matches[2] -le 120) { $label = $Matches[1].Trim(); $nameFps = [int]$Matches[2] }
            $clean = (($label -replace '^gcp_(?:bg|mapbg)_', '') -replace '_\d{4}$', '').Trim()
            if ($clean) { $label = $clean }
            $fps = [int]$(if ($settings.fps) { $settings.fps } elseif ($nameFps) { $nameFps } else { 12 })
            $width = [int]$(if ($settings.width) { $settings.width } elseif ($mode -eq 'still') { 1920 } else { 960 })

            $stamp = (@($files | Where-Object Name -ne '.refresh_stamp' | ForEach-Object { "$($_.Name):$($_.Length):$($_.LastWriteTimeUtc.Ticks)" }) + "mode=$mode;fps=$fps;width=$width;start=$($settings.start);seconds=$($settings.seconds)") -join '|'
            $stampFile = if ($dir.Folder) { Join-Path $dir.Folder '.refresh_stamp' } else { Join-Path $root ".$slug.refresh_stamp" }
            $stampText = if (Test-Path -LiteralPath $stampFile) { [string](Get-Content -Raw -LiteralPath $stampFile) } else { '' }
            if ($have.Count -gt 0 -and $stampText.Trim() -eq "$stamp|$($have.Count)") {
                $entries += [pscustomobject]@{ Label = $label; Slug = $slug; Prefix = $prefix; Count = $have.Count; Fps = $fps; Still = ($mode -eq 'still') }
                Write-Host "  $($dir.Name): unchanged ($($have.Count) frame(s))"
                continue
            }
            @(Get-Frames $temp) | Remove-Item

            if ($vids.Count -gt 0 -and ($mode -eq 'flipbook' -or $imgs.Count -eq 0)) {
                if (-not $ffmpeg) { throw "a video needs ffmpeg on PATH (https://ffmpeg.org)" }
                $start = if ($settings.start) { $settings.start } else { '0' }
                $out = Join-Path $images "$temp%04d.png"
                if ($mode -eq 'still') {
                    & ffmpeg -hide_banner -loglevel error -y -ss $start -i $vids[0].FullName -frames:v 1 -vf "scale='min(${width},iw)':-2" $out
                } else {
                    $seconds = if ($settings.seconds) { $settings.seconds } else { '10' }
                    & ffmpeg -hide_banner -loglevel error -y -ss $start -i $vids[0].FullName -t $seconds -an -vf "fps=$fps,scale='min(${width},iw)':-2" $out
                }
                if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed ($LASTEXITCODE)" }
            } else {
                $use = if ($mode -eq 'still') { @($imgs[0]) } else { $imgs }
                $i = 0
                foreach ($img in $use) { $i++; Save-Png $img.FullName (Join-Path $images ("$temp{0:D4}.png" -f $i)) $width }
            }
            $made = @(Get-Frames $temp)
            if ($made.Count -eq 0) { throw "no frames were made" }
            $have | Remove-Item
            foreach ($f in $made) { Rename-Item -LiteralPath $f.FullName -NewName ($prefix + $f.Name.Substring($temp.Length)) }
            $count = @(Get-Frames $prefix).Count
            Set-Content -LiteralPath $stampFile -Value "$stamp|$count" -Encoding UTF8
            (Get-Item -LiteralPath $stampFile -Force).Attributes = 'Hidden'
            if ($count -gt 300) { Write-Warning "'$($dir.Name)' has $count frames - that uses a lot of memory; consider fewer seconds or a lower fps" }
            $entries += [pscustomobject]@{ Label = $label; Slug = $slug; Prefix = $prefix; Count = $count; Fps = $fps; Still = ($mode -eq 'still') }
            Write-Host "  $($dir.Name): $mode, $count frame(s)"
        } catch {
            Write-Warning "Skipped '$($dir.Name)': $($_.Exception.Message)"
            try { @(Get-Frames $temp) | Remove-Item } catch { }
            $left = @(Get-Frames $prefix)
            if ($left.Count -gt 0) {
                $entries += [pscustomobject]@{ Label = $label; Slug = $slug; Prefix = $prefix; Count = $left.Count; Fps = $fps; Still = ($mode -eq 'still') }
                Write-Warning "  '$($dir.Name)': kept its old $($left.Count) frame(s)"
            }
        }
    }
    Get-ChildItem -LiteralPath $images -Filter "${prefixBase}*.png" | Where-Object {
        $s = $_.Name -replace "^${prefixBase}(.+)_\d{4}\.png$", '$1'; -not $slugs.ContainsKey($s)
    } | Remove-Item
    return $entries
}

function Lua-Text([string]$s) { return $s.Replace('\', '\\').Replace('"', '\"') }

$entries = @(Install-Backgrounds $here 'gcp_bg_')
$mapBgDir = Join-Path $mod $mapBgFolder
New-Item -ItemType Directory -Force -Path $mapBgDir | Out-Null
$mapBgs = @(Install-Backgrounds $mapBgDir 'gcp_mapbg_')

$lines = @('local books = rawget(_G, "BO7MenuFlipbooks") or {}')
foreach ($e in $entries) {
    $lines += "books[""$($e.Slug)""] = { prefix = ""$($e.Prefix)"", count = $($e.Count), fps = $($e.Fps), still = $($e.Still.ToString().ToLower()), label = ""$(Lua-Text $e.Label)"" }"
}
$lines += 'rawset(_G, "BO7MenuFlipbooks", books)'
$lines += 'local mapbooks = rawget(_G, "BO7MenuMapBackgrounds") or {}'
foreach ($e in $mapBgs) {
    $key = Lua-Text $e.Label.ToUpper().Trim()
    $lines += "mapbooks[""$key""] = { prefix = ""$($e.Prefix)"", count = $($e.Count), fps = $($e.Fps), still = $($e.Still.ToString().ToLower()), label = ""$key"" }"
}
$lines += 'rawset(_G, "BO7MenuMapBackgrounds", mapbooks)'

$maps = @()
$mapDir = Join-Path $mod $mapFolder
New-Item -ItemType Directory -Force -Path $mapDir | Out-Null
foreach ($img in Get-ChildItem -LiteralPath $mapDir -File | Where-Object { $imgExt -contains $_.Extension.ToLower() } | Sort-Object Name) {
    $slug = ($img.BaseName.ToLower() -replace '[^a-z0-9]+', '_').Trim('_')
    if ($slug -eq '') { continue }
    $out = Join-Path $images "gcp_usermap_$slug.png"
    if (-not (Test-Path -LiteralPath $out) -or (Get-Item -LiteralPath $out).LastWriteTimeUtc -lt $img.LastWriteTimeUtc) {
        Save-Png $img.FullName $out 1280
        Write-Output "  map picture: $($img.BaseName)"
    }
    $maps += [pscustomobject]@{ Key = $img.BaseName.ToUpper().Trim(); Material = "gcp_usermap_$slug" }
}
$mapSlugs = @{}; foreach ($m in $maps) { $mapSlugs[$m.Material] = $true }
Get-ChildItem -LiteralPath $images -Filter 'gcp_usermap_*.png' | Where-Object { -not $mapSlugs.ContainsKey($_.BaseName) } | Remove-Item
$lines += 'local maps = rawget(_G, "BO7MenuMapImages") or {}'
foreach ($m in $maps) { $lines += "maps[""$(Lua-Text $m.Key)""] = ""$($m.Material)""" }
$lines += 'rawset(_G, "BO7MenuMapImages", maps)'

[IO.File]::WriteAllText($luaOut, ($lines -join "`r`n") + "`r`n", (New-Object Text.UTF8Encoding $false))
Write-Output "$($entries.Count) background(s), $($mapBgs.Count) map background(s) and $($maps.Count) map picture(s) installed. Fully restart the game, then pick a background with EDIT LAYOUT > BACKGROUND."
