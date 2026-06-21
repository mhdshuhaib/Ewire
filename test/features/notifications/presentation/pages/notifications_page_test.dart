import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luxeshop/features/notifications/presentation/pages/notifications_page.dart';

void main() {
  Future<void> pumpNotificationsPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) {
          return const MaterialApp(home: NotificationsPage());
        },
      ),
    );
  }

  testWidgets('renders all empty notifications screen elements', (
    tester,
  ) async {
    await pumpNotificationsPage(tester);

    // Verify AppBar Title
    expect(find.text('Notifications'), findsOneWidget);

    // Verify Icons
    expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);

    // Verify Empty State Text
    expect(find.text('No Notifications Yet'), findsOneWidget);
    expect(
      find.text(
        "We'll let you know when we have updates, price drops, or special offers ready for you.",
      ),
      findsOneWidget,
    );

    // Verify Back to Shopping button
    expect(find.text('Back to Shopping'), findsOneWidget);
  });

  testWidgets('Back to Shopping button navigates back', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) {
          return MaterialApp(
            home: Navigator(
              onGenerateRoute: (settings) {
                return MaterialPageRoute<void>(
                  builder: (context) => Scaffold(
                    body: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => const NotificationsPage(),
                          ),
                        );
                      },
                      child: const Text('Go To Notifications'),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );

    // Go to notifications
    await tester.tap(find.text('Go To Notifications'));
    await tester.pumpAndSettle();

    expect(find.text('No Notifications Yet'), findsOneWidget);

    // Tap Back to Shopping
    await tester.tap(find.text('Back to Shopping'));
    await tester.pumpAndSettle();

    // Verify we popped back to main page
    expect(find.text('Go To Notifications'), findsOneWidget);
    expect(find.text('No Notifications Yet'), findsNothing);
  });
}
