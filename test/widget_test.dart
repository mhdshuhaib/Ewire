import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:luxeshop/core/routes/app_routes.dart';
import 'package:luxeshop/features/auth/presentation/pages/login_page.dart';
import 'package:luxeshop/features/auth/presentation/pages/signup_page.dart';

void main() {
  Future<void> pumpAuthPage(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) {
          return MaterialApp(
            onGenerateRoute: (settings) {
              if (settings.name == AppRoutes.home) {
                return MaterialPageRoute<void>(
                  builder: (_) => const SizedBox.shrink(),
                );
              }
              return null;
            },
            home: page,
          );
        },
      ),
    );
  }

  testWidgets('login validates email and clears errors while editing', (
    tester,
  ) async {
    await pumpAuthPage(tester, const LoginPage());

    await tester.tap(find.text('Sign In'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'bad-email');
    await tester.pump();

    expect(find.text('Please enter your email'), findsNothing);
    expect(find.text('Please enter a valid email'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'user@test.com');
    await tester.pump();

    expect(find.text('Please enter a valid email'), findsNothing);

    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.pump();

    expect(find.text('Please enter your password'), findsNothing);
    expect(find.text('Password must be at least 6 characters'), findsNothing);
  });

  testWidgets('signup validates name, email, and emoji-free password', (
    tester,
  ) async {
    await pumpAuthPage(tester, const SignUpPage());

    final signUpButton = find.widgetWithText(ElevatedButton, 'Sign Up');
    await tester.ensureVisible(signUpButton);
    await tester.tap(signUpButton);
    await tester.pump();

    expect(find.text('Please enter your full name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'John@Doe');
    await tester.pump();

    expect(find.text('Please enter your full name'), findsNothing);
    expect(
      find.text('Full name can only contain letters and spaces'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'ABCDEFGHIJKLMNOPQRSTU',
    );
    await tester.pump();

    final nameField = tester.widget<TextFormField>(
      find.byType(TextFormField).at(0),
    );
    expect(nameField.controller?.text.length, 20);

    await tester.enterText(find.byType(TextFormField).at(0), 'John Doe');
    await tester.enterText(find.byType(TextFormField).at(1), 'bad-email');
    await tester.enterText(find.byType(TextFormField).at(2), 'Pass@123😀');
    await tester.enterText(find.byType(TextFormField).at(3), 'Pass@123😀');
    await tester.pump();

    expect(
      find.text('Full name can only contain letters and spaces'),
      findsNothing,
    );
    expect(find.text('Please enter a valid email'), findsOneWidget);
    expect(find.text('Password cannot contain emoji'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'user@test.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'Pass@123!');
    await tester.enterText(find.byType(TextFormField).at(3), 'Pass@123!');
    await tester.pump();

    expect(find.text('Please enter a valid email'), findsNothing);
    expect(find.text('Password cannot contain emoji'), findsNothing);
    expect(find.text('Passwords do not match'), findsNothing);
  });
}
