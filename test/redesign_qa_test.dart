import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:health_keeper/app/theme/app_theme.dart';
import 'package:health_keeper/core/api/api_client.dart';
import 'package:health_keeper/core/api/token_store.dart';
import 'package:health_keeper/core/auth/auth_controller.dart';
import 'package:health_keeper/core/models/doctor.dart';
import 'package:health_keeper/core/models/health_zone_definitions.dart';
import 'package:health_keeper/core/models/lab.dart';
import 'package:health_keeper/core/models/member.dart';
import 'package:health_keeper/core/models/privacy_notice.dart';
import 'package:health_keeper/core/models/record_item.dart';
import 'package:health_keeper/core/models/vital_series.dart';
import 'package:health_keeper/core/state/api_providers.dart';
import 'package:health_keeper/core/state/doctor_providers.dart';
import 'package:health_keeper/core/state/export_providers.dart';
import 'package:health_keeper/core/state/lab_providers.dart';
import 'package:health_keeper/core/state/lab_upload_providers.dart';
import 'package:health_keeper/core/state/privacy_providers.dart';
import 'package:health_keeper/core/state/vitals_providers.dart';
import 'package:health_keeper/core/widgets/bottom_nav_shell.dart';
import 'package:health_keeper/features/auth/screens/consent_screen.dart';
import 'package:health_keeper/features/auth/screens/sign_in_screen.dart';
import 'package:health_keeper/features/doctors/screens/my_doctors_screen.dart';
import 'package:health_keeper/features/health_overview/screens/health_overview_screen.dart';
import 'package:health_keeper/features/health_records/screens/records_hub_screen.dart';
import 'package:health_keeper/features/home/screens/add_family_member_screen.dart';
import 'package:health_keeper/features/home/screens/family_members_screen.dart';
import 'package:health_keeper/features/home/screens/home_dashboard_screen.dart';
import 'package:health_keeper/features/invite/screens/invite_friends_screen.dart';
import 'package:health_keeper/features/labs/widgets/lab_flag_chip.dart';
import 'package:health_keeper/features/privacy/screens/data_export_screen.dart';
import 'package:health_keeper/features/privacy/screens/delete_account_screen.dart';
import 'package:health_keeper/features/privacy/screens/nominee_screen.dart';
import 'package:health_keeper/features/privacy/screens/privacy_and_data_screen.dart';
import 'package:health_keeper/features/privacy/screens/privacy_contact_screen.dart';
import 'package:health_keeper/features/settings/screens/settings_screen.dart';
import 'package:health_keeper/features/subscription/screens/manage_subscription_screen.dart';
import 'package:health_keeper/features/subscription/screens/paywall_screen.dart';
import 'package:health_keeper/features/vitals/screens/vitals_hub_screen.dart';
import 'package:health_keeper/features/vitals/widgets/health_zone_badge.dart';

class _StubAuthController extends AuthController {
  _StubAuthController(AuthState initial)
      : super(
          ApiClient(baseUrl: 'http://localhost:8000', tokens: TokenStore()),
        ) {
    state = initial;
  }

  @override
  Future<void> restore() async {}
}

const _sampleMe = Me(
  id: 'u1',
  email: 'rahul@example.com',
  name: 'Rahul Sharma',
  planId: 'free',
  planFeatures: {
    'max_family_members': {'limit': 4},
  },
  selfMemberId: 'm1',
  healthDataConsent: true,
);

final _sampleMembers = [
  Member(
    id: 'm1',
    name: 'Rahul Sharma',
    dateOfBirth: DateTime(1990, 5, 14),
    age: 36,
    sex: 'male',
    relation: 'self',
    version: 1,
  ),
  Member(
    id: 'm2',
    name: 'Meera Sharma',
    dateOfBirth: DateTime(1962, 8, 20),
    age: 64,
    sex: 'female',
    relation: 'parent',
    version: 1,
  ),
];

