# WeatherApp

A Swift command-line tool for fetching and displaying weather data for cities around the world.

## Features

- Current weather conditions for any city
- 7-day forecast display
- ASCII art temperature gauge and wind direction indicator
- In-memory caching with configurable TTL
- Historical weather data (2020–2025) for 10 major cities
- City coordinate lookup for 500+ cities

## Requirements

- macOS 13+
- Swift 5.9+
- Xcode 15+ (optional, for IDE support)

## Build

```bash
swift build -c release
```

The compiled binary will be at `.build/release/weather`.

## Run

```bash
# Current weather for a city
swift run weather London

# Or with the compiled binary
.build/release/weather "New York"
.build/release/weather Tokyo
.build/release/weather Paris
```

## Example Output

```
╔══════════════════════════════════════╗
║         London, GB                  ║
║         Partly Cloudy               ║
╚══════════════════════════════════════╝

Temperature:   18°C  ████████████░░░░░░░  (feels like 16°C)
Humidity:      72%
Wind:          14 km/h  ↗ NE
Pressure:      1013 hPa
Visibility:    12.5 km
UV Index:      3

7-Day Forecast:
Mon  ⛅  12° / 19°   Partly Cloudy
Tue  🌧  10° / 15°   Rainy
Wed  ☀️  13° / 22°   Sunny
Thu  ☀️  14° / 23°   Clear
Fri  🌥  11° / 18°   Cloudy
Sat  🌧   9° / 14°   Rainy
Sun  ⛅  12° / 20°   Partly Cloudy
```

## Architecture

```
Sources/WeatherApp/
├── main.swift                    # Entry point, argument parsing
├── Models/
│   ├── Weather.swift             # Core weather data model
│   └── Forecast.swift            # 7-day forecast model
├── Services/
│   ├── WeatherService.swift      # Fetches and parses weather data
│   └── CacheService.swift        # In-memory cache with TTL
├── Views/
│   └── WeatherDisplay.swift      # CLI formatting and ASCII art
└── Utilities/
    ├── DateFormatter+Extensions.swift
    └── String+Extensions.swift
```

## Data

The `Data/` directory contains:
- `historical-weather.json` — Daily weather records for 10 cities from 2020–2025
- `city-coordinates.json` — Latitude/longitude for 500+ cities worldwide
- `weather-stations.json` — 1000 weather station records

## Testing

```bash
swift test
```

## License

MIT
