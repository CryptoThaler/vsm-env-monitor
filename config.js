/**
 * VSM Environmental Monitor — Site Configuration
 * Edit this file to point the monitor at your field location.
 * All values here override the defaults in index.html.
 *
 * To find your NOAA grid: https://api.weather.gov/points/{lat},{lon}
 */

const SITE_CONFIG = {
  // ── Location ─────────────────────────────────────────────────
  lat:      30.52,          // decimal degrees (+ = N, - = S)
  lon:      -97.60,         // decimal degrees (+ = E, - = W)
  location: 'Central Texas',

  // ── Heartbeat intervals (milliseconds) ───────────────────────
  // Decrease for faster demo; increase to respect API rate limits.
  hb: {
    S1: 30_000,   // Open-Meteo soil      — 30 s
    S2: 60_000,   // NOAA Weather.gov     — 60 s
    S3: 90_000,   // RothC model compute  — 90 s (fires after S1+S2)
    S4: 300_000,  // Sentinel STAC / POWER — 5 min
    S5: 180_000,  // Carbon market (sim)  — 3 min
  },

  // ── Algedonic alarm thresholds ───────────────────────────────
  // Adjust to match field conditions for your site.
  alarms: {
    soilMoistureLo: 15,   // % vol. — below this triggers S1→S5 algedonic
    co2Hi:          700,  // ppm    — above this triggers algedonic
  },

  // ── Optional: Montana site example ──────────────────────────
  // lat:      46.87,
  // lon:      -110.36,
  // location: 'Montana Field Site',
};