final _sampleVitals = [
  VitalSummary(
    module: 'blood_pressure',
    metrics: const [
      VitalMetric(
          key: 'systolic', label: 'Systolic', unit: 'mmHg', isSum: false),
      VitalMetric(
          key: 'diastolic', label: 'Diastolic', unit: 'mmHg', isSum: false),
    ],
    latestDate: DateTime(2026, 11, 28, 9, 0),
    latestValues: const {'systolic': 124, 'diastolic': 78},
    sparkline: const [],
    stats: const {},
  ),
];

final _sampleDoctors = [
  Doctor(
    id: 'd1',
    name: 'Dr. Anita Desai',
    speciality: 'Cardiologist',
    phone: '+91 98765 43210',
    clinic: 'City Heart Clinic',
    recordCount: 4,
    lastRecordDate: DateTime(2026, 11, 10),
    version: 1,
  ),
];

const _sampleNotice = PrivacyNotice(
  policyVersion: '2026-11',
  controller: 'Health Keeper',
  contactEmail: 'privacy@healthkeeper.example',
  dataLocation: 'India',
  summary: 'Health Keeper stores your family records encrypted.',
  items: [
    (data: 'Health records', purpose: 'Shown across your signed-in devices.'),
  ],
  sharing: 'Your records are never sold.',
  rights: ['Export or delete your records at any time.'],
  withdraw: 'Withdrawing consent deletes your account and records.',
  complain: 'Contact support with any privacy concern.',
  notMedicalAdvice: 'Health Keeper does not provide medical advice.',
  links: {
    'privacy': 'https://example.com/privacy',
    'terms': 'https://example.com/terms',
    'health-data': 'https://example.com/health-data',
  },
);

List<Override> _baseOverrides() => [
      authProvider.overrideWith(
        (_) => _StubAuthController(
          AuthState(AuthStatus.signedIn, me: _sampleMe),
        ),
      ),
      membersProvider.overrideWith(() => _FakeMembersNotifier()),
      summaryProvider('m1').overrideWith(
        (_) async => const {'medical_visit': 2, 'prescription': 1},
      ),
      summaryProvider('m2').overrideWith((_) async => const {}),
      vitalsSummaryProvider('m1').overrideWith((_) async => _sampleVitals),
      vitalsSummaryProvider('m2').overrideWith((_) async => const []),
      labReportsProvider('m1').overrideWith((_) async => const []),
      labReportsProvider('m2').overrideWith((_) async => const []),
      labSummaryProvider('m1').overrideWith((_) async => const []),
      labSummaryProvider('m2').overrideWith((_) async => const []),
      labUploadsProvider('m1').overrideWith((_) async => const []),
      labUploadsProvider('m2').overrideWith((_) async => const []),
      doctorsProvider.overrideWith(() => _FakeDoctorsNotifier()),
      privacyNoticeProvider.overrideWith((_) async => _sampleNotice),
      consentsProvider.overrideWith(
        (_) async => const {ConsentPurpose.analytics: false},
      ),
      latestExportProvider.overrideWith((_) async => null),
      privacyRequestsProvider.overrideWith((_) async => const []),
      nomineeProvider.overrideWith((_) async => null),
    ];

class _FakeMembersNotifier extends MembersNotifier {
  @override
  Future<List<Member>> build() async => _sampleMembers;
}

class _FakeDoctorsNotifier extends DoctorsNotifier {
  @override
  Future<List<Doctor>> build() async => _sampleDoctors;
}

Widget _wrapScreen(
  Widget child, {
  List<Override>? overrides,
  double textScale = 1.0,
}) {
  final router = GoRouter(
    initialLocation: '/test',
    routes: [
      GoRoute(path: '/test', builder: (_, __) => child),
      GoRoute(path: '/records', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/vitals', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/settings', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/doctors', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/family', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/paywall', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/subscription', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/privacy', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/export', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/delete-account', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/invite', builder: (_, __) => const SizedBox()),
    ],
  );

  return ProviderScope(
    overrides: overrides ?? _baseOverrides(),
    child: MaterialApp.router(
      theme: AppTheme.light(),
      routerConfig: router,
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: c!,
      ),
    ),
  );
}

