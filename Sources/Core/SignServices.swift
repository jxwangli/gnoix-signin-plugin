import Foundation
import UIKit
import UserNotifications

/// 唤起 App / 打开网页 / 本地通知 / 云端链接，集中在这里。
enum SignServices {

    /// 唤起目标 App 的签到页。用 UIApplication.open，不依赖 canOpenURL 白名单，
    /// 失败时由调用方降级到网页。必须在主线程、用户手势中调用。
    @MainActor
    static func openApp(_ p: SignPlatform) {
        guard !p.scheme.isEmpty, let url = URL(string: p.scheme) else {
            openWeb(p); return
        }
        UIApplication.shared.open(url, options: [:]) { success in
            if !success {
                // 唤起失败，主线程降级打开网页签到页
                DispatchQueue.main.async { openWeb(p) }
            }
        }
    }

    @MainActor
    static func openWeb(_ p: SignPlatform) {
        guard let url = URL(string: p.web), !p.web.isEmpty else { return }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }

    /// 申请通知权限
    static func requestNotifyAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    /// 安排每日本地通知（到点提醒未签清单）
    static func scheduleDailyReminder(time: String, enabled: Bool, remaining: Int) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard enabled, remaining > 0 else { return }

        let parts = time.split(separator: ":")
        guard parts.count == 2,
              let hour = Int(parts[0]), let minute = Int(parts[1]) else { return }

        let content = UNMutableNotificationContent()
        content.title = "该签到啦 ⏰"
        content.body = "还有 \(remaining) 个平台没签，点开清单清一下"
        content.sound = .default

        var date = DateComponents()
        date.hour = hour
        date.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        let req = UNNotificationRequest(identifier: "signin.daily", content: content, trigger: trigger)
        center.add(req, withCompletionHandler: nil)
    }

    /// 检查插件更新：读取 GitHub Releases latest，返回最新版本号。
    /// 与宿主 PluginUpdateService 用同一接口，便于在插件内自证更新通道是否通畅。
    static func checkUpdate(completion: @escaping (Result<String, Error>) -> Void) {
        let url = URL(string: "https://api.github.com/repos/jxwangli/gnoix-signin-plugin/releases/latest")!
        var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        req.setValue("GnoixPluginUpdater/1.0", forHTTPHeaderField: "User-Agent")
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        URLSession.shared.dataTask(with: req) { data, _, err in
            if let err = err { completion(.failure(err)); return }
            guard let data = data,
                  let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
                  let tag = obj["tag_name"] as? String else {
                completion(.failure(NSError(domain: "signin", code: -3,
                    userInfo: [NSLocalizedDescriptionKey: "解析更新信息失败"])))
                return
            }
            let ver = tag.replacingOccurrences(of: "^[vV]", with: "", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            completion(.success(ver))
        }.resume()
    }

    /// 拉取云端链接配置：[{"id":"jd","scheme":"...","web":"..."}]
    static func fetchCloudLinks(urlString: String, completion: @escaping (Result<[[String: String]], Error>) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(.failure(NSError(domain: "signin", code: -1, userInfo: [NSLocalizedDescriptionKey: "地址无效"])))
            return
        }
        URLSession.shared.dataTask(with: url) { data, _, err in
            if let err = err { completion(.failure(err)); return }
            guard let data = data,
                  let arr = try? JSONSerialization.jsonObject(with: data) as? [[String: String]] else {
                completion(.failure(NSError(domain: "signin", code: -2, userInfo: [NSLocalizedDescriptionKey: "格式错误"])))
                return
            }
            completion(.success(arr))
        }.resume()
    }
}
