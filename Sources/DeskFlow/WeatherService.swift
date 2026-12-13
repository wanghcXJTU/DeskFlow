import Foundation

/// 轻量免 API Key 实时天气获取器（支持自定义城市或自动定位）
final class WeatherService {
    func fetchCurrentWeather(customCity: String = "") async -> WeatherSnapshot? {
        let trimmedCity = customCity.trimmingCharacters(in: .whitespacesAndNewlines)
        let cityPath: String
        if trimmedCity.isEmpty {
            cityPath = ""
        } else {
            cityPath = trimmedCity.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? ""
        }
        guard let url = URL(string: "https://wttr.in/\(cityPath)?format=j1&lang=zh-cn") else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 8
        request.setValue("DeskFlow/2.2", forHTTPHeaderField: "User-Agent")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                return nil
            }
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let currentList = json["current_condition"] as? [[String: Any]],
                  let current = currentList.first else {
                return nil
            }

            let tempStr = current["temp_C"] as? String ?? "0"
            let tempC = Int(tempStr) ?? 0
            let codeStr = current["weatherCode"] as? String ?? "113"
            let code = Int(codeStr) ?? 113

            var condition = "晴"
            if let zhList = current["lang_zh-cn"] as? [[String: Any]],
               let val = zhList.first?["value"] as? String, !val.isEmpty {
                condition = val
            } else if let descList = current["weatherDesc"] as? [[String: Any]],
                      let val = descList.first?["value"] as? String, !val.isEmpty {
                condition = val
            }

            var city = "本地"
            if let areas = json["nearest_area"] as? [[String: Any]],
               let firstArea = areas.first,
               let areaNames = firstArea["areaName"] as? [[String: Any]],
               let name = areaNames.first?["value"] as? String, !name.isEmpty {
                city = name
            }

            let symbol = symbolForWeatherCode(code)
            return WeatherSnapshot(
                city: city,
                tempC: tempC,
                condition: condition,
                symbolName: symbol,
                updatedAt: Date()
            )
        } catch {
            return nil
        }
    }

    private func symbolForWeatherCode(_ code: Int) -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        let isNight = (hour < 6 || hour >= 19)

        switch code {
        case 113:
            return isNight ? "moon.stars.fill" : "sun.max.fill"
        case 116:
            return isNight ? "cloud.moon.fill" : "cloud.sun.fill"
        case 119, 122:
            return "cloud.fill"
        case 143, 248, 260:
            return "cloud.fog.fill"
        case 176, 263, 266, 293, 296, 299, 302, 305, 308, 353, 356, 359:
            return "cloud.rain.fill"
        case 179, 182, 185, 227, 230, 317, 320, 323, 326, 329, 332, 335, 338, 368, 371:
            return "snowflake"
        case 200, 386, 389, 392, 395:
            return "cloud.bolt.rain.fill"
        default:
            return isNight ? "cloud.moon.fill" : "cloud.sun.fill"
        }
    }
}
