-- ========================================================================================
-- PROJECT: Automated Urban Airborne Pathogen & Respiratory Viral Transmission Risk Surveillance System
-- FILE: 01_live_pathogen_schema.sql
-- DESCRIPTION: Live Bio-Surveillance/Epidemiological database schema for viral aerosol physics.
-- AUTHOR: Aditi Pattanayak (Data & Business Analyst | B.Sc. Zoology)
-- ========================================================================================

CREATE DATABASE IF NOT EXISTS bio_surveillance_db;
USE bio_surveillance_db;

DROP TABLE IF EXISTS live_viral_transmission_logs;

CREATE TABLE live_viral_transmission_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    recorded_timestamp DATETIME NOT NULL,
    city VARCHAR(50) NOT NULL,
    latitude DECIMAL(7, 4) NOT NULL,
    longitude DECIMAL(7, 4) NOT NULL,
    temperature_c DECIMAL(5, 2) NOT NULL,
    relative_humidity_pct DECIMAL(5, 2) NOT NULL,
    dew_point_c DECIMAL(5, 2) NOT NULL,
    absolute_humidity_gpm3 DECIMAL(6, 2) NOT NULL,
    uv_index DECIMAL(4, 2) NOT NULL,
    wind_speed_kmh DECIMAL(5, 2) NOT NULL,
    surface_pressure_hpa DECIMAL(7, 2) NOT NULL,
    estimated_viral_halflife_mins DECIMAL(6, 1) NOT NULL,
    viral_transmission_risk_avtri DECIMAL(5, 1) NOT NULL,
    epidemiological_risk_tier VARCHAR(60) NOT NULL,
    clinical_public_health_alert VARCHAR(120) NOT NULL
);

-- Fast Lookups for Bio-Surveillance
CREATE INDEX idx_pathogen_timestamp ON live_viral_transmission_logs(recorded_timestamp);
CREATE INDEX idx_avtri_score ON live_viral_transmission_logs(viral_transmission_risk_avtri);
CREATE INDEX idx_risk_tier ON live_viral_transmission_logs(epidemiological_risk_tier);
CREATE INDEX idx_abs_humidity ON live_viral_transmission_logs(absolute_humidity_gpm3);

SELECT 'Bio-Surveillance Database Initialized Successfully!' AS Status;
