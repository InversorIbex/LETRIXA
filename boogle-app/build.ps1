Write-Host "🔍 Cargando configuración..." -ForegroundColor Cyan
if (-not (Test-Path .env.local)) {
    Write-Host "❌ ERROR: .env.local no encontrado" -ForegroundColor Red
    exit 1
}
Get-Content .env.local | ForEach-Object {
    if ($_ -match '^([^#][^=]+)=(.+)$') {
        $key = $matches[1].Trim()
        $value = $matches[2].Trim()
        Set-Item -Path "env:$key" -Value $value
    }
}
Write-Host "🔨 Building Android Release..." -ForegroundColor Yellow
flutter build appbundle --release --dart-define=SUPABASE_URL=$env:SUPABASE_URL --dart-define=SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY
Write-Host "✅ Build completado" -ForegroundColor Green
