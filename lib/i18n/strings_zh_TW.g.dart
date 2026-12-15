///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsZhTw = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.zhTw,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <zh-TW>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$newFeatures$zh_TW newFeatures = Translations$newFeatures$zh_TW.internal(_root);
	late final Translations$whatsNew$zh_TW whatsNew = Translations$whatsNew$zh_TW.internal(_root);
	late final Translations$campusMap$zh_TW campusMap = Translations$campusMap$zh_TW.internal(_root);
	late final Translations$preferences$zh_TW preferences = Translations$preferences$zh_TW.internal(_root);
	late final Translations$general$zh_TW general = Translations$general$zh_TW.internal(_root);
	late final Translations$errors$zh_TW errors = Translations$errors$zh_TW.internal(_root);
	late final Translations$intro$zh_TW intro = Translations$intro$zh_TW.internal(_root);
	late final Translations$login$zh_TW login = Translations$login$zh_TW.internal(_root);
	late final Translations$nav$zh_TW nav = Translations$nav$zh_TW.internal(_root);
	late final Translations$portal$zh_TW portal = Translations$portal$zh_TW.internal(_root);
	late final Translations$home$zh_TW home = Translations$home$zh_TW.internal(_root);
	late final Translations$studentUnion$zh_TW studentUnion = Translations$studentUnion$zh_TW.internal(_root);
	late final Translations$score$zh_TW score = Translations$score$zh_TW.internal(_root);
	late final Translations$calendar$zh_TW calendar = Translations$calendar$zh_TW.internal(_root);
	late final Translations$courseTable$zh_TW courseTable = Translations$courseTable$zh_TW.internal(_root);
	late final Translations$courseDetail$zh_TW courseDetail = Translations$courseDetail$zh_TW.internal(_root);
	late final Translations$iSchoolPlus$zh_TW iSchoolPlus = Translations$iSchoolPlus$zh_TW.internal(_root);
	late final Translations$profile$zh_TW profile = Translations$profile$zh_TW.internal(_root);
	late final Translations$scanner$zh_TW scanner = Translations$scanner$zh_TW.internal(_root);
	late final Translations$ntutWifi$zh_TW ntutWifi = Translations$ntutWifi$zh_TW.internal(_root);
	late final Translations$kioskLogin$zh_TW kioskLogin = Translations$kioskLogin$zh_TW.internal(_root);
	late final Translations$enrollmentStatus$zh_TW enrollmentStatus = Translations$enrollmentStatus$zh_TW.internal(_root);
	late final Translations$about$zh_TW about = Translations$about$zh_TW.internal(_root);
	late final Translations$forceUpdate$zh_TW forceUpdate = Translations$forceUpdate$zh_TW.internal(_root);
	late final Translations$regedit$zh_TW regedit = Translations$regedit$zh_TW.internal(_root);
	late final Translations$changePassword$zh_TW changePassword = Translations$changePassword$zh_TW.internal(_root);
}

// Path: newFeatures
class Translations$newFeatures$zh_TW {
	Translations$newFeatures$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$newFeatures$campusWifi$zh_TW campusWifi = Translations$newFeatures$campusWifi$zh_TW.internal(_root);
	late final Translations$newFeatures$androidWidget$zh_TW androidWidget = Translations$newFeatures$androidWidget$zh_TW.internal(_root);
	late final Translations$newFeatures$campusMap$zh_TW campusMap = Translations$newFeatures$campusMap$zh_TW.internal(_root);
	late final Translations$newFeatures$materialDownload$zh_TW materialDownload = Translations$newFeatures$materialDownload$zh_TW.internal(_root);
	late final Translations$newFeatures$ntutSu$zh_TW ntutSu = Translations$newFeatures$ntutSu$zh_TW.internal(_root);
}

// Path: whatsNew
class Translations$whatsNew$zh_TW {
	Translations$whatsNew$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '新功能'
	String get title => '新功能';

	/// zh-TW: 'TAT有新功能'
	String get announcement => 'TAT有新功能';

	/// zh-TW: '檢視'
	String get view => '檢視';

	/// zh-TW: '知道了'
	String get gotIt => '知道了';

	late final Translations$whatsNew$viewOnGitHub$zh_TW viewOnGitHub = Translations$whatsNew$viewOnGitHub$zh_TW.internal(_root);
}

// Path: campusMap
class Translations$campusMap$zh_TW {
	Translations$campusMap$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '校園地圖'
	String get title => '校園地圖';

	/// zh-TW: '選擇建築物'
	String get selectBuilding => '選擇建築物';

	/// zh-TW: '搜尋'
	String get search => '搜尋';

	/// zh-TW: '建築、房名或房號'
	String get searchHint => '建築、房名或房號';

	/// zh-TW: '找到$count個地點'
	String searchResults({required Object count}) => '找到${count}個地點';

	/// zh-TW: '可能符合的地點'
	String get searchSuggestions => '可能符合的地點';

	/// zh-TW: '建築物 · $code'
	String searchBuilding({required Object code}) => '建築物 · ${code}';

	/// zh-TW: '找不到符合的地點，請試試其他名稱或編號。'
	String get noResults => '找不到符合的地點，請試試其他名稱或編號。';

	/// zh-TW: '無法完成搜尋，請檢查網路後重試。'
	String get searchFailed => '無法完成搜尋，請檢查網路後重試。';

	/// zh-TW: '目前沒有此地點的位置資料。'
	String get locationUnavailable => '目前沒有此地點的位置資料。';

	/// zh-TW: '無法載入地圖資料，請檢查網路後重試。'
	String get loadFailed => '無法載入地圖資料，請檢查網路後重試。';

	/// zh-TW: '更新地圖資料'
	String get refresh => '更新地圖資料';

	/// zh-TW: '回正地圖'
	String get resetOrientation => '回正地圖';

	/// zh-TW: '分享地圖空間'
	String get shareSpace => '分享地圖空間';

	/// zh-TW: '空間詳細資料'
	String get roomDetails => '空間詳細資料';

	/// zh-TW: '複製ID'
	String get copyId => '複製ID';

	/// zh-TW: '複製完整資訊'
	String get copyDetails => '複製完整資訊';

	/// zh-TW: '複製Dart物件'
	String get copyDart => '複製Dart物件';

	/// zh-TW: '關閉'
	String get close => '關閉';

	late final Translations$campusMap$facility$zh_TW facility = Translations$campusMap$facility$zh_TW.internal(_root);
	Map<String, String> get campusNames => {
		'1': '西校區',
		'2': '東校區',
		'3': '南側校區',
		'4': '林森北路校區',
		'5': '建啤校區',
	};
	Map<String, String> get buildingNames => {
		'A1T': '第一教學大樓',
		'A2T': '第二教學大樓',
		'A3T': '第三教學大樓',
		'A4T': '第四教學大樓',
		'A5T': '生物科技館暨校友會館',
		'A6T': '第六教學大樓',
		'AC': '一大川堂',
		'AD': '行政大樓',
		'AM': '先鋒國際研發大樓',
		'B1D': '學生第一宿舍',
		'B2D': '學生第二宿舍',
		'BA': '量酒桶室',
		'BB': '綠樓',
		'BC': '紅樓',
		'BD': '空壓機室',
		'BE': '抽水機室',
		'BF': '儲酒室',
		'BG': '冷凍機及配電室',
		'BH': '釀造大樓',
		'BI': '用水處理室',
		'BJ': '警衛室',
		'BK': '鍋爐室',
		'BL': '糖化大樓',
		'BM': '配電室',
		'BN': '新發酵貯酒大樓',
		'BO': '會客室',
		'BP': '鍋爐室II',
		'BQ': '冷凍機室',
		'BR': '鍋爐室I',
		'BS': '貯酒大樓',
		'BT': '戶外發酵槽',
		'BU': '幫浦室',
		'CB': '綜合科館',
		'CE': '土木館',
		'CH': '化學館',
		'CK': '學生活動中心',
		'CM': '化工館',
		'DB': '設計館',
		'EL': '億光大樓',
		'GB': '共同科館',
		'GH': '光華館',
		'GR': '生態小屋',
		'HR': '宏裕科技大樓',
		'LB': '圖書館',
		'LY': '隆玉科技大樓',
		'ME': '分子館',
		'MR': '材資館',
		'RB': '紅樓',
		'SE': '忠孝東路警衛室',
		'SS': '新生南路警衛室',
		'SY': '國父百年紀念館',
	};
}

// Path: preferences
class Translations$preferences$zh_TW {
	Translations$preferences$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$preferences$startWithCourseTable$zh_TW startWithCourseTable = Translations$preferences$startWithCourseTable$zh_TW.internal(_root);

	/// zh-TW: '深色模式'
	String get darkMode => '深色模式';

	late final Translations$preferences$themeMode$zh_TW themeMode = Translations$preferences$themeMode$zh_TW.internal(_root);
	late final Translations$preferences$language$zh_TW language = Translations$preferences$language$zh_TW.internal(_root);

	/// zh-TW: '此設定由系統管理，目前無法變更。'
	String get managed => '此設定由系統管理，目前無法變更。';

	/// zh-TW: '無法載入偏好設定'
	String get loadFailed => '無法載入偏好設定';

	/// zh-TW: '無法儲存偏好設定，請稍後再試。'
	String get saveFailed => '無法儲存偏好設定，請稍後再試。';
}

// Path: general
class Translations$general$zh_TW {
	Translations$general$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: 'Project Tattoo'
	String get appTitle => 'Project Tattoo';

	/// zh-TW: '尚未實作'
	String get notImplemented => '尚未實作';

	/// zh-TW: '本資料僅供參考'
	String get dataDisclaimer => '本資料僅供參考';

	/// zh-TW: '學生'
	String get student => '學生';

	/// zh-TW: '未知'
	String get unknown => '未知';

	/// zh-TW: '未登入'
	String get notLoggedIn => '未登入';

	/// zh-TW: '複製'
	String get copy => '複製';

	/// zh-TW: '已複製'
	String get copied => '已複製';

	/// zh-TW: '已複製到剪貼簿'
	String get copiedToClipboard => '已複製到剪貼簿';

	/// zh-TW: '複製到剪貼簿失敗'
	String get copyToClipboardFailed => '複製到剪貼簿失敗';

	/// zh-TW: '返回'
	String get back => '返回';

	/// zh-TW: '確定'
	String get ok => '確定';

	/// zh-TW: '取消'
	String get cancel => '取消';

	/// zh-TW: '重試'
	String get retry => '重試';
}

// Path: errors
class Translations$errors$zh_TW {
	Translations$errors$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '發生錯誤'
	String get occurred => '發生錯誤';

	/// zh-TW: '發生未預期的錯誤'
	String get unexpected => '發生未預期的錯誤';

	/// zh-TW: '網路連線出現錯誤'
	String get networkError => '網路連線出現錯誤';

	/// zh-TW: '發生Flutter錯誤'
	String get flutterError => '發生Flutter錯誤';

	/// zh-TW: '發生非同步錯誤'
	String get asyncError => '發生非同步錯誤';

	/// zh-TW: '登入狀態已過期，請重新登入'
	String get sessionExpired => '登入狀態已過期，請重新登入';

	/// zh-TW: '登入憑證已失效，請重新登入'
	String get credentialsInvalid => '登入憑證已失效，請重新登入';

	/// zh-TW: '無法連線到伺服器，請檢查網路連線'
	String get connectionFailed => '無法連線到伺服器，請檢查網路連線';
}

// Path: intro
class Translations$intro$zh_TW {
	Translations$intro$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$intro$features$zh_TW features = Translations$intro$features$zh_TW.internal(_root);

	/// zh-TW: '由北科程式設計研究社開發\n所有資訊僅供參考，請以學校官方系統為準'
	String get developedBy => '由北科程式設計研究社開發\n所有資訊僅供參考，請以學校官方系統為準';

	/// zh-TW: '繼續'
	String get kContinue => '繼續';
}

// Path: login
class Translations$login$zh_TW {
	Translations$login$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '歡迎加入'
	String get welcomeLine1 => '歡迎加入';

	/// zh-TW: '北科生活'
	String get welcomeLine2 => '北科生活';

	/// zh-TW: '請使用${portalLink(北科校園入口網站)}的帳號密碼登入。'
	TextSpan instruction({required InlineSpanBuilder portalLink}) => TextSpan(children: [
		const TextSpan(text: '請使用'),
		portalLink('北科校園入口網站'),
		const TextSpan(text: '的帳號密碼登入。'),
	]);

	/// zh-TW: '學號'
	String get studentId => '學號';

	/// zh-TW: '密碼'
	String get password => '密碼';

	/// zh-TW: '登入'
	String get loginButton => '登入';

	/// zh-TW: '登入資訊將被安全地儲存在您的裝置中\n登入即表示您同意我們的${privacyPolicy(隱私條款)}'
	TextSpan privacyNotice({required InlineSpanBuilder privacyPolicy}) => TextSpan(children: [
		const TextSpan(text: '登入資訊將被安全地儲存在您的裝置中\n登入即表示您同意我們的'),
		privacyPolicy('隱私條款'),
	]);

	late final Translations$login$errors$zh_TW errors = Translations$login$errors$zh_TW.internal(_root);
}

// Path: nav
class Translations$nav$zh_TW {
	Translations$nav$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '首頁'
	String get home => '首頁';

	/// zh-TW: '課表'
	String get courseTable => '課表';

	/// zh-TW: '成績'
	String get scores => '成績';

	/// zh-TW: '傳送門'
	String get portal => '傳送門';

	/// zh-TW: '行事曆'
	String get calendar => '行事曆';

	/// zh-TW: '我'
	String get profile => '我';

	/// zh-TW: '投票登入'
	String get vote => '投票登入';
}

// Path: portal
class Translations$portal$zh_TW {
	Translations$portal$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '此功能仍在開發中，可能會有較大的改動。'
	String get sourceNotice => '此功能仍在開發中，可能會有較大的改動。';

	/// zh-TW: '開啟校園入口網站'
	String get openPortal => '開啟校園入口網站';

	/// zh-TW: '目前沒有可用的資訊系統'
	String get empty => '目前沒有可用的資訊系統';

	/// zh-TW: '我的最愛'
	String get favorites => '我的最愛';

	/// zh-TW: '加入最愛'
	String get addFavorite => '加入最愛';

	/// zh-TW: '取消最愛'
	String get removeFavorite => '取消最愛';
}

// Path: home
class Translations$home$zh_TW {
	Translations$home$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '課程載入失敗'
	String get courseScheduleLoadFailed => '課程載入失敗';

	/// zh-TW: '今日課程已結束'
	String get coursesEnded => '今日課程已結束';

	/// zh-TW: '今日沒有課程'
	String get noCoursesToday => '今日沒有課程';

	/// zh-TW: '查看上一個有課日'
	String get previousDay => '查看上一個有課日';

	/// zh-TW: '今日'
	String get today => '今日';

	/// zh-TW: '明日'
	String get tomorrow => '明日';

	/// zh-TW: '昨日'
	String get yesterday => '昨日';

