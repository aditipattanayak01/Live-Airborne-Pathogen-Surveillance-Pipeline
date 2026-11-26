"""
======================================================================================
PROJECT: Automated Urban Airborne Pathogen & Respiratory Viral Transmission Risk Surveillance System
FILE: live_pathogen_pipeline.py
AUTHOR: Aditi Pattanayak (Data & Business Analyst | B.Sc. Zoology)
DOMAIN: Bio-Surveillance, Aerosol Epidemiology & Microclimate Virology
DATA SOURCE: Open-Meteo Global Bio-Meteorological API (100% Automated, Zero Manual Input)
======================================================================================
"""

import math
import requests
import pandas as pd
import numpy as np

CITY = "Bengaluru"
LAT = 12.9716
LON = 77.5946

API_URL = (
    f"https://api.open-meteo.com/v1/forecast?"
    f"latitude={LAT}&longitude={LON}&"
    f"hourly=temperature_2m,relative_humidity_2m,dew_point_2m,uv_index,surface_pressure,wind_speed_10m&"
    f"timezone=Asia%2FKolkata"
)

def stream_live_pathogen_telemetry():
    print(f"Connecting to live bio-atmospheric telemetry for {CITY}...")
    response = requests.get(API_URL, timeout=15)
    response.raise_for_status()
    payload = response.json()
    
    hourly = payload.get("hourly", {})
    df = pd.DataFrame({
        "recorded_timestamp": hourly.get("time", []),
        "temperature_c": hourly.get("temperature_2m", []),
        "relative_humidity_pct": hourly.get("relative_humidity_2m", []),
        "dew_point_c": hourly.get("dew_point_2m", []),
        "uv_index": hourly.get("uv_index", []),
        "wind_speed_kmh": hourly.get("wind_speed_10m", []),
        "surface_pressure_hpa": hourly.get("surface_pressure", [])
    })
    
    df["city"] = CITY
    df["latitude"] = LAT
    df["longitude"] = LON
    
    # 1. Magnus-Tetens Equation for Saturation & Actual Vapor Pressure
    # Es in hPa, Ea in hPa
    temp = df["temperature_c"]
    rh = df["relative_humidity_pct"]
    es = 6.112 * np.exp((17.67 * temp) / (temp + 243.5))
    ea = es * (rh / 100.0)
    
    # 2. Absolute Humidity (AH in g/m^3)
    # Biological landmark: Low AH (<6.0 g/m^3) triggers rapid aerosol droplet desiccation
    df["absolute_humidity_gpm3"] = ((216.7 * ea) / (temp + 273.15)).round(2)
    
    # 3. Estimated Viral Aerosol Half-Life (Minutes)
    uv_factor = np.maximum(1.0, 1.0 + (df["uv_index"] * 3.5))
    ah_factor = np.maximum(1.0, (df["absolute_humidity_gpm3"] / 5.0))
    df["estimated_viral_halflife_mins"] = np.maximum(4.0, 95.0 / (uv_factor * ah_factor)).round(1)
    
    # 4. Airborne Viral Transmission Risk Index (AVTRI 0-100)
    ah_score = np.clip((1.0 - (df["absolute_humidity_gpm3"] / 16.0)) * 100.0, 0.0, 100.0)
    uv_score = np.clip((1.0 - (df["uv_index"] / 8.0)) * 100.0, 0.0, 100.0)
    wind_score = np.clip((1.0 - (df["wind_speed_kmh"] / 20.0)) * 100.0, 0.0, 100.0)
    
    df["viral_transmission_risk_avtri"] = (
        (ah_score * 0.50) + (uv_score * 0.35) + (wind_score * 0.15)
    ).round(1)
    
    # 5. Epidemiological Risk Tiers
    conditions = [
        (df["viral_transmission_risk_avtri"] >= 75.0),
        (df["viral_transmission_risk_avtri"] >= 50.0),
        (df["viral_transmission_risk_avtri"] >= 30.0)
    ]
    tiers = [
        "Critical Viral Suspension Window",
        "Elevated Droplet Viability Hazard",
        "Moderate Environmental Inactivation"
    ]
    alerts = [
        "High Aerosol Persistence - Enforce HEPA Filtration & Masking in Dense Transit",
        "Moderate Aerosol Persistence - Increase Indoor Fresh-Air Exchange",
        "Standard Air Circulation Sufficient"
    ]
    
    df["epidemiological_risk_tier"] = np.select(conditions, tiers, default="Low / Solar Inactivation Zone")
    df["clinical_public_health_alert"] = np.select(conditions, alerts, default="Routine Ventilation Protocols")
    
    output_path = "d:/JOB/Live_Pathogen_Surveillance_Pipeline/data/live_pathogen_transmission_feed.csv"
    df.to_csv(output_path, index=False)
    print(f"Successfully processed {len(df)} bio-surveillance records to {output_path}!")
    return df

if __name__ == "__main__":
    stream_live_pathogen_telemetry()
