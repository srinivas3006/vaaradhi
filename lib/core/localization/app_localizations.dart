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
      'changeLocation': 'స్థలం మార్చండి',
      'selectLocation': 'స్థలాన్ని ఎంచుకోండి',
      'pleaseSelectLocation': 'స్థానిక వార్తలు చూడటానికి మీ ప్రాంతాన్ని ఎంచుకోండి',
      // Categories
      'feat3': 'ఆడియో ద్వారా వార్తలను వినండి',
      'feat4': 'ఈ-పేపర్ మరియు షార్ట్స్ (రీల్స్)',
      // Top News Feed
      'topNewsMain': 'మెయిన్',
      'topNewsLocal': 'లోకల్',
      'bottomNavHome': 'హోమ్',
      'bottomNavNews': 'న్యూస్',
      'bottomNavReload': 'రీలోడ్',
      'noArticlesFound': 'వార్తలు కనుగొనబడలేదు.',
      // Notifications
      'notificationsTitle': 'నోటిఫికేషన్స్',
      'markAllRead': 'అన్నీ చదివినట్లుగా మార్క్ చేయండి',
      'noNewNotifications': 'కొత్త నోటిఫికేషన్లు లేవు',
      'allCaughtUp': 'మీరు అన్నింటినీ చదివేశారు!',
      // Comments
      'discussion': 'చర్చ',
      'sortNewest': 'కొత్తవి',
      'sortPopular': 'ప్రముఖమైనవి',
      'typeCommentHint': 'కామెంట్ చేయండి',
      'actionReply': 'రిప్లై',
      // News Upload
      'dashboardTitle': 'డాష్‌బోర్డ్',
      'newsTitleLabel': 'వార్త శీర్షిక',
      'enterHeadlineHint': 'హెడ్‌లైన్‌ను నమోదు చేయండి...',
      'categoryLabel': 'కేటగిరీ',
      'districtLabel': 'జిల్లా',
      'uploadMediaTypeLabel': 'మీడియా రకాన్ని ఎంచుకోండి',
      'mediaImage': 'చిత్రం',
      'mediaVideo': 'వీడియో',
      'videoSelected': 'వీడియో ఎంచుకోబడింది',
      'clickToUploadVideo': 'వీడియోను అప్‌లోడ్ చేయడానికి క్లిక్ చేయండి',
      'clickToUploadPhoto': 'ఫోటోను అప్‌లోడ్ చేయడానికి క్లిక్ చేయండి',
      'videoFormatText': 'MP4, MOV 50MB వరకు',
      'photoFormatText': 'PNG, JPG 10MB వరకు',
      'contentAreaLabel': 'వార్త కంటెంట్',
      'writeNewsContentHint': 'వార్తల కంటెంట్‌ను ఇక్కడ వివరంగా రాయండి...',
      'submitNewsBtn': 'వార్తను పంపండి',
      'submissionGuidelines': 'సమర్పణ మార్గదర్శకాలు',
      'guidelinesText': '⚠️ వార్తలు అడ్మిన్ ఆమోదం పొందిన తర్వాత ప్రచురించబడతాయి\n• వార్తలు ధృవీకరించబడినవి మరియు ఖచ్చితమైనవి అని నిర్ధారించుకోండి.\n• రెచ్చగొట్టే లేదా పక్షపాత భాషను వాడకండి.\n• ఉత్తమ నాణ్యత గల మీడియాను అప్‌లోడ్ చేయండి.',
      'yourStatistics': 'మీ గణాంకాలు',
      'totalSubmitted': 'మొత్తం పంపినవి',
      'statusPending': 'పెండింగ్‌లో ఉన్నాయి',
      'statusPublished': 'ప్రచురించబడినవి',
      'statusRejected': 'తిరస్కరించబడినవి',
      'recentSubmissions': 'ఇటీవలి సమర్పణలు',
      'noNewsSubmitted': 'మీరు ఇంకా ఎలాంటి వార్తను సమర్పించలేదు.',
      'headOverToUpload': 'ప్రారంభించడానికి \'వార్తలు అప్‌లోడ్ చేయండి\' కి వెళ్లండి!',
      'postFirstNewsBtn': 'మీ మొదటి వార్తను పోస్ట్ చేయండి',
      'becomeReporterTitle': 'రిపోర్టర్‌గా మారండి',
      'needToSignUpDesc': 'స్థానిక వార్తలను పోస్ట్ చేయడానికి మరియు రివార్డ్‌లను పొందడానికి మీరు సైన్ అప్ చేయాలి.',
      'signUpRegisterBtn': 'సైన్ అప్ / రిజిస్టర్ చేయండి',
      'submittedForReviewTitle': 'సమీక్ష కోసం సమర్పించబడింది',
      'submittedForReviewDesc': 'మీ వార్త సమీక్షకు పంపబడింది.',
      'okBtn': 'సరే',
      // Epaper
      'epaperTitle': 'ఈ-పేపర్',
      'noPagesFound': 'ఈ ఎడిషన్ కోసం ఎలాంటి పేజీలు కనుగొనబడలేదు',
      'pageText': 'పేజీ',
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
      // Help & Support missing
      'faq1Q': 'నా ఖాతాను ఎలా అప్‌డేట్ చేయాలి?',
      'faq1A': 'మీ ప్రొఫైల్ సెక్షన్ నుండి మార్పులు చేయవచ్చు.',
      'faq2Q': 'వార్తలను ఎలా సేవ్ చేయాలి?',
      'faq2A': 'వార్త క్రింద ఉన్న బుక్‌మార్క్ చిహ్నాన్ని నొక్కండి.',
      'faq3Q': 'యాప్ ఫీచర్స్‌లో ఏమైనా సమస్యలు ఉంటే?',
      'faq3A': 'మమ్మల్ని సంప్రదించండి, మేము దాన్ని పరిష్కరిస్తాము.',
      'faq4Q': 'నాకు నచ్చిన వార్తలను ఎలా పంచుకోవాలి?',
      'faq4A': 'షేర్ బటన్ ఉపయోగించి మీ స్నేహితులతో పంచుకోవచ్చు.',
      'faqTitle': 'తరచుగా అడిగే ప్రశ్నలు (FAQs)',
      'contactUs': 'మమ్మల్ని సంప్రదించండి (Contact Us)',
      // About Screen missing
      'appTitleDesc': 'మీ స్థానిక మరియు ప్రపంచ వార్తల కోసం నమ్మకమైన వేదిక.',
      'appVersion': 'వెర్షన్',
      'ourMissionTitle': 'మా లక్ష్యం',
      'ourMissionDesc': 'మీ చుట్టూ జరుగుతున్న తాజా విషయాలను వెంటనే మీకు చేరవేయడమే మా లక్ష్యం. ఎప్పటికప్పుడు అప్‌డేటెడ్ న్యూస్, నిష్పక్షపాత విశ్లేషణ, మరియు మీ కమ్యూనిటీతో మిమ్మల్ని కనెక్ట్ చేస్తాము.',
      'featuresTitle': 'ఫీచర్లు',
      'feat1': 'తక్షణ బ్రేకింగ్ న్యూస్ అలర్ట్స్',
      'feat2': 'మీ ఆసక్తి ఆధారంగా వార్తలు',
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
      // Auth / Signup
      'signUpTitle': 'కొత్త ఖాతాను సృష్టించండి',
      'signUpSubtitle': 'మీ ప్రాంతీయ వార్తల కోసం రిజిస్టర్ అవ్వండి\nవారధి వార్తా ప్రతినిధిగా మారండి!',
      'fullNameLabel': 'పూర్తి పేరు',
      'nameHint': 'మీ పేరును నమోదు చేయండి',
      'mobileLabel': 'మొబైల్ సంఖ్య',
      'mobileHint': 'మీ మొబైల్ నంబర్ ఇక్కడ ఇవ్వండి',
      'sendOtpBtn': 'ఓటిపి పంపండి',
      'enterOtpLabel': 'మేము పంపిన 4-అంకెల OTP కోడ్ను నమోదు చేయండి',
      'verifyBtn': 'ధృవీకరించండి',
      'goBackBtn': 'వెనక్కి వెళ్ళండి',
      'fillAllFieldsError': 'దయచేసి అన్ని ఫీల్డ్‌లను పూరించండి',
      // Additional Profile
      'becomeReporter': 'రిపోర్టర్‌గా మారండి / సైన్ అప్ చేయండి',
      'uploadNews': 'వార్తలు అప్‌లోడ్ చేయండి',
      'submitReport': 'రిపోర్ట్ సమర్పించండి',
      'changeNewsInterests': 'మీకు ఇష్టమైన వార్తా విభాగాలను మార్చుకోండి',
      'viewBookmarkedArticles': 'మీరు సేవ్ చేసిన వ్యాసాలను చూడండి',
      'toggleDarkTheme': 'యాప్ అంతటా డార్క్ థీమ్‌ను మార్చండి',
      'general': 'సాధారణం',
      'logout': 'లాగ్ అవుట్',
      'footerText': 'వారధి v1.0.0\nగోప్యతా విధానం • సేవా నిబంధనలు',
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
      'changeLocation': 'Change Location',
      'selectLocation': 'Select Location',
      'pleaseSelectLocation': 'Please select your area to see local news',
      // Categories
      'feat3': 'Text-to-speech audio reader',
      'feat4': 'E-paper and Shorts (Reels)',
      // Top News Feed
      'topNewsMain': 'Main',
      'topNewsLocal': 'Local',
      'bottomNavHome': 'Home',
      'bottomNavNews': 'News',
      'bottomNavReload': 'Reload',
      'noArticlesFound': 'No articles found.',
      // Notifications
      'notificationsTitle': 'Notifications',
      'markAllRead': 'Mark all read',
      'noNewNotifications': 'No new notifications',
      'allCaughtUp': 'You are all caught up!',
      // Comments
      'discussion': 'Discussion',
      'sortNewest': 'Newest',
      'sortPopular': 'Popular',
      'typeCommentHint': 'Type your comment...',
      'actionReply': 'Reply',
      // News Upload
      'dashboardTitle': 'Dashboard',
      'newsTitleLabel': 'News Title',
      'enterHeadlineHint': 'Enter headline...',
      'categoryLabel': 'Category',
      'districtLabel': 'District',
      'uploadMediaTypeLabel': 'Upload Media Type',
      'mediaImage': 'Image',
      'mediaVideo': 'Video',
      'videoSelected': 'Video Selected',
      'clickToUploadVideo': 'Click to upload video file',
      'clickToUploadPhoto': 'Click to upload photo',
      'videoFormatText': 'MP4, MOV up to 50MB',
      'photoFormatText': 'PNG, JPG up to 10MB',
      'contentAreaLabel': 'Content Area',
      'writeNewsContentHint': 'Write the news content here in detail...',
      'submitNewsBtn': 'Submit News',
      'submissionGuidelines': 'Submission Guidelines',
      'guidelinesText': '⚠️ News will be published after admin approval\n• Ensure the news is verified and accurate.\n• Avoid using provocative or biased language.\n• Upload high-quality media for better visibility.',
      'yourStatistics': 'Your Statistics',
      'totalSubmitted': 'Total Submitted',
      'statusPending': 'Pending',
      'statusPublished': 'Published',
      'statusRejected': 'Rejected',
      'recentSubmissions': 'Recent Submissions',
      'noNewsSubmitted': 'You haven\'t submitted any news yet.',
      'headOverToUpload': 'Head over to \'Upload News\' to get started!',
      'postFirstNewsBtn': 'Post your first news',
      'becomeReporterTitle': 'Become a Reporter',
      'needToSignUpDesc': 'You need to sign up to post local news and earn rewards.',
      'signUpRegisterBtn': 'Sign Up / Register',
      'submittedForReviewTitle': 'Submitted for review',
      'submittedForReviewDesc': 'Your news has been submitted for review.',
      'okBtn': 'OK',
      // Epaper
      'epaperTitle': 'E-Paper',
      'noPagesFound': 'No pages found for this edition',
      'pageText': 'Page',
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
      // Help & Support missing
      'faq1Q': 'How to update my account?',
      'faq1A': 'You can make changes from your profile section.',
      'faq2Q': 'How to save news?',
      'faq2A': 'Tap the bookmark icon below the news.',
      'faq3Q': 'What if there are issues with app features?',
      'faq3A': 'Contact us, we will resolve it.',
      'faq4Q': 'How to share news I like?',
      'faq4A': 'You can share with friends using the share button.',
      'faqTitle': 'Frequently Asked Questions (FAQs)',
      'contactUs': 'Contact Us',
      // About Screen missing
      'appTitleDesc': 'Your trusted platform for local and global news.',
      'appVersion': 'Version',
      'ourMissionTitle': 'Our Mission',
      'ourMissionDesc': 'Our mission is to bring you the latest happenings around you instantly. We connect you with updated news, unbiased analysis, and your community.',
      'featuresTitle': 'Features',
      'feat1': 'Instant breaking news alerts',
      'feat2': 'News based on your interests',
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
      // Auth / Signup
      'signUpTitle': 'Create a new account',
      'signUpSubtitle': 'Register for your regional news\nBecome a Varadhi news representative!',
      'fullNameLabel': 'Full Name',
      'nameHint': 'Enter your name',
      'mobileLabel': 'Mobile Number',
      'mobileHint': 'Enter your mobile number here',
      'sendOtpBtn': 'Send OTP',
      'enterOtpLabel': 'Enter the 4-digit OTP code we sent',
      'verifyBtn': 'Verify',
      'goBackBtn': 'Go Back',
      'fillAllFieldsError': 'Please fill all fields',
      // Additional Profile
      'becomeReporter': 'Become a Reporter / Sign Up',
      'uploadNews': 'Upload News',
      'submitReport': 'Submit Report',
      'changeNewsInterests': 'Change your news category interests',
      'viewBookmarkedArticles': 'View your bookmarked articles',
      'toggleDarkTheme': 'Toggle dark theme across the app',
      'general': 'General',
      'logout': 'Logout',
      'footerText': 'Varadhi v1.0.0\nPrivacy Policy • Terms of Service',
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
      // Auth / Signup
      'signUpTitle': 'नया खाता बनाएँ',
      'signUpSubtitle': 'अपने क्षेत्रीय समाचार के लिए पंजीकरण करें\nवारधी समाचार प्रतिनिधि बनें!',
      'fullNameLabel': 'पूरा नाम',
      'nameHint': 'अपना नाम दर्ज करें',
      'mobileLabel': 'मोबाइल नंबर',
      'mobileHint': 'अपना मोबाइल नंबर यहां दर्ज करें',
      'sendOtpBtn': 'OTP भेजें',
      'enterOtpLabel': 'हमारे द्वारा भेजा गया 4-अंकीय OTP कोड दर्ज करें',
      'verifyBtn': 'सत्यापित करें',
      'goBackBtn': 'वापस जाएँ',
      'fillAllFieldsError': 'कृपया सभी फ़ील्ड भरें',
      // Additional Profile
      'becomeReporter': 'रिपोर्टर बनें / साइन अप करें',
      'uploadNews': 'समाचार अपलोड करें',
      'submitReport': 'रिपोर्ट सबमिट करें',
      'changeNewsInterests': 'अपनी समाचार श्रेणी की रुचियां बदलें',
      'viewBookmarkedArticles': 'अपने बुकमार्क किए गए लेख देखें',
      'toggleDarkTheme': 'पूरे ऐप में डार्क थीम टॉगल करें',
      'general': 'सामान्य',
      'logout': 'लॉग आउट',
      'footerText': 'वारधी v1.0.0\nगोपनीयता नीति • सेवा की शर्तें',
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

  // Help & Support Getters
  String get faq1Q => _getValue('faq1Q');
  String get faq1A => _getValue('faq1A');
  String get faq2Q => _getValue('faq2Q');
  String get faq2A => _getValue('faq2A');
  String get faq3Q => _getValue('faq3Q');
  String get faq3A => _getValue('faq3A');
  String get faq4Q => _getValue('faq4Q');
  String get faq4A => _getValue('faq4A');
  String get faqTitle => _getValue('faqTitle');
  String get contactUs => _getValue('contactUs');

  // About Screen Getters
  String get appTitleDesc => _getValue('appTitleDesc');
  String get appVersion => _getValue('appVersion');
  String get ourMissionTitle => _getValue('ourMissionTitle');
  String get ourMissionDesc => _getValue('ourMissionDesc');
  String get featuresTitle => _getValue('featuresTitle');
  String get feat1 => _getValue('feat1');
  String get feat2 => _getValue('feat2');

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

  // Auth / Signup Getters
  String get signUpTitle => _getValue('signUpTitle');
  String get signUpSubtitle => _getValue('signUpSubtitle');
  String get fullNameLabel => _getValue('fullNameLabel');
  String get nameHint => _getValue('nameHint');
  String get mobileLabel => _getValue('mobileLabel');
  String get mobileHint => _getValue('mobileHint');
  String get sendOtpBtn => _getValue('sendOtpBtn');
  String get enterOtpLabel => _getValue('enterOtpLabel');
  String get verifyBtn => _getValue('verifyBtn');
  String get goBackBtn => _getValue('goBackBtn');
  String get fillAllFieldsError => _getValue('fillAllFieldsError');

  // Additional Profile Getters
  String get becomeReporter => _getValue('becomeReporter');
  String get uploadNews => _getValue('uploadNews');
  String get submitReport => _getValue('submitReport');
  String get changeNewsInterests => _getValue('changeNewsInterests');
  String get viewBookmarkedArticles => _getValue('viewBookmarkedArticles');
  String get toggleDarkTheme => _getValue('toggleDarkTheme');
  String get feat3 => _getValue('feat3');
  String get feat4 => _getValue('feat4');

  // Top News Feed
  String get topNewsMain => _getValue('topNewsMain');
  String get topNewsLocal => _getValue('topNewsLocal');
  String get bottomNavHome => _getValue('bottomNavHome');
  String get bottomNavNews => _getValue('bottomNavNews');
  String get bottomNavReload => _getValue('bottomNavReload');
  String get noArticlesFound => _getValue('noArticlesFound');

  // Notifications
  String get notificationsTitle => _getValue('notificationsTitle');
  String get markAllRead => _getValue('markAllRead');
  String get noNewNotifications => _getValue('noNewNotifications');
  String get allCaughtUp => _getValue('allCaughtUp');

  // Comments
  String get discussion => _getValue('discussion');
  String get sortNewest => _getValue('sortNewest');
  String get sortPopular => _getValue('sortPopular');
  String get typeCommentHint => _getValue('typeCommentHint');
  String get actionReply => _getValue('actionReply');
  String get general => _getValue('general');
  String get logout => _getValue('logout');
  String get footerText => _getValue('footerText');

  // News Upload
  String get dashboardTitle => _getValue('dashboardTitle');
  String get newsTitleLabel => _getValue('newsTitleLabel');
  String get enterHeadlineHint => _getValue('enterHeadlineHint');
  String get categoryLabel => _getValue('categoryLabel');
  String get districtLabel => _getValue('districtLabel');
  String get uploadMediaTypeLabel => _getValue('uploadMediaTypeLabel');
  String get mediaImage => _getValue('mediaImage');
  String get mediaVideo => _getValue('mediaVideo');
  String get videoSelected => _getValue('videoSelected');
  String get clickToUploadVideo => _getValue('clickToUploadVideo');
  String get clickToUploadPhoto => _getValue('clickToUploadPhoto');
  String get videoFormatText => _getValue('videoFormatText');
  String get photoFormatText => _getValue('photoFormatText');
  String get contentAreaLabel => _getValue('contentAreaLabel');
  String get writeNewsContentHint => _getValue('writeNewsContentHint');
  String get submitNewsBtn => _getValue('submitNewsBtn');
  String get submissionGuidelines => _getValue('submissionGuidelines');
  String get guidelinesText => _getValue('guidelinesText');
  String get yourStatistics => _getValue('yourStatistics');
  String get totalSubmitted => _getValue('totalSubmitted');
  String get statusPending => _getValue('statusPending');
  String get statusPublished => _getValue('statusPublished');
  String get statusRejected => _getValue('statusRejected');
  String get recentSubmissions => _getValue('recentSubmissions');
  String get noNewsSubmitted => _getValue('noNewsSubmitted');
  String get headOverToUpload => _getValue('headOverToUpload');
  String get postFirstNewsBtn => _getValue('postFirstNewsBtn');
  String get becomeReporterTitle => _getValue('becomeReporterTitle');
  String get needToSignUpDesc => _getValue('needToSignUpDesc');
  String get signUpRegisterBtn => _getValue('signUpRegisterBtn');
  String get submittedForReviewTitle => _getValue('submittedForReviewTitle');
  String get submittedForReviewDesc => _getValue('submittedForReviewDesc');
  String get okBtn => _getValue('okBtn');

  // Epaper
  String get epaperTitle => _getValue('epaperTitle');
  String get noPagesFound => _getValue('noPagesFound');
  String get pageText => _getValue('pageText');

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
