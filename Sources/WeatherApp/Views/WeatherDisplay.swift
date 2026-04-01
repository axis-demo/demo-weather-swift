import Foundation

// MARK: - WeatherDisplay

struct WeatherDisplay {
    static func render(_ weather: Weather) {
        printHeader(weather)
        printCurrentConditions(weather)
        printTemperatureGauge(weather)
        printDetails(weather)
        printForecast(weather.forecast)
    }

    // MARK: - Header

    static func printHeader(_ weather: Weather) {
        let title = "\(weather.cityName), \(weather.country)"
        let subtitle = weather.description
        let width = 42

        printSeparator("╔", "═", "╗", width)
        printCentered("║", title, "║", width)
        printCentered("║", subtitle, "║", width)
        printCentered("║", weather.condition.emoji + " " + weather.formattedTemperature, "║", width)
        printSeparator("╚", "═", "╝", width)
        print()
    }

    // MARK: - Temperature Gauge (ASCII Art)

    static func printTemperatureGauge(_ weather: Weather) {
        let minTemp = -20.0
        let maxTemp = 50.0
        let gaugeWidth = 20
        let normalized = max(0, min(1, (weather.temperature - minTemp) / (maxTemp - minTemp)))
        let filled = Int(normalized * Double(gaugeWidth))
        let empty = gaugeWidth - filled

        let bar = String(repeating: "█", count: filled) + String(repeating: "░", count: empty)

        let tempColor: String
        if weather.temperature < 0 {
            tempColor = " (❄️ freezing)"
        } else if weather.temperature < 10 {
            tempColor = " (🧥 cold)"
        } else if weather.temperature < 20 {
            tempColor = " (🌤 mild)"
        } else if weather.temperature < 30 {
            tempColor = " (🌞 warm)"
        } else {
            tempColor = " (🔥 hot)"
        }

        print("Temperature:   \(weather.formattedTemperature)  [\(bar)]\(tempColor)")
        print("               Feels like: \(weather.formattedFeelsLike)  |  Range: \(weather.formattedTempRange)")
        print()
    }

    // MARK: - Current Conditions

    static func printCurrentConditions(_ weather: Weather) {
        print(weather.condition.asciiArt)
        print()
    }

    // MARK: - Details Grid

    static func printDetails(_ weather: Weather) {
        let windLabel = "\(weather.formattedWindSpeed) \(weather.windCompassSymbol) \(weather.windDirection)"

        let rows: [(String, String)] = [
            ("Humidity",    weather.formattedHumidity),
            ("Wind",        windLabel),
            ("Pressure",    weather.formattedPressure),
            ("Visibility",  weather.formattedVisibility),
            ("UV Index",    uvIndexLabel(weather.uvIndex)),
            ("Dew Point",   String(format: "%.0f°C", weather.dewPoint)),
        ]

        let labelWidth = 14
        for (label, value) in rows {
            let padding = String(repeating: " ", count: labelWidth - label.count)
            print("\(label):\(padding)\(value)")
        }
        print()

        // Sunrise / sunset bar
        printSunBar(weather)
        print()
    }

    // MARK: - Sun Bar

    static func printSunBar(_ weather: Weather) {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let sunriseStr = formatter.string(from: weather.sunrise)
        let sunsetStr = formatter.string(from: weather.sunset)

        let barWidth = 24
        let nowHour = Calendar.current.component(.hour, from: Date())
        let position = Int(Double(nowHour) / 24.0 * Double(barWidth))
        var bar = String(repeating: "─", count: barWidth)
        if position < barWidth {
            var arr = Array(bar)
            arr[position] = "☀"
            bar = String(arr)
        }
        print("Sunrise: \(sunriseStr)  [\(bar)]  Sunset: \(sunsetStr)")
    }

    // MARK: - Forecast

    static func printForecast(_ forecasts: [Forecast]) {
        guard !forecasts.isEmpty else { return }
        print("7-Day Forecast:")
        print(String(repeating: "─", count: 50))
        for forecast in forecasts.prefix(7) {
            let line = forecast.summary
            print("  \(line)")
        }
        print()
    }

    // MARK: - Error Display

    static func renderError(_ error: Error) {
        let width = 42
        print()
        printSeparator("╔", "═", "╗", width)
        printCentered("║", "Error", "║", width)
        printSeparator("╠", "═", "╣", width)
        let message = error.localizedDescription
        // Word-wrap the message
        let words = message.split(separator: " ").map(String.init)
        var line = ""
        for word in words {
            if line.count + word.count + 1 > width - 4 {
                printCentered("║", line, "║", width)
                line = word
            } else {
                line = line.isEmpty ? word : line + " " + word
            }
        }
        if !line.isEmpty {
            printCentered("║", line, "║", width)
        }
        printSeparator("╚", "═", "╝", width)
        print()
    }

    // MARK: - Helpers

    private static func printSeparator(_ left: String, _ fill: String, _ right: String, _ width: Int) {
        print(left + String(repeating: fill, count: width) + right)
    }

    private static func printCentered(_ left: String, _ text: String, _ right: String, _ width: Int) {
        let inner = width - 2
        let truncated = text.count > inner ? String(text.prefix(inner)) : text
        let totalPad = inner - truncated.count
        let leftPad = totalPad / 2
        let rightPad = totalPad - leftPad
        let padded = String(repeating: " ", count: leftPad) + truncated + String(repeating: " ", count: rightPad)
        print("\(left) \(padded) \(right)")
    }

    private static func uvIndexLabel(_ index: Int) -> String {
        switch index {
        case 0...2:  return "\(index) (Low)"
        case 3...5:  return "\(index) (Moderate)"
        case 6...7:  return "\(index) (High)"
        case 8...10: return "\(index) (Very High)"
        default:     return "\(index) (Extreme)"
        }
    }
}