	/// zh-TW: '週${day}'
	String weekday({required Object day}) => '週${day}';

	late final Translations$home$courseStatus$zh_TW courseStatus = Translations$home$courseStatus$zh_TW.internal(_root);

	/// zh-TW: '連接校園Wi-Fi'
	String get campusWifi => '連接校園Wi-Fi';

	late final Translations$home$about$zh_TW about = Translations$home$about$zh_TW.internal(_root);
}

// Path: studentUnion
class Translations$studentUnion$zh_TW {
	Translations$studentUnion$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '學生會專區'
	String get title => '學生會專區';

	/// zh-TW: '學生權益相關連結'
	String get description => '學生權益相關連結';

	/// zh-TW: '校園事務轉達單'
	String get campusAffairsFeedback => '校園事務轉達單';

	/// zh-TW: '學權部案件追蹤系統'
	String get studentRightsCaseTracker => '學權部案件追蹤系統';

	/// zh-TW: '學生議會會議文件'
	String get studentCouncilMeetingDocuments => '學生議會會議文件';

	/// zh-TW: '學校預計推出政策'
	String get upcomingSchoolPolicies => '學校預計推出政策';
}

// Path: score
class Translations$score$zh_TW {
	Translations$score$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '成績載入失敗'
	String get loadFailed => '成績載入失敗';

	/// zh-TW: '成績更新失敗'
	String get refreshFailed => '成績更新失敗';

	/// zh-TW: '目前沒有任何成績紀錄'
	String get noRecords => '目前沒有任何成績紀錄';

	/// zh-TW: '本學期尚無成績'
	String get noScoresThisSemester => '本學期尚無成績';

	/// zh-TW: '課號: ${number} 編碼: ${code}'
	String courseNumber({required Object number, required Object code}) => '課號: ${number}  編碼: ${code}';

	/// zh-TW: '無'
	String get none => '無';

	late final Translations$score$summary$zh_TW summary = Translations$score$summary$zh_TW.internal(_root);
	late final Translations$score$ranking$zh_TW ranking = Translations$score$ranking$zh_TW.internal(_root);
	late final Translations$score$status$zh_TW status = Translations$score$status$zh_TW.internal(_root);
}

// Path: calendar
class Translations$calendar$zh_TW {
	Translations$calendar$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '今天'
	String get today => '今天';
}

// Path: courseTable
class Translations$courseTable$zh_TW {
	Translations$courseTable$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '找不到課表'
	String get notFound => '找不到課表';

	/// zh-TW: '未安排時間的課程'
	String get unscheduled => '未安排時間的課程';

	late final Translations$courseTable$detail$zh_TW detail = Translations$courseTable$detail$zh_TW.internal(_root);
	late final Translations$courseTable$summary$zh_TW summary = Translations$courseTable$summary$zh_TW.internal(_root);
	late final Translations$courseTable$actions$zh_TW actions = Translations$courseTable$actions$zh_TW.internal(_root);
	Map<String, String> get dayOfWeek => {
		'sunday': '日',
		'monday': '一',
		'tuesday': '二',
		'wednesday': '三',
		'thursday': '四',
		'friday': '五',
		'saturday': '六',
	};
	Map<String, String> get dayOfWeekLong => {
		'sunday': '星期日',
		'monday': '星期一',
		'tuesday': '星期二',
		'wednesday': '星期三',
		'thursday': '星期四',
		'friday': '星期五',
		'saturday': '星期六',
	};
}

// Path: courseDetail
class Translations$courseDetail$zh_TW {
	Translations$courseDetail$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$courseDetail$infoCard$zh_TW infoCard = Translations$courseDetail$infoCard$zh_TW.internal(_root);
}

// Path: iSchoolPlus
class Translations$iSchoolPlus$zh_TW {
	Translations$iSchoolPlus$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$iSchoolPlus$network$zh_TW network = Translations$iSchoolPlus$network$zh_TW.internal(_root);
}

// Path: profile
class Translations$profile$zh_TW {
	Translations$profile$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '僅供參考，非正式文件'
	String get dataDisclaimer => '僅供參考，非正式文件';

	late final Translations$profile$passwordExpiry$zh_TW passwordExpiry = Translations$profile$passwordExpiry$zh_TW.internal(_root);
	late final Translations$profile$sections$zh_TW sections = Translations$profile$sections$zh_TW.internal(_root);
	late final Translations$profile$options$zh_TW options = Translations$profile$options$zh_TW.internal(_root);

	/// zh-TW: '登出失敗，請再試一次'
	String get logoutFailed => '登出失敗，請再試一次';

	late final Translations$profile$avatar$zh_TW avatar = Translations$profile$avatar$zh_TW.internal(_root);
	late final Translations$profile$dangerZone$zh_TW dangerZone = Translations$profile$dangerZone$zh_TW.internal(_root);
}

// Path: scanner
class Translations$scanner$zh_TW {
	Translations$scanner$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '掃碼登入'
	String get title => '掃碼登入';

	/// zh-TW: '請將二維碼放入框內'
	String get scanInstruction => '請將二維碼放入框內';

	/// zh-TW: '掃碼登入i學園'
	String get loginIStudy => '掃碼登入i學園';

	/// zh-TW: '登入成功'
	String get success => '登入成功';

	/// zh-TW: '登入失敗'
	String get failed => '登入失敗';

	/// zh-TW: '正在處理…'
	String get processing => '正在處理…';

	/// zh-TW: '正在登入…'
	String get loggingIn => '正在登入…';

	/// zh-TW: '需要相機權限才能掃描QR code'
	String get permissionDenied => '需要相機權限才能掃描QR code';

	/// zh-TW: '請至設定中開啟相機權限，然後再試一次。'
	String get permissionDeniedDescription => '請至設定中開啟相機權限，然後再試一次。';

	/// zh-TW: '無法開啟相機，請檢查硬體或稍後再試。'
	String get cameraError => '無法開啟相機，請檢查硬體或稍後再試。';

	Map<String, String> get errors => {
		'201': '手機未登入',
		'202': '操作錯誤，請先至「首頁」，再點擊「校外人士登入」',
		'203': '已經是登入成功狀態',
		'204': 'QR code已失效，請重新整理頁面',
		'205': '已登入，要切換使用者必須先登出網頁',
		'206': 'QR code已過期，請在電腦上重新整理頁面',
		'unknown': '登入失敗，請確認 QR code 是否正確或從電腦頁面刷新',
	};

	/// zh-TW: '在電腦開啟i.ntut.club並點選QR code登入'
	String get howTo => '在電腦開啟i.ntut.club並點選QR code登入';

	late final Translations$scanner$guide$zh_TW guide = Translations$scanner$guide$zh_TW.internal(_root);

	/// zh-TW: '無效的網址'
	String get invalidUrl => '無效的網址';
}

// Path: ntutWifi
class Translations$ntutWifi$zh_TW {
	Translations$ntutWifi$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '目前僅能手動設定NTUT-802.1X。'
	String get manualOnlyPermission => '目前僅能手動設定NTUT-802.1X。';

	/// zh-TW: '目前可使用相容模式設定Wi-Fi。允許TAT控制Wi-Fi後，可使用網路建議模式。'
	String get compatAvailablePermission => '目前可使用相容模式設定Wi-Fi。允許TAT控制Wi-Fi後，可使用網路建議模式。';

	/// zh-TW: '上次使用相容模式設定Wi-Fi。允許TAT控制Wi-Fi後，可使用網路建議模式。'
	String get compatSavedPermission => '上次使用相容模式設定Wi-Fi。允許TAT控制Wi-Fi後，可使用網路建議模式。';

	/// zh-TW: '無法透過TAT更新Wi-Fi設定，請至系統Wi-Fi設定手動更新。'
	String get manualUpdateRequired => '無法透過TAT更新Wi-Fi設定，請至系統Wi-Fi設定手動更新。';

	/// zh-TW: '更改入口密碼後，請盡速更新所有裝置的Wi-Fi密碼，避免帳號鎖定。'
	String get accountLockoutWarning => '更改入口密碼後，請盡速更新所有裝置的Wi-Fi密碼，避免帳號鎖定。';

	/// zh-TW: '無法開啟權限設定'
	String get openPermissionSettingsFailed => '無法開啟權限設定';

	/// zh-TW: '若要使用自動設定，請允許TAT控制Wi-Fi，或依下方教學手動設定。'
	String get permissionRequired => '若要使用自動設定，請允許TAT控制Wi-Fi，或依下方教學手動設定。';

	/// zh-TW: '連接到校園WiFi'
	String get connectTitle => '連接到校園WiFi';

	/// zh-TW: '以下提供手動連線設定教學，也可以按底下的按鈕自動設定NTUT-802.1X。'
	String get description => '以下提供手動連線設定教學，也可以按底下的按鈕自動設定NTUT-802.1X。';

	/// zh-TW: '啟用自動連線'
	String get addConfiguration => '啟用自動連線';

	/// zh-TW: '移除自動連線設定'
	String get removeConfiguration => '移除自動連線設定';

	late final Translations$ntutWifi$autoSetup$zh_TW autoSetup = Translations$ntutWifi$autoSetup$zh_TW.internal(_root);
	late final Translations$ntutWifi$setupFeedback$zh_TW setupFeedback = Translations$ntutWifi$setupFeedback$zh_TW.internal(_root);
	late final Translations$ntutWifi$manualGuide$zh_TW manualGuide = Translations$ntutWifi$manualGuide$zh_TW.internal(_root);

	/// zh-TW: 'NTUT-802.1X'
	String get title => 'NTUT-802.1X';

	/// zh-TW: '使用既有校園入口帳密自動加入NTUT-802.1X校園Wi‑Fi'
	String get entryDescription => '使用既有校園入口帳密自動加入NTUT-802.1X校園Wi‑Fi';

	/// zh-TW: '使用已儲存的入口帳密加入NTUT-802.1X。'
	String get intro => '使用已儲存的入口帳密加入NTUT-802.1X。';

	/// zh-TW: '帳號直接使用學號或員編，不要加上@ntut.edu.tw。'
	String get accountHint => '帳號直接使用學號或員編，不要加上@ntut.edu.tw。';

	/// zh-TW: 'Android API ${sdkInt}'
	String androidVersion({required Object sdkInt}) => 'Android API ${sdkInt}';

	/// zh-TW: '此裝置僅支援手動設定，請依下方教學連接校園Wi-Fi。'
	String get unsupportedPlatform => '此裝置僅支援手動設定，請依下方教學連接校園Wi-Fi。';

	/// zh-TW: '請先登入以使用入口帳密。'
	String get notLoggedIn => '請先登入以使用入口帳密。';

	/// zh-TW: '請重新登入以儲存入口密碼。'
	String get credentialsMissing => '請重新登入以儲存入口密碼。';

	/// zh-TW: 'Android 10及11的設定欄位名稱可能不同。'
	String get olderAndroidWarning => 'Android 10及11的設定欄位名稱可能不同。';

	/// zh-TW: '複製失敗'
	String get copyFailed => '複製失敗';

	/// zh-TW: '無法開啟Wi-Fi設定'
	String get openSettingsFailed => '無法開啟Wi-Fi設定';

	/// zh-TW: '無法開啟Wi-Fi快捷面板'
	String get openPanelFailed => '無法開啟Wi-Fi快捷面板';

	/// zh-TW: '使用系統憑證、網域ntut.edu.tw及PEAP/GTC。'
	String get systemCertificatesHint => '使用系統憑證、網域ntut.edu.tw及PEAP/GTC。';

	/// zh-TW: '請依下方資訊手動設定。'
	String get automaticProvisionUnavailable => '請依下方資訊手動設定。';

	/// zh-TW: '上次使用相容模式設定Wi-Fi。'
	String get compatModeSavedHint => '上次使用相容模式設定Wi-Fi。';

	/// zh-TW: '入口帳密已變更，請再次設定Wi-Fi以更新帳密。'
	String get compatUpdateRequired => '入口帳密已變更，請再次設定Wi-Fi以更新帳密。';

	/// zh-TW: '自動設定未完成，請再試一次或依下方教學手動設定。'
	String get suggestionFallbackRequired => '自動設定未完成，請再試一次或依下方教學手動設定。';

	/// zh-TW: '此Android版本僅支援手動設定，請依下方教學連接校園Wi-Fi。'
	String get legacyManualOnly => '此Android版本僅支援手動設定，請依下方教學連接校園Wi-Fi。';

	late final Translations$ntutWifi$removal$zh_TW removal = Translations$ntutWifi$removal$zh_TW.internal(_root);
	late final Translations$ntutWifi$ios$zh_TW ios = Translations$ntutWifi$ios$zh_TW.internal(_root);
	late final Translations$ntutWifi$sections$zh_TW sections = Translations$ntutWifi$sections$zh_TW.internal(_root);
	late final Translations$ntutWifi$actions$zh_TW actions = Translations$ntutWifi$actions$zh_TW.internal(_root);
	late final Translations$ntutWifi$fields$zh_TW fields = Translations$ntutWifi$fields$zh_TW.internal(_root);
	late final Translations$ntutWifi$fieldValues$zh_TW fieldValues = Translations$ntutWifi$fieldValues$zh_TW.internal(_root);
	late final Translations$ntutWifi$fallbackSteps$zh_TW fallbackSteps = Translations$ntutWifi$fallbackSteps$zh_TW.internal(_root);
	late final Translations$ntutWifi$provisioning$zh_TW provisioning = Translations$ntutWifi$provisioning$zh_TW.internal(_root);
	late final Translations$ntutWifi$compatPrompt$zh_TW compatPrompt = Translations$ntutWifi$compatPrompt$zh_TW.internal(_root);
}

// Path: kioskLogin
class Translations$kioskLogin$zh_TW {
	Translations$kioskLogin$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '登入QR code'
	String get qrCode => '登入QR code';

	/// zh-TW: '重新產生'
	String get refresh => '重新產生';

	/// zh-TW: '請使用投票活動會場的iPad掃描此QR Code。\n為確保您的隱私，請勿將此QR Code分享給他人。'
	String get notice => '請使用投票活動會場的iPad掃描此QR Code。\n為確保您的隱私，請勿將此QR Code分享給他人。';

	/// zh-TW: '無法產生登入QR code，請稍後再試'
	String get loadFailed => '無法產生登入QR code，請稍後再試';

	/// zh-TW: '登入網址格式不正確，無法產生登入QR code'
	String get invalidSsoUrl => '登入網址格式不正確，無法產生登入QR code';
}

// Path: enrollmentStatus
class Translations$enrollmentStatus$zh_TW {
	Translations$enrollmentStatus$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '在學'
	String get learning => '在學';

	/// zh-TW: '休學'
	String get leaveOfAbsence => '休學';

	/// zh-TW: '退學'
	String get droppedOut => '退學';

	/// zh-TW: '畢業'
	String get graduated => '畢業';
}

// Path: about
class Translations$about$zh_TW {
	Translations$about$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: 'Project Tattoo (TAT)是國立臺北科技大學(NTUT)的非官方校園生活小幫手。我們致力於透過現代化且使用者友善的介面，提供更便利的校園生活體驗。'
	String get description => 'Project Tattoo (TAT)是國立臺北科技大學(NTUT)的非官方校園生活小幫手。我們致力於透過現代化且使用者友善的介面，提供更便利的校園生活體驗。';

