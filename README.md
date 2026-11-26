# 🦠 Automated Urban Airborne Pathogen & Respiratory Viral Transmission Risk Surveillance System

## 📌 Executive Summary
Public health institutions and hospital epidemiology divisions frequently struggle to anticipate respiratory viral surges (Influenza, RSV, Coronaviruses) due to reliance on retrospective diagnostic test results. This project develops an automated bio-surveillance pipeline ingesting real-time atmospheric and solar telemetry via the **Open-Meteo Bio-Meteorological REST API**.

By operationalizing aerosol physics and virological kinetics (leveraging academic principles in **Zoology and Animal Physiology**), the pipeline models **vapor pressure deficits**, **droplet desiccation half-lives**, and a novel **Airborne Viral Transmission Risk Index (AVTRI)** to forecast microclimate transmission windows 7 days in advance.

---

## 📊 Live Power BI Bio-Surveillance Dashboard
![Live Pathogen Surveillance Dashboard](power_bi/dashboard_preview.jpg)

---

## 🛠️ Technology Stack & Architecture
* **Live Ingestion & Stream Processing:** PowerShell Automated Scheduler / Python (`requests`, `pandas`, `numpy`)
* **Real-Time Data Feed:** Open-Meteo Global Bio-Meteorological REST API (Temperature, RH, Dew Point, Solar UV Index, Surface Pressure)
* **Relational Database:** MySQL 8.0 (`bio_surveillance_db.live_viral_transmission_logs`)
* **Surveillance Analytics & BI:** Microsoft Power BI Desktop (DAX viral decay modeling, diurnal risk corridors, clinical alert matrices)

```
[Open-Meteo Bio-Atmospheric API] 
                 │ (Automated HTTP GET / JSON)
                 ▼
[Python / PowerShell Pipeline] ───► Feature Engineering: Absolute Humidity (AH) & AVTRI Model
                 │
                 ├───► [MySQL 8.0 (Bio-Surveillance Database)]
                 │
                 └───► [Power BI Surveillance Dashboard] ───► Early-Warning Infection Control Intelligence
```

---

## 🔬 Domain Innovations & Virological Modeling (Zoology Superpower)
1. **Absolute Humidity ($AH$) & Droplet Desiccation:**
   Relative humidity is temperature-dependent and misleads clinical risk. Using the **Magnus-Tetens Equation**, the pipeline derives Absolute Humidity ($AH$ in $\text{g/m}^3$):
   $$E_s = 6.112 \times \exp\left(\frac{17.67 \times T}{T + 243.5}\right), \quad E_a = E_s \times \frac{RH}{100}, \quad AH = \frac{216.7 \times E_a}{T + 273.15}$$
   * When $AH < 6.0\text{ g/m}^3$: Evaporative loss causes rapid droplet shrinkage into microscopic droplet nuclei ($<5\ \mu\text{m}$), remaining suspended indefinitely in stagnant air.
   * When $AH > 11.0\text{ g/m}^3$: Droplets retain water mass and fall out rapidly via gravitational settling.

2. **Solar UV-A/UV-B Photolytic Viral Inactivation:**
   Direct solar UV flux induces nucleic acid dimerization, inactivating virions rapidly outdoors. At night ($\text{UV} = 0$), viral half-life increases from $<5$ minutes to $>50$ minutes, creating peak infection transmission vulnerability in evening transit hubs.

---

## 📂 Repository Structure
```
Live_Pathogen_Surveillance_Pipeline/
├── data/
│   └── live_pathogen_transmission_feed.csv # Live automated 168-hour bio-surveillance feed
├── power_bi/
│   ├── LIVE_PATHOGEN_DASHBOARD_GUIDE.md    # Visual layout & DAX formulas
│   └── Live_Pathogen_Surveillance_Dashboard.pbix # Interactive epidemiological report
├── scripts/
│   ├── fetch_live_pathogen_risk.ps1        # Automated live API ingestion (PowerShell)
│   └── live_pathogen_pipeline.py           # Python virological kinetics & index modeling
├── sql/
│   └── 01_live_pathogen_schema.sql         # Relational database schema & indexing
└── README.md                               # Complete project documentation
```

---

## 🚀 How to Run the Pipeline
1. **Fetch Fresh Bio-Meteorological Telemetry:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\fetch_live_pathogen_risk.ps1
   ```
2. **Initialize Bio-Surveillance Database:**
   Run `sql/01_live_pathogen_schema.sql` in MySQL Workbench.
3. **Launch Power BI Surveillance Suite:**
   Import `data/live_pathogen_transmission_feed.csv` into Power BI Desktop following `power_bi/LIVE_PATHOGEN_DASHBOARD_GUIDE.md`.

---
**Author:** Aditi Pattanayak  
*B.Sc. Zoology | MBA Business Analytics & Marketing*
