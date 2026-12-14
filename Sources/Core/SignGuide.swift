import Foundation

/// 签到路径知识库。
/// 第三方插件无法代替用户在 App 内签到（这是 App 的安全边界），能做的极限是：
/// 1) 有公开签到页 deep link 的平台，点击一键直达签到页；
/// 2) 其余平台打开目标 App 后给出精确路径，让用户照着点。
/// 路径统一用 → 分隔，便于 UI 拆分展示。
enum SignGuide {
    /// 有直达签到页 deep link 的平台（点击即落到签到页，无需指路）。
    /// scheme 来自公开抓包库，均为官方活动页结构；若个别活动下线，openApp 会自动降级网页。
    // v1.1.31：44 个平台均有权威抓包签到清单依据，scheme 完整、路径为签到/任务页。
    static let directIDs: Set<String> = [
        "jd", "smzdm", "taobao", "pdd", "youku", "baidumap", "cainiao",
        "aliyundrive", "miyoushe", "ccb", "cmb", "icbc", "ximalaya", "ccblife",
        "alipay", "unionpay", "weibo", "kuaishou", "dewu", "gaode", "jdjr",
        "xianyu", "meituan", "baidupanet",
        "mgtv", "qqreader", "dotao", "douyin", "starrail", "aliyun", "xuexi", "ddxq",
        "xiaodigu", "changan",
        // v1.1.31 新增（权威抓包清单落地页为签到/任务页）
        "iqiyi", "vipshop", "tmall", "eleme", "fliggy",
        "ucbrowser", "didi", "toutiaolite", "zhuanzhuan", "youa",
        // v1.1.39 补齐遗漏（权威清单标注签到、落地页为签到/任务页、去一次性token）
        "tencentvideo", "xiaomi", "wangzheyingdi", "hepingyingdi", "meituanwaimai",
        "ali1688", "cmcc", "unicom", "gmcchh", "cmmcloud", "qq", "kfc", "jingxi", "sf"
    ]

    static func isDirect(_ p: SignPlatform) -> Bool { directIDs.contains(p.id) }

