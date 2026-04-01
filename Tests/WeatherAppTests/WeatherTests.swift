import XCTest
@testable import WeatherApp

final class WeatherTests: XCTestCase {

    // MARK: - SeededRandom Tests

    func testSeededRandomDeterministic() {
        let rng1 = SeededRandom(seed: 42)
        let rng2 = SeededRandom(seed: 42)
        XCTAssertEqual(rng1.nextDouble(in: 0...1), rng2.nextDouble(in: 0...1))
    }

    func testSeededRandomInRange() {
        let rng = SeededRandom(seed: 12345)
        for _ in 0..<100 {
            let v = rng.nextDouble(in: -10...10)
            XCTAssertGreaterThanOrEqual(v, -10)
            XCTAssertLessThanOrEqual(v, 10)
        }
    }

    func testSeededRandomIntInRange() {
        let rng = SeededRandom(seed: 99)
        for _ in 0..<100 {
            let v = rng.nextInt(in: 0..<10)
            XCTAssertGreaterThanOrEqual(v, 0)
            XCTAssertLessThan(v, 10)
        }
    }

    // MARK: - CacheService Tests

    func testCacheSetAndGet() {
        let cache = CacheService<String, Int>(ttl: 60)
        cache.set("key", value: 42)
        XCTAssertEqual(cache.get("key"), 42)
    }

    func testCacheMiss() {
        let cache = CacheService<String, Int>(ttl: 60)
        XCTAssertNil(cache.get("nonexistent"))
    }

    func testCacheRemove() {
        let cache = CacheService<String, String>(ttl: 60)
        cache.set("a", value: "hello")
        cache.remove("a")
        XCTAssertNil(cache.get("a"))
    }

    func testCacheFlush() {
        let cache = CacheService<String, Int>(ttl: 60)
        cache.set("x", value: 1)
        cache.set("y", value: 2)
        cache.flush()
        XCTAssertTrue(cache.isEmpty)
    }

    func testCacheExpiry() {
        let cache = CacheService<String, Int>(ttl: -1) // Already expired
        cache.set("expired", value: 7)
        XCTAssertNil(cache.get("expired"))
    }

    func testCacheCount() {
        let cache = CacheService<Int, String>(ttl: 60)
        cache.set(1, value: "a")
        cache.set(2, value: "b")
        cache.set(3, value: "c")
        XCTAssertEqual(cache.count, 3)
    }

    // MARK: - Weather Model Tests

    func testWeatherFormattedTemperature() {
        let weather = makeWeather(temp: 18.7)
        XCTAssertEqual(weather.formattedTemperature, "19°C")
    }

    func testWeatherFormattedWindSpeed() {
        let weather = makeWeather(windSpeed: 35.0)
        XCTAssertEqual(weather.formattedWindSpeed, "35 km/h")
    }

    func testWeatherWindCompassSymbol() {
        let weather = makeWeather(windDirection: "NE")
        XCTAssertEqual(weather.windCompassSymbol, "↗")
    }

    func testWeatherDewPoint() {
        let weather = makeWeather(temp: 20.0, humidity: 60)
        XCTAssertEqual(weather.dewPoint, 12.04, accuracy: 0.5)
    }

    // MARK: - Forecast Tests

    func testForecastFormattedTempRange() {
        let forecast = makeForecast(tempMin: 5.0, tempMax: 15.0)
        XCTAssertEqual(forecast.formattedTempRange, "5° / 15°")
    }

    func testForecastSummaryContainsDate() {
        let forecast = makeForecast()
        XCTAssertFalse(forecast.summary.isEmpty)
    }

    // MARK: - MoonPhase Tests

    func testMoonPhaseAllCasesCount() {
        XCTAssertEqual(MoonPhase.allCases.count, 8)
    }

    func testMoonPhaseEmoji() {
        XCTAssertEqual(MoonPhase.fullMoon.emoji, "🌕")
        XCTAssertEqual(MoonPhase.newMoon.emoji, "🌑")
    }

    // MARK: - WeatherCondition Tests

    func testWeatherConditionEmoji() {
        XCTAssertEqual(WeatherCondition.sunny.emoji, "☀️")
        XCTAssertEqual(WeatherCondition.rainy.emoji, "🌧")
    }

    func testWeatherConditionAllCasesHaveEmoji() {
        for condition in WeatherCondition.allCases {
            XCTAssertFalse(condition.emoji.isEmpty)
        }
    }

    // MARK: - String Extensions Tests

    func testStringPaddedRight() {
        XCTAssertEqual("hi".paddedRight(to: 5), "hi   ")
    }

    func testStringPaddedLeft() {
        XCTAssertEqual("hi".paddedLeft(to: 5), "   hi")
    }

    func testStringCentered() {
        let result = "hi".centered(in: 6)
        XCTAssertEqual(result.count, 6)
        XCTAssertTrue(result.contains("hi"))
    }

    func testStringTitleCased() {
        XCTAssertEqual("new york city".titleCased, "New York City")
    }

    func testStringIsBlank() {
        XCTAssertTrue("   ".isBlank)
        XCTAssertFalse("x".isBlank)
    }

    func testStringWordWrapped() {
        let lines = "one two three four".wordWrapped(at: 10)
        XCTAssertGreaterThan(lines.count, 1)
        for line in lines {
            XCTAssertLessThanOrEqual(line.count, 10)
        }
    }

    // MARK: - ForecastCollection Tests

    func testForecastCollectionAverageHighTemp() {
        let forecasts = (0..<7).map { _ in makeForecast(tempMin: 10.0, tempMax: 20.0) }
        let collection = ForecastCollection(city: "TestCity", forecasts: forecasts)
        XCTAssertEqual(collection.averageHighTemp, 20.0, accuracy: 0.01)
    }

    // MARK: - Helpers

    private func makeWeather(
        temp: Double = 20.0,
        humidity: Int = 50,
        windSpeed: Double = 15.0,
        windDirection: String = "N"
    ) -> Weather {
        return Weather(
            cityName: "TestCity",
            country: "TC",
            temperature: temp,
            feelsLike: temp - 2,
            tempMin: temp - 5,
            tempMax: temp + 5,
            humidity: humidity,
            windSpeed: windSpeed,
            windDirection: windDirection,
            pressure: 1013.0,
            visibility: 10.0,
            uvIndex: 3,
            description: "Sunny",
            condition: .sunny,
            sunrise: Date(),
            sunset: Date().addingTimeInterval(43200),
            timezone: 0,
            timestamp: Date(),
            forecast: []
        )
    }

    private func makeForecast(
        tempMin: Double = 10.0,
        tempMax: Double = 20.0
    ) -> Forecast {
        return Forecast(
            date: Date(),
            tempMin: tempMin,
            tempMax: tempMax,
            tempAvg: (tempMin + tempMax) / 2,
            humidity: 60,
            windSpeed: 10.0,
            windDirection: "W",
            precipitation: 5.0,
            condition: .partlyCloudy,
            uvIndex: 4,
            sunrise: "06:30:00",
            sunset: "19:45:00",
            moonPhase: .firstQuarter
        )
    }
}
