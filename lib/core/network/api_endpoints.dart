class ApiEndpoints {
  // Auth
  static const String register = 'auth/register/';
  static const String login = 'auth/login/';
  static const String refreshToken = 'auth/token/refresh/';
  static const String profile = 'auth/me/';
  static const String logout = 'auth/logout/';
  static const String changePassword = 'auth/password/change/';
  static const String passwordResetRequest = 'auth/password/reset/request/';
  static const String passwordResetVerify = 'auth/password/reset/verify/';
  static const String passwordResetConfirm = 'auth/password/reset/confirm/';
  static const String sessions = 'auth/sessions/';
  
  // User
  static const String userLocation = 'user/location/';
  static const String userPreferences = 'users/me/preferences/';
  
  // Public APIs
  static const String health = 'health/';
  static const String categories = 'categories/';
  static const String articleFeed = 'articles/feed/';
  static String articleDetail(String slug) => 'articles/$slug/';
  static const String featuredArticles = 'articles/featured/';
  static const String articleRecommendations = 'articles/recommendations/';
  static const String shortsFeed = 'articles/shorts-feed/';
  static const String videoFeed = 'articles/video-feed/';
  static const String liveNews = 'articles/live/';
  static const String blogs = 'articles/blogs/';
  static const String epapers = 'articles/epapers/';
  static const String unifiedFeed = 'feed/';
  static const String search = 'search/';
  static const String trendingSearches = 'search/trending/';
  static const String zeroResultsSearch = 'search/zero-results/';
  static const String posters = 'posters/';
  static const String randomQuotes = 'quotes/random/';
  static const String polls = 'polls/';
  static String pollDetail(String pollId) => 'polls/$pollId/';
  static String cmsPage(String slug) => 'cms/$slug/';
  static const String ads = 'ads/';
  static const String adsAreas = 'ads/areas/';
  static const String adsPricing = 'ads/pricing/';
  static const String adsBookings = 'ads/bookings/';
  static const String ugcFeed = 'ugc/feed/';
  static const String ugcSendOtp = 'ugc/send-otp/';
  static const String ugcVerifyOtp = 'ugc/verify-otp/';
}
