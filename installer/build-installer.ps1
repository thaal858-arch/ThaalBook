$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

Write-Host "Building ThaalBook for Windows (Release)..." -ForegroundColor Cyan
flutter pub get
if ($LASTEXITCODE -ne 0) { throw "flutter pub get failed." }

flutter build windows --release
if ($LASTEXITCODE -ne 0) { throw "Flutter Windows release build failed." }

$releaseDir = Join-Path $root "build\windows\x64\runner\Release"
$exe = Join-Path $releaseDir "thaal_book.exe"
if (!(Test-Path $exe)) { throw "Release executable not found: $exe" }

$compilerCandidates = @(
  "$env:ProgramFiles(x86)\Inno Setup 6\ISCC.exe",
  "$env:ProgramFiles\Inno Setup 6\ISCC.exe"
)
$iscc = $compilerCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (!$iscc) {
  throw "Inno Setup 6 compiler (ISCC.exe) not found. Install Inno Setup 6, then run this script again."
}

Write-Host "Creating installer..." -ForegroundColor Cyan
& $iscc (Join-Path $PSScriptRoot "ThaalBook.iss")
if ($LASTEXITCODE -ne 0) { throw "Inno Setup compilation failed." }

$installer = Join-Path $root "dist\ThaalBook-Setup-1.0.0-x64.exe"
if (!(Test-Path $installer)) { throw "Installer was not created at $installer" }
Write-Host "Installer created: $installer" -ForegroundColor Green
