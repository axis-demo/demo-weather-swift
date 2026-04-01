import Foundation

// MARK: - WeatherError

enum WeatherError: Error, LocalizedError {
    case cityNotFound(String)
    case networkError(String)
    case decodingError(String)
    case rateLimitExceeded
    case serviceUnavailable
    case invalidCoordinates
    case timeout

    var errorDescription: String? {
        switch self {
        case .cityNotFound(let city):
            return "City '\(city)' not found. Please check the spelling."
        case .networkError(let message):
            return "Network error: \(message)"
        case .decodingError(let message):
            return "Failed to parse weather data: \(message)"
        case .rateLimitExceeded:
            return "Rate limit exceeded. Please wait before making another request."
        case .serviceUnavailable:
            return "Weather service is currently unavailable. Please try again later."
        case .invalidCoordinates:
            return "Invalid coordinates provided."
        case .timeout:
            return "Request timed out. Please check your connection."
        }
    }
}

// MARK: - WeatherService

final class WeatherService {
    private let cache: CacheService<String, Weather>
    private let cities: [String: CityCoordinate]

    struct CityCoordinate {
        let lat: Double
        let lon: Double
        let country: String
        let timezone: Int
    }

    init(cache: CacheService<String, Weather> = CacheService(ttl: 600)) {
        self.cache = cache
        self.cities = Self.loadBuiltInCities()
    }

    // MARK: - Public API

    func fetchWeather(for city: String) async throws -> Weather {
        let key = city.lowercased().trimmingCharacters(in: .whitespaces)

        if let cached = cache.get(key) {
            return cached
        }

        guard let coord = cities[key] ?? cities[city.lowercased()] else {
            throw WeatherError.cityNotFound(city)
        }

        let weather = try await fetchFromMockAPI(city: city, coord: coord)
        cache.set(key, value: weather)
        return weather
    }

    func fetchForecast(for city: String, days: Int = 7) async throws -> [Forecast] {
        let weather = try await fetchWeather(for: city)
        return weather.forecast
    }

    func fetchWeatherByCoordinates(lat: Double, lon: Double) async throws -> Weather {
        guard lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180 else {
            throw WeatherError.invalidCoordinates
        }
        let city = findNearestCity(lat: lat, lon: lon) ?? "Unknown"
        return try await fetchWeather(for: city)
    }

    func searchCities(matching query: String) -> [String] {
        let q = query.lowercased()
        return cities.keys
            .filter { $0.contains(q) }
            .map { $0.capitalized }
            .sorted()
            .prefix(10)
            .map { $0 }
    }

    // MARK: - Mock API

    private func fetchFromMockAPI(city: String, coord: CityCoordinate) async throws -> Weather {
        // Simulate network latency
        try await Task.sleep(nanoseconds: 100_000_000)

        let now = Date()
        let rng = SeededRandom(seed: UInt64(city.hashValue.magnitude))

        let baseTemp = baseTemperature(for: city, coord: coord)
        let temp = baseTemp + rng.nextDouble(in: -5...5)
        let humidity = rng.nextInt(in: 40...95)
        let condition = randomCondition(rng: rng)

        let calendar = Calendar.current
        var sunriseComponents = calendar.dateComponents([.year, .month, .day], from: now)
        sunriseComponents.hour = 6
        sunriseComponents.minute = rng.nextInt(in: 0...59)
        let sunrise = calendar.date(from: sunriseComponents) ?? now

        var sunsetComponents = sunriseComponents
        sunsetComponents.hour = 19
        sunsetComponents.minute = rng.nextInt(in: 0...59)
        let sunset = calendar.date(from: sunsetComponents) ?? now

        let forecast = (1...7).map { offset -> Forecast in
            let forecastDate = calendar.date(byAdding: .day, value: offset, to: now) ?? now
            let fRng = SeededRandom(seed: UInt64(abs(city.hashValue &+ offset)))
            return Forecast(
                date: forecastDate,
                tempMin: baseTemp + fRng.nextDouble(in: -8...0),
                tempMax: baseTemp + fRng.nextDouble(in: 0...10),
                tempAvg: baseTemp + fRng.nextDouble(in: -3...5),
                humidity: fRng.nextInt(in: 35...90),
                windSpeed: fRng.nextDouble(in: 0...60),
                windDirection: randomWindDirection(rng: fRng),
                precipitation: fRng.nextDouble(in: 0...25),
                condition: randomCondition(rng: fRng),
                uvIndex: fRng.nextInt(in: 0...11),
                sunrise: "06:\(fRng.nextInt(in: 0...59)):00",
                sunset: "19:\(fRng.nextInt(in: 0...59)):00",
                moonPhase: MoonPhase.forDate(forecastDate)
            )
        }

        return Weather(
            cityName: city.capitalized,
            country: coord.country,
            temperature: temp,
            feelsLike: temp - rng.nextDouble(in: 0...4),
            tempMin: temp - rng.nextDouble(in: 3...8),
            tempMax: temp + rng.nextDouble(in: 2...8),
            humidity: humidity,
            windSpeed: rng.nextDouble(in: 0...80),
            windDirection: randomWindDirection(rng: rng),
            pressure: rng.nextDouble(in: 980...1030),
            visibility: rng.nextDouble(in: 2...20),
            uvIndex: rng.nextInt(in: 0...11),
            description: condition.rawValue.capitalized,
            condition: condition,
            sunrise: sunrise,
            sunset: sunset,
            timezone: coord.timezone,
            timestamp: now,
            forecast: forecast
        )
    }

