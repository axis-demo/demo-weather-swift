import Foundation

// MARK: - Entry Point

let version = "1.0.0"

func printUsage() {
    print("""
    WeatherApp v\(version) — Swift CLI Weather Tool

    Usage:
      weather <city>             Show current weather for a city
      weather <city> --forecast  Show 7-day forecast
      weather --search <query>   Search for city names
      weather --version          Print version
      weather --help             Show this help message

    Examples:
      weather London
      weather "New York"
      weather Tokyo --forecast
      weather --search "par"

    Supported cities (built-in):
      London, New York, Tokyo, Paris, Sydney,
      Berlin, Toronto, Mumbai, Cairo, São Paulo,
      Moscow, Beijing, Dubai, Singapore, Chicago
    """)
}

func printVersion() {
    print("WeatherApp v\(version)")
}

// MARK: - Argument Parsing

struct Arguments {
    let city: String?
    let showForecast: Bool
    let searchQuery: String?
    let showHelp: Bool
    let showVersion: Bool

    static func parse(_ args: [String]) -> Arguments {
        var city: String? = nil
        var showForecast = false
        var searchQuery: String? = nil
        var showHelp = false
        var showVersion = false
        var i = 0

        while i < args.count {
            let arg = args[i]
            switch arg {
            case "--help", "-h":
                showHelp = true
            case "--version", "-v":
                showVersion = true
            case "--forecast", "-f":
                showForecast = true
            case "--search", "-s":
                i += 1
                if i < args.count {
                    searchQuery = args[i]
                }
            default:
                if !arg.hasPrefix("--") {
                    city = city == nil ? arg : (city! + " " + arg)
                }
            }
            i += 1
        }

        return Arguments(
            city: city,
            showForecast: showForecast,
            searchQuery: searchQuery,
            showHelp: showHelp,
            showVersion: showVersion
        )
    }
}

// MARK: - Main Logic

@main
struct WeatherCLI {
    static func main() async {
        let args = Array(CommandLine.arguments.dropFirst())

        if args.isEmpty {
            printUsage()
            exit(0)
        }

        let parsed = Arguments.parse(args)

        if parsed.showHelp {
            printUsage()
            exit(0)
        }

        if parsed.showVersion {
            printVersion()
            exit(0)
        }

        let service = WeatherService()

        // Handle city search
        if let query = parsed.searchQuery {
            let results = service.searchCities(matching: query)
            if results.isEmpty {
                print("No cities found matching '\(query)'.")
            } else {
                print("Cities matching '\(query)':")
                results.forEach { print("  - \($0)") }
            }
            exit(0)
        }

        // Handle weather lookup
        guard let city = parsed.city else {
            print("Error: please provide a city name.")
            print("Run 'weather --help' for usage.")
            exit(1)
        }

        do {
            let weather = try await service.fetchWeather(for: city)

            if parsed.showForecast {
                print("\nForecast for \(weather.cityName), \(weather.country)\n")
                print(String(repeating: "═", count: 50))
                for forecast in weather.forecast {
                    print(forecast.summary)
                    print("  Precipitation: \(String(format: "%.1f mm", forecast.precipitation))  |  Humidity: \(forecast.humidity)%  |  \(forecast.moonPhase.emoji) \(forecast.moonPhase.description)")
                    print()
                }
            } else {
                WeatherDisplay.render(weather)
                printCacheNotice()
            }

            exit(0)
        } catch {
            WeatherDisplay.renderError(error)
            exit(1)
        }
    }

    private static func printCacheNotice() {
        print("Data cached for 10 minutes. Run again to refresh.")
        print("Last updated: \(Date().timeString)")
    }
}