	/// zh-TW: '開發團隊'
	String get developers => '開發團隊';

	/// zh-TW: '幫助我們翻譯TAT!'
	String get helpTranslate => '幫助我們翻譯TAT!';

	/// zh-TW: '查看原始碼與貢獻'
	String get viewSource => '查看原始碼與貢獻';

	/// zh-TW: '相關連結'
	String get relatedLinks => '相關連結';

	/// zh-TW: '隱私權政策'
	String get privacyPolicy => '隱私權政策';

	/// zh-TW: 'https://github.com/NTUT-NPC/tattoo/blob/main/PRIVACY.zh-TW.md'
	String get privacyPolicyUrl => 'https://github.com/NTUT-NPC/tattoo/blob/main/PRIVACY.zh-TW.md';

	/// zh-TW: '查看隱私權政策'
	String get viewPrivacyPolicy => '查看隱私權政策';

	/// zh-TW: '開放原始碼授權'
	String get openSourceLicenses => '開放原始碼授權';

	/// zh-TW: 'TAT的實作歸功於開放原始碼社群'
	String get viewOpenSourceLicenses => 'TAT的實作歸功於開放原始碼社群';

	/// zh-TW: '© 2025北科程式設計研究社\n以GNU GPL v3.0授權條款釋出'
	String get copyright => '© 2025北科程式設計研究社\n以GNU GPL v3.0授權條款釋出';
}

// Path: forceUpdate
class Translations$forceUpdate$zh_TW {
	Translations$forceUpdate$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '有新版本可用'
	String get title => '有新版本可用';

	/// zh-TW: '請更新至最新版本以繼續使用TAT。'
	String get message => '請更新至最新版本以繼續使用TAT。';

	/// zh-TW: '版本 ${version}'
	String requiredVersion({required Object version}) => '版本 ${version}';

	/// zh-TW: '立即更新'
	String get updateButton => '立即更新';

	/// zh-TW: '稍後'
	String get later => '稍後';

	/// zh-TW: '查看'
	String get view => '查看';

	/// zh-TW: '此為強制更新。'
	String get isForced => '此為強制更新。';
}

// Path: regedit
class Translations$regedit$zh_TW {
	Translations$regedit$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '登錄編輯程式'
	String get title => '登錄編輯程式';

	/// zh-TW: '從遠端獲取'
	String get fetch => '從遠端獲取';

	/// zh-TW: '沒有登錄項目'
	String get noRegistry => '沒有登錄項目';

	/// zh-TW: '登錄檔已更新'
	String get refreshed => '登錄檔已更新';

	/// zh-TW: '重設為預設值'
	String get reset => '重設為預設值';

	late final Translations$regedit$status$zh_TW status = Translations$regedit$status$zh_TW.internal(_root);

	/// zh-TW: '輸入格式錯誤'
	String get invalidInput => '輸入格式錯誤';
}

// Path: changePassword
class Translations$changePassword$zh_TW {
	Translations$changePassword$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '變更密碼'
	String get title => '變更密碼';

	/// zh-TW: '您的密碼已過期，請立即變更'
	String get expiredNotice => '您的密碼已過期，請立即變更';

	/// zh-TW: '目前密碼'
	String get currentPassword => '目前密碼';

	/// zh-TW: '新密碼'
	String get newPassword => '新密碼';

	/// zh-TW: '確認新密碼'
	String get confirmPassword => '確認新密碼';

	/// zh-TW: '變更密碼'
	String get submit => '變更密碼';

	/// zh-TW: '密碼變更成功'
	String get success => '密碼變更成功';

	/// zh-TW: '密碼已變更，請使用新密碼登入'
	String get signInWithNewPassword => '密碼已變更，請使用新密碼登入';

	/// zh-TW: '密碼需要介於8到14個字元之間，包含「大小寫英文字母」、「數字」及「符號」，且不得包含帳號ID或與前三組密碼相同。'
	String get passwordRequirement => '密碼需要介於8到14個字元之間，包含「大小寫英文字母」、「數字」及「符號」，且不得包含帳號ID或與前三組密碼相同。';

	/// zh-TW: '更改密碼後，請盡速在其他裝置重新登入TAT，並更改Wi-Fi、Email客戶端等密碼，避免因頻繁自動重試導致帳號被鎖定。'
	String get afterChangeNotice => '更改密碼後，請盡速在其他裝置重新登入TAT，並更改Wi-Fi、Email客戶端等密碼，避免因頻繁自動重試導致帳號被鎖定。';

	late final Translations$changePassword$errors$zh_TW errors = Translations$changePassword$errors$zh_TW.internal(_root);
}

// Path: newFeatures.campusWifi
class Translations$newFeatures$campusWifi$zh_TW {
	Translations$newFeatures$campusWifi$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '自動連接校園Wi-Fi'
	String get title => '自動連接校園Wi-Fi';

	/// zh-TW: '現在可使用入口帳密自動加入NTUT-802.1X校園Wi-Fi，不必再手動設定。'
	String get iosDescription => '現在可使用入口帳密自動加入NTUT-802.1X校園Wi-Fi，不必再手動設定。';

	/// zh-TW: '修正連接NTUT-802.1X校園Wi-Fi時發生的問題，現在可以順利連線。'
	String get androidDescription => '修正連接NTUT-802.1X校園Wi-Fi時發生的問題，現在可以順利連線。';
}

// Path: newFeatures.androidWidget
class Translations$newFeatures$androidWidget$zh_TW {
	Translations$newFeatures$androidWidget$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '桌面小工具'
	String get title => '桌面小工具';

	/// zh-TW: '可將最新課表新增到桌面上，方便隨時查看。'
	String get description => '可將最新課表新增到桌面上，方便隨時查看。';
}

// Path: newFeatures.campusMap
class Translations$newFeatures$campusMap$zh_TW {
	Translations$newFeatures$campusMap$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '校園地圖'
	String get title => '校園地圖';

	/// zh-TW: '可查看校園建築物地圖與各樓層平面圖，並可搜尋教室位置或教師名字。'
	String get description => '可查看校園建築物地圖與各樓層平面圖，並可搜尋教室位置或教師名字。';
}

// Path: newFeatures.materialDownload
class Translations$newFeatures$materialDownload$zh_TW {
	Translations$newFeatures$materialDownload$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '課程教材下載'
	String get title => '課程教材下載';

	/// zh-TW: '在課程詳細資料內，現在可瀏覽並下載i學園上的課程教材。'
	String get description => '在課程詳細資料內，現在可瀏覽並下載i學園上的課程教材。';
}

// Path: newFeatures.ntutSu
class Translations$newFeatures$ntutSu$zh_TW {
	Translations$newFeatures$ntutSu$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '學生會專區'
	String get title => '學生會專區';

	/// zh-TW: '提供學生權益相關連結，與學生會一起陪你解決校園大小事。'
	String get description => '提供學生權益相關連結，與學生會一起陪你解決校園大小事。';
}

// Path: whatsNew.viewOnGitHub
class Translations$whatsNew$viewOnGitHub$zh_TW {
	Translations$whatsNew$viewOnGitHub$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '在GitHub上檢視更多'
	String get title => '在GitHub上檢視更多';

	/// zh-TW: '如果你有GitHub帳號，歡迎幫我們按星星，可以加速開發。'
	String get description => '如果你有GitHub帳號，歡迎幫我們按星星，可以加速開發。';
}

// Path: campusMap.facility
class Translations$campusMap$facility$zh_TW {
	Translations$campusMap$facility$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '生理用品'
	String get periodProducts => '生理用品';

	/// zh-TW: '針對生理期間有緊急需求或未隨身攜帶生理用品者，提供多元生理用品，採免實名登記方式領取。以${announcement(學校公告)}為準。'
	TextSpan periodProductsNotice({required InlineSpanBuilder announcement}) => TextSpan(children: [
		const TextSpan(text: '針對生理期間有緊急需求或未隨身攜帶生理用品者，提供多元生理用品，採免實名登記方式領取。以'),
		announcement('學校公告'),
		const TextSpan(text: '為準。'),
	]);

	/// zh-TW: 'AED'
	String get aed => 'AED';

	/// zh-TW: '請持續壓胸，立即請旁人撥打119。取得AED後遵循說明，謹記口訣「開、貼、插、電」。電擊時請確認無人接觸；電擊後立即持續壓胸直到救護人員接手。位置以${announcement(學校公告)}為準。'
	TextSpan aedNotice({required InlineSpanBuilder announcement}) => TextSpan(children: [
		const TextSpan(text: '請持續壓胸，立即請旁人撥打119。取得AED後遵循說明，謹記口訣「開、貼、插、電」。電擊時請確認無人接觸；電擊後立即持續壓胸直到救護人員接手。位置以'),
		announcement('學校公告'),
		const TextSpan(text: '為準。'),
	]);

	/// zh-TW: '$building · $count台AED'
	String aedPinGroup({required Object building, required Object count}) => '${building} · ${count}台AED';

	/// zh-TW: '地圖僅顯示樓層'
	String get floorOnly => '地圖僅顯示樓層';

	/// zh-TW: '地圖僅顯示建築'
	String get buildingOnly => '地圖僅顯示建築';

	/// zh-TW: '$building · $count處'
	String pinGroup({required Object building, required Object count}) => '${building} · ${count}處';
}

// Path: preferences.startWithCourseTable
class Translations$preferences$startWithCourseTable$zh_TW {
	Translations$preferences$startWithCourseTable$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '啟動時開啟課表'
	String get title => '啟動時開啟課表';
}

// Path: preferences.themeMode
class Translations$preferences$themeMode$zh_TW {
	Translations$preferences$themeMode$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '預設'
	String get system => '預設';

	/// zh-TW: '淺色'
	String get light => '淺色';

	/// zh-TW: '深色'
	String get dark => '深色';
}

// Path: preferences.language
class Translations$preferences$language$zh_TW {
	Translations$preferences$language$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '語言'
	String get title => '語言';

	/// zh-TW: '預設'
	String get followSystem => '預設';

	/// zh-TW: '繁體中文'
	String get traditionalChinese => '繁體中文';

	/// zh-TW: '英文(English)'
	String get english => '英文(English)';

	/// zh-TW: '在iOS設定中切換語言'
	String get iosGuideTitle => '在iOS設定中切換語言';

	/// zh-TW: 'iOS由系統管理每個App的語言。點擊下方按鈕前往TAT設定，在「偏好的語言」區段點擊「語言」，再選擇要使用的語言。若未顯示「偏好的語言」區段，請先在「一般」>「語言與地區」加入另一種偏好的語言，再返回TAT設定。 '
	String get iosGuideDescription => 'iOS由系統管理每個App的語言。點擊下方按鈕前往TAT設定，在「偏好的語言」區段點擊「語言」，再選擇要使用的語言。若未顯示「偏好的語言」區段，請先在「一般」>「語言與地區」加入另一種偏好的語言，再返回TAT設定。\n';

	/// zh-TW: '前往系統設定'
	String get openSettings => '前往系統設定';

	/// zh-TW: '無法變更語言，請稍後再試。'
	String get changeFailed => '無法變更語言，請稍後再試。';

	/// zh-TW: '無法開啟系統語言設定，請稍後再試。'
	String get openFailed => '無法開啟系統語言設定，請稍後再試。';
}

// Path: intro.features
class Translations$intro$features$zh_TW {
	Translations$intro$features$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$intro$features$courseTable$zh_TW courseTable = Translations$intro$features$courseTable$zh_TW.internal(_root);
	late final Translations$intro$features$scores$zh_TW scores = Translations$intro$features$scores$zh_TW.internal(_root);
	late final Translations$intro$features$campusLife$zh_TW campusLife = Translations$intro$features$campusLife$zh_TW.internal(_root);
}

// Path: login.errors
class Translations$login$errors$zh_TW {
	Translations$login$errors$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '請填寫學號與密碼'
	String get emptyFields => '請填寫學號與密碼';

	/// zh-TW: '請直接使用學號登入，不要使用電子郵件'
	String get useStudentId => '請直接使用學號登入，不要使用電子郵件';

	/// zh-TW: '登入失敗，請確認帳號密碼'
	String get loginFailed => '登入失敗，請確認帳號密碼';

	/// zh-TW: '學號或密碼錯誤'
	String get wrongCredentials => '學號或密碼錯誤';

	/// zh-TW: '登入失敗次數過多，帳號已被鎖定，請稍後再試'
	String get accountLocked => '登入失敗次數過多，帳號已被鎖定，請稍後再試';

	/// zh-TW: '需要進行手機驗證，請至校園入口網站完成驗證'
	String get mobileVerificationRequired => '需要進行手機驗證，請至校園入口網站完成驗證';
}

// Path: home.courseStatus
class Translations$home$courseStatus$zh_TW {
	Translations$home$courseStatus$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '進行中'
	String get ongoing => '進行中';

	/// zh-TW: '即將開始'
	String get imminent => '即將開始';

	/// zh-TW: '下一堂課'
	String get next => '下一堂課';
}

// Path: home.about
class Translations$home$about$zh_TW {
	Translations$home$about$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '關於TAT'
	String get title => '關於TAT';

	/// zh-TW: '了解Project Tattoo，並支持開發團隊'
	String get description => '了解Project Tattoo，並支持開發團隊';
}

// Path: score.summary
class Translations$score$summary$zh_TW {
	Translations$score$summary$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '歷年GPA'
	String get cumulativeGpa => '歷年GPA';

	/// zh-TW: '操行成績'
	String get conduct => '操行成績';

	/// zh-TW: '學期平均'
	String get semesterAverage => '學期平均';

	/// zh-TW: '實得學分'
	String get creditsPassed => '實得學分';

	/// zh-TW: '修課總學分'
	String get totalCredits => '修課總學分';
}

// Path: score.ranking
class Translations$score$ranking$zh_TW {
	Translations$score$ranking$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '排名資訊'
	String get title => '排名資訊';

	late final Translations$score$ranking$type$zh_TW type = Translations$score$ranking$type$zh_TW.internal(_root);

	/// zh-TW: '學期'
	String get semester => '學期';

	/// zh-TW: '歷年'
	String get cumulative => '歷年';

	/// zh-TW: '${rank} / ${total} (${percentage}%)'
	String rankAndTotal({required Object rank, required Object total, required Object percentage}) => '${rank} / ${total} (${percentage}%)';

	/// zh-TW: '尚無排名'
	String get empty => '尚無排名';
}

// Path: score.status
class Translations$score$status$zh_TW {
	Translations$score$status$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '未輸入'
	String get notEntered => '未輸入';

	/// zh-TW: '撤選'
	String get withdraw => '撤選';

	/// zh-TW: '未送成績'
	String get undelivered => '未送成績';

	/// zh-TW: '通過'
	String get pass => '通過';

	/// zh-TW: '不通過'
	String get fail => '不通過';

