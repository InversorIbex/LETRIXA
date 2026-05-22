Write-Host "Cargando configuracion..." -ForegroundColor Cyan
if (-not (Test-Path .env.local)) {
    Write-Host "ERROR: .env.local no encontrado" -ForegroundColor Red
    exit 1
}
Get-Content .env.local | ForEach-Object {
    if ($_ -match '^([^#][^=]+)=(.+)$') {
        $key = $matches[1].Trim()
        $value = $matches[2].Trim()
        Set-Item -Path "env:$key" -Value $value
    }
}

if (-not $env:SUPABASE_URL -or -not $env:SUPABASE_ANON_KEY) {
    Write-Host "ERROR: SUPABASE_URL o SUPABASE_ANON_KEY no definidos en .env.local" -ForegroundColor Red
    exit 1
}

$admobMissing = @()
if (-not $env:ADMOB_APP_ID_RELEASE) { $admobMissing += "ADMOB_APP_ID_RELEASE" }
if (-not $env:ADMOB_BANNER_ID_RELEASE) { $admobMissing += "ADMOB_BANNER_ID_RELEASE" }
if (-not $env:ADMOB_INTERSTITIAL_ID_RELEASE) { $admobMissing += "ADMOB_INTERSTITIAL_ID_RELEASE" }
if ($admobMissing.Count -gt 0) {
    Write-Host "WARN: Faltan IDs AdMob release: $($admobMissing -join ', ')" -ForegroundColor Yellow
    Write-Host "      Usara IDs de TEST. OK solo para internal testing." -ForegroundColor Yellow
}

Write-Host "Building Android App Bundle (release)..." -ForegroundColor Yellow

$flutterArgs = @(
    "build", "appbundle", "--release",
    "--dart-define=SUPABASE_URL=$($env:SUPABASE_URL)",
    "--dart-define=SUPABASE_ANON_KEY=$($env:SUPABASE_ANON_KEY)"
)
if ($env:ADMOB_BANNER_ID_RELEASE) {
    $flutterArgs += "--dart-define=ADMOB_BANNER_ID=$($env:ADMOB_BANNER_ID_RELEASE)"
}
if ($env:ADMOB_INTERSTITIAL_ID_RELEASE) {
    $flutterArgs += "--dart-define=ADMOB_INTERSTITIAL_ID=$($env:ADMOB_INTERSTITIAL_ID_RELEASE)"
}
if ($env:ADMOB_APP_ID_RELEASE) {
    $flutterArgs += "-PADMOB_APP_ID_RELEASE=$($env:ADMOB_APP_ID_RELEASE)"
}

& flutter @flutterArgs
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: build fallo" -ForegroundColor Red
    exit $LASTEXITCODE
}

Write-Host "Build completado" -ForegroundColor Green
Write-Host "AAB en build/app/outputs/bundle/release/app-release.aab" -ForegroundColor Cyan
