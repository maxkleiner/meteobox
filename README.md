# meteobox
weatherstation with forecasting and reverse geocoding
In the Weather & Meteo Overview Web App, the weather forecast and meteo data are powered directly by client-side JavaScript running in your browser.
https://raw.githack.com/maxkleiner/meteobox/main/source/meteomax4.htm

Docu Overview:
Open-Meteo Weather Station maXboxJS
- Tutor 210 Weather Station Box, December 2026
- Tutor 210_1 Operation Guide (User Guideline), January 2027
- Tutor 210_2 Code Operation Manual (System Manual), January 2027

Depending on the specific location selected, the app utilizes open, keyless meteorological data feeds (such as the Open-Meteo API) alongside client-side meteorological calculation models and telemetry. 
This allows it to generate real-time metrics, hourly trends, and 7-day forecasts dynamically without requiring backend servers or private API keys.

<img width="922" height="494" alt="1512ResolverScreenshot2026-12-17213245" src="https://github.com/user-attachments/assets/eb131bfc-94a6-407d-bb17-3f6773480160" />

OpenWeatherMap: Features a dedicated Weather Stations API 3.0 (supporting METAR and CWOP data protocols), allowing developers and about 80000 station owners to register 
unique station identifiers and upload live hardware measurements (temperature, wind, surface pressure, humidity, rain) directly to the platform.
Open-Meteo: Queries continuous spatial grid coordinates rather than managing individual user-submitted station hardware profiles. 
In client applications (such as the maXbox mX52 dashboard), location queries are typically organized via coordinate pickers or preset city lists (such as 55 global cities).

<img width="2720" height="1530" alt="Weather_Station_Functional_Architecture_Infographic55" src="https://github.com/user-attachments/assets/8a9270d0-fdcd-4ccf-906a-49a31e0061dc" />

OpenWeatherMap: Managed via user API keys (APPID) through a unified suite (such as the One Call API 3.0), offering a free tier of 1,000 API calls per day along with 
pay-per-call and subscription options.
Open-Meteo: Operates an open REST endpoint (https://api.open-meteo.com/v1/forecast) that can be queried directly without mandatory API key authentication for standard requests.
Click any of the 55 station markers or click any landmass/ocean coordinate to query live weather.

<img width="2720" height="1530" alt="Weather_Station_Telemetry_Operational_Guide55" src="https://github.com/user-attachments/assets/7d508d6b-0daf-402a-8a39-d21ac052af5c" />

The Sources tool is where you debug JavaScript. To open DevTools, right-click the webpage, and then select Inspect. Or, press Ctrl+Shift+I (Windows, Linux) or Command+Option+I (macOS). DevTools opens: Select the Sources tool. Select the Page tab, and then select the JavaScript file, get-started.js:

<img width="916" height="494" alt="1512_jsinspect_stationmap_Screenshot 2026-12-27113018" src="https://github.com/user-attachments/assets/e8e06a29-0754-436e-a161-730e3a517982" />

Real-time WMO surface telemetry, barometric sea-level pressure diagnostics, 7-day forecast analytics, and Nominatim reverse geocoding across 56 global grid stations or custom coordinates V2.8. Click any of the 56 station markers or click any landmass/ocean coordinate to query live weather.

<img width="916" height="494" alt="1512_meteomax_stations_Screenshot2026-12-30144454" src="https://github.com/user-attachments/assets/ba8201e4-4b61-4ea9-b2b2-3489a762e909" />
