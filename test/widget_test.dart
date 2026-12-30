import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hotel_sourabh/main.dart';
import 'package:hotel_sourabh/state/app_state.dart';

void main() {
  testWidgets('Renders cleanly on mobile width with all tabs', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await tester.pumpWidget(HotelSourabhApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('Hotel Sourabh'), findsWidgets);
    expect(find.text('Rooms'), findsWidgets);
    expect(find.text('Dining'), findsWidgets);
    expect(find.text('Events'), findsWidgets);
    expect(find.text('Info'), findsWidgets);

    // Switch through all tabs to ensure zero layout overflow
    for (final tab in ['Rooms', 'Dining', 'Events', 'Info', 'Home']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Renders cleanly on desktop web width with NavigationRail',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await tester.pumpWidget(HotelSourabhApp(state: state));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Hotel Sourabh'), findsWidgets);
  });
}
