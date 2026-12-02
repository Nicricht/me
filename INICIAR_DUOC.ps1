# Local demo only, run from an isolated clone of Nicricht/me.
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
Set-Location $root
if (-not (Test-Path "backend/docker-compose.yml") -or -not (Test-Path "backend/compose.duoc.yml")) { throw "No se encuentra la configuracion de me." }
docker info --format '{{.ServerVersion}}'
if ($LASTEXITCODE -ne 0) { throw "Inicia Docker Desktop con el motor Linux." }

$secret = Read-Host "Clave local de demostracion (12-72 caracteres ASCII sin espacios)" -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
try {
    $env:EDUBIO_DEMO_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
    if ($env:EDUBIO_DEMO_PASSWORD -cnotmatch '^[!-~]{12,72}$') { throw "Clave invalida." }
    Set-Location (Join-Path $root "backend")
    docker compose -f docker-compose.yml -f compose.duoc.yml up -d --build --wait --wait-timeout 480
    if ($LASTEXITCODE -ne 0) { throw "El entorno no alcanzo el estado saludable. Revisa docker compose ps -a y logs." }
    docker compose ps
    $accounts = @{ "admin@duoc.cl" = "ADMIN"; "estudiante@duoc.cl" = "STUDENT"; "orientador@duoc.cl" = "ORIENTADOR" }
    foreach ($email in $accounts.Keys) {
        $ok = $false
        $body = @{ email = $email; password = $env:EDUBIO_DEMO_PASSWORD } | ConvertTo-Json -Compress
        for ($attempt = 0; $attempt -lt 30; $attempt++) {
            try {
                $result = Invoke-RestMethod -Uri "http://127.0.0.1:8080/api/auth/login" -Method Post -ContentType "application/json" -Body $body -TimeoutSec 10
                if ($result.role -eq $accounts[$email] -and $result.token) { $ok = $true; break }
            } catch { }
            Start-Sleep -Seconds 2
        }
        if (-not $ok) { throw "No se pudo verificar $email. Si ya existia, se conserva su clave y rol anteriores." }
        Write-Host "[OK] $email ($($accounts[$email]))"
    }
    foreach ($service in @("auth","academic","guidance","notification","analytics","import")) {
        $spec = Invoke-RestMethod -Uri "http://127.0.0.1:8080/openapi/$service" -TimeoutSec 20
        if ($spec.servers[0].url -ne "/" -or $spec.components.securitySchemes.bearerAuth.scheme -ne "bearer") { throw "Contrato Swagger invalido: $service" }
    }
    $catalog = Invoke-RestMethod -Uri "http://127.0.0.1:8088/api/ofertas" -TimeoutSec 20
    if (@($catalog).Count -eq 0) { throw "Catalogo vacio." }
    Write-Host "[OK] React, Gateway, catalogo y seis contratos Swagger"
    Start-Process "http://localhost:8088"
    Start-Process "http://localhost:8080/swagger-ui/index.html"
} finally {
    Remove-Item Env:EDUBIO_DEMO_PASSWORD -ErrorAction SilentlyContinue
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
    Set-Location $root
}
