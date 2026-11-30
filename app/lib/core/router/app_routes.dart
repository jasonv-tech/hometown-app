/// Typed route table (docs/04_navigation_and_routes).
/// `K-*` contractor, `C-*` consumer, `S-*` shared. Use `AppRoutes.x.path`.
enum AppRoutes {
  // Entry / onboarding / auth
  splash('/splash'),
  onboarding('/onboarding'),
  signIn('/auth/sign-in'),
  signUp('/auth/sign-up'),
  forgotPassword('/auth/forgot-password'),
  join('/join'),

  // Contractor shell (4 tabs)
  dash('/dash'),
  messages('/messages'),
  mySchedule('/my-schedule'),
  social('/social'),

  // Consumer shell (5 tabs)
  home('/home'),
  search('/search'),
  inbox('/inbox'),
  schedule('/schedule'),
  projects('/projects'),

  // Consumer: browse before/after work and book a similar service.
  discover('/discover'),
  discoverDetail('/discover/detail'),

  // Shared pushes
  customers('/customers'),
  // Contractor prospecting: find local businesses to sign up, then work the
  // list. Distinct from customers - these are pros, not clients.
  prospects('/prospects'),
  customerDetail('/customer/:id'),
  calendar('/calendar'),
  jobs('/jobs'),
  jobDetail('/job/:id'),
  estimates('/estimates'),
  estimateNew('/estimate/new'),
  estimateDetail('/estimate/:id'),
  invoices('/invoices'),
  invoiceNew('/invoice/new'),
  invoiceEdit('/invoice/:id/edit'),
  invoiceDetail('/invoice/:id'),
  receipts('/receipts'),
  receiptDetail('/receipt/:id'),
  mileage('/mileage'),
  mileageDetail('/mileage/:id'),
  threadDetail('/messages/:id'),
  settings('/settings'),
  // The add-ons Hometown serves (1.5.0); the pro's Store tab since 1.7.0.
  addOns('/store'),
  // The same store opened over a page or a sheet, with its back arrow.
  storeOver('/add-ons'),
  paywall('/paywall'),
  verification('/verification'),
  smsOptIn('/sms-opt-in'),
  editProfile('/account/edit'),
  phoneSettings('/settings/phone'),
  availabilityEditor('/settings/availability'),
  welcomeActions('/welcome-actions'),
  blockedUsers('/settings/blocked'),
  earnings('/earnings'),
  referrals('/referrals'),
  proposeService('/settings/propose-service'),
  notificationSettings('/settings/notifications'),
  notifications('/notifications'),
  alarm('/alarm/:id'),
  // Consumer detail pushes
  postDetail('/post/:id'),
  contractorDetail('/contractor/:id'),
  socialConnections('/social/connections'),
  socialSaved('/social/saved'),
  socialHashtag('/social/hashtag/:slug'),
  searchResults('/search/results'),
  scheduleDetail('/schedule/:id'),
  projectNew('/projects/new'),
  projectDetail('/projects/:id'),
  liveTracking('/track/:id')
  ;

  const AppRoutes(this.path);
  final String path;
}
