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
                     scheme:"smzdm://home/0000?json={%22url%22:%22https://h5.smzdm.com/user/lottery/checkin%22}", web:"https://www.smzdm.com/", desc:"签到领积分"),
        SignPlatform(id:"jd", name:"京东", emoji:"🐶", colorHex:"FFE6E6",
                     scheme:"openapp.jdmobile://virtual?params=%7B%22category%22%3A%22jump%22%2C%22modulename%22%3A%22JDReactCollectJDBeans%22%2C%22des%22%3A%22jdreactcommon%22%2C%22param%22%3A%7B%22page%22%3A%22collectJDBeansHomePage%22%7D%7D",
                     web:"https://bean.jd.com/", desc:"签到领京豆"),
        // v1.1.24 照小卡包淘宝签到页修复：h5Url 内嵌的 ? 必须编码为 %3F，
        // 否则与外层 tbopen 的 ? 冲突导致淘宝解析错乱、打不开签到页。
        SignPlatform(id:"taobao", name:"淘宝", emoji:"🛍️", colorHex:"FFF0E0",
                     scheme:"taobao://m.taobao.com/tbopen/index.html?h5Url=https%3A%2F%2Fpages.tmall.com%2Fwow%2Fz%2Ftmtjb%2Ftown%2Fhome%3FdisableNav%3DYES", web:"https://pages.tmall.com/wow/z/tmtjb/town/home?disableNav=YES", desc:"淘金币签到"),
        SignPlatform(id:"alipay", name:"支付宝", emoji:"💰", colorHex:"E4F2FF",
                     scheme:"alipays://platformapi/startapp?appId=68687805&url=https://render.alipay.com/p/yuyan/180020380000000023/point-sign-in.html", web:"https://www.alipay.com/", desc:"会员签到"),
        SignPlatform(id:"pdd", name:"拼多多", emoji:"📦", colorHex:"FFEAEA",
                     scheme:"pinduoduo://com.xunmeng.pinduoduo/https://mobile.yangkeduo.com/pythagoras_ctc_ca.html", web:"https://mobile.yangkeduo.com/", desc:"每日签到"),
        SignPlatform(id:"meituan", name:"美团", emoji:"🍜", colorHex:"FFF3D6",
                     scheme:"imeituan://www.meituan.com/web?notitlebar=1&url=https://cube.meituan.com/cube/block/7bb53f589b1f/21960/index.html", web:"https://i.meituan.com/", desc:"签到领红包"),
        SignPlatform(id:"eleme", name:"饿了么", emoji:"🛵", colorHex:"E6F0FF",
                     scheme:"eleme://web?action=ali.open.nav&module=h5&packageName=me.ele&fastmode=1&url=https://air.tb.ele.me/app/conch-page/svip-grade-home/home%3Fpha%3Dtrue", web:"https://h5.ele.me/", desc:"会员签到"),
        SignPlatform(id:"weibo", name:"微博", emoji:"📱", colorHex:"FFE9EC",
                     scheme:"sinaweibo://browser?back_me_refresh=1&url=https://m.weibo.cn/c/checkin%3Fhash%3Dsign", web:"https://weibo.com/", desc:"签到打卡"),
        SignPlatform(id:"kuaishou", name:"快手", emoji:"🎬", colorHex:"FFF1E6",
                     scheme:"kwai://webview?url=https://encourage.kuaishou.com/kwai/task?layoutType=4%26source=unionSignInCalendar", web:"https://www.kuaishou.com/", desc:"签到看直播"),
        SignPlatform(id:"iqiyi", name:"爱奇艺", emoji:"🎞️", colorHex:"E6F7E9",
                     scheme:"iqiyi://mobile/webview?url=https://vip.iqiyi.com/pcw_task.html", web:"https://www.iqiyi.com/", desc:"VIP签到"),
        SignPlatform(id:"youku", name:"优酷", emoji:"🎥", colorHex:"E9EFFA",
                     scheme:"youku://weex/?wh_weex=true&action=weex&url=https://market.m.taobao.com/app/ykvip-weex-page/yk-time-coin-rax/home", web:"https://www.youku.com/", desc:"每日签到"),
        SignPlatform(id:"tencentvideo", name:"腾讯视频", emoji:"📽️", colorHex:"FFF4E0",
                     scheme:"tenvideo2://?action=10&openurl=https://film.video.qq.com/x/grade/?ptag=Vgrade.share", web:"https://v.qq.com/", desc:"VIP签到"),
        SignPlatform(id:"gaode", name:"高德地图", emoji:"🗺️", colorHex:"E4F2FF",
                     scheme:"amapuri://webview/amaponline?url=https://dache.amap.com/common/amap%3FbizVersion%3D060205%23/welfare/welfare-center", web:"https://www.amap.com/", desc:"签到领积分"),
        SignPlatform(id:"fliggy", name:"飞猪", emoji:"✈️", colorHex:"FFF0E6",
                     scheme:"taobaotravel://smartbanner?params={%22naviType%22:0}", web:"https://www.fliggy.com/", desc:"会员签到"),
        SignPlatform(id:"vipshop", name:"唯品会", emoji:"🛍️", colorHex:"FFE8E8",
                     scheme:"vipshop://showWebview?url=https://mst.vip.com/MNQg6Al5iqqRNrjbEp3ylw.php%3Fwapid%3Dmst_100012184", web:"https://www.vip.com/", desc:"每日签到"),
        SignPlatform(id:"cmb", name:"招商银行", emoji:"🏦", colorHex:"FFE9E9",
                     scheme:"cmbmobilebank://cmbls/functionjump?action=gocorpno&corpno=281957", web:"https://www.cmbchina.com/", desc:"App内签到领积分"),
        SignPlatform(id:"icbc", name:"工商银行", emoji:"🏦", colorHex:"FFECEC",
                     scheme:"com.icbc.iphoneclient://startType=PORTALINJECT&menuId=taskCenter", web:"https://www.icbc.com.cn/", desc:"App内签到"),
        SignPlatform(id:"unionpay", name:"云闪付", emoji:"💳", colorHex:"FFE8E8",
                     scheme:"upwallet://applet?toLink=https://cloudvip.95516.com/?type=gainPoint&activeId=0", web:"https://www.unionpay.com/", desc:"签到领红包"),
        SignPlatform(id:"jdjr", name:"京东金融", emoji:"📈", colorHex:"FFECEC",
                     scheme:"jdmobile://share?jumpType=8&jumpUrl=https://mcr.jd.com/credit_home/pages/index.html%3FbtPageType%3DBT%26channelName%3D024", web:"https://jr.jd.com/", desc:"签到领钢镚"),
        SignPlatform(id:"ccblife", name:"建行生活", emoji:"🏦", colorHex:"EAF0FF",
                     scheme:"cloudapp://utils?t=1&target=url&ccbParam=https://res.yunbusiness.ccb.com/gbchannel/e_report/CCBLIFE/index.html#/signIn", web:"http://www.ccb.com/", desc:"签到领券"),
        // v1.1.22 来自小卡包官网、用户实测可直达的建行手机银行签到活动入口
        SignPlatform(id:"ccb", name:"建设银行", emoji:"🏦", colorHex:"EAF0FF",
                     scheme:"com.ccb.ccbDemo://CCBCallCenter?openflag=1&link_id=b7fbcbdcf9814297bdb479ebcd224419&funcid=01909001", web:"http://www.ccb.com/", desc:"每日签到领积分"),
        SignPlatform(id:"tmall", name:"天猫", emoji:"🐱", colorHex:"FFE9E9",
                     scheme:"tmall://page.tm/appLink?h5Url=https://pages.tmall.com/wow/go/mx-default/mx-business/7620699c5305458191b82af51826eaee", web:"https://www.tmall.com/", desc:"签到领积分"),
        SignPlatform(id:"dewu", name:"得物", emoji:"👟", colorHex:"ECECF5",
                     scheme:"dewuapp://m.poizon.com/router/web/BrowserPage?loadUrl=https://cdn-m.dewu.com/h5-growth/sign-in%3FnavControl%3D1%26toolbarControl%3D1%26env%3Dpro", web:"https://www.dewu.com/", desc:"每日签到"),
        SignPlatform(id:"baidupanet", name:"百度网盘", emoji:"☁️", colorHex:"E6EFFF",
                     scheme:"bdnetdisk://n/action.HUO_DONG?type=invitation&ext={%22activityId%22:879311679984}", web:"https://pan.baidu.com/", desc:"签到领积分换会员"),
        SignPlatform(id:"ximalaya", name:"喜马拉雅", emoji:"🎙️", colorHex:"FFF0E6",
                     scheme:"iting://open?msg_type=94&bundle=rn_credit_center&reuse=true&srcChannel=mine_page", web:"https://www.ximalaya.com/", desc:"签到领现金/会员"),
        SignPlatform(id:"ucbrowser", name:"UC浏览器", emoji:"🌐", colorHex:"E6F0FF",
                     scheme:"uclink://www.uc.cn/f11f7cb5d16fa0969d670c1eccc6053d?action=open_url&url=https://broccoli.uc.cn/apps/uc_welfare/routes/welfare_piggy", web:"https://www.ucweb.com/", desc:"签到领积分"),
        SignPlatform(id:"baidumap", name:"百度地图", emoji:"🗺️", colorHex:"E4F2FF",
                     scheme:"baidumap://map/cost_share?url=https://map.baidu.com/goldmall/index.html%3Ftask_from%3Dweibo", web:"https://map.baidu.com/", desc:"签到领积分"),
        SignPlatform(id:"cainiao", name:"菜鸟", emoji:"📮", colorHex:"E6F5EB",
                     scheme:"cainiao://startapp/web?url=https://page.cainiao.com/mcn/daily-redpacket-v2/index.html", web:"https://www.cainiao.com/", desc:"签到领积分"),
        SignPlatform(id:"aliyundrive", name:"阿里云盘", emoji:"☁️", colorHex:"E6F0FF",
                     scheme:"smartdrive://webview?source_type=scheme&url=https://pages.aliyundrive.com/mobile-page/web/dailycheck.html%3FdisableNav%3DYES", web:"https://www.aliyundrive.com/", desc:"签到领会员/空间"),
        SignPlatform(id:"miyoushe", name:"米游社", emoji:"🎮", colorHex:"E6F0FF",
                     scheme:"mihoyobbs://webview?link=https://webstatic.mihoyo.com/bbs/event/signin-ys/index.html%3Fbbs_auth_required%3Dtrue%26act_id%3De202009291139501", web:"https://www.miyoushe.com/", desc:"社区签到领米游币")
    ]

    static let defaultSelected: [String] = ["smzdm", "jd", "taobao", "alipay", "pdd", "meituan"]

    static func todayString() -> String {
        let d = Date()
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "zh_CN")
        return f.string(from: d)
    }
}

