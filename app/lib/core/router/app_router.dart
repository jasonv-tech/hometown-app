import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/router/bottom_nav_shell.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/features/account/presentation/edit_profile_page.dart';
import 'package:hometown_workforce/features/ai_estimator/presentation/new_estimate_page.dart';
import 'package:hometown_workforce/features/auth/presentation/forgot_password_page.dart';
import 'package:hometown_workforce/features/auth/presentation/sign_in_page.dart';
import 'package:hometown_workforce/features/auth/presentation/sign_up_page.dart';
import 'package:hometown_workforce/features/availability/presentation/availability_editor_page.dart';
import 'package:hometown_workforce/features/calendar/presentation/contractor_schedule_page.dart';
import 'package:hometown_workforce/features/customers/presentation/customer_detail_page.dart';
import 'package:hometown_workforce/features/customers/presentation/customers_page.dart';
import 'package:hometown_workforce/features/discover/data/discover_repository.dart';
import 'package:hometown_workforce/features/discover/presentation/before_after_detail_page.dart';
import 'package:hometown_workforce/features/discover/presentation/discover_page.dart';
import 'package:hometown_workforce/features/earnings/presentation/earnings_page.dart';
import 'package:hometown_workforce/features/estimates/presentation/estimate_detail_page.dart';
import 'package:hometown_workforce/features/estimates/presentation/estimates_page.dart';
import 'package:hometown_workforce/features/home_consumer/presentation/consumer_home_page.dart';
import 'package:hometown_workforce/features/home_consumer/presentation/consumer_projects_page.dart';
import 'package:hometown_workforce/features/home_consumer/presentation/consumer_schedule_page.dart';
import 'package:hometown_workforce/features/home_contractor/presentation/contractor_dashboard_page.dart';
import 'package:hometown_workforce/features/home_contractor/presentation/contractor_social_page.dart';
import 'package:hometown_workforce/features/home_contractor/presentation/welcome_actions_page.dart';
import 'package:hometown_workforce/features/invoices/data/invoices_repository.dart';
import 'package:hometown_workforce/features/invoices/presentation/invoice_detail_page.dart';
import 'package:hometown_workforce/features/invoices/presentation/invoice_editor_page.dart';
import 'package:hometown_workforce/features/invoices/presentation/invoices_page.dart';
import 'package:hometown_workforce/features/jobs/presentation/job_detail_page.dart';
import 'package:hometown_workforce/features/jobs/presentation/jobs_page.dart';
import 'package:hometown_workforce/features/messenger/presentation/messages_page.dart';
import 'package:hometown_workforce/features/messenger/presentation/thread_detail_page.dart';
import 'package:hometown_workforce/features/mileage/presentation/mileage_detail_page.dart';
import 'package:hometown_workforce/features/mileage/presentation/mileage_page.dart';
import 'package:hometown_workforce/features/notifications/presentation/alarm_page.dart';
import 'package:hometown_workforce/features/notifications/presentation/notification_settings_page.dart';
import 'package:hometown_workforce/features/notifications/presentation/notifications_page.dart';
import 'package:hometown_workforce/features/onboarding/presentation/onboarding_flow.dart';
import 'package:hometown_workforce/features/profiles/presentation/contractor_profile_page.dart';
import 'package:hometown_workforce/features/projects/presentation/new_project_page.dart';
import 'package:hometown_workforce/features/projects/presentation/project_detail_page.dart';
import 'package:hometown_workforce/features/prospects/presentation/prospects_page.dart';
import 'package:hometown_workforce/features/receipts/presentation/receipt_detail_page.dart';
import 'package:hometown_workforce/features/receipts/presentation/receipts_page.dart';
import 'package:hometown_workforce/features/referrals/presentation/referrals_page.dart';
import 'package:hometown_workforce/features/settings/presentation/propose_service_page.dart';
import 'package:hometown_workforce/features/schedule/presentation/appointment_detail_page.dart';
import 'package:hometown_workforce/features/search/presentation/consumer_search_page.dart';
import 'package:hometown_workforce/features/search/presentation/search_results_page.dart';
import 'package:hometown_workforce/features/settings/presentation/blocked_users_page.dart';
import 'package:hometown_workforce/features/settings/presentation/phone_settings_page.dart';
import 'package:hometown_workforce/features/store/presentation/add_ons_page.dart';
import 'package:hometown_workforce/features/settings/presentation/settings_page.dart';
import 'package:hometown_workforce/features/social/presentation/connections_page.dart';
import 'package:hometown_workforce/features/social/presentation/hashtag_feed_page.dart';
import 'package:hometown_workforce/features/social/presentation/post_detail_page.dart';
import 'package:hometown_workforce/features/social/presentation/saved_posts_page.dart';
import 'package:hometown_workforce/features/subscription/presentation/paywall_page.dart';
import 'package:hometown_workforce/features/tracking/presentation/live_tracking_page.dart';
import 'package:hometown_workforce/features/verification/presentation/sms_opt_in_page.dart';
import 'package:hometown_workforce/features/verification/presentation/verification_wizard.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

