import Foundation

// MARK: - Weather

struct Weather: Codable {
    let cityName: String
    let country: String
    let temperature: Double
    let feelsLike: Double
    let tempMin: Double
    let tempMax: Double
    let humidity: Int
    let windSpeed: Double
    let windDirection: String
    let pressure: Double
    let visibility: Double
    let uvIndex: Int
    let description: String
    let condition: WeatherCondition
    let sunrise: Date
    let sunset: Date
    let timezone: Int
    let timestamp: Date
    let forecast: [Forecast]

    enum CodingKeys: String, CodingKey {
        case cityName = "city_name"
        case country
        case temperature
        case feelsLike = "feels_like"
        case tempMin = "temp_min"
        case tempMax = "temp_max"
        case humidity
        case windSpeed = "wind_speed"
        case windDirection = "wind_direction"
        case pressure
        case visibility
        case uvIndex = "uv_index"
        case description
        case condition
        case sunrise
        case sunset
        case timezone
        case timestamp
        case forecast
    }
}

// MARK: - Computed Properties

extension Weather {
    var formattedTemperature: String {
        return String(format: "%.0f°C", temperature)
    }

    var formattedFeelsLike: String {
        return String(format: "%.0f°C", feelsLike)
    }

    var formattedTempRange: String {
        return String(format: "%.0f° / %.0f°", tempMin, tempMax)
    }

    var formattedWindSpeed: String {
        return String(format: "%.0f km/h", windSpeed)
    }

    var formattedHumidity: String {
        return "\(humidity)%"
    }

    var formattedPressure: String {
        return String(format: "%.0f hPa", pressure)
    }

    var formattedVisibility: String {
        return String(format: "%.1f km", visibility)
    }

    var isDay: Bool {
        let now = timestamp
        return now >= sunrise && now <= sunset
    }

    var heatIndex: Double {
        if temperature < 27 || humidity < 40 {
            return temperature
        }
        let t = temperature
        let rh = Double(humidity)
        return -8.78469475556
            + 1.61139411 * t
            + 2.33854883889 * rh
            - 0.14611605 * t * rh
            - 0.012308094 * t * t
            - 0.0164248277778 * rh * rh
            + 0.002211732 * t * t * rh
            + 0.00072546 * t * rh * rh
            - 0.000003582 * t * t * rh * rh
    }

    var dewPoint: Double {
        let a = 17.27
        let b = 237.7
        let alpha = ((a * temperature) / (b + temperature)) + log(Double(humidity) / 100.0)
        return (b * alpha) / (a - alpha)
    }

    var windCompassSymbol: String {
        switch windDirection {
        case "N":  return "↑"
        case "NE": return "↗"
        case "E":  return "→"
        case "SE": return "↘"
        case "S":  return "↓"
        case "SW": return "↙"
        case "W":  return "←"
        case "NW": return "↖"
        default:   return "•"
        }
    }
}

// MARK: - WeatherCondition

enum WeatherCondition: String, Codable, CaseIterable {
    case sunny = "sunny"
    case partlyCloudy = "partly cloudy"
    case cloudy = "cloudy"
    case rainy = "rainy"
    case stormy = "stormy"
    case snowy = "snowy"
    case windy = "windy"
    case foggy = "foggy"
    case clear = "clear"
    case overcast = "overcast"

    var emoji: String {
        switch self {
        case .sunny:        return "☀️"
        case .partlyCloudy: return "⛅"
        case .cloudy:       return "🌥"
        case .rainy:        return "🌧"
        case .stormy:       return "⛈"
        case .snowy:        return "❄️"
        case .windy:        return "💨"
        case .foggy:        return "🌫"
        case .clear:        return "🌙"
        case .overcast:     return "☁️"
        }
    }

    var asciiArt: String {
        switch self {
        case .sunny, .clear: return "  \\  |  /\n   (   )\n  /  |  \\"
        case .partlyCloudy:  return "   \\_/\n  ( ( )\n   /_\\"
        case .cloudy, .overcast: return "  ( ( )\n ( ( ( )\n  (_(_)"
        case .rainy:         return "  ( ( )\n( ( ( )\n  ////"
        case .stormy:        return "  ( ( )\n( ( ( )\n  //⚡/"
        case .snowy:         return "  ( ( )\n( ( ( )\n  ****"
        case .windy:         return "  ~~~~~\n ~~~~~\n  ~~~~~"
        case .foggy:         return "  _____\n _____\n  _____"
        }
    }
}
