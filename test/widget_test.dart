import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:kitty_prestamos/main.dart';
import 'package:kitty_prestamos/providers/app_provider.dart';

void main() {
  testWidgets('Auth screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppProvider(),
        child: const KittyPrestamosApp(),
      ),
    );
    expect(find.text('KittyPréstamos'), findsOneWidget);
  });
}
