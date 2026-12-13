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
        SignPlatform(id:"taobao", name:"淘宝", emoji:"🛍️", colorHex:"FFF0E0",
                     scheme:"taobao://m.taobao.com/tbopen/index.html?h5Url=https://pages.tmall.com/wow/z/tmtjb/town/home?disableNav=YES", web:"https://www.taobao.com/", desc:"淘气值签到"),
        SignPlatform(id:"alipay", name:"支付宝", emoji:"💰", colorHex:"E4F2FF",
                     scheme:"alipays://platformapi/startapp?appId=68687805&url=https://render.alipay.com/p/yuyan/180020380000000023/point-sign-in.html", web:"https://www.alipay.com/", desc:"会员签到"),
        SignPlatform(id:"pdd", name:"拼多多", emoji:"📦", colorHex:"FFEAEA",
                     scheme:"pinduoduo://com.xunmeng.pinduoduo/https://mobile.yangkeduo.com/pythagoras_ctc_ca.html", web:"https://mobile.yangkeduo.com/", desc:"每日签到"),
        SignPlatform(id:"xianyu", name:"闲鱼", emoji:"🐟", colorHex:"FFF4D6",
                     scheme:"fleamarket://", web:"https://www.goofish.com/", desc:"签到做任务"),
        SignPlatform(id:"meituan", name:"美团", emoji:"🍜", colorHex:"FFF3D6",
                     scheme:"imeituan://www.meituan.com/web?notitlebar=1&url=https://cube.meituan.com/cube/block/7bb53f589b1f/21960/index.html", web:"https://i.meituan.com/", desc:"签到领红包"),
        SignPlatform(id:"eleme", name:"饿了么", emoji:"🛵", colorHex:"E6F0FF",
                     scheme:"eleme://web?action=ali.open.nav&module=h5&packageName=me.ele&fastmode=1&url=https://air.tb.ele.me/app/conch-page/svip-grade-home/home%3Fpha%3Dtrue", web:"https://h5.ele.me/", desc:"会员签到"),
        SignPlatform(id:"douyin", name:"抖音", emoji:"🎵", colorHex:"EAEAEA",
                     scheme:"snssdk1128://", web:"https://www.douyin.com/", desc:"看视频签到"),
        SignPlatform(id:"weibo", name:"微博", emoji:"📱", colorHex:"FFE9EC",
                     scheme:"sinaweibo://browser?back_me_refresh=1&url=https://m.weibo.cn/c/checkin%3Fhash%3Dsign", web:"https://weibo.com/", desc:"签到打卡"),
        SignPlatform(id:"netease", name:"网易云音乐", emoji:"🎧", colorHex:"FFE6E6",
                     scheme:"orpheus://", web:"https://music.163.com/", desc:"签到打卡"),
        SignPlatform(id:"bilibili", name:"哔哩哔哩", emoji:"📺", colorHex:"E6F6FF",
                     scheme:"bilibili://", web:"https://m.bilibili.com/", desc:"每日签到"),
        // —— 视频 / 音乐 / 社区 ——
        SignPlatform(id:"kuaishou", name:"快手", emoji:"🎬", colorHex:"FFF1E6",
                     scheme:"kwai://webview?url=https://encourage.kuaishou.com/kwai/task?layoutType=4%26source=unionSignInCalendar", web:"https://www.kuaishou.com/", desc:"签到看直播"),
        SignPlatform(id:"xiaohongshu", name:"小红书", emoji:"📕", colorHex:"FFE8EC",
                     scheme:"xhsdiscover://", web:"https://www.xiaohongshu.com/", desc:"每日签到"),
        SignPlatform(id:"zhihu", name:"知乎", emoji:"💬", colorHex:"E6F0FF",
                     scheme:"zhihu://", web:"https://www.zhihu.com/", desc:"签到领盐"),
        SignPlatform(id:"iqiyi", name:"爱奇艺", emoji:"🎞️", colorHex:"E6F7E9",
                     scheme:"iqiyi://mobile/webview?url=https://vip.iqiyi.com/pcw_task.html", web:"https://www.iqiyi.com/", desc:"VIP签到"),
        SignPlatform(id:"youku", name:"优酷", emoji:"🎥", colorHex:"E9EFFA",
                     scheme:"youku://weex/?wh_weex=true&action=weex&url=https://market.m.taobao.com/app/ykvip-weex-page/yk-time-coin-rax/home", web:"https://www.youku.com/", desc:"每日签到"),
        SignPlatform(id:"tencentvideo", name:"腾讯视频", emoji:"📽️", colorHex:"FFF4E0",
                     scheme:"tenvideo2://?action=10&openurl=https://film.video.qq.com/x/grade/?ptag=Vgrade.share", web:"https://v.qq.com/", desc:"VIP签到"),
        SignPlatform(id:"mango", name:"芒果TV", emoji:"🥭", colorHex:"FFF0DC",
                     scheme:"imgotv://", web:"https://www.mgtv.com/", desc:"每日签到"),
        SignPlatform(id:"neteasemusic", name:"QQ音乐", emoji:"🎼", colorHex:"E8F0FF",
                     scheme:"qqmusic://", web:"https://y.qq.com/", desc:"每日签到"),
        // —— 出行 / 旅游 ——
        SignPlatform(id:"gaode", name:"高德地图", emoji:"🗺️", colorHex:"E4F2FF",
                     scheme:"amapuri://webview/amaponline?url=https://dache.amap.com/common/amap%3FbizVersion%3D060205%23/welfare/welfare-center", web:"https://www.amap.com/", desc:"签到领积分"),
        SignPlatform(id:"didi", name:"滴滴出行", emoji:"🚕", colorHex:"FFF4E0",
                     scheme:"diditaxi://", web:"https://www.didiglobal.com/", desc:"签到领券"),
        SignPlatform(id:"ctrip", name:"携程", emoji:"🧳", colorHex:"E6F3FF",
                     scheme:"ctrip://", web:"https://www.ctrip.com/", desc:"签到领积分"),
        SignPlatform(id:"qunar", name:"去哪儿", emoji:"🐴", colorHex:"E6F0FF",
                     scheme:"qunarphone://", web:"https://www.qunar.com/", desc:"签到领券"),
        SignPlatform(id:"fliggy", name:"飞猪", emoji:"✈️", colorHex:"FFF0E6",
                     scheme:"taobaotravel://smartbanner?params={%22naviType%22:0}", web:"https://www.fliggy.com/", desc:"会员签到"),
        // —— 购物 / 生活 ——
        SignPlatform(id:"vipshop", name:"唯品会", emoji:"🛍️", colorHex:"FFE8E8",
                     scheme:"vipshop://showWebview?url=https://mst.vip.com/MNQg6Al5iqqRNrjbEp3ylw.php%3Fwapid%3Dmst_100012184", web:"https://www.vip.com/", desc:"每日签到"),
        SignPlatform(id:"suning", name:"苏宁易购", emoji:"🏬", colorHex:"FFECEC",
                     scheme:"suning://", web:"https://www.suning.com/", desc:"签到领券"),
        SignPlatform(id:"jdhealth", name:"京东健康", emoji:"💊", colorHex:"E6F5F0",
                     scheme:"openapp.jdmobile://virtual", web:"https://health.jd.com/", desc:"签到领豆"),
        // —— 银行（scheme 留空，走官方网页签到，避免跳错页）——
        SignPlatform(id:"cmb", name:"招商银行", emoji:"🏦", colorHex:"FFE9E9",
                     scheme:"cmbmobilebank://cmbls/functionjump?action=gocorpno&corpno=281957", web:"https://www.cmbchina.com/", desc:"App内签到领积分"),
        SignPlatform(id:"icbc", name:"工商银行", emoji:"🏦", colorHex:"FFECEC",
                     scheme:"com.icbc.iphoneclient://startType=PORTALINJECT&menuId=taskCenter", web:"https://www.icbc.com.cn/", desc:"App内签到"),
        SignPlatform(id:"ccb", name:"建设银行", emoji:"🏦", colorHex:"EAF0FF",
                     scheme:"ccbmobilebank://", web:"http://www.ccb.com/", desc:"App内签到"),
        SignPlatform(id:"boc", name:"中国银行", emoji:"🏦", colorHex:"FFEDEA",
                     scheme:"BOCMBCIphone://", web:"https://www.boc.cn/", desc:"App内签到"),
        SignPlatform(id:"abchina", name:"农业银行", emoji:"🏦", colorHex:"EAF5EB",
                     scheme:"bankabc://", web:"https://www.abchina.com/", desc:"App内签到"),
        SignPlatform(id:"psbc", name:"邮储银行", emoji:"🏦", colorHex:"EDF0FF",
                     scheme:"psbcmbank://", web:"https://www.psbc.com/", desc:"App内签到"),
        // —— 运营商 ——
        SignPlatform(id:"cmcc", name:"中国移动", emoji:"📶", colorHex:"E6F2FF",
                     scheme:"leadeon://", web:"https://www.10086.cn/index/", desc:"App签到领流量"),
        SignPlatform(id:"unicom", name:"中国联通", emoji:"📶", colorHex:"FFF0E6",
                     scheme:"chinaunicom://", web:"https://www.10010.com/", desc:"App签到领流量"),
        SignPlatform(id:"telecom", name:"中国电信", emoji:"📶", colorHex:"EAF3FF",
                     scheme:"ctclient://startapp/ios/open?LinkType=48", web:"https://www.189.cn/", desc:"App签到领流量"),
        // —— 汽车 / 其他 ——
        SignPlatform(id:"nio", name:"蔚来", emoji:"🚗", colorHex:"E6EEF5",
                     scheme:"", web:"https://www.nio.cn/", desc:"App社区签到"),
        SignPlatform(id:"12306", name:"铁路12306", emoji:"🚄", colorHex:"E6F0FF",
                     scheme:"cn.12306://", web:"https://www.12306.cn/", desc:"会员签到"),
        // —— 支付 / 金融（补充）——
        SignPlatform(id:"unionpay", name:"云闪付", emoji:"💳", colorHex:"FFE8E8",
                     scheme:"upwallet://applet?toLink=https://cloudvip.95516.com/?type=gainPoint&activeId=0", web:"https://www.unionpay.com/", desc:"签到领红包"),
        SignPlatform(id:"jdjr", name:"京东金融", emoji:"📈", colorHex:"FFECEC",
                     scheme:"jdmobile://share?jumpType=8&jumpUrl=https://mcr.jd.com/credit_home/pages/index.html%3FbtPageType%3DBT%26channelName%3D024", web:"https://jr.jd.com/", desc:"签到领钢镚"),
        SignPlatform(id:"ccblife", name:"建行生活", emoji:"🏦", colorHex:"EAF0FF",
                     scheme:"cloudapp://utils?t=1&target=url&ccbParam=https://res.yunbusiness.ccb.com/gbchannel/e_report/CCBLIFE/index.html#/signIn", web:"http://www.ccb.com/", desc:"签到领券"),
        SignPlatform(id:"commbank", name:"交通银行", emoji:"🏦", colorHex:"FFF0E0",
                     scheme:"bocom://", web:"https://www.bankcomm.com/", desc:"签到领积分"),
        SignPlatform(id:"ebank", name:"翼支付", emoji:"💠", colorHex:"E6F0FF",
                     scheme:"", web:"https://www.bestpay.com.cn/", desc:"任务中心签到"),
        // —— 极速版 / 现金类（补充）——
        SignPlatform(id:"toutiao", name:"今日头条", emoji:"📰", colorHex:"FFECEC",
                     scheme:"snssdk141://", web:"https://www.toutiao.com/", desc:"签到领金币"),
        SignPlatform(id:"douyinlite", name:"抖音极速版", emoji:"🎵", colorHex:"EAEAEA",
                     scheme:"snssdk2329://", web:"https://www.douyin.com/", desc:"签到领金币"),
        SignPlatform(id:"fanqie", name:"番茄小说", emoji:"🍅", colorHex:"FFE6E0",
                     scheme:"snssdk1180://", web:"https://fanqienovel.com/", desc:"看书领金币"),
        // —— 购物 / 生活（补充）——
        SignPlatform(id:"tmall", name:"天猫", emoji:"🐱", colorHex:"FFE9E9",
                     scheme:"tmall://page.tm/appLink?h5Url=https://pages.tmall.com/wow/go/mx-default/mx-business/7620699c5305458191b82af51826eaee", web:"https://www.tmall.com/", desc:"签到领积分"),
        SignPlatform(id:"dewu", name:"得物", emoji:"👟", colorHex:"ECECF5",
                     scheme:"dewuapp://m.poizon.com/router/web/BrowserPage?loadUrl=https://cdn-m.dewu.com/h5-growth/sign-in%3FnavControl%3D1%26toolbarControl%3D1%26env%3Dpro", web:"https://www.dewu.com/", desc:"每日签到"),
        SignPlatform(id:"dianping", name:"大众点评", emoji:"⭐", colorHex:"FFF4DE",
                     scheme:"dianping://", web:"https://www.dianping.com/", desc:"签到领积分"),
        SignPlatform(id:"jddread", name:"京东读书", emoji:"📖", colorHex:"FFF0E6",
                     scheme:"", web:"https://read.jd.com/", desc:"签到领书"),
        SignPlatform(id:"miwallet", name:"小米钱包", emoji:"📱", colorHex:"FFF0E6",
                     scheme:"", web:"https://www.mi.com/", desc:"签到领现金"),
        // —— 出行 / 公共事业（补充）——
        SignPlatform(id:"hellobike", name:"哈啰出行", emoji:"🚲", colorHex:"E6F0FF",
                     scheme:"hellobike://", web:"https://hellobike.com/", desc:"签到领奖励金"),
        SignPlatform(id:"sgcc", name:"网上国网", emoji:"⚡", colorHex:"E4F2FF",
                     scheme:"com.wsgw.e.zsdl://", web:"https://www.95598.cn/", desc:"签到攒积分"),
        SignPlatform(id:"baidu", name:"百度", emoji:"🔍", colorHex:"E6EFFF",
                     scheme:"baidu://", web:"https://www.baidu.com/", desc:"签到领积分"),
        // —— 生鲜 / 超市 / 购物（补充）——
        SignPlatform(id:"duodian", name:"多点", emoji:"🥬", colorHex:"EAF5EB",
                     scheme:"duodian://", web:"http://www.duodian.com/", desc:"签到领积分"),
        SignPlatform(id:"hema", name:"盒马", emoji:"🦛", colorHex:"E6F0FF",
                     scheme:"hema://", web:"https://www.freshhema.com/", desc:"签到领积分"),
        SignPlatform(id:"dingdong", name:"叮咚买菜", emoji:"🥕", colorHex:"E8F5E9",
                     scheme:"dingdongmaicai://", web:"https://www.100.me/", desc:"签到领积分"),
        SignPlatform(id:"daojia", name:"京东到家", emoji:"🛒", colorHex:"FFECEC",
                     scheme:"", web:"https://daojia.jd.com/", desc:"签到领鲜豆"),
        SignPlatform(id:"etao", name:"一淘", emoji:"🪙", colorHex:"FFF0E0",
                     scheme:"etao://", web:"https://www.etao.com/", desc:"签到领集分宝"),
        // —— 网盘 / 阅读 / 工具（补充）——
        SignPlatform(id:"baidupanet", name:"百度网盘", emoji:"☁️", colorHex:"E6EFFF",
                     scheme:"bdnetdisk://n/action.HUO_DONG?type=invitation&ext={%22activityId%22:879311679984}", web:"https://pan.baidu.com/", desc:"签到领积分换会员"),
        SignPlatform(id:"quark", name:"夸克", emoji:"⚡", colorHex:"EAF0FF",
                     scheme:"quark://", web:"https://quark.sm.cn/", desc:"签到领积分/空间"),
        SignPlatform(id:"weread", name:"微信读书", emoji:"📚", colorHex:"E8F5E9",
                     scheme:"weread://", web:"https://weread.qq.com/", desc:"签到领书架"),
        SignPlatform(id:"miguvideo", name:"咪咕视频", emoji:"📺", colorHex:"FFF0E6",
                     scheme:"", web:"https://www.miguvideo.com/", desc:"签到领积分"),
        // —— 航司 / 里程（补充）——
        SignPlatform(id:"airchina", name:"中国国航", emoji:"✈️", colorHex:"E6EFFF",
                     scheme:"", web:"https://m.airchina.com.cn/activity/20240722133252/jbzxindex/jbzxindex.html", desc:"App金币中心签到"),
        SignPlatform(id:"ceair", name:"东方航空", emoji:"🛫", colorHex:"E6F2FF",
                     scheme:"", web:"https://www.ceair.com/", desc:"签到有礼领里程"),
        SignPlatform(id:"csair", name:"南方航空", emoji:"🛬", colorHex:"EAF2FF",
                     scheme:"", web:"https://www.csair.com/", desc:"签到领里程"),
        // —— 信用卡APP（补充，走APP内签到）——
        SignPlatform(id:"zsh", name:"掌上生活", emoji:"💳", colorHex:"FFE9E9",
                     scheme:"cmbmobilebank://", web:"https://www.cmbchina.com/", desc:"招行信用卡签到"),
        SignPlatform(id:"maidanba", name:"买单吧", emoji:"💳", colorHex:"FFF0E0",
                     scheme:"mdb://", web:"https://www.bankcomm.com/", desc:"交行信用卡签到"),
        SignPlatform(id:"dongkakongjian", name:"动卡空间", emoji:"💳", colorHex:"FFF0E6",
                     scheme:"citicbank://", web:"https://creditcard.ecitic.com/", desc:"中信信用卡签到"),
        SignPlatform(id:"yangguang", name:"阳光惠生活", emoji:"💳", colorHex:"FFF4DE",
                     scheme:"yghsh://", web:"https://www.cebbank.com/", desc:"光大信用卡签到"),
        SignPlatform(id:"pudaxixi", name:"浦大喜奔", emoji:"💳", colorHex:"EAF0FF",
                     scheme:"spdbccc://", web:"https://www.spdb.com.cn/", desc:"浦发信用卡签到"),
        SignPlatform(id:"faxianjingcai", name:"发现精彩", emoji:"💳", colorHex:"FFECEC",
                     scheme:"credit://", web:"https://www.cgbchina.com.cn/", desc:"广发信用卡签到"),
        SignPlatform(id:"haoxingdong", name:"好兴动", emoji:"💳", colorHex:"EAF5EB",
                     scheme:"cibmb://", web:"https://www.cib.com.cn/", desc:"兴业信用卡签到"),
        SignPlatform(id:"icbcelife", name:"工银e生活", emoji:"💳", colorHex:"FFECEC",
                     scheme:"", web:"https://www.icbc.com.cn/", desc:"工行信用卡签到"),
        // —— v1.1.7 全网补充（均已实测网页可达）——
        // 视频 / 音乐 / 短剧
        SignPlatform(id:"ximalaya", name:"喜马拉雅", emoji:"🎙️", colorHex:"FFF0E6",
                     scheme:"iting://open?msg_type=94&bundle=rn_credit_center&reuse=true&srcChannel=mine_page", web:"https://www.ximalaya.com/", desc:"签到领现金/会员"),
        SignPlatform(id:"ixigua", name:"西瓜视频", emoji:"🍉", colorHex:"EAF5EB",
                     scheme:"snssdk32://", web:"https://www.ixigua.com/", desc:"签到领金币(网页反爬,走App)"),
        SignPlatform(id:"qishui", name:"汽水音乐", emoji:"🥤", colorHex:"E8F5E9",
                     scheme:"awememusic://", web:"https://qishui.douyin.com/", desc:"听歌签到领金币"),
        SignPlatform(id:"huoshan", name:"抖音火山版", emoji:"🔥", colorHex:"FFECEC",
                     scheme:"snssdk1112://", web:"https://www.huoshanzhibo.com/", desc:"签到领金币"),
        SignPlatform(id:"hongguoduanju", name:"红果短剧", emoji:"🍎", colorHex:"FFE9E9",
                     scheme:"hongguo://", web:"https://hongguoduanju.com/", desc:"看短剧签到领金币"),
        SignPlatform(id:"changdutingshu", name:"番茄畅听", emoji:"🎧", colorHex:"FFF0E0",
                     scheme:"", web:"https://www.changdunovel.com/", desc:"听书签到领金币"),
        // 极速版（现金类）
        SignPlatform(id:"kuaishoulite", name:"快手极速版", emoji:"⚡", colorHex:"FFF1E6",
                     scheme:"kwaifast://", web:"https://nebula.kuaishou.com/", desc:"签到看视频领金币"),
        SignPlatform(id:"baidulite", name:"百度极速版", emoji:"🔎", colorHex:"E6EFFF",
                     scheme:"", web:"https://www.baidu.com/", desc:"签到领金币"),
        SignPlatform(id:"toutiaolite", name:"头条极速版", emoji:"📰", colorHex:"FFECEC",
                     scheme:"", web:"https://m.toutiao.com/", desc:"签到领金币"),
        // 浏览器 / 工具
        SignPlatform(id:"wukongbrowser", name:"悟空浏览器", emoji:"🐒", colorHex:"FFF4E0",
                     scheme:"", web:"https://www.wkbrowser.com/", desc:"签到领金币"),
        SignPlatform(id:"ucbrowser", name:"UC浏览器", emoji:"🌐", colorHex:"E6F0FF",
                     scheme:"uclink://www.uc.cn/f11f7cb5d16fa0969d670c1eccc6053d?action=open_url&url=https://broccoli.uc.cn/apps/uc_welfare/routes/welfare_piggy", web:"https://www.ucweb.com/", desc:"签到领积分"),
        SignPlatform(id:"qqbrowser", name:"QQ浏览器", emoji:"🌐", colorHex:"E6F2FF",
                     scheme:"mtt://", web:"https://browser.qq.com/", desc:"签到领积分"),
        // 出行 / 生活 / 地图
        SignPlatform(id:"ly", name:"同程旅行", emoji:"🧭", colorHex:"E6F3FF",
                     scheme:"", web:"https://www.ly.com/", desc:"签到领积分"),
        SignPlatform(id:"baidumap", name:"百度地图", emoji:"🗺️", colorHex:"E4F2FF",
                     scheme:"baidumap://map/cost_share?url=https://map.baidu.com/goldmall/index.html%3Ftask_from%3Dweibo", web:"https://map.baidu.com/", desc:"签到领积分"),
        SignPlatform(id:"cainiao", name:"菜鸟", emoji:"📮", colorHex:"E6F5EB",
                     scheme:"cainiao://startapp/web?url=https://page.cainiao.com/mcn/daily-redpacket-v2/index.html", web:"https://www.cainiao.com/", desc:"签到领积分"),
        SignPlatform(id:"keep", name:"Keep", emoji:"🏃", colorHex:"EAF0FF",
                     scheme:"keep://", web:"https://www.gotokeep.com/", desc:"运动签到打卡"),
        // 银行 / 生活补充
        SignPlatform(id:"pingan", name:"平安口袋银行", emoji:"🏦", colorHex:"FFECEC",
                     scheme:"paebqw://", web:"https://bank.pingan.com/", desc:"App签到领积分"),
        SignPlatform(id:"moji", name:"墨迹天气", emoji:"🌤️", colorHex:"E6F4FF",
                     scheme:"rm434209233MojiWeather://", web:"https://www.moji.com/", desc:"签到领积分"),
        // —— v1.1.11 GitHub 开源清单补充（官网均实测 200 可达）——
        SignPlatform(id:"aliyundrive", name:"阿里云盘", emoji:"☁️", colorHex:"E6F0FF",
                     scheme:"smartdrive://webview?source_type=scheme&url=https://pages.aliyundrive.com/mobile-page/web/dailycheck.html%3FdisableNav%3DYES", web:"https://www.aliyundrive.com/", desc:"签到领会员/空间"),
        SignPlatform(id:"kgqq", name:"全民K歌", emoji:"🎤", colorHex:"FFECEC",
                     scheme:"kge://", web:"https://kg.qq.com/", desc:"签到领鲜花"),
        SignPlatform(id:"youdaonote", name:"有道云笔记", emoji:"📝", colorHex:"FFF0E0",
                     scheme:"youdaonote://", web:"https://note.youdao.com/", desc:"签到领存储空间"),
        SignPlatform(id:"acfun", name:"AcFun", emoji:"🍊", colorHex:"FFF0E6",
                     scheme:"acfun://", web:"https://www.acfun.cn/", desc:"签到领香蕉"),
        SignPlatform(id:"xiaomiyoupin", name:"小米有品", emoji:"🛍️", colorHex:"FFF3E6",
                     scheme:"mijia://", web:"https://www.xiaomiyoupin.com/", desc:"签到领红包/积分"),
        SignPlatform(id:"miyoushe", name:"米游社", emoji:"🎮", colorHex:"E6F0FF",
                     scheme:"mihoyobbs://webview?link=https://webstatic.mihoyo.com/bbs/event/signin-ys/index.html%3Fbbs_auth_required%3Dtrue%26act_id%3De202009291139501", web:"https://www.miyoushe.com/", desc:"社区签到领米游币"),
        SignPlatform(id:"damai", name:"大麦", emoji:"🎫", colorHex:"FFECEC",
                     scheme:"damai://", web:"https://www.damai.cn/", desc:"签到领积分/优惠"),
        // —— v1.1.19 GitHub权威签到清单交叉核对补充 ——
        SignPlatform(id:"tieba", name:"百度贴吧", emoji:"🗣️", colorHex:"E6F0FF",
                     scheme:"com.baidu.tieba://", web:"https://tieba.baidu.com/", desc:"贴吧每日签到领经验"),
        SignPlatform(id:"wps", name:"WPS Office", emoji:"📄", colorHex:"E6F0FF",
                     scheme:"KingsoftOfficeApp://", web:"https://www.wps.cn/", desc:"签到领会员天数"),
        SignPlatform(id:"cloud189", name:"天翼云盘", emoji:"☁️", colorHex:"E6F4FF",
                     scheme:"", web:"https://cloud.189.cn/", desc:"签到领空间/抽奖"),
        SignPlatform(id:"duokan", name:"多看阅读", emoji:"📖", colorHex:"FFF0E0",
                     scheme:"", web:"https://www.duokan.com/", desc:"签到领书豆"),
        SignPlatform(id:"ireader", name:"掌阅iReader", emoji:"📚", colorHex:"FFF0E6",
                     scheme:"iReader://", web:"https://www.ireader.com/", desc:"签到领书券"),
        SignPlatform(id:"wzyd", name:"王者营地", emoji:"🎮", colorHex:"ECECFA",
                     scheme:"", web:"https://www.gametalk.com/", desc:"每日签到领礼包"),
        SignPlatform(id:"mimotion", name:"小米运动", emoji:"🏃", colorHex:"E6F0FF",
                     scheme:"", web:"https://www.mi.com/", desc:"运动刷步签到"),
        SignPlatform(id:"oneplus", name:"一加社区", emoji:"➕", colorHex:"EAF0FF",
                     scheme:"", web:"https://www.oneplusbbs.com/", desc:"论坛每日签到"),
        SignPlatform(id:"meizu", name:"魅族社区", emoji:"💬", colorHex:"E6F0FF",
                     scheme:"", web:"https://bbs.meizu.cn/", desc:"社区签到领积分"),
        SignPlatform(id:"heyTap", name:"欢太商城", emoji:"🛍️", colorHex:"FFF0E0",
                     scheme:"", web:"https://www.opposhop.cn/", desc:"签到领积分"),
        SignPlatform(id:"v2ex", name:"V2EX", emoji:"💬", colorHex:"ECECFA",
                     scheme:"", web:"https://www.v2ex.com/", desc:"签到领铜币"),
        SignPlatform(id:"csdn", name:"CSDN", emoji:"💻", colorHex:"FFECEC",
                     scheme:"", web:"https://www.csdn.net/", desc:"每日签到抽奖"),
        SignPlatform(id:"pojie", name:"吾爱破解", emoji:"🔓", colorHex:"FFF0E0",
                     scheme:"", web:"https://www.52pojie.cn/", desc:"签到领吾爱币"),
        SignPlatform(id:"picacomic", name:"哔咔漫画", emoji:"📖", colorHex:"FFE8EC",
                     scheme:"", web:"https://www.picacomic.com/", desc:"签到领成长值")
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
