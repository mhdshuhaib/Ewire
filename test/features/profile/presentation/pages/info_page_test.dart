import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luxeshop/features/profile/presentation/pages/info_page.dart';

void main() {
  Widget buildTestableWidget(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        home: child,
      ),
    );
  }

  testWidgets('renders InfoPage with title and sections correctly', (tester) async {
    const title = 'Test Info Title';
    const sections = [
      InfoSection(
        heading: 'Heading 1',
        body: 'Body text 1 description content.',
        icon: Icons.shield_rounded,
      ),
      InfoSection(
        heading: 'Heading 2',
        body: 'Body text 2 description content.',
        icon: Icons.lock_outline_rounded,
      ),
    ];

    await tester.pumpWidget(
      buildTestableWidget(
        const InfoPage(
          title: title,
          sections: sections,
        ),
      ),
    );

    // Verify Title and banner texts
    expect(find.text(title), findsOneWidget);
    expect(find.text('Luxe Shop Premium Commerce'), findsOneWidget);
    expect(find.text('Version 2.4.0'), findsOneWidget);

    // Verify Headings
    expect(find.text('Heading 1'), findsOneWidget);
    expect(find.text('Heading 2'), findsOneWidget);

    // Verify Bodies
    expect(find.text('Body text 1 description content.'), findsOneWidget);
    expect(find.text('Body text 2 description content.'), findsOneWidget);

    // Verify Icons
    expect(find.byIcon(Icons.shield_rounded), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);

    // Verify Back Button works
    expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
  });
}
