import Foundation

// MARK: - Forecast

struct Forecast: Codable {
    let date: Date
    let tempMin: Double
    let tempMax: Double
    let tempAvg: Double
    let humidity: Int
    let windSpeed: Double
    let windDirection: String
    let precipitation: Double
    let condition: WeatherCondition
    let uvIndex: Int
    let sunrise: String
    let sunset: String
    let moonPhase: MoonPhase

    enum CodingKeys: String, CodingKey {
        case date
        case tempMin = "temp_min"
        case tempMax = "temp_max"
        case tempAvg = "temp_avg"
        case humidity
        case windSpeed = "wind_speed"
        case windDirection = "wind_direction"
        case precipitation
        case condition
        case uvIndex = "uv_index"
        case sunrise
        case sunset
        case moonPhase = "moon_phase"
    }
}

// MARK: - Computed Properties

extension Forecast {
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }

    var formattedDateLong: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }

    var formattedTempRange: String {
        return String(format: "%.0f° / %.0f°", tempMin, tempMax)
    }

    var precipitationChance: Int {
        switch condition {
        case .rainy:   return Int.random(in: 70...95)
        case .stormy:  return Int.random(in: 85...100)
        case .snowy:   return Int.random(in: 60...90)
        case .cloudy, .overcast: return Int.random(in: 20...50)
        case .partlyCloudy: return Int.random(in: 10...30)
        default: return Int.random(in: 0...15)
        }
    }

    var summary: String {
        return "\(formattedDate)  \(condition.emoji)  \(formattedTempRange)  \(condition.rawValue.capitalized)"
    }
}

// MARK: - MoonPhase

enum MoonPhase: String, Codable, CaseIterable {
    case newMoon       = "new_moon"
    case waxingCrescent = "waxing_crescent"
    case firstQuarter  = "first_quarter"
    case waxingGibbous = "waxing_gibbous"
    case fullMoon      = "full_moon"
    case waningGibbous = "waning_gibbous"
    case lastQuarter   = "last_quarter"
    case waningCrescent = "waning_crescent"

    var emoji: String {
        switch self {
        case .newMoon:        return "🌑"
        case .waxingCrescent: return "🌒"
        case .firstQuarter:   return "🌓"
        case .waxingGibbous:  return "🌔"
        case .fullMoon:       return "🌕"
        case .waningGibbous:  return "🌖"
        case .lastQuarter:    return "🌗"
        case .waningCrescent: return "🌘"
        }
    }

    var description: String {
        return rawValue.replacingOccurrences(of: "_", with: " ").capitalized
    }

    static func forDate(_ date: Date) -> MoonPhase {
        let reference = Date(timeIntervalSince1970: 947_174_400) // Known new moon
        let synodicMonth = 29.530588
        let daysSince = date.timeIntervalSince(reference) / 86400
        let phase = (daysSince.truncatingRemainder(dividingBy: synodicMonth)) / synodicMonth
        let index = Int(phase * 8) % 8
        return MoonPhase.allCases[index]
    }
}

// MARK: - ForecastCollection

struct ForecastCollection {
    let city: String
    let forecasts: [Forecast]

    var averageHighTemp: Double {
        guard !forecasts.isEmpty else { return 0 }
        return forecasts.map(\.tempMax).reduce(0, +) / Double(forecasts.count)
    }

    var averageLowTemp: Double {
        guard !forecasts.isEmpty else { return 0 }
        return forecasts.map(\.tempMin).reduce(0, +) / Double(forecasts.count)
    }

    var totalPrecipitation: Double {
        return forecasts.map(\.precipitation).reduce(0, +)
    }

    var dominantCondition: WeatherCondition {
        let counts = Dictionary(forecasts.map { ($0.condition, 1) }, uniquingKeysWith: +)
        return counts.max(by: { $0.value < $1.value })?.key ?? .partlyCloudy
    }
}
