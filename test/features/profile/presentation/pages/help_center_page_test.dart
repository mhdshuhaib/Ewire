import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:luxeshop/features/profile/presentation/pages/help_center_page.dart';
import 'package:luxeshop/features/settings/presentation/providers/theme_provider.dart';

class FakeThemeProvider extends ChangeNotifier implements ThemeProvider {
  @override
  ThemeMode themeMode = ThemeMode.light;

  @override
  bool get isDark => themeMode == ThemeMode.dark;

  @override
  bool get isLight => themeMode == ThemeMode.light;

  @override
  bool get isSystem => themeMode == ThemeMode.system;

  @override
  void toggleTheme() {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  @override
  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }
}

void main() {
  late FakeThemeProvider fakeThemeProvider;

  setUp(() {
    fakeThemeProvider = FakeThemeProvider();
  });

  Future<void> pumpHelpCenterPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>.value(value: fakeThemeProvider),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (context, child) {
            return const MaterialApp(
              home: HelpCenterPage(),
            );
          },
        ),
      ),
    );
  }

  testWidgets('renders HelpCenterPage elements and contact cards', (tester) async {
    await pumpHelpCenterPage(tester);

    // Verify Title and Subheaders
    expect(find.text('Help Center'), findsOneWidget);
    expect(find.text('How can we help you?'), findsOneWidget);
    expect(find.text('Choose a channel to connect with us instantly or send us a message below.'), findsOneWidget);

    // Verify Quick Contact Options
    expect(find.text('Call Us'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);

    // Verify form header and text fields
    expect(find.text('Send us a Message'), findsOneWidget);
    expect(find.text('Subject'), findsOneWidget);
    expect(find.text('Message'), findsOneWidget);
    expect(find.text('Submit Message'), findsOneWidget);
  });

  testWidgets('performs form validation', (tester) async {
    await pumpHelpCenterPage(tester);

    final submitButton = find.text('Submit Message');
    expect(submitButton, findsOneWidget);

    // Tap submit when form is empty
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // Verify error text appears
    expect(find.text('Please enter a subject'), findsOneWidget);
    expect(find.text('Please enter your message'), findsOneWidget);

    // Fill in subject only
    await tester.enterText(find.widgetWithText(TextFormField, 'e.g., Delivery Issue'), 'Refund Status');
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // Verify subject error is gone, message error remains
    expect(find.text('Please enter a subject'), findsNothing);
    expect(find.text('Please enter your message'), findsOneWidget);

    // Fill in short message
    await tester.enterText(find.widgetWithText(TextFormField, 'Describe your issue or query here...'), 'Short');
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // Verify length validation message
    expect(find.text('Message must be at least 10 characters'), findsOneWidget);

    // Fill in valid message
    await tester.enterText(find.widgetWithText(TextFormField, 'Describe your issue or query here...'), 'This is a valid support message enquiry.');
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // Verify all errors are gone
    expect(find.text('Message must be at least 10 characters'), findsNothing);
    expect(find.text('Please enter your message'), findsNothing);

    // Let the AppSnackBar auto-dismiss timer finish
    await tester.pump(const Duration(seconds: 3));
  });
}