/// 平台分类（仅用于展示分组，不改变持久化数据）
/// 自定义平台统一归入「自定义」，内置平台按 id 映射，未映射的兜底到「其他」。
enum PlatformCategory: String, CaseIterable {
    case shopping = "购物电商"
    case fresh    = "生鲜超市"
    case life     = "生活服务"
    case finance  = "金融支付"
    case bank     = "银行信用卡"
    case video    = "视频音乐"
    case info     = "资讯阅读"
    case travel   = "出行旅游"
    case cloud    = "网盘工具"
    case utility  = "运营商/公共"
    case other    = "其他"
    case custom   = "自定义"

    /// 内置平台 id → 分类
    private static let idMap: [String: PlatformCategory] = [
        // 购物电商
        "smzdm":.shopping, "jd":.shopping, "taobao":.shopping, "pdd":.shopping,
        "xianyu":.shopping, "vipshop":.shopping, "suning":.shopping, "jdhealth":.shopping,
        "tmall":.shopping, "dewu":.shopping, "etao":.shopping, "daojia":.shopping,
        "jddread":.shopping,
        // 生鲜超市
        "duodian":.fresh, "hema":.fresh, "dingdong":.fresh,
        // 生活服务
        "meituan":.life, "eleme":.life, "dianping":.life,
        // 金融支付
        "alipay":.finance, "unionpay":.finance, "jdjr":.finance, "ebank":.finance,
        "miwallet":.finance, "ccblife":.finance,
        // 银行信用卡
        "cmb":.bank, "icbc":.bank, "ccb":.bank, "boc":.bank, "abchina":.bank,
        "psbc":.bank, "commbank":.bank, "zsh":.bank, "maidanba":.bank,
        "dongkakongjian":.bank, "yangguang":.bank, "pudaxixi":.bank,
        "faxianjingcai":.bank, "haoxingdong":.bank, "icbcelife":.bank,
        // 视频音乐
        "bilibili":.video, "douyin":.video, "douyinlite":.video, "kuaishou":.video,
        "iqiyi":.video, "youku":.video, "tencentvideo":.video, "mango":.video,
        "neteasemusic":.video, "netease":.video, "miguvideo":.video,
        // 资讯阅读
        "weibo":.info, "zhihu":.info, "xiaohongshu":.info, "toutiao":.info,
        "baidu":.info, "fanqie":.info, "weread":.info,
        // 出行旅游
        "gaode":.travel, "didi":.travel, "hellobike":.travel, "ctrip":.travel,
        "qunar":.travel, "fliggy":.travel, "12306":.travel, "airchina":.travel,
        "ceair":.travel, "csair":.travel, "nio":.travel,
        // 网盘工具
        "baidupanet":.cloud, "quark":.cloud,
        // 运营商/公共
        "cmcc":.utility, "unicom":.utility, "telecom":.utility, "sgcc":.utility,
        // —— v1.1.7 新增平台分类（仅新增 id，已映射的不重复）——
        "ximalaya":.video, "ixigua":.video, "qishui":.video, "huoshan":.video,
        "hongguoduanju":.video, "changdutingshu":.video,
        "kuaishoulite":.video, "baidulite":.info, "toutiaolite":.info,
        "wukongbrowser":.info, "ucbrowser":.info, "qqbrowser":.cloud,
        "ly":.travel, "baidumap":.travel, "cainiao":.life,
        "keep":.life, "moji":.utility, "pingan":.bank,
        // —— v1.1.11 GitHub 清单新增分类 ——
        "aliyundrive":.cloud, "youdaonote":.cloud,
        "kgqq":.video, "acfun":.video,
        "xiaomiyoupin":.shopping, "damai":.life,
        "miyoushe":.info,
        "tieba":.info,
        "wps":.utility,
        "cloud189":.cloud,
        "duokan":.info,
        "ireader":.info,
        "wzyd":.video,
        "mimotion":.life,
        "oneplus":.info,
        "meizu":.info,
        "heyTap":.shopping,
        "v2ex":.info,
        "csdn":.info,
        "pojie":.info,
        "picacomic":.video
    ]

