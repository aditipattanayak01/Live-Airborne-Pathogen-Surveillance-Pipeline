<#
======================================================================================
PROJECT: Automated Urban Airborne Pathogen & Respiratory Viral Transmission Risk Surveillance System
FILE: fetch_live_pathogen_risk.ps1
DESCRIPTION: 100% Automated live bio-meteorological sensor ingestion from Open-Meteo REST API.
             Zero manual input. Models Absolute Humidity (AH), UV photolysis, and
             Airborne Viral Transmission Risk Index (AVTRI) for public health surveillance.
AUTHOR: Aditi Pattanayak (Data & Business Analyst | B.Sc. Zoology)
======================================================================================
#>

$ErrorActionPreference = "Stop"

$CITY = "Bengaluru"
$LAT = 12.9716
$LON = 77.5946

$API_URL = "https://api.open-meteo.com/v1/forecast?latitude=$LAT&longitude=$LON&hourly=temperature_2m,relative_humidity_2m,dew_point_2m,uv_index,surface_pressure,wind_speed_10m&timezone=Asia%2FKolkata"

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host " [PATHOGEN PIPELINE] Connecting to Live Bio-Atmospheric Stream..." -ForegroundColor Yellow
Write-Host " Monitoring Microclimate & Viral Aerosol Physics for $CITY..." -ForegroundColor Yellow
Write-Host "=================================================================" -ForegroundColor Cyan

try {
    $response = Invoke-RestMethod -Uri $API_URL -Method Get -TimeoutSec 15
} catch {
    Write-Error "Failed to connect to Open-Meteo Bio-Climate API: $($_.Exception.Message)"
    exit 1
}

$hourly = $response.hourly
$timestamps = $hourly.time
Write-Host "Live hourly bio-meteorological records received: $($timestamps.Count)" -ForegroundColor Green

$processedRows = [System.Collections.Generic.List[PSCustomObject]]::new()

for ($i = 0; $i -lt $timestamps.Count; $i++) {
    $ts = $timestamps[$i]
    $tempC = [double]$hourly.temperature_2m[$i]
    $rhPct = [double]$hourly.relative_humidity_2m[$i]
    $dewPointC = [double]$hourly.dew_point_2m[$i]
    $uvIndex = [double]$hourly.uv_index[$i]
    $windKmh = [double]$hourly.wind_speed_10m[$i]
    $pressureHpa = [double]$hourly.surface_pressure[$i]

    # 1. Compute Saturation & Actual Vapor Pressure (Magnus-Tetens formula)
    # Es in hPa
    $es = 6.112 * [Math]::Exp((17.67 * $tempC) / ($tempC + 243.5))
    $ea = $es * ($rhPct / 100.0)

    # 2. Compute Absolute Humidity (AH in g/m^3)
    # Critical physiological metric: Virions stabilize when AH < 6.0 g/m3
    $absHumidityGpm3 = [Math]::Round(((216.7 * $ea) / ($tempC + 273.15)), 2)

    # 3. Estimated Viral Aerosol Half-Life (Minutes)
    # Baseline half-life ~90 min at low AH and 0 UV; drops significantly with UV photolysis and high AH
    $uvDecayFactor = [Math]::Max(1.0, 1.0 + ($uvIndex * 3.5))
    $ahDecayFactor = [Math]::Max(1.0, ($absHumidityGpm3 / 5.0))
    $estimatedHalfLifeMins = [Math]::Round(([Math]::Max(4.0, 95.0 / ($uvDecayFactor * $ahDecayFactor))), 1)

    # 4. Airborne Viral Transmission Risk Index (AVTRI 0 - 100)
    # Factor A: Absolute Humidity deficit (50% weight)
    $ahScore = [Math]::Max(0.0, [Math]::Min(100.0, (1.0 - ($absHumidityGpm3 / 16.0)) * 100.0))
    # Factor B: UV Lack Factor (35% weight)
    $uvScore = [Math]::Max(0.0, [Math]::Min(100.0, (1.0 - ($uvIndex / 8.0)) * 100.0))
    # Factor C: Stagnant Air Factor (15% weight)
    $stagnantScore = [Math]::Max(0.0, [Math]::Min(100.0, (1.0 - ($windKmh / 20.0)) * 100.0))

    $avtriScore = [Math]::Round(($ahScore * 0.50 + $uvScore * 0.35 + $stagnantScore * 0.15), 1)

    # 5. Epidemiological Risk Stratification
    $riskTier = "Low / Solar Inactivation Zone"
    $publicAlert = "Routine Ventilation Protocols"
    if ($avtriScore -ge 75.0) {
        $riskTier = "Critical Viral Suspension Window"
        $publicAlert = "High Aerosol Persistence - Enforce HEPA Filtration & Masking in Dense Transit"
    } elseif ($avtriScore -ge 50.0) {
        $riskTier = "Elevated Droplet Viability Hazard"
        $publicAlert = "Moderate Aerosol Persistence - Increase Indoor Fresh-Air Exchange"
    } elseif ($avtriScore -ge 30.0) {
        $riskTier = "Moderate Environmental Inactivation"
        $publicAlert = "Standard Air Circulation Sufficient"
    }

    $processedRows.Add([PSCustomObject]@{
        recorded_timestamp              = $ts
        city                            = $CITY
        latitude                        = $LAT
        longitude                       = $LON
        temperature_c                   = $tempC
        relative_humidity_pct           = $rhPct
        dew_point_c                     = $dewPointC
        absolute_humidity_gpm3          = $absHumidityGpm3
        uv_index                        = $uvIndex
        wind_speed_kmh                  = $windKmh
        surface_pressure_hpa            = $pressureHpa
        estimated_viral_halflife_mins   = $estimatedHalfLifeMins
        viral_transmission_risk_avtri   = $avtriScore
        epidemiological_risk_tier       = $riskTier
        clinical_public_health_alert    = $publicAlert
    })
}

# Ensure data directory exists
$dataDir = "d:\JOB\Live_Pathogen_Surveillance_Pipeline\data"
if (-not (Test-Path $dataDir)) {
    New-Item -ItemType Directory -Path $dataDir -Force | Out-Null
}

$outputCsv = Join-Path $dataDir "live_pathogen_transmission_feed.csv"
$processedRows | Export-Csv -Path $outputCsv -NoTypeInformation -Encoding UTF8

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host " [SUCCESS] Processed $($processedRows.Count) live bio-surveillance records!" -ForegroundColor Green
Write-Host " Output Saved To: $outputCsv" -ForegroundColor Green
Write-Host "=================================================================" -ForegroundColor Cyan