    // MARK: - Helpers

    private func baseTemperature(for city: String, coord: CityCoordinate) -> Double {
        let month = Calendar.current.component(.month, from: Date())
        let seasonalOffset = sin(Double(month - 1) / 12.0 * 2 * .pi) * 10
        let latitudeBase = 25.0 - abs(coord.lat) * 0.5
        return latitudeBase + seasonalOffset
    }

    private func randomCondition(rng: SeededRandom) -> WeatherCondition {
        let all = WeatherCondition.allCases
        return all[rng.nextInt(in: 0..<all.count)]
    }

    private func randomWindDirection(rng: SeededRandom) -> String {
        let dirs = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        return dirs[rng.nextInt(in: 0..<dirs.count)]
    }

    private func findNearestCity(lat: Double, lon: Double) -> String? {
        return cities.min(by: { a, b in
            let dA = pow(a.value.lat - lat, 2) + pow(a.value.lon - lon, 2)
            let dB = pow(b.value.lat - lat, 2) + pow(b.value.lon - lon, 2)
            return dA < dB
        })?.key.capitalized
    }

    private static func loadBuiltInCities() -> [String: CityCoordinate] {
        return [
            "london": CityCoordinate(lat: 51.51, lon: -0.13, country: "GB", timezone: 0),
            "new york": CityCoordinate(lat: 40.71, lon: -74.01, country: "US", timezone: -5),
            "tokyo": CityCoordinate(lat: 35.68, lon: 139.69, country: "JP", timezone: 9),
            "paris": CityCoordinate(lat: 48.86, lon: 2.35, country: "FR", timezone: 1),
            "sydney": CityCoordinate(lat: -33.87, lon: 151.21, country: "AU", timezone: 10),
            "berlin": CityCoordinate(lat: 52.52, lon: 13.40, country: "DE", timezone: 1),
            "toronto": CityCoordinate(lat: 43.65, lon: -79.38, country: "CA", timezone: -5),
            "mumbai": CityCoordinate(lat: 19.08, lon: 72.88, country: "IN", timezone: 5),
            "cairo": CityCoordinate(lat: 30.06, lon: 31.25, country: "EG", timezone: 2),
            "são paulo": CityCoordinate(lat: -23.55, lon: -46.63, country: "BR", timezone: -3),
            "moscow": CityCoordinate(lat: 55.75, lon: 37.62, country: "RU", timezone: 3),
            "beijing": CityCoordinate(lat: 39.91, lon: 116.39, country: "CN", timezone: 8),
            "dubai": CityCoordinate(lat: 25.20, lon: 55.27, country: "AE", timezone: 4),
            "singapore": CityCoordinate(lat: 1.29, lon: 103.85, country: "SG", timezone: 8),
            "chicago": CityCoordinate(lat: 41.88, lon: -87.63, country: "US", timezone: -6),
        ]
    }
}

// MARK: - SeededRandom

final class SeededRandom {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed == 0 ? 1 : seed
    }

    private func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }

    func nextDouble(in range: ClosedRange<Double>) -> Double {
        let raw = Double(next()) / Double(UInt64.max)
        return range.lowerBound + raw * (range.upperBound - range.lowerBound)
    }

    func nextInt(in range: Range<Int>) -> Int {
        return range.lowerBound + Int(next() % UInt64(range.upperBound - range.lowerBound))
    }

    func nextInt(in range: ClosedRange<Int>) -> Int {
        return nextInt(in: range.lowerBound..<(range.upperBound + 1))
    }
}
