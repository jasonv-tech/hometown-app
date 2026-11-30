/// All API paths in one place (docs/18_backend_integration). Most of these
/// already exist on the Laravel backend; a few thin endpoints (estimator,
/// quotes, invoices, magic-links, verification, phone settings) are added in
/// Phase D.
abstract final class ApiEndpoints {
  // Auth (exists)
  static const String register = '/api/register';
  static const String login = '/api/login';
  static const String google = '/api/auth/google';
  static const String apple = '/api/auth/apple';
  static const String logout = '/api/logout';
  static const String me = '/api/user';
  static const String profile = '/api/user/profile';
  static const String userSettings = '/api/user/settings';
  static const String profileCompleteness = '/api/profile/completeness';
  static const String becomeContractor = '/api/profile/become-contractor';
  static const String avatar = '/api/user/avatar';
  static const String password = '/api/user/password';
  static const String accountDelete = '/api/user/account';
  static const String passwordSendCode = '/api/password/send-code';
  static const String passwordVerifyCode = '/api/password/verify-code';

  // Sync (Phase C)
  static const String syncAll = '/api/sync/all';

  // What the app may show and do, decided by the server (1.5.0).
  static const String capabilities = '/api/app/capabilities';
  static const String versionPolicy = '/api/app/version-policy';
  static const String plugins = '/api/app/plugins';
  static const String homeTiles = '/api/app/home-tiles';
  static String pluginActivate(String slug) => '/api/app/plugins/$slug/activate';
  static String pluginDeactivate(String slug) =>
      '/api/app/plugins/$slug/deactivate';
  static const String appCredits = '/api/app/credits';
  static const String jobs = '/api/jobs';
  static String jobPhotos(String clientId) => '/api/jobs/$clientId/photos';
  static String jobShowcase(String clientId) => '/api/jobs/$clientId/showcase';
  static String jobPhoto(String clientId, int photoId) =>
      '/api/jobs/$clientId/photos/$photoId';
  // Free-text message → structured job fields for the New Job form.
  static const String jobParseText = '/api/jobs/parse-text';
  // The How To Guide button: what the work involves, plus a low and high the
  // pricing engine computed rather than the model recalled.
  static const String jobHowTo = '/api/jobs/how-to';
  static const String punchListParsePhoto = '/api/punch-list/parse-photo';
  static const String customers = '/api/customers';

  // Devices + subscription (Phase C)
  static const String devicesRegister = '/api/devices/register';
  static String deviceDelete(String token) => '/api/devices/$token';
  static const String subscription = '/api/subscription';
  static const String promoRedeem = '/api/app/promo/redeem';

  // Contractor prospecting (Google Places live + our own status/notes)
  static const String prospectSearch = '/api/app/prospects/search';
  static const String prospects = '/api/app/prospects';
  static String prospect(int id) => '/api/app/prospects/$id';
  static String prospectNotes(int id) => '/api/app/prospects/$id/notes';
  static const String feedback = '/api/app/feedback';
  static const String referral = '/api/app/referral';

  // Estimator + estimates (Phase D)
  static const String estimatorPhoto = '/api/estimator/photo';
  static const String quotes = '/api/quotes';
  static String quote(String id) => '/api/quotes/$id';
  static String quoteSend(String id) => '/api/quotes/$id/send';

  // Invoices (Phase D)
  static const String invoices = '/api/invoices';
  static String invoice(String id) => '/api/invoices/$id';
  static String invoiceSend(String id) => '/api/invoices/$id/send';

  // Receipts + mileage sync (Phase D)
  static const String receiptsMeta = '/api/receipts';
  static String receiptPhoto(String clientId) =>
      '/api/receipts/$clientId/photo';
  static const String mileageMeta = '/api/mileage';

  // AI structuring of receipt OCR text (vendor/total/items/category).
  static const String receiptParse = '/api/receipts/parse';

  // Magic links (Phase D)
  static const String magicLinks = '/api/magic-links';
  static String magicLink(String token) => '/api/magic-links/$token';

  // Maps proxy (Google Places/Geocoding/Static Maps; key stays server-side)
  static const String placesAutocomplete = '/api/app/places/autocomplete';
  static String placeDetails(String placeId) => '/api/app/places/$placeId';
  static const String geocode = '/api/app/geocode';
  static const String staticMap = '/api/app/staticmap';
  static const String routeMap = '/api/app/routemap';
  // Driving route polyline for the interactive Google Map (Uber-style).
  static const String directions = '/api/app/directions';

  // Live en-route appointment tracking (Uber-style)
  static String appointmentTracking(String id) =>
      '/api/app/appointments/$id/tracking';

  // Contractor availability + merged calendar feed (dynamic agenda)
  static const String contractorAvailability = '/api/contractor/availability';
  static const String contractorCalendarEvents =
      '/api/contractor/calendar/events';

  // Chat (exists)
  static const String chats = '/api/chats';
  static const String chatDirectMessage = '/api/chats/direct-message';
  static const String chatStartSms = '/api/chats/start-sms';
  static String chat(String id) => '/api/chats/$id';
  static String chatMessages(String threadId) =>
      '/api/chats/$threadId/messages';
  static String chatDeleteMessage(String threadId, String messageId) =>
      '/api/chats/$threadId/messages/$messageId';
  static String chatDelete(String threadId) => '/api/chats/$threadId';
  static String chatHasNew(String threadId, int lastId) =>
      '/api/chats/$threadId/has-new/$lastId';
  static String chatAiStatus(String id) => '/api/chats/$id/ai-status';
  static String chatAiActive(String id) => '/api/chats/$id/ai-active';
  static String chatPulse(String id) => '/api/chats/$id/pulse';
  static String chatTyping(String id) => '/api/chats/$id/typing';
  static String chatRead(String id) => '/api/chats/$id/read';