	/// zh-TW: '抵免'
	String get creditTransfer => '抵免';
}

// Path: courseTable.detail
class Translations$courseTable$detail$zh_TW {
	Translations$courseTable$detail$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$courseTable$detail$tabs$zh_TW tabs = Translations$courseTable$detail$tabs$zh_TW.internal(_root);
	late final Translations$courseTable$detail$roster$zh_TW roster = Translations$courseTable$detail$roster$zh_TW.internal(_root);
	late final Translations$courseTable$detail$materials$zh_TW materials = Translations$courseTable$detail$materials$zh_TW.internal(_root);
}

// Path: courseTable.summary
class Translations$courseTable$summary$zh_TW {
	Translations$courseTable$summary$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '(one) {${count}學分} (other) {${count}學分}'
	String credits({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}學分',
		other: '${count}學分',
	);

	/// zh-TW: '(one) {${count}小時} (other) {${count}小時}'
	String hours({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count,
		one: '${count}小時',
		other: '${count}小時',
	);
}

// Path: courseTable.actions
class Translations$courseTable$actions$zh_TW {
	Translations$courseTable$actions$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '顯示更多選項'
	String get showMoreOptions => '顯示更多選項';

	/// zh-TW: '顯示選項'
	String get displayOptions => '顯示選項';

	/// zh-TW: '切換至週檢視'
	String get showWeeklyView => '切換至週檢視';

	/// zh-TW: '切換至網格檢視'
	String get showGridView => '切換至網格檢視';
}

// Path: courseDetail.infoCard
class Translations$courseDetail$infoCard$zh_TW {
	Translations$courseDetail$infoCard$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '老師'
	String get teacher => '老師';

	/// zh-TW: '班級'
	String get classes => '班級';

	/// zh-TW: '上課時間'
	String get period => '上課時間';

	/// zh-TW: '學分'
	String get credits => '學分';

	/// zh-TW: '時數'
	String get hours => '時數';

	/// zh-TW: '階段'
	String get phase => '階段';

	/// zh-TW: '類型'
	String get type => '類型';

	/// zh-TW: '○ 系共同必修 △ 校共同必修 ☆ 共同選修 ● 系專業必修 ▲ 校專業必修 ★ 專業選修'
	String get typeDescription => '○ 系共同必修\n△ 校共同必修\n☆ 共同選修\n● 系專業必修\n▲ 校專業必修\n★ 專業選修';

	/// zh-TW: '教室'
	String get classroom => '教室';

	/// zh-TW: '尋找教室功能即將推出'
	String get findClassroomComingSoon => '尋找教室功能即將推出';

	/// zh-TW: '在地圖上尋找教室'
	String get findClassroomOnMap => '在地圖上尋找教室';
}

// Path: iSchoolPlus.network
class Translations$iSchoolPlus$network$zh_TW {
	Translations$iSchoolPlus$network$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: 'i學園功能需要使用學校網路。'
	String get loadingNetworkHint => 'i學園功能需要使用學校網路。';

	/// zh-TW: '無法連接到i學園服務'
	String get title => '無法連接到i學園服務';

	/// zh-TW: 'i學園受學校資安政策限制，請先連接學校網路，例如校園Wi-Fi或VPN，再重試此功能。'
	String get description => 'i學園受學校資安政策限制，請先連接學校網路，例如校園Wi-Fi或VPN，再重試此功能。';

	/// zh-TW: '仍在嘗試連線，完成後即可重試。'
	String get stillTrying => '仍在嘗試連線，完成後即可重試。';

	/// zh-TW: '瞭解更多'
	String get learnMore => '瞭解更多';

	/// zh-TW: '查看VPN連線說明'
	String get openGuide => '查看VPN連線說明';

	/// zh-TW: '無法開啟VPN連線說明，請稍後再試。'
	String get openGuideFailed => '無法開啟VPN連線說明，請稍後再試。';
}

// Path: profile.passwordExpiry
class Translations$profile$passwordExpiry$zh_TW {
	Translations$profile$passwordExpiry$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '您的密碼已經過期，請盡速更改'
	String get expired => '您的密碼已經過期，請盡速更改';

	/// zh-TW: '(one) {密碼將在1天後過期} (other) {密碼將在${days}天後過期}'
	String warning({required num days}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(days,
		one: '密碼將在1天後過期',
		other: '密碼將在${days}天後過期',
	);

	/// zh-TW: '更改'
	String get action => '更改';
}

// Path: profile.sections
class Translations$profile$sections$zh_TW {
	Translations$profile$sections$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '帳號設定'
	String get accountSettings => '帳號設定';

	/// zh-TW: '應用程式設定'
	String get appSettings => '應用程式設定';

	/// zh-TW: '危險區域'
	String get dangerZone => '危險區域';
}

// Path: profile.options
class Translations$profile$options$zh_TW {
	Translations$profile$options$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '連接NTUT-802.1X'
	String get ntutWifi => '連接NTUT-802.1X';

	/// zh-TW: '更改密碼'
	String get changePassword => '更改密碼';

	/// zh-TW: '更改個人圖片'
	String get changeAvatar => '更改個人圖片';

	/// zh-TW: '支持我們'
	String get supportUs => '支持我們';

	/// zh-TW: '關於TAT'
	String get about => '關於TAT';

	/// zh-TW: '北科程式設計研究社'
	String get npcClub => '北科程式設計研究社';

	/// zh-TW: '偏好設定'
	String get preferences => '偏好設定';

	/// zh-TW: '登出帳號'
	String get logout => '登出帳號';
}

// Path: profile.avatar
class Translations$profile$avatar$zh_TW {
	Translations$profile$avatar$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '正在更新個人圖片…'
	String get uploading => '正在更新個人圖片…';

	/// zh-TW: '個人圖片已更新'
	String get uploadSuccess => '個人圖片已更新';

	/// zh-TW: '圖片大小超過20 MB限制'
	String get tooLarge => '圖片大小超過20 MB限制';

	/// zh-TW: '無法辨識的圖片格式'
	String get invalidFormat => '無法辨識的圖片格式';

	/// zh-TW: '更改個人圖片失敗，請稍後再試'
	String get uploadFailed => '更改個人圖片失敗，請稍後再試';
}

// Path: profile.dangerZone
class Translations$profile$dangerZone$zh_TW {
	Translations$profile$dangerZone$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '非Flutter框架崩潰'
	String get nonFlutterCrash => '非Flutter框架崩潰';

	/// zh-TW: '模擬非同步錯誤'
	String get nonFlutterCrashException => '模擬非同步錯誤';

	/// zh-TW: '酒吧暫未營業'
	String get closedTitle => '酒吧暫未營業';

	/// zh-TW: '酒吧今天打烊了，改天再來探索吧！'
	String get closedMessage => '酒吧今天打烊了，改天再來探索吧！';

	/// zh-TW: '你被店員勸退，還是早點回家休息吧～'
	String get kickedMessage => '你被店員勸退，還是早點回家休息吧～';

	/// zh-TW: '酒吧陷入火海'
	String get fireMessage => '酒吧陷入火海';

	/// zh-TW: '酒吧開門了'
	String get barOpen => '酒吧開門了';

	/// zh-TW: '酒吧倒閉了'
	String get barClosed => '酒吧倒閉了';

	/// zh-TW: '去酒吧${action}'
	String goAction({required Object action}) => '去酒吧${action}';

	List<String> get actions => [
		'點0杯啤酒',
		'點999999999杯啤酒',
		'點1支蜥蜴',
		'點-1杯啤酒',
		'點1份asdfghjkl',
		'點1碗炒飯',
		'跑進吧檯被店員拖出去',
	];

	/// zh-TW: '清除快取'
	String get clearCache => '清除快取';

	/// zh-TW: '清除Cookies'
	String get clearCookies => '清除Cookies';

	/// zh-TW: '清除偏好設定'
	String get clearPreferences => '清除偏好設定';

	/// zh-TW: '清除登入憑證'
	String get clearCredentials => '清除登入憑證';

	/// zh-TW: '清除使用者資料'
	String get clearUserData => '清除使用者資料';

	/// zh-TW: '已清除${item}'
	String cleared({required Object item}) => '已清除${item}';

	/// zh-TW: '清除${item}失敗'
	String clearFailed({required Object item}) => '清除${item}失敗';

	late final Translations$profile$dangerZone$items$zh_TW items = Translations$profile$dangerZone$items$zh_TW.internal(_root);
}

// Path: scanner.guide
class Translations$scanner$guide$zh_TW {
	Translations$scanner$guide$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '如何掃碼登入？'
	String get title => '如何掃碼登入？';

	/// zh-TW: '1. 電腦前往下列網址：'
	String get step1 => '1. 電腦前往下列網址：';

	/// zh-TW: 'https://i.ntut.club'
	String get url => 'https://i.ntut.club';

	/// zh-TW: '2. 點擊導覽列的「外校人士登入」'
	String get step2 => '2. 點擊導覽列的「外校人士登入」';

	/// zh-TW: '3. 點擊「QR Code 登入」'
	String get step3 => '3. 點擊「QR Code 登入」';

	/// zh-TW: '我知道了'
	String get button => '我知道了';
}

// Path: ntutWifi.autoSetup
class Translations$ntutWifi$autoSetup$zh_TW {
	Translations$ntutWifi$autoSetup$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '自動連線設定'
	String get title => '自動連線設定';

	/// zh-TW: '自動更新Wi-Fi密碼'
	String get automaticUpdateTitle => '自動更新Wi-Fi密碼';

	/// zh-TW: '透過TAT設定後，校園入口網站密碼變更時，重新登入TAT即可自動更新Wi-Fi設定。'
	String get automaticUpdateDescription => '透過TAT設定後，校園入口網站密碼變更時，重新登入TAT即可自動更新Wi-Fi設定。';

	/// zh-TW: '更新Wi-Fi密碼'
	String get confirmUpdateTitle => '更新Wi-Fi密碼';

	/// zh-TW: '透過TAT設定後，校園入口網站密碼變更時，請重新登入TAT，並依提示更新Wi-Fi設定。'
	String get confirmUpdateDescription => '透過TAT設定後，校園入口網站密碼變更時，請重新登入TAT，並依提示更新Wi-Fi設定。';

	/// zh-TW: '避免非預期連線'
	String get avoidAutoJoinTitle => '避免非預期連線';

	/// zh-TW: '可在系統Wi-Fi設定中關閉自動連線，並於有需求時手動連線，以避免裝置自動連上校園Wi-Fi。'
	String get avoidAutoJoinDescription => '可在系統Wi-Fi設定中關閉自動連線，並於有需求時手動連線，以避免裝置自動連上校園Wi-Fi。';

	/// zh-TW: '請前往「設定」→「Wi-Fi」操作。'
	String get iosSettingsHint => '請前往「設定」→「Wi-Fi」操作。';
}

// Path: ntutWifi.setupFeedback
class Translations$ntutWifi$setupFeedback$zh_TW {
	Translations$ntutWifi$setupFeedback$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '未取得Wi-Fi控制權限，請再試一次或手動設定。'
	String get approvalRejectedRetry => '未取得Wi-Fi控制權限，請再試一次或手動設定。';

	/// zh-TW: '未取得Wi-Fi控制權限，請依教學手動設定。'
	String get approvalRejectedManual => '未取得Wi-Fi控制權限，請依教學手動設定。';

	/// zh-TW: '設定失敗，請再試一次或手動設定。'
	String get failedRetry => '設定失敗，請再試一次或手動設定。';

	/// zh-TW: '已取消設定。'
	String get cancelled => '已取消設定。';

	/// zh-TW: '已儲存Wi-Fi設定，請至系統設定確認連線。'
	String get compatSuccess => '已儲存Wi-Fi設定，請至系統設定確認連線。';

	/// zh-TW: '網路已存在，請至Wi-Fi設定確認帳密。'
	String get compatAlreadyExists => '網路已存在，請至Wi-Fi設定確認帳密。';
}

// Path: ntutWifi.manualGuide
class Translations$ntutWifi$manualGuide$zh_TW {
	Translations$ntutWifi$manualGuide$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '手動連線設定教學'
	String get title => '手動連線設定教學';

	/// zh-TW: '1. 選擇網路'
	String get selectNetwork => '1. 選擇網路';

	/// zh-TW: '開啟Wi-Fi設定，選擇NTUT-802.1X。'
	String get openAndroid => '開啟Wi-Fi設定，選擇NTUT-802.1X。';

	/// zh-TW: '前往「設定」→「Wi-Fi」，選擇NTUT-802.1X。'
	String get openIos => '前往「設定」→「Wi-Fi」，選擇NTUT-802.1X。';

	/// zh-TW: '2. 輸入入口帳密'
	String get enterAccount => '2. 輸入入口帳密';

	/// zh-TW: '3. 確認並連線'
	String get connect => '3. 確認並連線';

	/// zh-TW: '選擇PEAP與GTC，CA憑證選「使用系統憑證」，網域填ntut.edu.tw，再連線。'
	String get configureAndroid => '選擇PEAP與GTC，CA憑證選「使用系統憑證」，網域填ntut.edu.tw，再連線。';

	/// zh-TW: '選擇PEAP與GTC、使用系統憑證，網域填ntut.edu.tw。欄位名稱可能因版本不同。'
	String get configureOlderAndroid => '選擇PEAP與GTC、使用系統憑證，網域填ntut.edu.tw。欄位名稱可能因版本不同。';

	/// zh-TW: '複製帳號'
	String get copyIdentity => '複製帳號';

	/// zh-TW: '複製密碼'
	String get copyPassword => '複製密碼';

	/// zh-TW: '若要移除設定，請至系統Wi-Fi設定忘記此網路。'
	String get removeManually => '若要移除設定，請至系統Wi-Fi設定忘記此網路。';

	/// zh-TW: '點選「加入」。若出現憑證提示，確認為校園伺服器ntut.edu.tw的憑證後再信任。'
	String get trustIos => '點選「加入」。若出現憑證提示，確認為校園伺服器ntut.edu.tw的憑證後再信任。';
}

// Path: ntutWifi.removal
class Translations$ntutWifi$removal$zh_TW {
	Translations$ntutWifi$removal$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '移除NTUT-802.1X設定'
	String get button => '移除NTUT-802.1X設定';

	/// zh-TW: '移除NTUT-802.1X？'
	String get title => '移除NTUT-802.1X？';

	late final Translations$ntutWifi$removal$confirmation$zh_TW confirmation = Translations$ntutWifi$removal$confirmation$zh_TW.internal(_root);

	/// zh-TW: '移除設定'
	String get confirm => '移除設定';

	/// zh-TW: '正在移除設定…'
	String get removing => '正在移除設定…';

	/// zh-TW: '已移除TAT的網路建議並停用自動更新。手動儲存的網路仍需至Wi-Fi設定忘記。'
	String get removed => '已移除TAT的網路建議並停用自動更新。手動儲存的網路仍需至Wi-Fi設定忘記。';

	/// zh-TW: '已請求移除並停用自動更新，請至「設定」>「Wi-Fi」確認。'
	String get requested => '已請求移除並停用自動更新，請至「設定」>「Wi-Fi」確認。';

