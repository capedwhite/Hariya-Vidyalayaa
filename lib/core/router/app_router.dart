import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/presentation/screens/climate_identity_screen.dart';
import '../../features/auth/presentation/screens/landing_pt2_screen.dart';
import '../../features/auth/presentation/screens/landing_pt3_screen.dart';
import '../../features/auth/presentation/screens/landing_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/principal/presentation/screens/principal_bulk_upload_screen.dart';
import '../../features/principal/presentation/screens/principal_dashboard_screen.dart';
import '../../features/principal/presentation/screens/principal_reports_screen.dart';
import '../../features/principal/presentation/screens/principal_teachers_screen.dart';
import '../../features/student_urban/presentation/screens/check_in_screen.dart';
import '../../features/student_urban/presentation/screens/co2_result_screen.dart';
import '../../features/student_urban/presentation/screens/student_analysis_screen.dart';
import '../../features/student_urban/presentation/screens/student_class_screen.dart';
import '../../features/student_urban/presentation/screens/student_dashboard_screen.dart';
import '../../features/student_urban/presentation/screens/student_learn_screen.dart';
import '../../features/student_urban/presentation/screens/student_profile_screen.dart';
import '../../features/student_urban/presentation/screens/student_quiz_screen.dart';
import '../../features/student_urban/presentation/screens/student_video_screen.dart';
import '../../features/student_urban/presentation/screens/weekly_check_in_screen.dart';
import '../../features/student_urban/presentation/screens/weekly_result_screen.dart';
import '../../features/teacher/presentation/screens/teacher_content_screen.dart';
import '../../features/teacher/presentation/screens/teacher_dashboard_screen.dart';
import '../../features/teacher/presentation/screens/teacher_quizzes_screen.dart';
import '../../features/teacher/presentation/screens/teacher_students_screen.dart';
import '../../features/teacher/presentation/screens/teacher_task_verification_screen.dart';
import '../../shared/providers/auth_state_provider.dart';
import '../../shared/providers/demo_provider.dart';
import '../../shared/providers/user_profile_provider.dart';

// ---------------------------------------------------------------------------
// Route path constants
// ---------------------------------------------------------------------------
abstract class AppRoutes {
  // Auth / onboarding
  static const landing         = '/';
  static const landingPt2      = '/landing-pt2';
  static const landingPt3      = '/landing-pt3';
  static const login           = '/login';
  static const teacherLogin    = '/teacher/login';
  static const principalLogin  = '/principal/login';
  static const onboarding      = '/onboarding';
  static const climateIdentity = '/climate-identity';

  // Student shell tabs
  static const studentDashboard = '/student/dashboard';
  static const studentCheckIn   = '/student/check-in';
  static const studentAnalysis  = '/student/analysis';
  static const studentClass     = '/student/class';
  static const studentLearn     = '/student/learn';

  // Student push screens
  static const studentRuralCheckIn = '/student/rural-check-in';
  static const studentResult       = '/student/result';
  static const studentProfile      = '/student/profile';
  static const studentVideo        = '/student/video';
  static const studentQuiz         = '/student/quiz';
  static const weeklyCheckin       = '/student/weekly-checkin';
  static const weeklyResult        = '/student/weekly-result';

  // Teacher shell tabs
  static const teacherDashboard  = '/teacher/dashboard';
  static const teacherContent    = '/teacher/content';
  static const teacherQuizzes    = '/teacher/quizzes';
  static const teacherStudents   = '/teacher/students';
  static const teacherTaskVerify = '/teacher/verify';

  // Principal
  static const principalDashboard  = '/principal/dashboard';
  static const principalTeachers   = '/principal/teachers';
  static const principalReports    = '/principal/reports';
  static const principalBulkUpload = '/principal/bulk-upload';
}

// ---------------------------------------------------------------------------
// Public routes — no auth required
// ---------------------------------------------------------------------------
const _publicRoutes = {
  AppRoutes.landing,
  AppRoutes.landingPt2,
  AppRoutes.landingPt3,
  AppRoutes.login,
  AppRoutes.teacherLogin,
  AppRoutes.principalLogin,
  AppRoutes.climateIdentity,
};

