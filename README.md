# VSM Environmental Monitor

Real-time 3D visualization of environmental data streams structured as a Viable System Model (VSM) hierarchy — S1 field sensors through S5 policy/market layer. Built on Three.js with live API integrations. Deployable as a static GitHub Pages site with no build step.

## Live Data Sources

| VSM Level | Role | API | Data | Interval |
|-----------|------|-----|------|----------|
| **S1** Operations | Field Sensors | [Open-Meteo](https://open-meteo.com) | Soil moisture (0–7cm), soil temperature, CO₂ efflux estimate | 30 s |
| **S2** Coordination | Climate | [NOAA Weather.gov](https://api.weather.gov) | Precipitation, humidity, barometric pressure | 60 s |
| **S3** Control | Carbon Model | Computed (simplified RothC) | SOC g/kg, sequestration t/ha, model confidence | 90 s |
| **S4** Intelligence | Satellite RS | [Copernicus STAC](https://catalogue.dataspace.copernicus.eu) + [NASA POWER](https://power.larc.nasa.gov) | NDVI proxy, solar radiation, days since S2 acquisition | 5 min |
| **S5** Policy | Registry/Market | Simulated (OU process) | Carbon price $/tCO₂e, credits, registry health | 3 min |

All APIs are **free and require no API key**. S5 carbon price is simulated — no free public endpoint exists for Xpansiv/CBL. Replace `fetchS5()` in `index.html` when a key is available.

## Algedonic Signal

When S1 breaches alarm thresholds (soil moisture < 15% or CO₂ > 700 ppm), a red beam fires directly from S1 to S5 — implementing Beer's algedonic channel bypassing S2–S4.

## Setup

### Local

```bash
git clone https://github.com/YOUR_USERNAME/vsm-env-monitor.git
cd vsm-env-monitor
# Any static file server works:
npx serve .
# or
python3 -m http.server 8080
```

Open `http://localhost:8080`.

### GitHub Pages

1. Push this repo to GitHub
2. Go to **Settings → Pages → Source**: select `GitHub Actions`
3. The `pages.yml` workflow deploys automatically on push to `main`

### Configure Location

Edit `config.js`:

```js
const SITE_CONFIG = {
  lat:      30.52,
  lon:      -97.60,
  location: 'Central Texas',
  hb: {
    S1: 30_000,   // heartbeat ms
    S2: 60_000,
    S3: 90_000,
    S4: 300_000,
    S5: 180_000,
  },
  alarms: {
    soilMoistureLo: 15,
    co2Hi:          700,
  }
};
```

The NOAA grid is resolved automatically from lat/lon on first load and cached for the session.

## Wiring Real S1 Hardware

Replace `fetchS1()` in `index.html` with a call to your ESPHome REST endpoint:

```js
async function fetchS1() {
  // ESPHome native API exposes sensor state at:
  const base = 'http://YOUR_ESP32_IP/sensor';
  const [sm, temp, co2] = await Promise.all([
    fetchJSON(`${base}/soil_moisture/state`),
    fetchJSON(`${base}/soil_temperature/state`),
    fetchJSON(`${base}/co2/state`),
  ]);
  return {
    'Soil Moisture': sm.value,
    'CO₂ (est.)':   co2.value,
    'Soil Temp':     temp.value,
  };
}
```

If the ESP32 is not on the same network as the browser, expose it via a reverse proxy (Cloudflare Tunnel, Tailscale Funnel, or nginx).

## Extending to Real S5 Data

Xpansiv/CBL provides a market data API — request access at [xpansiv.com](https://xpansiv.com). Once you have a key:

```js
async function fetchS5() {
  const data = await fetchJSON(
    'https://api.xpansiv.com/v1/market/cblex/latest',
    { headers: { Authorization: `Bearer ${YOUR_KEY}` } }
  );
  return {
    'Carbon Price': data.price,
    'Credits':      data.volume,
    'Registry':     data.registry_health_pct,
  };
}
```

## Architecture

```
index.html          — Three.js scene + API fetch layer + HUD
config.js           — Location and heartbeat configuration
.github/workflows/  — GitHub Pages CI/CD
```

The S3 RothC model fires automatically when S1 and S2 data refresh, feeding computed SOC and sequestration estimates downstream. The VSM control loop is closed: S3 output (optimal sequestration conditions) can be wired to downstream actuation (irrigation controllers, input recommendations) via the same heartbeat architecture.

## License

MIT
