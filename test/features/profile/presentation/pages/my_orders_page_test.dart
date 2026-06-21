import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:luxeshop/features/profile/presentation/pages/my_orders_page.dart';
import 'package:luxeshop/features/profile/presentation/providers/order_provider.dart';
import 'package:luxeshop/features/profile/data/models/order_model.dart';

class FakeOrderProvider extends ChangeNotifier implements OrderProvider {
  @override
  List<OrderModel> orders = [];

  @override
  bool isLoading = false;

  @override
  bool get isEmpty => orders.isEmpty;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeOrderProvider fakeOrderProvider;

  setUp(() {
    fakeOrderProvider = FakeOrderProvider();
  });

  Future<void> pumpMyOrdersPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<OrderProvider>.value(value: fakeOrderProvider),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (context, child) {
            return const MaterialApp(
              home: MyOrdersPage(),
            );
          },
        ),
      ),
    );
  }

  testWidgets('renders empty state when orders history is empty', (tester) async {
    fakeOrderProvider.orders = [];

    await pumpMyOrdersPage(tester);

    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text('No Active Orders'), findsOneWidget);
    expect(find.text("You don't have any active orders right now. Start shopping to add items to your collection."), findsOneWidget);
    expect(find.text('Start Shopping'), findsOneWidget);
  });

  testWidgets('renders order cards list when orders exist in history', (tester) async {
    final order = OrderModel(
      orderNumber: 'LS-2026-98765',
      itemCount: 3,
      totalPrice: 249.99,
      expectedDeliveryDate: 'Friday, Jun 26',
    );

    fakeOrderProvider.orders = [order];

    await pumpMyOrdersPage(tester);

    // Verify page header
    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text('No Active Orders'), findsNothing);

    // Verify order card details
    expect(find.text('Order ID'), findsOneWidget);
    expect(find.text('LS-2026-98765'), findsOneWidget);
    expect(find.text('Delivering by Friday, Jun 26'), findsOneWidget);
    expect(find.text('3 items'), findsOneWidget);
    expect(find.text('\$249.99'), findsOneWidget);
  });
}
