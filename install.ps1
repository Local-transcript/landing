# Local Transcriber installer for Windows (PowerShell 5.1+).
#
#   irm https://transcript.sierock.com/install.ps1 | iex
#
# Options (set before running, e.g.  $env:LT_INSTALL = 'core'; irm ... | iex):
#   $env:LT_INSTALL = 'app'      (default) the desktop app: runs its installer (no admin needed)
#   $env:LT_INSTALL = 'msi'      the x64 MSI installer instead
#   $env:LT_INSTALL = 'core'     only the background service + command line (ltcd, ltc),
#                                no desktop app → %LOCALAPPDATA%\Programs\local-transcript-core, on your PATH
#   $env:LT_VERSION = '0.2.0'    a specific version instead of the newest
#   $env:LT_DOWNLOAD_ONLY = '1'  download and verify, install nothing
#
# Downloads the newest release from GitHub (and nothing else) and checks it
# against the release's SHA256SUMS.txt before running anything.
# Read it before you run it: https://github.com/Local-transcript/landing/blob/main/install.ps1

& {
  $ErrorActionPreference = 'Stop'
  $ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest is very slow with the progress bar
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

  $UiRepo = 'Local-transcript/ui'
  $CoreRepo = 'Local-transcript/core'
  $kind = if ($env:LT_INSTALL) { $env:LT_INSTALL.ToLower() } else { 'app' }
  $version = if ($env:LT_VERSION) { $env:LT_VERSION.TrimStart('v') } else { '' }
  $downloadOnly = $env:LT_DOWNLOAD_ONLY -eq '1'

  function Fail($msg) { throw "Local Transcriber installer: $msg" }

  if ($kind -notin @('app', 'msi', 'core')) { Fail "unknown LT_INSTALL '$kind' (use app, msi or core)" }
  if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
    Fail 'this installer is for Windows. On Linux run: curl -fsSL https://transcript.sierock.com/install.sh | sh  (macOS is not supported)'
  }

  $cpu = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
  $arch = switch ($cpu) { 'AMD64' { 'x64' } 'ARM64' { 'arm64' } default { Fail "unsupported CPU: $cpu. Builds exist for x64 and ARM64." } }
  if ($kind -eq 'msi' -and $arch -ne 'x64') { Fail 'the MSI is x64 only; use the default installer on ARM64' }

  function Get-NewestTag($repo, $pattern) {
    $rels = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases?per_page=50" -Headers @{ Accept = 'application/vnd.github+json' }
    ($rels | Where-Object { -not $_.draft -and -not $_.prerelease -and $_.tag_name -match $pattern } | Select-Object -First 1).tag_name
  }

  if ($kind -eq 'core') {
    $repo = $CoreRepo
    $tag = if ($version) { "v$version" } else { Get-NewestTag $repo '^v\d+\.\d+\.\d+$' }
    if (-not $tag) { Fail "no release of the core-only package yet. Install the desktop app (it includes ltc), or build the core: https://github.com/$CoreRepo" }
    $ver = $tag.TrimStart('v')
    $file = "local-transcript-core-$ver-windows-$arch.zip"
  } else {
    $repo = $UiRepo
    $tag = if ($version) { "v$version-windows" } else { Get-NewestTag $repo '^v\d+\.\d+\.\d+-windows$' }
    if (-not $tag) { Fail "couldn't find a Windows release on GitHub. See https://github.com/$UiRepo/releases" }
    $ver = $tag.TrimStart('v') -replace '-windows$', ''
    $file = if ($kind -eq 'msi') { "LocalTranscriber_${ver}_windows_x64.msi" } else { "LocalTranscriber_${ver}_windows_$arch-setup.exe" }
  }

  $base = "https://github.com/$repo/releases/download/$tag"
  $dir = Join-Path ([IO.Path]::GetTempPath()) ("local-transcriber-" + [Guid]::NewGuid().ToString('N').Substring(0, 8))
  New-Item -ItemType Directory -Path $dir | Out-Null
  $path = Join-Path $dir $file

  Write-Host "Local Transcriber $ver · $file"
  Invoke-WebRequest -UseBasicParsing -Uri "$base/$file" -OutFile $path
  $sums = (Invoke-WebRequest -UseBasicParsing -Uri "$base/SHA256SUMS.txt").Content
  if ($sums -is [byte[]]) { $sums = [Text.Encoding]::UTF8.GetString($sums) }
  $want = $null
  foreach ($line in ($sums -split "`r?`n")) {
    $parts = $line.Trim() -split '\s+', 2
    if ($parts.Count -eq 2 -and $parts[1].TrimStart('*') -eq $file) { $want = $parts[0].ToLower(); break }
  }
  if (-not $want) { Fail "$file is not listed in SHA256SUMS.txt" }
  $got = (Get-FileHash -Algorithm SHA256 -Path $path).Hash.ToLower()
  if ($got -ne $want) { Remove-Item -Recurse -Force $dir; Fail "checksum mismatch for $file (expected $want, got $got). Nothing was installed." }
  Write-Host '[x] SHA-256 verified'

  if ($downloadOnly) { Write-Host "Downloaded to $path (not installed)"; return }

  switch ($kind) {
    'app' {
      # /P = passive: progress window only, no questions. Installs for the current user.
      $p = Start-Process -FilePath $path -ArgumentList '/P' -Wait -PassThru
      if ($p.ExitCode -ne 0) { Fail "the installer exited with code $($p.ExitCode)" }
      Write-Host '[x] Installed. Start Local Transcriber from the Start menu.  (Command line: local-transcribe --cli --help)'
    }
    'msi' {
      $p = Start-Process -FilePath 'msiexec.exe' -ArgumentList @('/i', "`"$path`"", '/passive') -Wait -PassThru
      if ($p.ExitCode -ne 0) { Fail "msiexec exited with code $($p.ExitCode)" }
      Write-Host '[x] Installed. Start Local Transcriber from the Start menu.'
    }
    'core' {
      $target = Join-Path $env:LOCALAPPDATA 'Programs\local-transcript-core'
      $unz = Join-Path $dir 'unz'
      Expand-Archive -Path $path -DestinationPath $unz
      $src = Join-Path $unz ([IO.Path]::GetFileNameWithoutExtension($file))
      if (-not (Test-Path (Join-Path $src 'ltc.exe'))) { Fail "unexpected package layout in $file" }
      if (Test-Path $target) { Remove-Item -Recurse -Force $target }
      New-Item -ItemType Directory -Path (Split-Path $target) -Force | Out-Null
      Move-Item -Path $src -Destination $target
      $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
      if (($userPath -split ';') -notcontains $target) {
        [Environment]::SetEnvironmentVariable('Path', (($userPath.TrimEnd(';') + ';' + $target).TrimStart(';')), 'User')
        $env:Path += ";$target"
      }
      Write-Host "[x] Installed ltcd + ltc in $target (added to your PATH; open a new terminal)"
      Write-Host 'Next: ltc service install  (start the core at login)  ·  ltc --help  ·  ltc tui'
    }
  }
  Remove-Item -Recurse -Force $dir -ErrorAction SilentlyContinue
}