	/// zh-TW: '已停用自動更新，請至Wi-Fi設定忘記已儲存的網路。'
	String get manualRequired => '已停用自動更新，請至Wi-Fi設定忘記已儲存的網路。';

	/// zh-TW: '請至Wi-Fi設定手動忘記網路。'
	String get unsupported => '請至Wi-Fi設定手動忘記網路。';

	/// zh-TW: '移除失敗，請重試或至Wi-Fi設定忘記網路。'
	String get failed => '移除失敗，請重試或至Wi-Fi設定忘記網路。';

	late final Translations$ntutWifi$removal$snackbar$zh_TW snackbar = Translations$ntutWifi$removal$snackbar$zh_TW.internal(_root);
}

// Path: ntutWifi.ios
class Translations$ntutWifi$ios$zh_TW {
	Translations$ntutWifi$ios$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '使用已儲存的入口帳密連接NTUT-802.1X，並允許系統提示。'
	String get intro => '使用已儲存的入口帳密連接NTUT-802.1X，並允許系統提示。';

	/// zh-TW: '連接NTUT-802.1X'
	String get connect => '連接NTUT-802.1X';

	/// zh-TW: '使用PEAP及ntut.edu.tw的系統信任憑證。'
	String get certificatesHint => '使用PEAP及ntut.edu.tw的系統信任憑證。';

	/// zh-TW: '自動設定需要實體iPhone或iPad。'
	String get deviceRequired => '自動設定需要實體iPhone或iPad。';

	/// zh-TW: '已儲存設定，請至「設定」>「Wi-Fi」確認連線。'
	String get configured => '已儲存設定，請至「設定」>「Wi-Fi」確認連線。';

	/// zh-TW: '已取消請求。'
	String get cancelled => '已取消請求。';

	/// zh-TW: '目前已連線，請至「設定」>「Wi-Fi」確認儲存的帳密。'
	String get alreadyAssociated => '目前已連線，請至「設定」>「Wi-Fi」確認儲存的帳密。';

	/// zh-TW: '帳密已變更，請再次連接以更新。'
	String get updateRequired => '帳密已變更，請再次連接以更新。';

	/// zh-TW: '1. 開啟「設定」>「Wi-Fi」。'
	String get openSettings => '1. 開啟「設定」>「Wi-Fi」。';

	/// zh-TW: '3. 輸入帳密，僅信任校園伺服器的憑證。'
	String get enterCredentials => '3. 輸入帳密，僅信任校園伺服器的憑證。';
}

// Path: ntutWifi.sections
class Translations$ntutWifi$sections$zh_TW {
	Translations$ntutWifi$sections$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '快速操作'
	String get quickActions => '快速操作';

	/// zh-TW: '建議設定'
	String get recommendedSettings => '建議設定';

	/// zh-TW: '手動設定'
	String get fallback => '手動設定';
}

// Path: ntutWifi.actions
class Translations$ntutWifi$actions$zh_TW {
	Translations$ntutWifi$actions$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '自動加入NTUT-802.1X'
	String get autoProvision => '自動加入NTUT-802.1X';

	/// zh-TW: '正在加入NTUT-802.1X…'
	String get autoProvisioning => '正在加入NTUT-802.1X…';

	/// zh-TW: '使用相容模式重試'
	String get retryCompatProvision => '使用相容模式重試';

	/// zh-TW: '使用相容模式更新'
	String get updateCompatProvision => '使用相容模式更新';

	/// zh-TW: '開啟Wi-Fi設定'
	String get openWifiSettings => '開啟Wi-Fi設定';

	/// zh-TW: '開啟Wi‑Fi快捷面板'
	String get openWifiPanel => '開啟Wi‑Fi快捷面板';

	/// zh-TW: '前往權限設定'
	String get openWifiPermissionSettings => '前往權限設定';
}

// Path: ntutWifi.fields
class Translations$ntutWifi$fields$zh_TW {
	Translations$ntutWifi$fields$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '網路名稱'
	String get ssid => '網路名稱';

	/// zh-TW: 'EAP方法'
	String get eapMethod => 'EAP方法';

	/// zh-TW: '第二階段驗證'
	String get phase2Auth => '第二階段驗證';

	/// zh-TW: '身分'
	String get identity => '身分';

	/// zh-TW: '密碼'
	String get password => '密碼';

	/// zh-TW: 'CA憑證'
	String get caCertificate => 'CA憑證';

	/// zh-TW: '網域'
	String get domain => '網域';
}

// Path: ntutWifi.fieldValues
class Translations$ntutWifi$fieldValues$zh_TW {
	Translations$ntutWifi$fieldValues$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '已儲存在裝置，可直接複製'
	String get passwordSaved => '已儲存在裝置，可直接複製';

	/// zh-TW: '需要重新登入才能複製密碼'
	String get passwordUnavailable => '需要重新登入才能複製密碼';

	/// zh-TW: '使用系統憑證'
	String get systemCertificates => '使用系統憑證';
}

// Path: ntutWifi.fallbackSteps
class Translations$ntutWifi$fallbackSteps$zh_TW {
	Translations$ntutWifi$fallbackSteps$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '1. 開啟Wi‑Fi設定或快捷面板。'
	String get openSettings => '1. 開啟Wi‑Fi設定或快捷面板。';

	/// zh-TW: '2. 選擇或新增NTUT-802.1X。'
	String get selectNetwork => '2. 選擇或新增NTUT-802.1X。';

	/// zh-TW: '3. 將下方顯示的SSID、PEAP、GTC、帳號、密碼與網域填入。'
	String get useDisplayedValues => '3. 將下方顯示的SSID、PEAP、GTC、帳號、密碼與網域填入。';
}

// Path: ntutWifi.provisioning
class Translations$ntutWifi$provisioning$zh_TW {
	Translations$ntutWifi$provisioning$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '已新增Wi-Fi網路建議。'
	String get success => '已新增Wi-Fi網路建議。';

	/// zh-TW: '已新增網路建議，請開啟Wi-Fi。'
	String get successPendingWifi => '已新增網路建議，請開啟Wi-Fi。';

	/// zh-TW: '請允許系統的Wi-Fi設定請求。'
	String get approvalPending => '請允許系統的Wi-Fi設定請求。';

	/// zh-TW: '請在Wi-Fi控制設定允許TAT，或手動設定。'
	String get approvalRejected => '請在Wi-Fi控制設定允許TAT，或手動設定。';

	/// zh-TW: '無法完成Wi-Fi設定，請依教學手動設定。'
	String get validationUnavailable => '無法完成Wi-Fi設定，請依教學手動設定。';

	/// zh-TW: '不支援自動設定。'
	String get unsupportedPlatform => '不支援自動設定。';

	/// zh-TW: '設定失敗，請改用手動設定。'
	String get failed => '設定失敗，請改用手動設定。';

	/// zh-TW: '已儲存Wi-Fi設定。'
	String get compatSuccess => '已儲存Wi-Fi設定。';

	/// zh-TW: '網路已儲存，請至Wi-Fi設定確認密碼。'
	String get compatAlreadyExists => '網路已儲存，請至Wi-Fi設定確認密碼。';

	/// zh-TW: '已取消更新。'
	String get compatCancelled => '已取消更新。';

	/// zh-TW: '更新失敗，請改用手動設定。'
	String get compatFailed => '更新失敗，請改用手動設定。';
}

// Path: ntutWifi.compatPrompt
class Translations$ntutWifi$compatPrompt$zh_TW {
	Translations$ntutWifi$compatPrompt$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '更新 NTUT-802.1X'
	String get title => '更新 NTUT-802.1X';

	/// zh-TW: '立即更新'
	String get updateNow => '立即更新';

	/// zh-TW: '稍後'
	String get later => '稍後';

	/// zh-TW: '入口帳密已變更，請更新先前儲存的NTUT-802.1X系統Wi-Fi設定。'
	String get credentialChanged => '入口帳密已變更，請更新先前儲存的NTUT-802.1X系統Wi-Fi設定。';

	/// zh-TW: '系統無法自動更新 NTUT-802.1X，是否現在改用相容模式完成更新？'
	String get suggestionFallbackRequired => '系統無法自動更新 NTUT-802.1X，是否現在改用相容模式完成更新？';
}

// Path: regedit.status
class Translations$regedit$status$zh_TW {
	Translations$regedit$status$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '預設值'
	String get local => '預設值';

	/// zh-TW: '雲端設定'
	String get remote => '雲端設定';

	/// zh-TW: '使用者覆寫'
	String get localOverride => '使用者覆寫';

	/// zh-TW: '強制覆寫（遠端）'
	String get remoteOverride => '強制覆寫（遠端）';
}

// Path: changePassword.errors
class Translations$changePassword$errors$zh_TW {
	Translations$changePassword$errors$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '請填寫所有欄位'
	String get emptyFields => '請填寫所有欄位';

	/// zh-TW: '兩次輸入的密碼不一致'
	String get mismatch => '兩次輸入的密碼不一致';

	/// zh-TW: '變更密碼失敗：${error}'
	String failed({required Object error}) => '變更密碼失敗：${error}';

	/// zh-TW: '密碼長度須介於8至14個字元之間'
	String get invalidLength => '密碼長度須介於8至14個字元之間';

	/// zh-TW: '密碼須包含英文大小寫字母、數字及符號'
	String get invalidComplexity => '密碼須包含英文大小寫字母、數字及符號';

	/// zh-TW: '密碼不可與學號相同'
	String get sameAsUsername => '密碼不可與學號相同';

	late final Translations$changePassword$errors$server$zh_TW server = Translations$changePassword$errors$server$zh_TW.internal(_root);
}

// Path: intro.features.courseTable
class Translations$intro$features$courseTable$zh_TW {
	Translations$intro$features$courseTable$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '查課表'
	String get title => '查課表';

	/// zh-TW: '快速查看課表和課程資訊，並可快速切換學期。'
	String get description => '快速查看課表和課程資訊，並可快速切換學期。';
}

// Path: intro.features.scores
class Translations$intro$features$scores$zh_TW {
	Translations$intro$features$scores$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '看成績'
	String get title => '看成績';

	/// zh-TW: '即時查詢各科成績與學分，整合歷年成績紀錄。'
	String get description => '即時查詢各科成績與學分，整合歷年成績紀錄。';
}

// Path: intro.features.campusLife
class Translations$intro$features$campusLife$zh_TW {
	Translations$intro$features$campusLife$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '北科生活'
	String get title => '北科生活';

	/// zh-TW: '彙整其他校園生活資訊，更多功能敬請期待。'
	String get description => '彙整其他校園生活資訊，更多功能敬請期待。';
}

// Path: score.ranking.type
class Translations$score$ranking$type$zh_TW {
	Translations$score$ranking$type$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '班級'
	String get classLevel => '班級';

	/// zh-TW: '分組'
	String get groupLevel => '分組';

	/// zh-TW: '系所'
	String get departmentLevel => '系所';
}

// Path: courseTable.detail.tabs
class Translations$courseTable$detail$tabs$zh_TW {
	Translations$courseTable$detail$tabs$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '教材清單'
	String get materials => '教材清單';

	/// zh-TW: '同學名單'
	String get roster => '同學名單';

	/// zh-TW: '課程大綱'
	String get syllabus => '課程大綱';
}

// Path: courseTable.detail.roster
class Translations$courseTable$detail$roster$zh_TW {
	Translations$courseTable$detail$roster$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '學號'
	String get studentId => '學號';

	/// zh-TW: '姓名'
	String get name => '姓名';

	/// zh-TW: '目前沒有同學名單'
	String get empty => '目前沒有同學名單';

	/// zh-TW: '無法載入同學名單。'
	String get loadFailed => '無法載入同學名單。';

	/// zh-TW: '正在嘗試更新同學名單。此功能需要連接學校網路。'
	String get networkSnackbar => '正在嘗試更新同學名單。此功能需要連接學校網路。';

	/// zh-TW: '無法更新同學名單，仍顯示先前的資料。'
	String get updateFailed => '無法更新同學名單，仍顯示先前的資料。';

	/// zh-TW: '同學名單已更新。'
	String get updateSuccess => '同學名單已更新。';

	/// zh-TW: '返回同學名單'
	String get backToRoster => '返回同學名單';
}

// Path: courseTable.detail.materials
class Translations$courseTable$detail$materials$zh_TW {
	Translations$courseTable$detail$materials$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '重新整理'
	String get refresh => '重新整理';

	/// zh-TW: '目前沒有教材'
	String get empty => '目前沒有教材';

	/// zh-TW: '無法載入教材清單。'
	String get loadFailed => '無法載入教材清單。';

	/// zh-TW: '正在嘗試更新教材清單。此功能需要連接學校網路。'
	String get networkSnackbar => '正在嘗試更新教材清單。此功能需要連接學校網路。';

	/// zh-TW: '無法更新教材清單，此功能需要連接學校網路。'
	String get updateFailed => '無法更新教材清單，此功能需要連接學校網路。';

	/// zh-TW: '教材清單已更新。'
	String get updateSuccess => '教材清單已更新。';

	/// zh-TW: '返回教材清單'
	String get backToMaterials => '返回教材清單';

	/// zh-TW: '因系統限制，無法下載課程錄影。'
	String get streamUnavailable => '因系統限制，無法下載課程錄影。';

	/// zh-TW: '下載'
	String get download => '下載';

	/// zh-TW: '正在下載…'
	String get downloading => '正在下載…';

	/// zh-TW: '選擇儲存位置…'
	String get saving => '選擇儲存位置…';

	/// zh-TW: '取消'
	String get cancel => '取消';

	late final Translations$courseTable$detail$materials$saved$zh_TW saved = Translations$courseTable$detail$materials$saved$zh_TW.internal(_root);

	/// zh-TW: '無法下載或儲存教材。此功能需要使用學校網路。'
	String get downloadFailed => '無法下載或儲存教材。此功能需要使用學校網路。';

	/// zh-TW: '未命名教材'
	String get unnamed => '未命名教材';
}

// Path: profile.dangerZone.items
class Translations$profile$dangerZone$items$zh_TW {
	Translations$profile$dangerZone$items$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '快取'
	String get cache => '快取';

	/// zh-TW: 'Cookies'
	String get cookies => 'Cookies';

	/// zh-TW: '偏好設定'
	String get preferences => '偏好設定';

	/// zh-TW: '登入憑證'
	String get credentials => '登入憑證';

	/// zh-TW: '使用者資料'
	String get userData => '使用者資料';
}

// Path: ntutWifi.removal.confirmation
class Translations$ntutWifi$removal$confirmation$zh_TW {
	Translations$ntutWifi$removal$confirmation$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '移除TAT的網路建議並停用自動更新？這可能中斷Wi-Fi。手動儲存的網路需至Wi-Fi設定忘記。'
	String get android10 => '移除TAT的網路建議並停用自動更新？這可能中斷Wi-Fi。手動儲存的網路需至Wi-Fi設定忘記。';