void main() {
  group('Responsive & Scaled-Text Redesign QA', () {
    final viewports = <(String, Size, double)>[
      ('small 360x640', const Size(360, 640), 1.0),
      ('small scaled 1.35x', const Size(360, 640), 1.35),
      ('standard 412x915', const Size(412, 915), 1.0),
      ('large 600x960', const Size(600, 960), 1.2),
      // Android's largest font size.
      ('largest text 2.0x', const Size(360, 800), 2.0),
    ];

    final screens = <(String, Widget Function())>[
      ('SignInScreen', () => const SignInScreen()),
      ('ConsentScreen', () => const ConsentScreen()),
      (
        'HomeDashboardScreen',
        () => const BottomNavShell(child: HomeDashboardScreen()),
      ),
      (
        'RecordsHubScreen',
        () => const BottomNavShell(child: RecordsHubScreen()),
      ),
      (
        'VitalsHubScreen',
        () => const BottomNavShell(child: VitalsHubScreen()),
      ),
      ('FamilyMembersScreen', () => const FamilyMembersScreen()),
      ('AddFamilyMemberScreen', () => const AddFamilyMemberScreen()),
      (
        'HealthOverviewScreen',
        () => const HealthOverviewScreen(memberId: 'm1'),
      ),
      ('MyDoctorsScreen', () => const MyDoctorsScreen()),
      (
        'SettingsScreen',
        () => const BottomNavShell(child: SettingsScreen()),
      ),
      ('PrivacyAndDataScreen', () => const PrivacyAndDataScreen()),
      ('DataExportScreen', () => const DataExportScreen()),
      ('PrivacyContactScreen', () => const PrivacyContactScreen()),
      ('NomineeScreen', () => const NomineeScreen()),
      ('DeleteAccountScreen', () => const DeleteAccountScreen()),
      ('ManageSubscriptionScreen', () => const ManageSubscriptionScreen()),
      ('PaywallScreen', () => const PaywallScreen()),
      ('InviteFriendsScreen', () => const InviteFriendsScreen()),
    ];

    for (final (name, builder) in screens) {
      testWidgets('$name renders cleanly across small/standard/large viewports',
          (tester) async {
        addTearDown(tester.view.reset);
        for (final (vpName, size, scale) in viewports) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(_wrapScreen(builder(), textScale: scale));
          await tester.pumpAndSettle();

          expect(
            tester.takeException(),
            isNull,
            reason: '$name failed on $vpName',
          );
        }
      });
    }
  });

  group('Healthcare Accessibility & Non-Color-Only Indicators', () {
    testWidgets('HealthZoneBadge renders both icon and text label',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: HealthZoneBadge(
              zones: HealthZoneDefinitions.bloodPressureSystolic,
              value: 145,
            ),
          ),
        ),
      );
      expect(find.text('High'), findsOneWidget);
      expect(find.byIcon(Icons.priority_high_rounded), findsOneWidget);
    });

    testWidgets('LabFlagChip renders both icon and text label', (tester) async {
      final item = LabResultItem.fromJson({
        'id': 'r1',
        'report_id': 'p1',
        'member_id': 'm1',
        'test_id': 'hba1c',
        'name': 'HbA1c',
        'category': 'Diabetes',
        'taken_on': '2026-11-20',
        'value': 6.9,
        'unit': '%',
        'decimals': 1,
        'entered': {'value': 6.9, 'unit': '%'},
        'ref_low': 4.0,
        'ref_high': 5.6,
        'flag': 'high',
        'flag_label': 'Above range',
        'range_source': 'report',
        'version': 1,
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: LabFlagChip(result: item)),
        ),
      );
      expect(find.text('High'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_upward_rounded), findsOneWidget);
    });
  });
}