// Reads onboarding status synchronously from the cached profile AsyncValue.
// Returns null while loading, false if onboarding is needed, true if done.
final onboardingStatusProvider = Provider<bool?>((ref) {
  final profileAsync = ref.watch(currentUserProfileProvider);
  return profileAsync.when(
    data: (p) => p?['onboarding_complete'] as bool? ?? false,
    loading: () => null,
    error: (_, _) => null,
  );
});

// Reads the user's role synchronously — null while the profile is loading.
final userRoleProvider = Provider<String?>((ref) {
  final profileAsync = ref.watch(currentUserProfileProvider);
  return profileAsync.when(
    data:    (p) => p?['role'] as String?,
    loading: () => null,
    error:   (_, _) => null,
  );
});

// ---------------------------------------------------------------------------
// Provider
// ---------------------------------------------------------------------------
final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);
  return GoRouter(
    initialLocation: AppRoutes.landing,
    debugLogDiagnostics: false,
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [
      // ── Auth ──────────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.landing,
        builder: (_, _) => const LandingScreen(),
      ),
      GoRoute(
        path: AppRoutes.landingPt2,
        builder: (_, _) => const LandingPt2Screen(),
      ),
      GoRoute(
        path: AppRoutes.landingPt3,
        builder: (_, _) => const LandingPt3Screen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.teacherLogin,
        builder: (_, _) => const _Stub('Teacher Login'),
      ),
      GoRoute(
        path: AppRoutes.principalLogin,
        builder: (_, _) => const _Stub('Principal Login'),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.climateIdentity,
        builder: (_, _) => const ClimateIdentityScreen(),
      ),

      // ── Student ───────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.studentDashboard,
        builder: (_, _) => const StudentDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.studentCheckIn,
        builder: (_, _) => const CheckInScreen(),
      ),
      GoRoute(
        path: AppRoutes.studentAnalysis,
        builder: (_, _) => const StudentAnalysisScreen(),
      ),
      GoRoute(
        path: AppRoutes.studentClass,
        builder: (_, _) => const StudentClassScreen(),
      ),
      GoRoute(
        path: AppRoutes.studentLearn,
        builder: (_, _) => const StudentLearnScreen(),
      ),
      GoRoute(
        path: AppRoutes.studentRuralCheckIn,
        builder: (_, _) => const _Stub('Rural Check-In'),
      ),
      GoRoute(
        path: AppRoutes.studentResult,
        builder: (_, _) => const Co2ResultScreen(),
      ),
      GoRoute(
        path: AppRoutes.studentProfile,
        builder: (_, _) => const StudentProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.studentVideo,
        builder: (_, state) => StudentVideoScreen(
          video: (state.extra as Map<String, dynamic>?) ?? const {},
        ),
      ),
      GoRoute(
        path: AppRoutes.studentQuiz,
        builder: (_, state) => StudentQuizScreen(
          quizGroup: (state.extra as Map<String, dynamic>?) ?? const {},
        ),
      ),
      GoRoute(
        path: AppRoutes.weeklyCheckin,
        builder: (_, _) => const WeeklyCheckInScreen(),
      ),
      GoRoute(
        path: AppRoutes.weeklyResult,
        builder: (_, _) => const WeeklyResultScreen(),
      ),

      // ── Teacher ───────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.teacherDashboard,
        builder: (_, _) => const TeacherDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.teacherContent,
        builder: (_, _) => const TeacherContentScreen(),
      ),
      GoRoute(
        path: AppRoutes.teacherQuizzes,
        builder: (_, _) => const TeacherQuizzesScreen(),
      ),
      GoRoute(
        path: AppRoutes.teacherStudents,
        builder: (_, _) => const TeacherStudentsScreen(),
      ),
      GoRoute(
        path: AppRoutes.teacherTaskVerify,
        builder: (_, _) => const TeacherTaskVerificationScreen(),
      ),

      // ── Principal ─────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.principalDashboard,
        builder: (_, _) => const PrincipalDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.principalTeachers,
        builder: (_, _) => const PrincipalTeachersScreen(),
      ),
      GoRoute(
        path: AppRoutes.principalReports,
        builder: (_, _) => const PrincipalReportsScreen(),
      ),
      GoRoute(
        path: AppRoutes.principalBulkUpload,
        builder: (_, _) => const PrincipalBulkUploadScreen(),
      ),
    ],
  );
});