	/// zh-TW: '移除TAT的網路建議並停用自動更新？這可能中斷Wi-Fi。相容模式或手動儲存的網路需至Wi-Fi設定忘記。'
	String get android => '移除TAT的網路建議並停用自動更新？這可能中斷Wi-Fi。相容模式或手動儲存的網路需至Wi-Fi設定忘記。';

	/// zh-TW: '請求移除TAT的設定並停用自動更新？這可能中斷Wi-Fi，其他來源的設定不受影響。'
	String get ios => '請求移除TAT的設定並停用自動更新？這可能中斷Wi-Fi，其他來源的設定不受影響。';
}

// Path: ntutWifi.removal.snackbar
class Translations$ntutWifi$removal$snackbar$zh_TW {
	Translations$ntutWifi$removal$snackbar$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '已移除網路建議'
	String get removed => '已移除網路建議';

	/// zh-TW: '已送出移除請求'
	String get requested => '已送出移除請求';

	/// zh-TW: '請至Wi-Fi設定忘記網路'
	String get manualRequired => '請至Wi-Fi設定忘記網路';

	/// zh-TW: '需要手動移除網路'
	String get unsupported => '需要手動移除網路';

	/// zh-TW: '移除失敗'
	String get failed => '移除失敗';
}

// Path: changePassword.errors.server
class Translations$changePassword$errors$server$zh_TW {
	Translations$changePassword$errors$server$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '目前密碼錯誤'
	String get authFailed => '目前密碼錯誤';

	/// zh-TW: '密碼於1天內不得再修改'
	String get minAge => '密碼於1天內不得再修改';

	/// zh-TW: '密碼不可與前3組重複'
	String get historyRepeat => '密碼不可與前3組重複';

	/// zh-TW: '密碼不可與學號相同'
	String get sameAsUsername => '密碼不可與學號相同';

	/// zh-TW: '密碼長度須介於8至14個字元之間'
	String get length => '密碼長度須介於8至14個字元之間';

	/// zh-TW: '密碼須包含英文大小寫字母、數字及符號'
	String get complexity => '密碼須包含英文大小寫字母、數字及符號';
}

// Path: courseTable.detail.materials.saved
class Translations$courseTable$detail$materials$saved$zh_TW {
	Translations$courseTable$detail$materials$saved$zh_TW.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// zh-TW: '已儲存至「檔案」App。'
	String get ios => '已儲存至「檔案」App。';

