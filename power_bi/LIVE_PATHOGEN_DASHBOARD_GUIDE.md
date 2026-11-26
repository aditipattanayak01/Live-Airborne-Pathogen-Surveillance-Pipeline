# 🦠 Live Urban Airborne Pathogen Surveillance Dashboard Guide

**Project:** Automated Urban Airborne Pathogen & Respiratory Viral Transmission Risk Surveillance System  
**Target:** 1-Page Real-Time Epidemiological Decision Support Suite  
**Data Source:** Open-Meteo Bio-Meteorological REST API (100% Automated, Zero Manual Input)  

---

## 1. Connecting Data in Power BI Desktop
1. Click **Get Data** ➔ **Text/CSV**.
2. Select: `d:\JOB\Live_Pathogen_Surveillance_Pipeline\data\live_pathogen_transmission_feed.csv`
3. Click **Load**!

*(Note: Whenever you want the latest 7-day hourly atmospheric viral risk forecast, click `Refresh` in Power BI!).*

---

## 2. Power BI DAX Measures (Copy & Paste)

### Measure 1: Current Transmission Risk Index (AVTRI)
```dax
Current AVTRI Score = AVERAGE(live_pathogen_transmission_feed[viral_transmission_risk_avtri])
```

### Measure 2: Average Absolute Humidity (AH g/m³)
```dax
Avg Absolute Humidity = AVERAGE(live_pathogen_transmission_feed[absolute_humidity_gpm3])
```

### Measure 3: Average Estimated Viral Half-Life (Minutes)
```dax
Avg Viral HalfLife Mins = AVERAGE(live_pathogen_transmission_feed[estimated_viral_halflife_mins])
```

---

## 3. Recommended 1-Page Bio-Surveillance Dashboard Layout

### 📌 Top Row: Public Health & Virology KPI Cards
1. **Current Transmission Risk Index (AVTRI) Card:** (e.g. `64.6 / 100`)
2. **Current Absolute Humidity Card:** (e.g. `9.08 g/m³` - Red alert if <6.0)
3. **Estimated Viral Aerosol Half-Life Card:** (e.g. `52.3 Minutes`)
4. **Current Epidemiological Risk Status Card:** (e.g. `"Elevated Droplet Viability Hazard"`)

---

### 📌 Middle Row: Aerosol Dynamics & Diurnal Vulnerability Windows

* **Visual 1 (Left - 60% Width): Hourly Diurnal Viral Risk vs Solar UV Decay**
  * **Chart Type:** Line and Clustered Column Chart
  * **X-Axis:** `recorded_timestamp`
  * **Line Y-Axis:** `viral_transmission_risk_avtri`
  * **Column Y-Axis:** `uv_index`
  * **Insight:** Clearly exposes the "Nighttime Transmission Window" (when solar UV drops to 0, viral half-life surges by 5x)!

* **Visual 2 (Right - 40% Width): Epidemiological Risk Tier Breakdown**
  * **Chart Type:** Donut Chart
  * **Legend:** `epidemiological_risk_tier`
  * **Values:** `Count of recorded_timestamp`

---

### 📌 Bottom Row: Microclimate Moisture vs Aerosol Persistence

* **Visual 3 (Left - 50% Width): Absolute Humidity vs Estimated Viral Half-Life**
  * **Chart Type:** Scatter Chart OR Line Chart
  * **X-Axis:** `absolute_humidity_gpm3`
  * **Y-Axis:** `estimated_viral_halflife_mins`
  * **Insight:** Demonstrates the scientific non-linear curve: dry air drastically prolongs viral suspension!

* **Visual 4 (Right - 50% Width): Clinical Public Health Alert Matrix**
  * **Chart Type:** Clustered Bar Chart
  * **Y-Axis:** `clinical_public_health_alert`
  * **X-Axis:** `Count of recorded_timestamp`
