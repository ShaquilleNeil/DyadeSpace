import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:dyadespace/app.dart';
import 'package:dyadespace/l10n/app_strings.dart';
import 'package:dyadespace/models/app_user.dart';
import 'package:dyadespace/providers/auth_provider.dart';
import 'package:dyadespace/providers/locale_provider.dart';
import 'package:dyadespace/root_navigator.dart';
import 'package:dyadespace/screens/privacy_screen.dart';
import 'package:dyadespace/screens/sign_in_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Root routing of [DyadeSpaceApp]: which screen each profile
/// state lands on. The profile stream is faked — no Firebase.
void main() {
  const strings = AppStrings('en');

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpApp(WidgetTester tester, Stream<AppUser?> profile) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          stringsProvider.overrideWithValue(strings),
          currentUserProvider.overrideWith((ref) => profile),
        ],
        child: const DyadeSpaceApp(),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('signed out lands on the sign-in screen', (tester) async {
    await pumpApp(tester, Stream.value(null));
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('a deactivated account is told so, not sent to sign-in',
      (tester) async {
    await pumpApp(
      tester,
      Stream.value(const AppUser(
        id: 'u1',
        name: 'Alex Morgan',
        email: 'alex@example.com',
        role: UserRole.worker,
        active: false,
      )),
    );
    expect(find.text(strings.accountDeactivatedTitle), findsOneWidget);
    expect(find.text(strings.signOut), findsOneWidget);
    expect(find.byType(SignInScreen), findsNothing);
  });

  testWidgets('permission-denied at sign-out lands on sign-in',
      (tester) async {
    await pumpApp(
      tester,
      Stream.error(FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      )),
    );
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('any other profile error offers a retry', (tester) async {
    await pumpApp(tester, Stream.error(Exception('network')));
    expect(find.text(strings.profileLoadFailed), findsOneWidget);
    expect(find.text(strings.retry), findsOneWidget);
    expect(find.byType(SignInScreen), findsNothing);
  });

  testWidgets('/privacy opens without signing in', (tester) async {
    await pumpApp(tester, Stream.value(null));
    rootNavigatorKey.currentState!.pushNamed('/privacy');
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyScreen), findsOneWidget);
  });
}