// ---------------------------------------------------------------------------
// Router notifier
// ---------------------------------------------------------------------------
class _RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  _RouterNotifier(Ref ref) : _ref = ref {
    ref.listen<AsyncValue<AuthState>>(
      authChangeProvider,
      (_, _) => notifyListeners(),
    );
    ref.listen<bool>(
      demoModeProvider,
      (_, _) => notifyListeners(),
    );
    ref.listen<bool?>(
      onboardingStatusProvider,
      (_, _) => notifyListeners(),
    );
    ref.listen<String?>(
      userRoleProvider,
      (_, _) => notifyListeners(),
    );
  }

  String? redirect(BuildContext context, GoRouterState state) {
    // Demo mode bypasses all auth checks.
    if (_ref.read(demoModeProvider)) return null;

    final bool isLoggedIn;
    try {
      isLoggedIn = Supabase.instance.client.auth.currentSession != null;
    } catch (_) {
      return null;
    }

    final loc  = state.matchedLocation;
    final role = _ref.read(userRoleProvider); // null = profile still loading

    // ── Unauthenticated: send to login ─────────────────────────────────────
    if (!isLoggedIn && !_publicRoutes.contains(loc)) {
      return AppRoutes.login;
    }

    // ── Authenticated + on a login/landing page: send to role home ─────────
    if (isLoggedIn && _publicRoutes.contains(loc)) {
      if (role == null) return null; // wait for profile to load
      return _homeForRole(role);
    }

    // ── Onboarding guard (students only) ───────────────────────────────────
    // Teachers and principals never go through onboarding — kick them out
    // immediately if they somehow land on those screens.
    if (isLoggedIn && role != null && role != 'student' &&
        (loc == AppRoutes.onboarding || loc == AppRoutes.climateIdentity)) {
      return _homeForRole(role);
    }

    if (isLoggedIn &&
        role == 'student' &&
        loc != AppRoutes.onboarding &&
        loc != AppRoutes.climateIdentity) {
      final onboardingDone = _ref.read(onboardingStatusProvider);
      if (onboardingDone == false) return AppRoutes.onboarding;
    }

    if (isLoggedIn && loc == AppRoutes.onboarding) {
      final onboardingDone = _ref.read(onboardingStatusProvider);
      if (onboardingDone == true && role != null) return _homeForRole(role);
    }

    // ── Role-based access guard ────────────────────────────────────────────
    // Only enforce once we know the role; let loading pass through.
    if (isLoggedIn && role != null) {
      if (role == 'student' && _isTeacherRoute(loc)) {
        return AppRoutes.studentDashboard;
      }
      if (role == 'student' && _isPrincipalRoute(loc)) {
        return AppRoutes.studentDashboard;
      }
      if (role == 'teacher' && _isStudentRoute(loc)) {
        return AppRoutes.teacherDashboard;
      }
      if (role == 'teacher' && _isPrincipalRoute(loc)) {
        return AppRoutes.teacherDashboard;
      }
      if (role == 'principal' && _isStudentRoute(loc)) {
        return AppRoutes.principalDashboard;
      }
      if (role == 'principal' && _isTeacherRoute(loc)) {
        return AppRoutes.principalDashboard;
      }
    }

    return null;
  }

  static String _homeForRole(String role) {
    switch (role) {
      case 'teacher':   return AppRoutes.teacherDashboard;
      case 'principal': return AppRoutes.principalDashboard;
      default:          return AppRoutes.studentDashboard;
    }
  }

  static bool _isStudentRoute(String loc) =>
      loc.startsWith('/student/');

  static bool _isTeacherRoute(String loc) =>
      loc.startsWith('/teacher/');

  static bool _isPrincipalRoute(String loc) =>
      loc.startsWith('/principal/');
}

// ---------------------------------------------------------------------------
// Placeholder widget
// ---------------------------------------------------------------------------
class _Stub extends StatelessWidget {
  final String name;
  const _Stub(this.name);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(name)),
        body: Center(child: Text('$name — coming soon')),
      );
}
