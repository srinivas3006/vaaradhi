import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) 
        ?? AppLocalizations(const Locale('te')); // Default to Telugu
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'te': {
      'profileTitle': 'ప్రొఫైల్',
      'languageOption': 'భాష (Language)',
      'darkMode': 'డార్క్ మోడ్',
      'selectLanguage': 'భాషను ఎంచుకోండి',
      'signInSync': 'మీ సేవ్ చేసిన కథనాలను సమకాలీకరించడానికి సైన్ ఇన్ చేయండి',
      // Nav bar
      'navHome': 'హోమ్',
      'navReels': 'రీల్స్',
      'navEpaper': 'ఈ-పేపర్',
      'navSaved': 'సేవ్డ్',
      'navLocation': 'స్థానిక వార్తలు', // Local News
      'navPostNews': 'వార్తను పంపండి',
      'changeLocation': 'స్థలం మార్చండి',
      'selectLocation': 'స్థలాన్ని ఎంచుకోండి',
      'pleaseSelectLocation': 'స్థానిక వార్తలు చూడటానికి మీ ప్రాంతాన్ని ఎంచుకోండి',
      // Categories
      'catLatest': 'తాజా వార్తలు',
      'catAP': 'ఆంధ్రప్రదేశ్',
      'catTS': 'తెలంగాణ',
      'catNational': 'జాతీయం',
      'catInternational': 'అంతర్జాతీయం',
      'catPolitics': 'రాజకీయాలు',
      'catBusiness': 'వ్యాపారం',
      'catSports': 'క్రీడలు',
      'catCinema': 'సినిమా',
      'catTech': 'టెక్నాలజీ',
      'catJobs': 'విద్య & ఉద్యోగాలు',
      'catHealth': 'ఆరోగ్యం',
      'catAgriculture': 'వ్యవసాయం',
      'catSpiritual': 'ఆధ్యాత్మికం',
      'catVideos': 'వీడియోలు',
      'catPhotos': 'ఫోటోలు',
      // Profile & Settings
      'guestUser': 'గెస్ట్ యూజర్ (Guest)',
      'editPreferences': 'అభిరుచులు మార్చుకోండి',
      'pushNotifications': 'పుష్ నోటిఫికేషన్స్',
      'helpSupport': 'సహాయం & మద్దతు',
      'aboutVaradhi': 'వారధి గురించి',
      'permissionsTitle': 'మీ ప్రాంత వార్తల కోసం...',
      'permissionsDesc': 'మీ జిల్లా, మండల స్థాయిలోని తాజా వార్తలను మరియు బ్రేకింగ్ న్యూస్ అలర్ట్స్ వేగంగా పొందడానికి లోకేషన్ అనుమతి ఇవ్వండి.',
      'permissionsAllow': 'అనుమతించు (Allow)',
      'permissionsSkip': 'తర్వాత (Skip)',
      // Screen specific texts
      'savedArticles': 'సేవ్ చేసిన వార్తలు',
      'noSavedArticles': 'సేవ్ చేసిన వార్తలు లేవు',
      'savedArticlesWillAppearHere': 'మీరు సేవ్ చేసిన వార్తలు ఇక్కడ కనిపిస్తాయి',
      'noArticlesInCategory': 'ఈ కేటగిరీలో వార్తలు లేవు',
      'noSavedArticlesInCategory': 'మీరు ఈ కేటగిరీలో ఎలాంటి వార్తలను సేవ్ చేయలేదు',
      'removedFromSaved': 'సేవ్ నుండి తీసివేయబడింది',
      'savedToBookmarks': 'సేవ్ చేయబడింది',
      'searchNews': 'వార్తలను వెతకండి...',
      'noResultsFound': 'ఫలితాలు కనుగొనబడలేదు',
      'noResultsMatchedQuery': 'మీ శోధనకు తగిన వార్తలు లేవు',
      // Actions & Articles
      'actionLike': 'లైక్',
      'actionDislike': 'డిస్‌లైక్',
      'actionSave': 'సేవ్',
      'actionShare': 'షేర్',
      'actionComment': 'కామెంట్',
      'actionFollow': 'ఫాలో',
      'publisherName': 'వారధి పబ్లిషర్',
      'specialNews': 'ప్రత్యేక వార్తలు',
      'readingArticle': 'చదువుతోంది...',
      'listenToArticle': 'వార్తను వినండి',
      'reelsSubtitle': 'ఈ రోజు ప్రధాన వార్తలు 60 సెకన్లలో... పూర్తి వివరాలు వినండి.',
      'typeComment': 'మీ కామెంట్ ఇక్కడ రాయండి...',
      'postComment': 'పోస్ట్',
      'topNews': 'ప్రధాన వార్తలు',
      'liveUpdate': 'లైవ్ అప్‌డేట్',
      'twoHoursAgo': '2 గంటల క్రితం',
      // Exit App
      'exitAppTitle': 'యాప్ నుండి నిష్క్రమించండి',
      'exitAppMessage': 'మీరు నిజంగా వారధి యాప్ నుండి నిష్క్రమించాలనుకుంటున్నారా?',
      'yes': 'అవును',
      'no': 'కాదు',
      // Profile extras
      'explore': 'అన్వేషించండి',
      'settings': 'సెట్టింగులు',
      'advertiseWithUs': 'మాతో ప్రకటన ఇవ్వండి',
      'newsPreferences': 'వార్తల అభిరుచులు',
      'privacyPolicy': 'గోప్యతా విధానం',
      'changePassword': 'పాస్‌వర్డ్ మార్చండి',
      'logout': 'లాగౌట్',
    },
    'en': {
      'profileTitle': 'Profile',
      'languageOption': 'Language',
      'darkMode': 'Dark Mode',
      'selectLanguage': 'Select Language',
      'signInSync': 'Sign in to sync your saved articles',
      // Nav bar
      'navHome': 'Home',
      'navReels': 'Reels',
      'navEpaper': 'E-paper',
      'navSaved': 'Saved',
      'navLocation': 'Local News',
      'navPostNews': 'Post News',
      'changeLocation': 'Change Location',
      'selectLocation': 'Select Location',
      'pleaseSelectLocation': 'Please select your area to see local news',
      // Categories
      'catLatest': 'Latest News',
      'catAP': 'Andhra Pradesh',
      'catTS': 'Telangana',
      'catNational': 'National',
      'catInternational': 'International',
      'catPolitics': 'Politics',
      'catBusiness': 'Business',
      'catSports': 'Sports',
      'catCinema': 'Cinema',
      'catTech': 'Technology',
      'catJobs': 'Education & Jobs',
      'catHealth': 'Health',
      'catAgriculture': 'Agriculture',
      'catSpiritual': 'Spiritual',
      'catVideos': 'Videos',
      'catPhotos': 'Photos',
      // Profile & Settings
      'guestUser': 'Guest User',
      'editPreferences': 'Edit Preferences',
      'pushNotifications': 'Push Notifications',
      'helpSupport': 'Help & Support',
      'aboutVaradhi': 'About Varadhi',
      'permissionsTitle': 'For your area news...',
      'permissionsDesc': 'Allow location permission to get fast breaking news alerts and latest news at your district and mandal level.',
      'permissionsAllow': 'Allow',
      'permissionsSkip': 'Skip',
      // Screen specific texts
      'savedArticles': 'Saved Articles',
      'noSavedArticles': 'No saved articles yet',
      'savedArticlesWillAppearHere': 'Articles you save will appear here',
      'noArticlesInCategory': 'No articles in this category',
      'noSavedArticlesInCategory': 'You haven\'t saved any articles in this category',
      'removedFromSaved': 'Removed from saved articles',
      'savedToBookmarks': 'Saved to bookmarks',
      'searchNews': 'Search news...',
      'noResultsFound': 'No results found',
      'noResultsMatchedQuery': 'No results matched your search query',
      // Actions & Articles
      'actionLike': 'Like',
      'actionDislike': 'Dislike',
      'actionSave': 'Save',
      'actionShare': 'Share',
      'actionComment': 'Comment',
      'actionFollow': 'Follow',
      'publisherName': 'Varadhi Publisher',
      'specialNews': 'Special News',
      'readingArticle': 'Reading...',
      'listenToArticle': 'Listen to news',
      'reelsSubtitle': 'Today\'s top news in 60 seconds... Listen for full details.',
      'typeComment': 'Type your comment here...',
      'postComment': 'Post',
      'topNews': 'Top News',
      'liveUpdate': 'LIVE UPDATE',
      'twoHoursAgo': '2 hours ago',
      // Exit App
      'exitAppTitle': 'Exit Vaaradhi?',
      'exitAppMessage': 'Are you sure you want to exit the app?',
      'yes': 'Yes',
      'no': 'No',
      // Profile extras
      'explore': 'Explore',
      'settings': 'Settings',
      'advertiseWithUs': 'Advertise with Us',
      'newsPreferences': 'News Preferences',
      'privacyPolicy': 'Privacy Policy',
      'changePassword': 'Change Password',
      'logout': 'Logout',
    },
    'hi': {
      'profileTitle': 'प्रोफ़ाइल',
      'languageOption': 'भाषा (Language)',
      'darkMode': 'डार्क मोड',
      'selectLanguage': 'भाषा चुनें',
      'signInSync': 'अपने सहेजे गए लेखों को सिंक करने के लिए साइन इन करें',
      // Nav bar
      'navHome': 'होम',
      'navReels': 'रील्स',
      'navEpaper': 'ई-पेपर',
      'navSaved': 'सेव्ड',
      'navLocation': 'स्थानीय समाचार',
      'navPostNews': 'न्यूज़ पोस्ट करें',
      'changeLocation': 'स्थान बदलें',
      'selectLocation': 'स्थान चुनें',
      'pleaseSelectLocation': 'स्थानीय समाचार देखने के लिए अपना क्षेत्र चुनें',
      // Categories
      'catLatest': 'ताज़ा ख़बरें',
      'catAP': 'आंध्र प्रदेश',
      'catTS': 'तेलंगाना',
      'catNational': 'राष्ट्रीय',
      'catInternational': 'अंतर्राष्ट्रीय',
      'catPolitics': 'राजनीति',
      'catBusiness': 'व्यापार',
      'catSports': 'खेल',
      'catCinema': 'सिनेमा',
      'catTech': 'तकनीकी',
      'catJobs': 'शिक्षा और नौकरियां',
      'catHealth': 'स्वास्थ्य',
      'catAgriculture': 'कृषि',
      'catSpiritual': 'आध्यात्मिक',
      'catVideos': 'वीडियो',
      'catPhotos': 'तस्वीरें',
      // Profile & Settings
      'guestUser': 'अतिथि उपयोगकर्ता (Guest)',
      'editPreferences': 'प्राथमिकताएं संपादित करें',
      'pushNotifications': 'पुश नोटिफिकेशन',
      'helpSupport': 'सहायता एवं समर्थन',
      'aboutVaradhi': 'वारधी के बारे में',
      'permissionsTitle': 'आपके क्षेत्र की खबरों के लिए...',
      'permissionsDesc': 'अपने जिले और मंडल स्तर पर ताज़ा खबरें और ब्रेकिंग न्यूज़ अलर्ट तेज़ी से प्राप्त करने के लिए स्थान की अनुमति दें।',
      'permissionsAllow': 'अनुमति दें (Allow)',
      'permissionsSkip': 'बाद में (Skip)',
      // Screen specific texts
      'savedArticles': 'सेव किए गए लेख',
      'noSavedArticles': 'अभी तक कोई लेख सेव नहीं किया गया',
      'savedArticlesWillAppearHere': 'आपके द्वारा सेव किए गए लेख यहां दिखाई देंगे',
      'noArticlesInCategory': 'इस श्रेणी में कोई खबर नहीं है',
      'noSavedArticlesInCategory': 'आपने इस श्रेणी में कोई लेख सेव नहीं किया है',
      'removedFromSaved': 'सेव से हटा दिया गया',
      'savedToBookmarks': 'सेव कर लिया गया',
      'searchNews': 'खबरें खोजें...',
      'noResultsFound': 'कोई परिणाम नहीं मिला',
      'noResultsMatchedQuery': 'आपकी खोज से मेल खाने वाले कोई परिणाम नहीं',
      // Actions & Articles
      'actionLike': 'पसंद',
      'actionDislike': 'नापसंद',
      'actionSave': 'सेव',
      'actionShare': 'शेयर',
      'actionComment': 'टिप्पणी',
      'actionFollow': 'फॉलो',
      'publisherName': 'वारधी पब्लिशर',
      'specialNews': 'विशेष समाचार',
      'readingArticle': 'पढ़ रहा है...',
      'listenToArticle': 'समाचार सुनें',
      'reelsSubtitle': 'आज की प्रमुख खबरें 60 सेकंड में... पूरी जानकारी सुनें।',
      'typeComment': 'अपनी टिप्पणी यहां लिखें...',
      'postComment': 'पोस्ट',
      'topNews': 'प्रमुख खबरें',
      'liveUpdate': 'लाइव अपडेट',
      'twoHoursAgo': '2 घंटे पहले',
      // Exit App
      'exitAppTitle': 'ऐप से बाहर निकलें',
      'exitAppMessage': 'क्या आप वाकई वारधी ऐप से बाहर निकलना चाहते हैं?',
      'yes': 'हाँ',
      'no': 'नहीं',
      // Profile extras
      'explore': 'अन्वेषण करें',
      'settings': 'सेटिंग्स',
      'advertiseWithUs': 'हमारे साथ विज्ञापन दें',
      'newsPreferences': 'समाचार प्राथमिकताएं',
      'privacyPolicy': 'गोपनीयता नीति',
      'changePassword': 'पासवर्ड बदलें',
      'logout': 'लॉग आउट',
    },
  };

  String _getValue(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? _localizedValues['te']![key]!;
  }

  // UI Getters
  String get profileTitle => _getValue('profileTitle');
  String get languageOption => _getValue('languageOption');
  String get darkMode => _getValue('darkMode');
  String get selectLanguage => _getValue('selectLanguage');
  String get signInSync => _getValue('signInSync');
  
  // Nav Bar Getters
  String get navHome => _getValue('navHome');
  String get navReels => _getValue('navReels');
  String get navEpaper => _getValue('navEpaper');
  String get navSaved => _getValue('navSaved');
  String get navLocation => _getValue('navLocation');
  String get navPostNews => _getValue('navPostNews');

  // Profile & Settings Getters
  String get guestUser => _getValue('guestUser');
  String get editPreferences => _getValue('editPreferences');
  String get pushNotifications => _getValue('pushNotifications');
  String get helpSupport => _getValue('helpSupport');
  String get aboutVaradhi => _getValue('aboutVaradhi');
  String get changeLocation => _getValue('changeLocation');
  String get selectLocation => _getValue('selectLocation');
  String get pleaseSelectLocation => _getValue('pleaseSelectLocation');

  // Permissions Getters
  String get permissionsTitle => _getValue('permissionsTitle');
  String get permissionsDesc => _getValue('permissionsDesc');
  String get permissionsAllow => _getValue('permissionsAllow');
  String get permissionsSkip => _getValue('permissionsSkip');

  // Screen Specific Texts
  String get savedArticles => _getValue('savedArticles');
  String get noSavedArticles => _getValue('noSavedArticles');
  String get savedArticlesWillAppearHere => _getValue('savedArticlesWillAppearHere');
  String get noArticlesInCategory => _getValue('noArticlesInCategory');
  String get noSavedArticlesInCategory => _getValue('noSavedArticlesInCategory');
  String get removedFromSaved => _getValue('removedFromSaved');
  String get savedToBookmarks => _getValue('savedToBookmarks');
  String get searchNews => _getValue('searchNews');
  String get noResultsFound => _getValue('noResultsFound');
  String get noResultsMatchedQuery => _getValue('noResultsMatchedQuery');

  // Actions & Reels Getters
  String get actionLike => _getValue('actionLike');
  String get actionDislike => _getValue('actionDislike');
  String get actionSave => _getValue('actionSave');
  String get actionShare => _getValue('actionShare');
  String get actionComment => _getValue('actionComment');
  String get actionFollow => _getValue('actionFollow');
  String get publisherName => _getValue('publisherName');
  String get specialNews => _getValue('specialNews');
  String get readingArticle => _getValue('readingArticle');
  String get listenToArticle => _getValue('listenToArticle');
  String get reelsSubtitle => _getValue('reelsSubtitle');
  String get typeComment => _getValue('typeComment');
  String get postComment => _getValue('postComment');
  String get topNews => _getValue('topNews');
  String get liveUpdate => _getValue('liveUpdate');
  String get twoHoursAgo => _getValue('twoHoursAgo');
  
  // Exit App
  String get exitAppTitle => _getValue('exitAppTitle');
  String get exitAppMessage => _getValue('exitAppMessage');
  String get yes => _getValue('yes');
  String get no => _getValue('no');
  
  // Profile extras
  String get explore => _getValue('explore');
  String get settings => _getValue('settings');
  String get advertiseWithUs => _getValue('advertiseWithUs');
  String get newsPreferences => _getValue('newsPreferences');
  String get privacyPolicy => _getValue('privacyPolicy');
  String get changePassword => _getValue('changePassword');
  String get logout => _getValue('logout');

  // Category Getters mapped out to list structure arrays
  List<String> get newsCategories => [
    _getValue('catLatest'), _getValue('catAP'), _getValue('catTS'),
    _getValue('catNational'), _getValue('catInternational'), _getValue('catPolitics'),
    _getValue('catBusiness'), _getValue('catSports'), _getValue('catCinema'),
    _getValue('catTech'), _getValue('catJobs'), _getValue('catHealth'),
    _getValue('catAgriculture'), _getValue('catSpiritual'), _getValue('catVideos'),
    _getValue('catPhotos')
  ];
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['te', 'en', 'hi'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