  // Appointments (exists)
  // Consumer projects (docs C-04)
  static const String projects = '/api/projects';
  static const String projectsPlan = '/api/projects/plan';
  static String project(int id) => '/api/projects/$id';
  static String projectSteps(int id) => '/api/projects/$id/steps';
  static String projectStep(int id, int stepId) =>
      '/api/projects/$id/steps/$stepId';

  static const String appointments = '/api/appointments';
  static const String appointmentQuickBook = '/api/appointments/quick-book';

  // Pro-to-pro job referrals
  static String jobReferralNearby(String appointmentId) =>
      '/api/app/job-referrals/$appointmentId/nearby-pros';
  static const String jobReferrals = '/api/app/job-referrals';
  // Pros kept at hand for referrals, found by name wherever they work.
  static const String prosSearch = '/api/app/pros/search';
  static const String proFavorites = '/api/app/pro-favorites';
  static String proFavorite(int companyId) =>
      '/api/app/pro-favorites/$companyId';

  /// No pro nearby is signed up: hand the job to the team to place by hand.
  static const String jobReferralToStaff = '/api/app/job-referrals/to-staff';
  // Answering one. These lived on the web portal only, so a pro handed a job
  // on their phone had to open a browser to take it.
  static const String jobReferralInbox = '/api/app/job-referrals/inbox';
  static String jobReferralAccept(int id) =>
      '/api/app/job-referrals/$id/accept';
  static String jobReferralDecline(int id) =>
      '/api/app/job-referrals/$id/decline';

  /// What the pro owes, or is owed, for referred jobs.
  static const String jobReferralSettlements =
      '/api/app/job-referrals/settlements';

  /// "Propose a service": the form's choices and the pro's own requests.
  static const String serviceRequests = '/api/app/service-requests';
  static String appointment(String id) => '/api/appointments/$id';
  static String appointmentCancel(String id) => '/api/appointments/$id/cancel';
  static String appointmentReschedule(String id) =>
      '/api/appointments/$id/reschedule';
  static String appointmentRate(String id) => '/api/appointments/$id/rate';

  // Social feed (exists)
  static const String socialFeed = '/api/social/feed';
  static const String socialPosts = '/api/social/posts';
  static String socialPost(String id) => '/api/social/posts/$id';
  static String socialPostComments(String id) =>
      '/api/social/posts/$id/comments';
  static String socialPostCommentDelete(String postId, String commentId) =>
      '/api/social/posts/$postId/comments/$commentId';
  static String socialPostReactions(String id) =>
      '/api/social/posts/$id/reactions';
  static String socialPostReaction(String id, String kind) =>
      '/api/social/posts/$id/reactions/$kind';
  static String socialPostShare(String id) => '/api/social/posts/$id/share';
  static String socialUserProfile(String id) => '/api/social/users/$id/profile';
  static String socialUserPortfolio(String id) =>
      '/api/social/users/$id/portfolio';
  static String socialUserPosts(String id) => '/api/social/users/$id/posts';
  static String socialUserFollow(String id) => '/api/social/users/$id/follow';
  static String socialUserFollowers(String id) =>
      '/api/social/users/$id/followers';
  static String socialUserFollowing(String id) =>
      '/api/social/users/$id/following';
  static const String socialMeProfile = '/api/social/me/profile';
  static const String socialMeCover = '/api/social/me/cover';
  static const String socialSearch = '/api/social/search';
  static const String socialTrendingHashtags = '/api/social/hashtags/trending';
  static String socialHashtagPosts(String slug) =>
      '/api/social/hashtags/$slug/posts';

  // Social graph (blocks, saves, connections) — added jun 2026.
  static String socialUserBlock(String id) => '/api/social/users/$id/block';
  static const String socialMeBlocks = '/api/social/me/blocks';
  static String socialPostSave(String id) => '/api/social/posts/$id/save';
  static const String socialMeSaved = '/api/social/me/saved';
  static String socialConnectionRequest(String userId) =>
      '/api/social/connections/$userId';
  static const String socialConnections = '/api/social/connections';
  static const String socialConnectionRequests =
      '/api/social/connections/requests';
  static String socialConnectionAccept(int id) =>
      '/api/social/connections/$id/accept';
  static String socialConnectionDecline(int id) =>
      '/api/social/connections/$id';

  static const String moderationReports = '/api/moderation/reports';

  // Verification (Phase D)
  static const String verificationSubmit = '/api/verification/submit';
  static const String verificationStatus = '/api/verification/status';
  static const String smsOptIn = '/api/sms/opt-in';

  // Phone / business line settings (Phase D)
  static const String phoneSettings = '/api/settings/phone';

  // In-app notifications (exists)
  static const String notifications = '/api/notifications';
  static String notificationRead(String id) => '/api/notifications/$id/read';
  static const String notificationsReadAll = '/api/notifications/read-all';
}