	/// zh-TW: '教材已儲存。'
	String get other => '教材已儲存。';
}

/// The flat map containing all translations for locale <zh-TW>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'newFeatures.campusWifi.title' => '自動連接校園Wi-Fi',
			'newFeatures.campusWifi.iosDescription' => '現在可使用入口帳密自動加入NTUT-802.1X校園Wi-Fi，不必再手動設定。',
			'newFeatures.campusWifi.androidDescription' => '修正連接NTUT-802.1X校園Wi-Fi時發生的問題，現在可以順利連線。',
			'newFeatures.androidWidget.title' => '桌面小工具',
			'newFeatures.androidWidget.description' => '可將最新課表新增到桌面上，方便隨時查看。',
			'newFeatures.campusMap.title' => '校園地圖',
			'newFeatures.campusMap.description' => '可查看校園建築物地圖與各樓層平面圖，並可搜尋教室位置或教師名字。',
			'newFeatures.materialDownload.title' => '課程教材下載',
			'newFeatures.materialDownload.description' => '在課程詳細資料內，現在可瀏覽並下載i學園上的課程教材。',
			'newFeatures.ntutSu.title' => '學生會專區',
			'newFeatures.ntutSu.description' => '提供學生權益相關連結，與學生會一起陪你解決校園大小事。',
			'whatsNew.title' => '新功能',
			'whatsNew.announcement' => 'TAT有新功能',
			'whatsNew.view' => '檢視',
			'whatsNew.gotIt' => '知道了',
			'whatsNew.viewOnGitHub.title' => '在GitHub上檢視更多',
			'whatsNew.viewOnGitHub.description' => '如果你有GitHub帳號，歡迎幫我們按星星，可以加速開發。',
			'campusMap.title' => '校園地圖',
			'campusMap.selectBuilding' => '選擇建築物',
			'campusMap.search' => '搜尋',
			'campusMap.searchHint' => '建築、房名或房號',
			'campusMap.searchResults' => ({required Object count}) => '找到${count}個地點',
			'campusMap.searchSuggestions' => '可能符合的地點',
			'campusMap.searchBuilding' => ({required Object code}) => '建築物 · ${code}',
			'campusMap.noResults' => '找不到符合的地點，請試試其他名稱或編號。',
			'campusMap.searchFailed' => '無法完成搜尋，請檢查網路後重試。',
			'campusMap.locationUnavailable' => '目前沒有此地點的位置資料。',
			'campusMap.loadFailed' => '無法載入地圖資料，請檢查網路後重試。',
			'campusMap.refresh' => '更新地圖資料',
			'campusMap.resetOrientation' => '回正地圖',
			'campusMap.shareSpace' => '分享地圖空間',
			'campusMap.roomDetails' => '空間詳細資料',
			'campusMap.copyId' => '複製ID',
			'campusMap.copyDetails' => '複製完整資訊',
			'campusMap.copyDart' => '複製Dart物件',
			'campusMap.close' => '關閉',
			'campusMap.facility.periodProducts' => '生理用品',
			'campusMap.facility.periodProductsNotice' => ({required InlineSpanBuilder announcement}) => TextSpan(children: [ const TextSpan(text: '針對生理期間有緊急需求或未隨身攜帶生理用品者，提供多元生理用品，採免實名登記方式領取。以'), announcement('學校公告'), const TextSpan(text: '為準。'), ]), 
			'campusMap.facility.aed' => 'AED',
			'campusMap.facility.aedNotice' => ({required InlineSpanBuilder announcement}) => TextSpan(children: [ const TextSpan(text: '請持續壓胸，立即請旁人撥打119。取得AED後遵循說明，謹記口訣「開、貼、插、電」。電擊時請確認無人接觸；電擊後立即持續壓胸直到救護人員接手。位置以'), announcement('學校公告'), const TextSpan(text: '為準。'), ]), 
			'campusMap.facility.aedPinGroup' => ({required Object building, required Object count}) => '${building} · ${count}台AED',
			'campusMap.facility.floorOnly' => '地圖僅顯示樓層',
			'campusMap.facility.buildingOnly' => '地圖僅顯示建築',
			'campusMap.facility.pinGroup' => ({required Object building, required Object count}) => '${building} · ${count}處',
			'campusMap.campusNames."1"' => '西校區',
			'campusMap.campusNames."2"' => '東校區',
			'campusMap.campusNames."3"' => '南側校區',
			'campusMap.campusNames."4"' => '林森北路校區',
			'campusMap.campusNames."5"' => '建啤校區',
			'campusMap.buildingNames.A1T' => '第一教學大樓',
			'campusMap.buildingNames.A2T' => '第二教學大樓',
			'campusMap.buildingNames.A3T' => '第三教學大樓',
			'campusMap.buildingNames.A4T' => '第四教學大樓',
			'campusMap.buildingNames.A5T' => '生物科技館暨校友會館',
			'campusMap.buildingNames.A6T' => '第六教學大樓',
			'campusMap.buildingNames.AC' => '一大川堂',
			'campusMap.buildingNames.AD' => '行政大樓',
			'campusMap.buildingNames.AM' => '先鋒國際研發大樓',
			'campusMap.buildingNames.B1D' => '學生第一宿舍',
			'campusMap.buildingNames.B2D' => '學生第二宿舍',
			'campusMap.buildingNames.BA' => '量酒桶室',
			'campusMap.buildingNames.BB' => '綠樓',
			'campusMap.buildingNames.BC' => '紅樓',
			'campusMap.buildingNames.BD' => '空壓機室',
			'campusMap.buildingNames.BE' => '抽水機室',
			'campusMap.buildingNames.BF' => '儲酒室',
			'campusMap.buildingNames.BG' => '冷凍機及配電室',
			'campusMap.buildingNames.BH' => '釀造大樓',
			'campusMap.buildingNames.BI' => '用水處理室',
			'campusMap.buildingNames.BJ' => '警衛室',
			'campusMap.buildingNames.BK' => '鍋爐室',
			'campusMap.buildingNames.BL' => '糖化大樓',
			'campusMap.buildingNames.BM' => '配電室',
			'campusMap.buildingNames.BN' => '新發酵貯酒大樓',
			'campusMap.buildingNames.BO' => '會客室',
			'campusMap.buildingNames.BP' => '鍋爐室II',
			'campusMap.buildingNames.BQ' => '冷凍機室',
			'campusMap.buildingNames.BR' => '鍋爐室I',
			'campusMap.buildingNames.BS' => '貯酒大樓',
			'campusMap.buildingNames.BT' => '戶外發酵槽',
			'campusMap.buildingNames.BU' => '幫浦室',
			'campusMap.buildingNames.CB' => '綜合科館',
			'campusMap.buildingNames.CE' => '土木館',
			'campusMap.buildingNames.CH' => '化學館',
			'campusMap.buildingNames.CK' => '學生活動中心',
			'campusMap.buildingNames.CM' => '化工館',
			'campusMap.buildingNames.DB' => '設計館',
			'campusMap.buildingNames.EL' => '億光大樓',
			'campusMap.buildingNames.GB' => '共同科館',
			'campusMap.buildingNames.GH' => '光華館',
			'campusMap.buildingNames.GR' => '生態小屋',
			'campusMap.buildingNames.HR' => '宏裕科技大樓',
			'campusMap.buildingNames.LB' => '圖書館',
			'campusMap.buildingNames.LY' => '隆玉科技大樓',
			'campusMap.buildingNames.ME' => '分子館',
			'campusMap.buildingNames.MR' => '材資館',
			'campusMap.buildingNames.RB' => '紅樓',
			'campusMap.buildingNames.SE' => '忠孝東路警衛室',
			'campusMap.buildingNames.SS' => '新生南路警衛室',
			'campusMap.buildingNames.SY' => '國父百年紀念館',
			'preferences.startWithCourseTable.title' => '啟動時開啟課表',
			'preferences.darkMode' => '深色模式',
			'preferences.themeMode.system' => '預設',
			'preferences.themeMode.light' => '淺色',
			'preferences.themeMode.dark' => '深色',
			'preferences.language.title' => '語言',
			'preferences.language.followSystem' => '預設',
			'preferences.language.traditionalChinese' => '繁體中文',
			'preferences.language.english' => '英文(English)',
			'preferences.language.iosGuideTitle' => '在iOS設定中切換語言',
			'preferences.language.iosGuideDescription' => 'iOS由系統管理每個App的語言。點擊下方按鈕前往TAT設定，在「偏好的語言」區段點擊「語言」，再選擇要使用的語言。若未顯示「偏好的語言」區段，請先在「一般」>「語言與地區」加入另一種偏好的語言，再返回TAT設定。\n',
			'preferences.language.openSettings' => '前往系統設定',
			'preferences.language.changeFailed' => '無法變更語言，請稍後再試。',
			'preferences.language.openFailed' => '無法開啟系統語言設定，請稍後再試。',
			'preferences.managed' => '此設定由系統管理，目前無法變更。',
			'preferences.loadFailed' => '無法載入偏好設定',
			'preferences.saveFailed' => '無法儲存偏好設定，請稍後再試。',
			'general.appTitle' => 'Project Tattoo',
			'general.notImplemented' => '尚未實作',
			'general.dataDisclaimer' => '本資料僅供參考',
			'general.student' => '學生',
			'general.unknown' => '未知',
			'general.notLoggedIn' => '未登入',
			'general.copy' => '複製',
			'general.copied' => '已複製',
			'general.copiedToClipboard' => '已複製到剪貼簿',
			'general.copyToClipboardFailed' => '複製到剪貼簿失敗',
			'general.back' => '返回',
			'general.ok' => '確定',
			'general.cancel' => '取消',
			'general.retry' => '重試',
			'errors.occurred' => '發生錯誤',
			'errors.unexpected' => '發生未預期的錯誤',
			'errors.networkError' => '網路連線出現錯誤',
			'errors.flutterError' => '發生Flutter錯誤',
			'errors.asyncError' => '發生非同步錯誤',
			'errors.sessionExpired' => '登入狀態已過期，請重新登入',
			'errors.credentialsInvalid' => '登入憑證已失效，請重新登入',
			'errors.connectionFailed' => '無法連線到伺服器，請檢查網路連線',
			'intro.features.courseTable.title' => '查課表',
			'intro.features.courseTable.description' => '快速查看課表和課程資訊，並可快速切換學期。',
			'intro.features.scores.title' => '看成績',
			'intro.features.scores.description' => '即時查詢各科成績與學分，整合歷年成績紀錄。',
			'intro.features.campusLife.title' => '北科生活',
			'intro.features.campusLife.description' => '彙整其他校園生活資訊，更多功能敬請期待。',
			'intro.developedBy' => '由北科程式設計研究社開發\n所有資訊僅供參考，請以學校官方系統為準',
			'intro.kContinue' => '繼續',
			'login.welcomeLine1' => '歡迎加入',
			'login.welcomeLine2' => '北科生活',
			'login.instruction' => ({required InlineSpanBuilder portalLink}) => TextSpan(children: [ const TextSpan(text: '請使用'), portalLink('北科校園入口網站'), const TextSpan(text: '的帳號密碼登入。'), ]), 
			'login.studentId' => '學號',
			'login.password' => '密碼',
			'login.loginButton' => '登入',
			'login.privacyNotice' => ({required InlineSpanBuilder privacyPolicy}) => TextSpan(children: [ const TextSpan(text: '登入資訊將被安全地儲存在您的裝置中\n登入即表示您同意我們的'), privacyPolicy('隱私條款'), ]), 
			'login.errors.emptyFields' => '請填寫學號與密碼',
			'login.errors.useStudentId' => '請直接使用學號登入，不要使用電子郵件',
			'login.errors.loginFailed' => '登入失敗，請確認帳號密碼',
			'login.errors.wrongCredentials' => '學號或密碼錯誤',
			'login.errors.accountLocked' => '登入失敗次數過多，帳號已被鎖定，請稍後再試',
			'login.errors.mobileVerificationRequired' => '需要進行手機驗證，請至校園入口網站完成驗證',
			'nav.home' => '首頁',
			'nav.courseTable' => '課表',
			'nav.scores' => '成績',
			'nav.portal' => '傳送門',
			'nav.calendar' => '行事曆',
			'nav.profile' => '我',
			'nav.vote' => '投票登入',
			'portal.sourceNotice' => '此功能仍在開發中，可能會有較大的改動。',
			'portal.openPortal' => '開啟校園入口網站',
			'portal.empty' => '目前沒有可用的資訊系統',
			'portal.favorites' => '我的最愛',
			'portal.addFavorite' => '加入最愛',
			'portal.removeFavorite' => '取消最愛',
			'home.courseScheduleLoadFailed' => '課程載入失敗',
			'home.coursesEnded' => '今日課程已結束',
			'home.noCoursesToday' => '今日沒有課程',
			'home.previousDay' => '查看上一個有課日',
			'home.today' => '今日',
			'home.tomorrow' => '明日',
			'home.yesterday' => '昨日',
			'home.weekday' => ({required Object day}) => '週${day}',
			'home.courseStatus.ongoing' => '進行中',
			'home.courseStatus.imminent' => '即將開始',
			'home.courseStatus.next' => '下一堂課',
			'home.campusWifi' => '連接校園Wi-Fi',
			'home.about.title' => '關於TAT',
			'home.about.description' => '了解Project Tattoo，並支持開發團隊',
			'studentUnion.title' => '學生會專區',
			'studentUnion.description' => '學生權益相關連結',
			'studentUnion.campusAffairsFeedback' => '校園事務轉達單',
			'studentUnion.studentRightsCaseTracker' => '學權部案件追蹤系統',
			'studentUnion.studentCouncilMeetingDocuments' => '學生議會會議文件',
			'studentUnion.upcomingSchoolPolicies' => '學校預計推出政策',
			'score.loadFailed' => '成績載入失敗',
			'score.refreshFailed' => '成績更新失敗',
			'score.noRecords' => '目前沒有任何成績紀錄',
			'score.noScoresThisSemester' => '本學期尚無成績',
			'score.courseNumber' => ({required Object number, required Object code}) => '課號: ${number}  編碼: ${code}',
			'score.none' => '無',
			'score.summary.cumulativeGpa' => '歷年GPA',
			'score.summary.conduct' => '操行成績',
			'score.summary.semesterAverage' => '學期平均',
			'score.summary.creditsPassed' => '實得學分',
			'score.summary.totalCredits' => '修課總學分',
			'score.ranking.title' => '排名資訊',
			'score.ranking.type.classLevel' => '班級',
			'score.ranking.type.groupLevel' => '分組',
			'score.ranking.type.departmentLevel' => '系所',
			'score.ranking.semester' => '學期',
			'score.ranking.cumulative' => '歷年',
			'score.ranking.rankAndTotal' => ({required Object rank, required Object total, required Object percentage}) => '${rank} / ${total} (${percentage}%)',
			'score.ranking.empty' => '尚無排名',
			'score.status.notEntered' => '未輸入',
			'score.status.withdraw' => '撤選',
			'score.status.undelivered' => '未送成績',
			'score.status.pass' => '通過',
			'score.status.fail' => '不通過',
			'score.status.creditTransfer' => '抵免',
			'calendar.today' => '今天',
			'courseTable.notFound' => '找不到課表',
			'courseTable.unscheduled' => '未安排時間的課程',
			'courseTable.detail.tabs.materials' => '教材清單',
			'courseTable.detail.tabs.roster' => '同學名單',
			'courseTable.detail.tabs.syllabus' => '課程大綱',
			'courseTable.detail.roster.studentId' => '學號',
			'courseTable.detail.roster.name' => '姓名',
			'courseTable.detail.roster.empty' => '目前沒有同學名單',
			'courseTable.detail.roster.loadFailed' => '無法載入同學名單。',
			'courseTable.detail.roster.networkSnackbar' => '正在嘗試更新同學名單。此功能需要連接學校網路。',
			'courseTable.detail.roster.updateFailed' => '無法更新同學名單，仍顯示先前的資料。',
			'courseTable.detail.roster.updateSuccess' => '同學名單已更新。',
			'courseTable.detail.roster.backToRoster' => '返回同學名單',
			'courseTable.detail.materials.refresh' => '重新整理',
			'courseTable.detail.materials.empty' => '目前沒有教材',
			'courseTable.detail.materials.loadFailed' => '無法載入教材清單。',
			'courseTable.detail.materials.networkSnackbar' => '正在嘗試更新教材清單。此功能需要連接學校網路。',
			'courseTable.detail.materials.updateFailed' => '無法更新教材清單，此功能需要連接學校網路。',
			'courseTable.detail.materials.updateSuccess' => '教材清單已更新。',
			'courseTable.detail.materials.backToMaterials' => '返回教材清單',
			'courseTable.detail.materials.streamUnavailable' => '因系統限制，無法下載課程錄影。',
			'courseTable.detail.materials.download' => '下載',
			'courseTable.detail.materials.downloading' => '正在下載…',
			'courseTable.detail.materials.saving' => '選擇儲存位置…',
			'courseTable.detail.materials.cancel' => '取消',
			'courseTable.detail.materials.saved.ios' => '已儲存至「檔案」App。',
			'courseTable.detail.materials.saved.other' => '教材已儲存。',
			'courseTable.detail.materials.downloadFailed' => '無法下載或儲存教材。此功能需要使用學校網路。',
			'courseTable.detail.materials.unnamed' => '未命名教材',
			'courseTable.summary.credits' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}學分', other: '${count}學分', ), 
			'courseTable.summary.hours' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(count, one: '${count}小時', other: '${count}小時', ), 
			'courseTable.actions.showMoreOptions' => '顯示更多選項',
			'courseTable.actions.displayOptions' => '顯示選項',
			'courseTable.actions.showWeeklyView' => '切換至週檢視',
			'courseTable.actions.showGridView' => '切換至網格檢視',
			'courseTable.dayOfWeek.sunday' => '日',
			'courseTable.dayOfWeek.monday' => '一',
			'courseTable.dayOfWeek.tuesday' => '二',
			'courseTable.dayOfWeek.wednesday' => '三',
			'courseTable.dayOfWeek.thursday' => '四',
			'courseTable.dayOfWeek.friday' => '五',
			'courseTable.dayOfWeek.saturday' => '六',
			'courseTable.dayOfWeekLong.sunday' => '星期日',
			'courseTable.dayOfWeekLong.monday' => '星期一',
			'courseTable.dayOfWeekLong.tuesday' => '星期二',
			'courseTable.dayOfWeekLong.wednesday' => '星期三',
			'courseTable.dayOfWeekLong.thursday' => '星期四',
			'courseTable.dayOfWeekLong.friday' => '星期五',
			'courseTable.dayOfWeekLong.saturday' => '星期六',
			'courseDetail.infoCard.teacher' => '老師',
			'courseDetail.infoCard.classes' => '班級',
			'courseDetail.infoCard.period' => '上課時間',
			'courseDetail.infoCard.credits' => '學分',
			'courseDetail.infoCard.hours' => '時數',
			'courseDetail.infoCard.phase' => '階段',
			'courseDetail.infoCard.type' => '類型',
			'courseDetail.infoCard.typeDescription' => '○ 系共同必修\n△ 校共同必修\n☆ 共同選修\n● 系專業必修\n▲ 校專業必修\n★ 專業選修',
			'courseDetail.infoCard.classroom' => '教室',
			'courseDetail.infoCard.findClassroomComingSoon' => '尋找教室功能即將推出',
			'courseDetail.infoCard.findClassroomOnMap' => '在地圖上尋找教室',
			'iSchoolPlus.network.loadingNetworkHint' => 'i學園功能需要使用學校網路。',
			'iSchoolPlus.network.title' => '無法連接到i學園服務',
			'iSchoolPlus.network.description' => 'i學園受學校資安政策限制，請先連接學校網路，例如校園Wi-Fi或VPN，再重試此功能。',
			'iSchoolPlus.network.stillTrying' => '仍在嘗試連線，完成後即可重試。',
			'iSchoolPlus.network.learnMore' => '瞭解更多',
			'iSchoolPlus.network.openGuide' => '查看VPN連線說明',
			'iSchoolPlus.network.openGuideFailed' => '無法開啟VPN連線說明，請稍後再試。',
			'profile.dataDisclaimer' => '僅供參考，非正式文件',
			'profile.passwordExpiry.expired' => '您的密碼已經過期，請盡速更改',
			'profile.passwordExpiry.warning' => ({required num days}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(days, one: '密碼將在1天後過期', other: '密碼將在${days}天後過期', ), 
			'profile.passwordExpiry.action' => '更改',
			'profile.sections.accountSettings' => '帳號設定',
			'profile.sections.appSettings' => '應用程式設定',
			'profile.sections.dangerZone' => '危險區域',
			'profile.options.ntutWifi' => '連接NTUT-802.1X',
			'profile.options.changePassword' => '更改密碼',
			'profile.options.changeAvatar' => '更改個人圖片',
			'profile.options.supportUs' => '支持我們',
			'profile.options.about' => '關於TAT',
			'profile.options.npcClub' => '北科程式設計研究社',
			'profile.options.preferences' => '偏好設定',
			'profile.options.logout' => '登出帳號',
			'profile.logoutFailed' => '登出失敗，請再試一次',
			'profile.avatar.uploading' => '正在更新個人圖片…',
			'profile.avatar.uploadSuccess' => '個人圖片已更新',
			'profile.avatar.tooLarge' => '圖片大小超過20 MB限制',
			'profile.avatar.invalidFormat' => '無法辨識的圖片格式',
			'profile.avatar.uploadFailed' => '更改個人圖片失敗，請稍後再試',
			'profile.dangerZone.nonFlutterCrash' => '非Flutter框架崩潰',
			'profile.dangerZone.nonFlutterCrashException' => '模擬非同步錯誤',
			'profile.dangerZone.closedTitle' => '酒吧暫未營業',
			'profile.dangerZone.closedMessage' => '酒吧今天打烊了，改天再來探索吧！',
			'profile.dangerZone.kickedMessage' => '你被店員勸退，還是早點回家休息吧～',
			'profile.dangerZone.fireMessage' => '酒吧陷入火海',
			'profile.dangerZone.barOpen' => '酒吧開門了',
			'profile.dangerZone.barClosed' => '酒吧倒閉了',
			'profile.dangerZone.goAction' => ({required Object action}) => '去酒吧${action}',
			'profile.dangerZone.actions.0' => '點0杯啤酒',
			'profile.dangerZone.actions.1' => '點999999999杯啤酒',
			'profile.dangerZone.actions.2' => '點1支蜥蜴',
			'profile.dangerZone.actions.3' => '點-1杯啤酒',
			'profile.dangerZone.actions.4' => '點1份asdfghjkl',
			'profile.dangerZone.actions.5' => '點1碗炒飯',
			'profile.dangerZone.actions.6' => '跑進吧檯被店員拖出去',
			'profile.dangerZone.clearCache' => '清除快取',
			'profile.dangerZone.clearCookies' => '清除Cookies',
			'profile.dangerZone.clearPreferences' => '清除偏好設定',
			'profile.dangerZone.clearCredentials' => '清除登入憑證',
			'profile.dangerZone.clearUserData' => '清除使用者資料',
			'profile.dangerZone.cleared' => ({required Object item}) => '已清除${item}',
			'profile.dangerZone.clearFailed' => ({required Object item}) => '清除${item}失敗',
			'profile.dangerZone.items.cache' => '快取',
			'profile.dangerZone.items.cookies' => 'Cookies',
			'profile.dangerZone.items.preferences' => '偏好設定',
			'profile.dangerZone.items.credentials' => '登入憑證',
			'profile.dangerZone.items.userData' => '使用者資料',
			'scanner.title' => '掃碼登入',
			'scanner.scanInstruction' => '請將二維碼放入框內',
			'scanner.loginIStudy' => '掃碼登入i學園',
			'scanner.success' => '登入成功',
			'scanner.failed' => '登入失敗',
			'scanner.processing' => '正在處理…',
			'scanner.loggingIn' => '正在登入…',
			'scanner.permissionDenied' => '需要相機權限才能掃描QR code',
			'scanner.permissionDeniedDescription' => '請至設定中開啟相機權限，然後再試一次。',
			'scanner.cameraError' => '無法開啟相機，請檢查硬體或稍後再試。',
			'scanner.errors."201"' => '手機未登入',
			'scanner.errors."202"' => '操作錯誤，請先至「首頁」，再點擊「校外人士登入」',
			'scanner.errors."203"' => '已經是登入成功狀態',
			'scanner.errors."204"' => 'QR code已失效，請重新整理頁面',
			'scanner.errors."205"' => '已登入，要切換使用者必須先登出網頁',
			'scanner.errors."206"' => 'QR code已過期，請在電腦上重新整理頁面',
			'scanner.errors.unknown' => '登入失敗，請確認 QR code 是否正確或從電腦頁面刷新',
			'scanner.howTo' => '在電腦開啟i.ntut.club並點選QR code登入',
			'scanner.guide.title' => '如何掃碼登入？',
			'scanner.guide.step1' => '1. 電腦前往下列網址：',
			'scanner.guide.url' => 'https://i.ntut.club',
			'scanner.guide.step2' => '2. 點擊導覽列的「外校人士登入」',
			'scanner.guide.step3' => '3. 點擊「QR Code 登入」',
			'scanner.guide.button' => '我知道了',
			'scanner.invalidUrl' => '無效的網址',
			'ntutWifi.manualOnlyPermission' => '目前僅能手動設定NTUT-802.1X。',
			'ntutWifi.compatAvailablePermission' => '目前可使用相容模式設定Wi-Fi。允許TAT控制Wi-Fi後，可使用網路建議模式。',
			'ntutWifi.compatSavedPermission' => '上次使用相容模式設定Wi-Fi。允許TAT控制Wi-Fi後，可使用網路建議模式。',
			'ntutWifi.manualUpdateRequired' => '無法透過TAT更新Wi-Fi設定，請至系統Wi-Fi設定手動更新。',
			'ntutWifi.accountLockoutWarning' => '更改入口密碼後，請盡速更新所有裝置的Wi-Fi密碼，避免帳號鎖定。',
			'ntutWifi.openPermissionSettingsFailed' => '無法開啟權限設定',
			'ntutWifi.permissionRequired' => '若要使用自動設定，請允許TAT控制Wi-Fi，或依下方教學手動設定。',
			'ntutWifi.connectTitle' => '連接到校園WiFi',
			'ntutWifi.description' => '以下提供手動連線設定教學，也可以按底下的按鈕自動設定NTUT-802.1X。',
			'ntutWifi.addConfiguration' => '啟用自動連線',
			'ntutWifi.removeConfiguration' => '移除自動連線設定',
			'ntutWifi.autoSetup.title' => '自動連線設定',
			'ntutWifi.autoSetup.automaticUpdateTitle' => '自動更新Wi-Fi密碼',
			'ntutWifi.autoSetup.automaticUpdateDescription' => '透過TAT設定後，校園入口網站密碼變更時，重新登入TAT即可自動更新Wi-Fi設定。',
			'ntutWifi.autoSetup.confirmUpdateTitle' => '更新Wi-Fi密碼',
			'ntutWifi.autoSetup.confirmUpdateDescription' => '透過TAT設定後，校園入口網站密碼變更時，請重新登入TAT，並依提示更新Wi-Fi設定。',
			'ntutWifi.autoSetup.avoidAutoJoinTitle' => '避免非預期連線',
			'ntutWifi.autoSetup.avoidAutoJoinDescription' => '可在系統Wi-Fi設定中關閉自動連線，並於有需求時手動連線，以避免裝置自動連上校園Wi-Fi。',
			'ntutWifi.autoSetup.iosSettingsHint' => '請前往「設定」→「Wi-Fi」操作。',
			'ntutWifi.setupFeedback.approvalRejectedRetry' => '未取得Wi-Fi控制權限，請再試一次或手動設定。',
			'ntutWifi.setupFeedback.approvalRejectedManual' => '未取得Wi-Fi控制權限，請依教學手動設定。',
			'ntutWifi.setupFeedback.failedRetry' => '設定失敗，請再試一次或手動設定。',
			'ntutWifi.setupFeedback.cancelled' => '已取消設定。',
			'ntutWifi.setupFeedback.compatSuccess' => '已儲存Wi-Fi設定，請至系統設定確認連線。',
			'ntutWifi.setupFeedback.compatAlreadyExists' => '網路已存在，請至Wi-Fi設定確認帳密。',
			'ntutWifi.manualGuide.title' => '手動連線設定教學',
			'ntutWifi.manualGuide.selectNetwork' => '1. 選擇網路',
			'ntutWifi.manualGuide.openAndroid' => '開啟Wi-Fi設定，選擇NTUT-802.1X。',
			'ntutWifi.manualGuide.openIos' => '前往「設定」→「Wi-Fi」，選擇NTUT-802.1X。',
			'ntutWifi.manualGuide.enterAccount' => '2. 輸入入口帳密',
			'ntutWifi.manualGuide.connect' => '3. 確認並連線',
			'ntutWifi.manualGuide.configureAndroid' => '選擇PEAP與GTC，CA憑證選「使用系統憑證」，網域填ntut.edu.tw，再連線。',
			'ntutWifi.manualGuide.configureOlderAndroid' => '選擇PEAP與GTC、使用系統憑證，網域填ntut.edu.tw。欄位名稱可能因版本不同。',
			'ntutWifi.manualGuide.copyIdentity' => '複製帳號',
			'ntutWifi.manualGuide.copyPassword' => '複製密碼',
			'ntutWifi.manualGuide.removeManually' => '若要移除設定，請至系統Wi-Fi設定忘記此網路。',
			'ntutWifi.manualGuide.trustIos' => '點選「加入」。若出現憑證提示，確認為校園伺服器ntut.edu.tw的憑證後再信任。',
			'ntutWifi.title' => 'NTUT-802.1X',
			'ntutWifi.entryDescription' => '使用既有校園入口帳密自動加入NTUT-802.1X校園Wi‑Fi',
			'ntutWifi.intro' => '使用已儲存的入口帳密加入NTUT-802.1X。',
			'ntutWifi.accountHint' => '帳號直接使用學號或員編，不要加上@ntut.edu.tw。',
			'ntutWifi.androidVersion' => ({required Object sdkInt}) => 'Android API ${sdkInt}',
			'ntutWifi.unsupportedPlatform' => '此裝置僅支援手動設定，請依下方教學連接校園Wi-Fi。',
			'ntutWifi.notLoggedIn' => '請先登入以使用入口帳密。',
			'ntutWifi.credentialsMissing' => '請重新登入以儲存入口密碼。',
			'ntutWifi.olderAndroidWarning' => 'Android 10及11的設定欄位名稱可能不同。',
			'ntutWifi.copyFailed' => '複製失敗',
			'ntutWifi.openSettingsFailed' => '無法開啟Wi-Fi設定',
			'ntutWifi.openPanelFailed' => '無法開啟Wi-Fi快捷面板',
			'ntutWifi.systemCertificatesHint' => '使用系統憑證、網域ntut.edu.tw及PEAP/GTC。',
			'ntutWifi.automaticProvisionUnavailable' => '請依下方資訊手動設定。',
			'ntutWifi.compatModeSavedHint' => '上次使用相容模式設定Wi-Fi。',
			'ntutWifi.compatUpdateRequired' => '入口帳密已變更，請再次設定Wi-Fi以更新帳密。',
			'ntutWifi.suggestionFallbackRequired' => '自動設定未完成，請再試一次或依下方教學手動設定。',
			'ntutWifi.legacyManualOnly' => '此Android版本僅支援手動設定，請依下方教學連接校園Wi-Fi。',
			'ntutWifi.removal.button' => '移除NTUT-802.1X設定',
			'ntutWifi.removal.title' => '移除NTUT-802.1X？',
			'ntutWifi.removal.confirmation.android10' => '移除TAT的網路建議並停用自動更新？這可能中斷Wi-Fi。手動儲存的網路需至Wi-Fi設定忘記。',
			'ntutWifi.removal.confirmation.android' => '移除TAT的網路建議並停用自動更新？這可能中斷Wi-Fi。相容模式或手動儲存的網路需至Wi-Fi設定忘記。',
			'ntutWifi.removal.confirmation.ios' => '請求移除TAT的設定並停用自動更新？這可能中斷Wi-Fi，其他來源的設定不受影響。',
			'ntutWifi.removal.confirm' => '移除設定',
			'ntutWifi.removal.removing' => '正在移除設定…',
			'ntutWifi.removal.removed' => '已移除TAT的網路建議並停用自動更新。手動儲存的網路仍需至Wi-Fi設定忘記。',
			'ntutWifi.removal.requested' => '已請求移除並停用自動更新，請至「設定」>「Wi-Fi」確認。',
			'ntutWifi.removal.manualRequired' => '已停用自動更新，請至Wi-Fi設定忘記已儲存的網路。',
			'ntutWifi.removal.unsupported' => '請至Wi-Fi設定手動忘記網路。',
			'ntutWifi.removal.failed' => '移除失敗，請重試或至Wi-Fi設定忘記網路。',
			'ntutWifi.removal.snackbar.removed' => '已移除網路建議',
			'ntutWifi.removal.snackbar.requested' => '已送出移除請求',
			'ntutWifi.removal.snackbar.manualRequired' => '請至Wi-Fi設定忘記網路',
			'ntutWifi.removal.snackbar.unsupported' => '需要手動移除網路',
			'ntutWifi.removal.snackbar.failed' => '移除失敗',
			'ntutWifi.ios.intro' => '使用已儲存的入口帳密連接NTUT-802.1X，並允許系統提示。',
			'ntutWifi.ios.connect' => '連接NTUT-802.1X',
			'ntutWifi.ios.certificatesHint' => '使用PEAP及ntut.edu.tw的系統信任憑證。',
			'ntutWifi.ios.deviceRequired' => '自動設定需要實體iPhone或iPad。',
			'ntutWifi.ios.configured' => '已儲存設定，請至「設定」>「Wi-Fi」確認連線。',
			'ntutWifi.ios.cancelled' => '已取消請求。',
			'ntutWifi.ios.alreadyAssociated' => '目前已連線，請至「設定」>「Wi-Fi」確認儲存的帳密。',
			'ntutWifi.ios.updateRequired' => '帳密已變更，請再次連接以更新。',
			'ntutWifi.ios.openSettings' => '1. 開啟「設定」>「Wi-Fi」。',
			'ntutWifi.ios.enterCredentials' => '3. 輸入帳密，僅信任校園伺服器的憑證。',
			'ntutWifi.sections.quickActions' => '快速操作',
			'ntutWifi.sections.recommendedSettings' => '建議設定',
			'ntutWifi.sections.fallback' => '手動設定',
			'ntutWifi.actions.autoProvision' => '自動加入NTUT-802.1X',
			'ntutWifi.actions.autoProvisioning' => '正在加入NTUT-802.1X…',
			'ntutWifi.actions.retryCompatProvision' => '使用相容模式重試',
			'ntutWifi.actions.updateCompatProvision' => '使用相容模式更新',
			'ntutWifi.actions.openWifiSettings' => '開啟Wi-Fi設定',
			'ntutWifi.actions.openWifiPanel' => '開啟Wi‑Fi快捷面板',
			'ntutWifi.actions.openWifiPermissionSettings' => '前往權限設定',
			'ntutWifi.fields.ssid' => '網路名稱',
			'ntutWifi.fields.eapMethod' => 'EAP方法',
			'ntutWifi.fields.phase2Auth' => '第二階段驗證',
			'ntutWifi.fields.identity' => '身分',
			'ntutWifi.fields.password' => '密碼',
			'ntutWifi.fields.caCertificate' => 'CA憑證',
			'ntutWifi.fields.domain' => '網域',
			'ntutWifi.fieldValues.passwordSaved' => '已儲存在裝置，可直接複製',
			'ntutWifi.fieldValues.passwordUnavailable' => '需要重新登入才能複製密碼',
			'ntutWifi.fieldValues.systemCertificates' => '使用系統憑證',
			'ntutWifi.fallbackSteps.openSettings' => '1. 開啟Wi‑Fi設定或快捷面板。',
			'ntutWifi.fallbackSteps.selectNetwork' => '2. 選擇或新增NTUT-802.1X。',
			'ntutWifi.fallbackSteps.useDisplayedValues' => '3. 將下方顯示的SSID、PEAP、GTC、帳號、密碼與網域填入。',
			'ntutWifi.provisioning.success' => '已新增Wi-Fi網路建議。',
			'ntutWifi.provisioning.successPendingWifi' => '已新增網路建議，請開啟Wi-Fi。',
			'ntutWifi.provisioning.approvalPending' => '請允許系統的Wi-Fi設定請求。',
			'ntutWifi.provisioning.approvalRejected' => '請在Wi-Fi控制設定允許TAT，或手動設定。',
			'ntutWifi.provisioning.validationUnavailable' => '無法完成Wi-Fi設定，請依教學手動設定。',
			'ntutWifi.provisioning.unsupportedPlatform' => '不支援自動設定。',
			'ntutWifi.provisioning.failed' => '設定失敗，請改用手動設定。',
			'ntutWifi.provisioning.compatSuccess' => '已儲存Wi-Fi設定。',
			'ntutWifi.provisioning.compatAlreadyExists' => '網路已儲存，請至Wi-Fi設定確認密碼。',
			'ntutWifi.provisioning.compatCancelled' => '已取消更新。',
			'ntutWifi.provisioning.compatFailed' => '更新失敗，請改用手動設定。',
			'ntutWifi.compatPrompt.title' => '更新 NTUT-802.1X',
			'ntutWifi.compatPrompt.updateNow' => '立即更新',
			'ntutWifi.compatPrompt.later' => '稍後',
			'ntutWifi.compatPrompt.credentialChanged' => '入口帳密已變更，請更新先前儲存的NTUT-802.1X系統Wi-Fi設定。',
			'ntutWifi.compatPrompt.suggestionFallbackRequired' => '系統無法自動更新 NTUT-802.1X，是否現在改用相容模式完成更新？',
			'kioskLogin.qrCode' => '登入QR code',
			'kioskLogin.refresh' => '重新產生',
			'kioskLogin.notice' => '請使用投票活動會場的iPad掃描此QR Code。\n為確保您的隱私，請勿將此QR Code分享給他人。',
			'kioskLogin.loadFailed' => '無法產生登入QR code，請稍後再試',
			'kioskLogin.invalidSsoUrl' => '登入網址格式不正確，無法產生登入QR code',
			'enrollmentStatus.learning' => '在學',
			'enrollmentStatus.leaveOfAbsence' => '休學',
			'enrollmentStatus.droppedOut' => '退學',
			'enrollmentStatus.graduated' => '畢業',
			'about.description' => 'Project Tattoo (TAT)是國立臺北科技大學(NTUT)的非官方校園生活小幫手。我們致力於透過現代化且使用者友善的介面，提供更便利的校園生活體驗。',
			'about.developers' => '開發團隊',
			'about.helpTranslate' => '幫助我們翻譯TAT!',
			'about.viewSource' => '查看原始碼與貢獻',
			'about.relatedLinks' => '相關連結',
			'about.privacyPolicy' => '隱私權政策',
			'about.privacyPolicyUrl' => 'https://github.com/NTUT-NPC/tattoo/blob/main/PRIVACY.zh-TW.md',
			'about.viewPrivacyPolicy' => '查看隱私權政策',
			'about.openSourceLicenses' => '開放原始碼授權',
			'about.viewOpenSourceLicenses' => 'TAT的實作歸功於開放原始碼社群',
			'about.copyright' => '© 2025北科程式設計研究社\n以GNU GPL v3.0授權條款釋出',
			'forceUpdate.title' => '有新版本可用',
			'forceUpdate.message' => '請更新至最新版本以繼續使用TAT。',
			'forceUpdate.requiredVersion' => ({required Object version}) => '版本 ${version}',
			'forceUpdate.updateButton' => '立即更新',
			'forceUpdate.later' => '稍後',
			'forceUpdate.view' => '查看',
			'forceUpdate.isForced' => '此為強制更新。',
			'regedit.title' => '登錄編輯程式',
			'regedit.fetch' => '從遠端獲取',
			'regedit.noRegistry' => '沒有登錄項目',
			'regedit.refreshed' => '登錄檔已更新',
			_ => null,
		} ?? switch (path) {
			'regedit.reset' => '重設為預設值',
			'regedit.status.local' => '預設值',
			'regedit.status.remote' => '雲端設定',
			'regedit.status.localOverride' => '使用者覆寫',
			'regedit.status.remoteOverride' => '強制覆寫（遠端）',
			'regedit.invalidInput' => '輸入格式錯誤',
			'changePassword.title' => '變更密碼',
			'changePassword.expiredNotice' => '您的密碼已過期，請立即變更',
			'changePassword.currentPassword' => '目前密碼',
			'changePassword.newPassword' => '新密碼',
			'changePassword.confirmPassword' => '確認新密碼',
			'changePassword.submit' => '變更密碼',
			'changePassword.success' => '密碼變更成功',
			'changePassword.signInWithNewPassword' => '密碼已變更，請使用新密碼登入',
			'changePassword.passwordRequirement' => '密碼需要介於8到14個字元之間，包含「大小寫英文字母」、「數字」及「符號」，且不得包含帳號ID或與前三組密碼相同。',
			'changePassword.afterChangeNotice' => '更改密碼後，請盡速在其他裝置重新登入TAT，並更改Wi-Fi、Email客戶端等密碼，避免因頻繁自動重試導致帳號被鎖定。',
			'changePassword.errors.emptyFields' => '請填寫所有欄位',
			'changePassword.errors.mismatch' => '兩次輸入的密碼不一致',
			'changePassword.errors.failed' => ({required Object error}) => '變更密碼失敗：${error}',
			'changePassword.errors.invalidLength' => '密碼長度須介於8至14個字元之間',
			'changePassword.errors.invalidComplexity' => '密碼須包含英文大小寫字母、數字及符號',
			'changePassword.errors.sameAsUsername' => '密碼不可與學號相同',
			'changePassword.errors.server.authFailed' => '目前密碼錯誤',
			'changePassword.errors.server.minAge' => '密碼於1天內不得再修改',
			'changePassword.errors.server.historyRepeat' => '密碼不可與前3組重複',
			'changePassword.errors.server.sameAsUsername' => '密碼不可與學號相同',
			'changePassword.errors.server.length' => '密碼長度須介於8至14個字元之間',
			'changePassword.errors.server.complexity' => '密碼須包含英文大小寫字母、數字及符號',
			_ => null,
		};
	}
}
