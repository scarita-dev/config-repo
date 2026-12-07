<#
.SYNOPSIS
    Prueba los endpoints de Actuator y Prometheus de los microservicios del Laboratorio 15.

.DESCRIPTION
    Consulta /actuator, /actuator/health, /actuator/metrics y /actuator/prometheus
    en producto-service, cliente-service, categoria-service y pedido-service.
    Todas las respuestas se guardan en la carpeta "respuestas" ubicada junto a este script
    (evidencias lab15/respuestas/).

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File ".\evidencias lab15\probar_endpoints.ps1"

.NOTES
    Ejecutar despues de arrancar Config Server, Eureka y los cuatro microservicios.
#>

[CmdletBinding()]
param(
    [int]$TimeoutSec = 15
)

$ErrorActionPreference = 'Continue'

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$outputDir = Join-Path $scriptDir 'respuestas'
New-Item -ItemType Directory -Path $outputDir -Force | Out-Null

# Puertos configurados en los archivos .yml del perfil dev
$services = [ordered]@{
    'producto-service'  = 8083
    'cliente-service'   = 8084
    'categoria-service' = 8082
    'pedido-service'    = 8085
}

$endpoints = @(
    [pscustomobject]@{ Path = '/actuator';           FileName = 'actuator.json' }
    [pscustomobject]@{ Path = '/actuator/health';    FileName = 'health.json' }
    [pscustomobject]@{ Path = '/actuator/metrics';   FileName = 'metrics.json' }
    [pscustomobject]@{ Path = '/actuator/prometheus'; FileName = 'prometheus.txt' }
)

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$results = @()

Write-Host ''
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host ' LABORATORIO 15 - PRUEBA DE ENDPOINTS DE OBSERVABILIDAD' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host " Carpeta de salida: $outputDir" -ForegroundColor Gray
Write-Host ''

foreach ($serviceName in $services.Keys) {
    $port = $services[$serviceName]

    foreach ($endpoint in $endpoints) {
        $url = "http://localhost:$port$($endpoint.Path)"
        $outputFile = Join-Path $outputDir "$serviceName-$($endpoint.FileName)"
        $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
        $httpStatus = 'ERROR'
        $isSuccess = $false

        try {
            $response = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec $TimeoutSec
            $httpStatus = [int]$response.StatusCode
            $body = $response.Content
            $isSuccess = $true

            # Formatear JSON para que sea legible en las evidencias
            if ($endpoint.FileName -like '*.json') {
                try {
                    $body = $body | ConvertFrom-Json | ConvertTo-Json -Depth 50
                } catch {
                    # Si no es JSON valido se conserva el contenido original
                }
            }

            $header = "# URL: $url`r`n# Fecha: $timestamp`r`n# HTTP: $httpStatus`r`n`r`n"
            [System.IO.File]::WriteAllText($outputFile, $header + $body, $utf8NoBom)
        }
        catch {
            $errorMessage = $_.Exception.Message
            if ($_.Exception.Response -and $_.Exception.Response.StatusCode) {
                $httpStatus = [int]$_.Exception.Response.StatusCode
            }
            $content = "# URL: $url`r`n# Fecha: $timestamp`r`n# ERROR: $errorMessage`r`n"
            [System.IO.File]::WriteAllText($outputFile, $content, $utf8NoBom)
        }

        $results += [pscustomobject]@{
            Servicio = $serviceName
            Endpoint = $endpoint.Path
            URL      = $url
            HTTP     = $httpStatus
            Estado   = if ($isSuccess) { 'OK' } else { 'FALLO' }
            Archivo  = $outputFile
        }

        $color = if ($isSuccess) { 'Green' } else { 'Red' }
        Write-Host ("[{0,-5}] {1,-18} {2,-22} HTTP {3}" -f $results[-1].Estado, $serviceName, $endpoint.Path, $httpStatus) -ForegroundColor $color
    }
}

Write-Host ''
Write-Host '------------------------------------------------------------' -ForegroundColor Cyan
Write-Host ' RESUMEN' -ForegroundColor Cyan
Write-Host '------------------------------------------------------------' -ForegroundColor Cyan
$results | Format-Table -AutoSize

$csvPath = Join-Path $outputDir 'resumen_endpoints.csv'
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8
Write-Host " Resumen CSV: $csvPath" -ForegroundColor Gray

$total = $results.Count
$ok = @($results | Where-Object { $_.Estado -eq 'OK' }).Count
$fail = $total - $ok

Write-Host ''
Write-Host (" Total: {0} | Correctos: {1} | Fallidos: {2}" -f $total, $ok, $fail) -ForegroundColor Yellow
if ($fail -gt 0) {
    Write-Host ' Revise que los servicios esten arrancados en los puertos indicados.' -ForegroundColor Yellow
}
Write-Host ''
