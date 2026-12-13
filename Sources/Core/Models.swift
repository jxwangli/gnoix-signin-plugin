import Foundation

/// 一个签到平台
struct SignPlatform: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var emoji: String
    var colorHex: String
    var scheme: String
    var web: String
    var desc: String
    var isCustom: Bool

    init(id: String, name: String, emoji: String, colorHex: String,
         scheme: String, web: String, desc: String, isCustom: Bool = false) {
        self.id = id; self.name = name; self.emoji = emoji; self.colorHex = colorHex
        self.scheme = scheme; self.web = web; self.desc = desc; self.isCustom = isCustom
    }
}

/// 持久化状态
struct SignState: Codable {
    var date: String = ""
    var signed: [String] = []
    var selected: [String] = []
    var platforms: [SignPlatform] = []
    var remindTime: String = "21:00"
    var remindEnabled: Bool = true
    var cloudURL: String = ""
}

/// 内置常用平台（scheme 走 App，web 走网页兜底）
enum BuiltinPlatforms {
    static let all: [SignPlatform] = [
        SignPlatform(id:"smzdm", name:"什么值得买", emoji:"🛒", colorHex:"FFE9E0",
                     scheme:"smzdm://", web:"https://www.smzdm.com/", desc:"签到领积分"),
        SignPlatform(id:"jd", name:"京东", emoji:"🐶", colorHex:"FFE6E6",
                     scheme:"openapp.jdmobile://virtual?params=%7B%22category%22%3A%22jump%22%2C%22modulename%22%3A%22JDReactCollectJDBeans%22%2C%22des%22%3A%22jdreactcommon%22%2C%22param%22%3A%7B%22page%22%3A%22collectJDBeansHomePage%22%7D%7D",
                     web:"https://bean.jd.com/", desc:"签到领京豆"),
        SignPlatform(id:"taobao", name:"淘宝", emoji:"🛍️", colorHex:"FFF0E0",
                     scheme:"taobao://", web:"https://www.taobao.com/", desc:"淘气值签到"),
        SignPlatform(id:"alipay", name:"支付宝", emoji:"💰", colorHex:"E4F2FF",
                     scheme:"alipay://platformapi/startapp?appId=20000056", web:"https://www.alipay.com/", desc:"会员签到"),
        SignPlatform(id:"pdd", name:"拼多多", emoji:"📦", colorHex:"FFEAEA",
                     scheme:"pinduoduo://", web:"https://mobile.yangkeduo.com/", desc:"每日签到"),
        SignPlatform(id:"xianyu", name:"闲鱼", emoji:"🐟", colorHex:"FFF4D6",
                     scheme:"fleamarket://", web:"https://www.goofish.com/", desc:"签到做任务"),
        SignPlatform(id:"meituan", name:"美团", emoji:"🍜", colorHex:"FFF3D6",
                     scheme:"imeituan://", web:"https://i.meituan.com/", desc:"签到领红包"),
        SignPlatform(id:"eleme", name:"饿了么", emoji:"🛵", colorHex:"E6F0FF",
                     scheme:"eleme://", web:"https://h5.ele.me/", desc:"会员签到"),
        SignPlatform(id:"douyin", name:"抖音", emoji:"🎵", colorHex:"EAEAEA",
                     scheme:"snssdk1128://", web:"https://www.douyin.com/", desc:"看视频签到"),
        SignPlatform(id:"weibo", name:"微博", emoji:"📱", colorHex:"FFE9EC",
                     scheme:"weibo://", web:"https://weibo.com/", desc:"签到打卡"),
        SignPlatform(id:"netease", name:"网易云音乐", emoji:"🎧", colorHex:"FFE6E6",
                     scheme:"orpheus://", web:"https://music.163.com/", desc:"签到打卡"),
        SignPlatform(id:"bilibili", name:"哔哩哔哩", emoji:"📺", colorHex:"E6F6FF",
                     scheme:"bilibili://", web:"https://m.bilibili.com/", desc:"每日签到")
    ]

    static let defaultSelected: [String] = ["smzdm", "jd", "taobao", "alipay", "pdd", "xianyu"]

    static func todayString() -> String {
        let d = Date()
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "zh_CN")
        return f.string(from: d)
    }
}