    /// 分类展示图标（SF Symbols）
    var icon: String {
        switch self {
        case .shopping: return "cart.fill"
        case .fresh:    return "leaf.fill"
        case .life:     return "house.fill"
        case .finance:  return "yuan.sign.circle.fill"
        case .bank:     return "building.columns.fill"
        case .video:    return "play.rectangle.fill"
        case .info:     return "newspaper.fill"
        case .travel:   return "airplane"
        case .cloud:    return "cloud.fill"
        case .utility:  return "bolt.fill"
        case .other:    return "ellipsis.circle.fill"
        case .custom:   return "star.fill"
        }
    }

    static func of(_ p: SignPlatform) -> PlatformCategory {
        if p.isCustom { return .custom }
        return idMap[p.id] ?? .other
    }
}

/// 一个分类下的平台集合，供列表分组展示
struct PlatformGroup: Identifiable {
    let category: PlatformCategory
    let platforms: [SignPlatform]
    var id: String { category.rawValue }
}

/// 按分类顺序把平台分组，空分类自动跳过
func groupByCategory(_ platforms: [SignPlatform]) -> [PlatformGroup] {
    PlatformCategory.allCases.compactMap { cat in
        let items = platforms.filter { PlatformCategory.of($0) == cat }
        return items.isEmpty ? nil : PlatformGroup(category: cat, platforms: items)
    }
}
