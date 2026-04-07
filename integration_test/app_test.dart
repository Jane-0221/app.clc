import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:qingzhang/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('can open sheet and create one expense', (tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('青账'), findsWidgets);

    await tester.tap(find.text('记一笔').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('amountField')), '12.50');
    await tester.tap(find.byKey(const Key('accountField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('现金').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('categoryField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('餐饮').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('submitTransactionButton')));
    await tester.pumpAndSettle();

    expect(find.text('餐饮'), findsWidgets);
  });
}
