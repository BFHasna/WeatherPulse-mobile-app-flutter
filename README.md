# WeatherPulse (Flutter Weather App)

A mobile weather application built in Flutter and Dart as part of my Year 2, Semester 1 Mobile Application Development module. It integrates the free Open-Meteo Geocoding and Forecast APIs (no API key required) to provide live weather updates with dynamic icons, wind speed, and clean state handling over a layered cloud backdrop.

## Features
- **City Search:** Search for any city using the search bar or search icon button.
- **Live Weather Details:** View current temperature (°C), weather condition labels, and wind speed (`km/h`).
- **Dynamic Weather Icons:** Automatically updates icons to match weather codes (e.g., Clear Sky, Partly Cloudy, Overcast, Rain, Snow, Thunderstorm).
- **Loading & Error Handling:** Displays loading indicators while fetching data and clear feedback for invalid searches or network errors.
- **Custom Layered UI:** Dark-blue Material theme with a rounded weather card over a semi-transparent cloud background image.

## Project Structure
```text
weather_pulse/
├── assets/
│   └── bckgrnd.jpeg
├── lib/
│   └── main.dart
└── pubspec.yaml

```

## Technologies

* **Framework:** Flutter
* **Language:** Dart
* **Packages:** `http`
* **APIs:** Open-Meteo Geocoding API & Open-Meteo Forecast API
* **IDE / Tools:** VS Code, FlutLab
* **Concepts:** REST API Integration, Async/Await, JSON Parsing, State Management (`setState`), Material UI, Error Handling

## Author

**Hasna Fathima**

* GitHub: https://github.com/BFHasna
* LinkedIn: https://www.linkedin.com/in/hasna-fathima-7b23b2313

```

```