final _rootKey = rootNavigatorKey;

/// The root navigator, for the dialogs the app shows over any page.
final rootNavigatorKey = GlobalKey<NavigatorState>();
final _contractorShellKey = GlobalKey<NavigatorState>();
final _consumerShellKey = GlobalKey<NavigatorState>();

/// Flips true once the branded splash has shown long enough to play its
/// entrance — the redirect holds on `/splash` until then so the animation is
/// actually seen (advanced-app feel), not skipped by instant routing.
final _splashHeld = ValueNotifier<bool>(false);

// Exposes a public notify() since notifyListeners() is protected.
class _SurfaceRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

/// The app router. Two StatefulShellRoutes (contractor / consumer) plus shared
/// pushes. The top-level redirect implements the no-login-on-open and
/// onboarding gate from docs/04 + docs/06 (Rule 1).
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  // Re-run the redirect on surface change so the shell flips with the theme
  // (app.dart watches the surface); otherwise a non-navigating switch desyncs.
  final surfaceRefresh = _SurfaceRefreshNotifier();
  ref.listen(activeSurfaceProvider, (_, _) => surfaceRefresh.notify());
  ref.onDispose(surfaceRefresh.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: AppRoutes.splash.path,
    refreshListenable: Listenable.merge([_splashHeld, surfaceRefresh]),
    redirect: (context, state) {
      final onboarded = ref.read(onboardingStatusProvider);
      final signedIn = ref.read(isSignedInProvider);
      final surface = ref.read(activeSurfaceProvider);

      // A platform deep link can arrive as a raw URI (hometownwf://contractor/2
      // or https://myhomet.com/app/...). GoRouter would 404 on the literal —
      // normalize it to the in-app path so external links resolve.
      final rawUri = state.uri;
      if (rawUri.scheme == 'hometownwf') {
        final p = '/${rawUri.host}${rawUri.path}'.replaceAll('//', '/');
        final q = rawUri.hasQuery ? '?${rawUri.query}' : '';
        if (p.length > 1) return '$p$q';
      } else if ((rawUri.scheme == 'http' || rawUri.scheme == 'https') &&
          rawUri.path.startsWith('/app')) {
        final p = rawUri.path.substring('/app'.length);
        final q = rawUri.hasQuery ? '?${rawUri.query}' : '';
        if (p.length > 1) return '$p$q';
      }

      final loc = state.matchedLocation;

      // Auth routes are reachable only when signed out.
      if (loc.startsWith('/auth/')) {
        return signedIn ? _homeFor(surface) : null;
      }

      // Splash holds until its entrance animation has played, then bounces to
      // onboarding or the right home surface.
      if (loc == AppRoutes.splash.path) {
        if (!_splashHeld.value) return null;
        return onboarded ? _homeFor(surface) : AppRoutes.onboarding.path;
      }

      // Must finish onboarding before the rest of the app. The availability
      // editor is the one exception: the pro onboarding step opens it to set
      // hours before finishing, so let it through instead of bouncing back to
      // the start of onboarding.
      if (!onboarded &&
          loc != AppRoutes.onboarding.path &&
          loc != AppRoutes.availabilityEditor.path) {
        return AppRoutes.onboarding.path;
      }

      // Surface separation: a shell TAB of the *other* surface is a
      // wrong-surface case, not a locked feature — bounce to this surface's
      // home. Only the EXACT tab roots are gated: detail routes sharing those
      // prefixes (/schedule/:id from appointment/referral pushes,
      // /search/results from "Book", /projects/:id, /messages/:id) are shared
      // destinations both surfaces open. Tier / sign-in gating is handled
      // IN-PAGE by PremiumGate so each of the 4 user types gets the correct
      // explanation (anon → needsSignIn, free → needsTier1/2) instead of a
      // bare paywall redirect that shows anon a purchase screen they can't
      // complete.
      return surfaceRedirect(loc, surface);
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash.path,
        builder: (_, _) => const _SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding.path,
        builder: (_, _) => const OnboardingFlow(),
      ),
      GoRoute(
        path: AppRoutes.signIn.path,
        builder: (_, _) => const SignInPage(),
      ),
      GoRoute(
        path: AppRoutes.signUp.path,
        builder: (_, _) => const SignUpPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword.path,
        builder: (_, _) => const ForgotPasswordPage(),
      ),

      // Invite landing (universal link /app/join?ref=CODE). No page of its
      // own: signed-out goes to sign-up, signed-in to home. The ref code is
      // ignored until the referral-rewards backend exists.
      GoRoute(
        path: AppRoutes.join.path,
        redirect: (_, _) => ref.read(isSignedInProvider)
            ? _homeFor(ref.read(activeSurfaceProvider))
            : AppRoutes.signUp.path,
      ),

      // Contractor shell (5 tabs)
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => BottomNavShell(
          shell: shell,
          destinations: NavDestinations.contractor(context),
        ),
        branches: [
          StatefulShellBranch(
            navigatorKey: _contractorShellKey,
            routes: [
              GoRoute(
                path: AppRoutes.dash.path,
                builder: (_, _) => const ContractorDashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.messages.path,
                builder: (_, _) => const MessagesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.mySchedule.path,
                builder: (_, _) => const ContractorSchedulePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.social.path,
                builder: (_, _) => const ContractorSocialPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.addOns.path,
                builder: (_, _) => const AddOnsPage(),
              ),
            ],
          ),
        ],
      ),

      // Consumer shell (4 tabs)
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => BottomNavShell(
          shell: shell,
          destinations: NavDestinations.consumer(context),
        ),
        branches: [
          StatefulShellBranch(
            navigatorKey: _consumerShellKey,
            routes: [
              GoRoute(
                path: AppRoutes.home.path,
                builder: (_, _) => const ConsumerHomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search.path,
                builder: (_, _) => const ConsumerSearchPage(),
              ),
            ],
          ),
          // Consumer inbox: their conversations with the AI assistant AND with
          // contractors. Reuses MessagesPage (it adapts to the active surface —
          // no SMS compose FAB for a consumer). Lives at /inbox because
          // /messages is surface-gated to the contractor.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.inbox.path,
                builder: (_, _) => const MessagesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.schedule.path,
                builder: (_, _) => const ConsumerSchedulePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.projects.path,
                builder: (_, _) => const ConsumerProjectsPage(),
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        path: AppRoutes.customers.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const CustomersPage(),
      ),
      GoRoute(
        path: AppRoutes.prospects.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const ProspectsPage(),
      ),
      GoRoute(
        path: AppRoutes.welcomeActions.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const WelcomeActionsPage(),
      ),
      GoRoute(
        path: AppRoutes.calendar.path,
        parentNavigatorKey: _rootKey,
        builder: (_, state) => ContractorSchedulePage(
          initialDay: DateTime.tryParse(
            state.uri.queryParameters['day'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.jobs.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const JobsPage(),
      ),
      GoRoute(
        path: AppRoutes.jobDetail.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) =>
            JobDetailPage(id: int.tryParse(s.pathParameters['id'] ?? '') ?? 0),
      ),
      GoRoute(
        path: AppRoutes.customerDetail.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => CustomerDetailPage(
          id: int.tryParse(s.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: AppRoutes.estimates.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const EstimatesPage(),
      ),
      GoRoute(
        path: AppRoutes.estimateNew.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const NewEstimatePage(),
      ),
      GoRoute(
        path: AppRoutes.estimateDetail.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => EstimateDetailPage(
          id: int.tryParse(s.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: AppRoutes.invoices.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const InvoicesPage(),
      ),
      GoRoute(
        path: AppRoutes.invoiceNew.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => InvoiceEditorPage(
          jobId: int.tryParse(s.uri.queryParameters['jobId'] ?? ''),
          customerId: int.tryParse(s.uri.queryParameters['customerId'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.invoiceEdit.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => Consumer(
          builder: (context, ref, _) {
            final id = int.tryParse(s.pathParameters['id'] ?? '') ?? 0;
            final invoice = ref.watch(invoiceByIdProvider(id)).value;
            return InvoiceEditorPage(existing: invoice);
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.invoiceDetail.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => InvoiceDetailPage(
          id: int.tryParse(s.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: AppRoutes.receipts.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const ReceiptsPage(),
      ),
      GoRoute(
        path: AppRoutes.receiptDetail.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => ReceiptDetailPage(
          id: int.tryParse(s.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: AppRoutes.mileage.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const MileagePage(),
      ),
      GoRoute(
        path: AppRoutes.mileageDetail.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => MileageDetailPage(
          id: int.tryParse(s.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: AppRoutes.threadDetail.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => ThreadDetailPage(
          id: int.tryParse(s.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: AppRoutes.paywall.path,
        parentNavigatorKey: _rootKey,
        builder: (_, state) => PaywallPage(
          intent: state.uri.queryParameters['intent'] == 'tier2'
              ? PaywallIntent.tier2
              : PaywallIntent.tier1,
          next: state.uri.queryParameters['next'],
        ),
      ),
      GoRoute(
        path: AppRoutes.settings.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const SettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.storeOver.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => AddOnsPage(first: s.uri.queryParameters['plugin']),
      ),
      GoRoute(
        path: AppRoutes.earnings.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const EarningsPage(),
      ),
      GoRoute(
        path: AppRoutes.referrals.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const ReferralsPage(),
      ),
      GoRoute(
        path: AppRoutes.proposeService.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const ProposeServicePage(),
      ),
      GoRoute(
        path: AppRoutes.notificationSettings.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const NotificationSettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.editProfile.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const EditProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.phoneSettings.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const PhoneSettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.availabilityEditor.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const AvailabilityEditorPage(),
      ),
      GoRoute(
        path: AppRoutes.blockedUsers.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const BlockedUsersPage(),
      ),
      GoRoute(
        path: AppRoutes.verification.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const VerificationWizard(),
      ),
      GoRoute(
        path: AppRoutes.smsOptIn.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => SmsOptInPage(
          // `?demo=1` pre-fills a sample number + consent so the opt-in form can
          // be captured fully completed for carrier (10DLC) evidence. Normal
          // entry shows the real empty, unchecked form.
          demo: s.uri.queryParameters['demo'] == '1',
        ),
      ),
      GoRoute(
        path: AppRoutes.notifications.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const NotificationsPage(),
      ),
      GoRoute(
        path: AppRoutes.alarm.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => AlarmPage(id: s.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.postDetail.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) =>
            PostDetailPage(remoteId: s.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.contractorDetail.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) =>
            ContractorProfilePage(userId: s.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.socialConnections.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const ConnectionsPage(),
      ),
      GoRoute(
        path: AppRoutes.socialSaved.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const SavedPostsPage(),
      ),
      GoRoute(
        path: AppRoutes.socialHashtag.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) =>
            HashtagFeedPage(slug: s.pathParameters['slug'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.searchResults.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) {
          final extra = s.extra;
          final args = extra is Map ? extra : const <Object?, Object?>{};
          // Prefer extra (in-app pushes), fall back to a ?prompt= query param
          // so deep links / the "book similar" entry can seed the chat too.
          return SearchResultsPage(
            initialPrompt:
                (args['prompt'] as String?) ?? s.uri.queryParameters['prompt'],
            linkProjectId: args['projectId'] as int?,
            linkStepId: args['stepId'] as int?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.discover.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const DiscoverPage(),
      ),
      GoRoute(
        path: AppRoutes.discoverDetail.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) {
          final item = s.extra;
          // Guard against a direct deep link with no item payload.
          if (item is! BeforeAfterItem) return const DiscoverPage();
          return BeforeAfterDetailPage(item: item);
        },
      ),
      GoRoute(
        path: AppRoutes.projectNew.path,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const NewProjectPage(),
      ),
      GoRoute(
        path: AppRoutes.projectDetail.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => ProjectDetailPage(
          id: int.tryParse(s.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: AppRoutes.scheduleDetail.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) =>
            AppointmentDetailPage(id: s.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.liveTracking.path,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => LiveTrackingPage(
          appointmentId: s.pathParameters['id'] ?? '',
          asContractor: s.uri.queryParameters['role'] == 'pro',
        ),
      ),
    ],
  );
}

String _homeFor(UserRole surface) =>
    surface == UserRole.contractor ? AppRoutes.dash.path : AppRoutes.home.path;

@visibleForTesting
String? surfaceRedirect(String location, UserRole surface) {
  const contractorTabs = [
    '/dash',
    '/messages',
    '/my-schedule',
    '/social',
    '/store',
  ];
  const consumerTabs = ['/home', '/search', '/inbox', '/schedule', '/projects'];
  if (contractorTabs.contains(location) && surface != UserRole.contractor) {
    return AppRoutes.home.path;
  }
  if (consumerTabs.contains(location) && surface == UserRole.contractor) {
    return AppRoutes.dash.path;
  }
  return null;
}

/// Branded launch splash: a deep brand-gradient field with the logo, wordmark,
/// and slogan animating in (fade + scale, staggered), a quiet loader, then a
/// brief hold so the entrance is actually seen before routing — the polished
/// cold-start of advanced apps. Flips [_splashHeld] when done.
class _SplashScreen extends StatefulWidget {
  const _SplashScreen();

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void initState() {
    super.initState();
    // Start the entrance; reduce-motion is honored in build() (reading
    // MediaQuery here, before initState completes, throws).
    unawaited(_c.forward());
    // Hold the splash long enough to play the entrance + a beat to read the
    // slogan, then release routing.
    Future<void>.delayed(const Duration(milliseconds: 1700), () {
      if (!_splashHeld.value) _splashHeld.value = true;
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Solid brand-ink, identical to the native splash — the native→Dart
    // handoff is seamless instead of jumping to a green gradient.
    const ink = Color(0xFF0A0A0B);
    const teal = Color(0xFF14B8A6); // brand accent, used only as a soft glow
    const onDark = Color(0xFFF5F5F5);

    // Honor reduce-motion: skip the entrance and show the final frame.
    if (context.reduceMotion && _c.value != 1) _c.value = 1;

    final logo = CurvedAnimation(
      parent: _c,
      curve: const Interval(0, 0.7, curve: Curves.easeOutCubic),
    );
    final text = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.35, 1, curve: Curves.easeOut),
    );

    return Scaffold(
      backgroundColor: ink,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo: fade + scale-in, on a soft teal glow that fades in
                  // with it — brand presence without a garish background.
                  AnimatedBuilder(
                    animation: logo,
                    builder: (context, child) {
                      final t = logo.value;
                      return Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: teal.withValues(alpha: 0.22 * t),
                              blurRadius: 64,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                        child: Opacity(
                          opacity: t.clamp(0.0, 1.0),
                          child: Transform.scale(
                            scale: 0.82 + 0.18 * t,
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: Image.asset(
                      'assets/images/brand_icon.png',
                      width: 96,
                      height: 96,
                      errorBuilder: (_, _, _) => const Icon(
                        AppIcons.sparkleFill,
                        size: 72,
                        color: onDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: Sp.s24),
                  // Wordmark + slogan: fade + slide up, slightly after the logo.
                  FadeTransition(
                    opacity: text,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(text),
                      child: Column(
                        children: [
                          Text(
                            context.l10n.appName,
                            style: context.textStyles.displayMedium?.copyWith(
                              color: onDark,
                            ),
                          ),
                          const SizedBox(height: Sp.s10),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Sp.s40,
                            ),
                            child: Text(
                              context.l10n.splashTagline,
                              textAlign: TextAlign.center,
                              style: context.textStyles.bodySmall?.copyWith(
                                color: onDark.withValues(alpha: 0.75),
                                height: 1.4,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // A slim, quiet progress bar — more refined than a spinner.
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: Sp.s40),
                child: FadeTransition(
                  opacity: text,
                  child: SizedBox(
                    width: 56,
                    height: 3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        valueColor: const AlwaysStoppedAnimation(teal),
                        minHeight: 3,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