    /// 打开 App 后的精确签到路径
    static let map: [String: String] = [
        // 内置 55 项（路径以 App 常见版本为准）
        "smzdm": "我的 → 签到领积分 → 每日抽奖",
        "jd": "京豆签到页（已一键直达）",
        "taobao": "我的淘宝 → 淘金币 → 每日签到",
        "alipay": "我的 → 支付宝会员 → 签到领积分",
        "pdd": "个人中心 → 每日签到 → 领现金券",
        "xianyu": "我的 → 做任务领闲鱼币 → 签到",
        "eleme": "我的 → 会员 → 吃货豆签到",
        "douyin": "我的 → 任务中心 → 每日签到领金币",
        "weibo": "我 → 签到打卡",
        "netease": "我的 → 云贝中心 → 每日签到",
        "bilibili": "我的 → 每日签到 → 领经验",
        "kuaishou": "我的 → 去赚钱 → 每日签到",
        "xiaohongshu": "我 → 签到 → 领积分",
        "zhihu": "我的 → 盐选会员 → 签到领盐",
        "iqiyi": "我的 → VIP会员 → 每日签到",
        "youku": "我的 → 会员中心 → 每日签到",
        "tencentvideo": "我的 → VIP会员 → 每日签到",
        "mango": "我的 → 会员中心 → 每日签到",
        "neteasemusic": "我的 → 会员中心 → 每日签到",
        "gaode": "我的 → 积分中心 → 签到领福利",
        "didi": "我的 → 福利中心 → 签到领券",
        "ctrip": "我的 → 会员中心 → 签到领积分",
        "qunar": "我的 → 会员中心 → 签到领券",
        "fliggy": "我的 → 飞猪会员 → 签到领里程",
        "suning": "我的 → 会员 → 签到领券",
        "jdhealth": "我的 → 签到领健康豆",
        "12306": "我的 → 铁路会员 → 签到领积分",
        "unionpay": "我的 → 会员中心 → 签到领红包",
        "jdjr": "我的 → 签到领钢镚",
        "toutiao": "我的 → 福利中心 → 签到领金币",
        "douyinlite": "我的 → 去赚钱 → 签到领金币",
        "fanqie": "我的 → 福利 → 签到看书领金币",
        "dewu": "我的 → 会员中心 → 每日签到",
        "dianping": "我的 → 会员中心 → 签到领积分",
        "hellobike": "我的 → 奖励金 → 签到领骑行券",
        "baidu": "我的 → 签到领积分",
        "baidupanet": "我的 → 积分商城 → 签到",
        "quark": "我的 → 签到领积分/空间",
        "weread": "我 → 书架 → 签到领体验卡",
        "ximalaya": "我的 → 会员 → 签到领现金/会员",
        "ixigua": "我的 → 去赚钱 → 签到领金币",
        "kuaishoulite": "我的 → 去赚钱 → 签到领金币",
        "baidulite": "我的 → 签到领金币",
        "toutiaolite": "我的 → 签到领金币",
        "ucbrowser": "我的 → 签到领积分",
        "qqbrowser": "我的 → 积分中心 → 签到",
        "baidumap": "我的 → 积分中心 → 签到",
        "cainiao": "我的 → 积分 → 签到领快递券",
        "keep": "我的 → 会员 → 运动签到打卡",
        "aliyundrive": "我的 → 会员 → 签到领会员/空间",
        "kgqq": "我的 → 签到领鲜花",
        "youdaonote": "我的 → 签到领存储空间",
        // 历史/自定义 id：保留可读兜底
        "cmb": "我的 → 掌上生活签到领积分",
        "icbc": "我的 → 签到领积分",
        "boc": "我的 → 签到领积分",
        "abchina": "我的 → 签到领积分",
        "psbc": "我的 → 签到领积分",
        "cmcc": "我的 → 签到领流量/积分",
        "unicom": "我的 → 签到领流量/积分",
        "telecom": "我的 → 签到领流量/积分",
        "ccblife": "首页 → 签到领券",
        "ccb": "首页 → 签到 → 每日签到",
        "commbank": "我的 → 签到领积分",
        "ebank": "我的 → 任务中心 → 签到",
        "sgcc": "首页 → 网上国网签到攒积分",
        "nio": "社区 → 每日签到领积分",
        "duodian": "我的 → 签到领积分",
        "hema": "我的 → 签到领会员积分",
        "dingdong": "我的 → 签到领积分",
        "daojia": "我的 → 签到领鲜豆",
        "etao": "我的 → 签到领集分宝",
        "miguvideo": "我的 → 签到领积分",
        "airchina": "金币中心 → 每日签到领里程",
        "ceair": "签到有礼 → 领里程",
        "csair": "我 → 每日签到领里程",
        "zsh": "我的 → 签到领积分",
        "maidanba": "我的 → 签到领积分",
        "dongkakongjian": "我的 → 签到领积分",
        "yangguang": "我的 → 签到领积分",
        "pudaxixi": "我的 → 签到领积分",
        "faxianjingcai": "我的 → 签到领积分",
        "haoxingdong": "我的 → 签到领积分",
        "icbcelife": "首页 → 签到领积分",
        "qishui": "我的 → 听歌签到领金币",
        "huoshan": "我的 → 签到领金币",
        "hongguoduanju": "我的 → 看短剧签到领金币",
        "changdutingshu": "福利中心 → 签到领金币",
        "wukongbrowser": "我的 → 签到领金币",
        "ly": "我的 → 签到领积分",
        "moji": "我的 → 签到领积分",
        "pingan": "我的 → 签到领积分",
        "acfun": "我的 → 签到领香蕉",
        "xiaomiyoupin": "我的 → 每日红包签到",
        "miyoushe": "我的 → 社区签到领米游币",
        "damai": "我的 → 签到领积分",
        // v1.1.19 补充
        "tieba": "我的 → 每日签到领经验",
        "wps": "我的 → 签到领会员天数/积分",
        "cloud189": "我的 → 每日签到 + 抽奖领空间",
        "duokan": "我的 → 签到领书豆",
        "ireader": "我的 → 签到领书券/积分",
        "wzyd": "我的 → 每日签到领礼包",
        "mimotion": "我的 → 运动刷步/签到",
        "oneplus": "社区 → 每日签到领积分",
        "meizu": "社区 → 每日签到领积分",
        "heyTap": "我的 → 签到领积分/优惠券",
        "v2ex": "右上角 → 每日签到领铜币",
        "csdn": "我的 → 每日签到 + 抽奖",
        "pojie": "签到区 → 每日签到领吾爱币",
        "picacomic": "我的 → 每日签到领成长值",
        "jddread": "我的 → 签到领书券",
        "miwallet": "我的 → 签到领现金",
        // v1.1.31 新增
        "vipshop": "我的 → 会员中心 → 每日签到",
        "tmall": "我的 → 天猫积分 → 猫猫币签到",
        "zhuanzhuan": "我的 → 赚钱任务 → 每日签到",
        "youa": "我的 → 福利中心 → 签到领空间",
        // v1.1.39 补齐遗漏
        "xiaomi": "我的 → 米金星球 → 每日签到",
        "wangzheyingdi": "活动中心 → 每日签到",
        "hepingyingdi": "活动 → 每日签到",
        "meituanwaimai": "我的 → 神会员 → 签到领红包",
        "ali1688": "我的 → 元宝签到 → 每日签到",
        "gmcchh": "我的 → 签到领积分",
        "cmmcloud": "我的 → 云朵签到",
        "qq": "动态 → 日签卡打卡",
        "kfc": "我的 → 签到领红包券",
        "jingxi": "我的 → 签到得现金",
        "sf": "我的 → 签到有礼",
    ]

    static func guide(for p: SignPlatform) -> String {
        map[p.id] ?? p.desc
    }

    /// 把路径拆成步骤，便于 UI 逐步展示
    static func steps(for p: SignPlatform) -> [String] {
        guide(for: p)
            .components(separatedBy: " → ")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
}
