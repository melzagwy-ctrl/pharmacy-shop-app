import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_shop/features/products/domain/entities/product.dart';
import 'package:pharmacy_shop/features/products/presentation/widgets/product_form_sheet.dart';

Future<Product?> openForm(WidgetTester tester, List<String> fields) async {
  Product? saved;
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(
        body: Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () async {
              saved = await ProductFormSheet.show(context);
            },
            child: const Text('فتح'),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('فتح'));
  await tester.pumpAndSettle();

  final Finder inputs = find.byType(TextFormField);
  for (int index = 0; index < fields.length; index++) {
    await tester.enterText(inputs.at(index), fields[index]);
  }

  await tester.tap(find.text('إضافة المنتج'));
  await tester.pumpAndSettle();
  return saved;
}

void main() {
  testWidgets('الأرقام العربي بتحفظ المنتج', (WidgetTester tester) async {
    final Product? product = await openForm(tester, <String>[
      'بانادول',
      'مسكنات',
      '٢٥',
      '١٠',
    ]);

    expect(product, isNotNull);
    expect(product!.price, 25);
    expect(product.quantity, 10);
  });

  testWidgets('الفاصلة العشرية بتتحول لنقطة', (WidgetTester tester) async {
    final Product? product = await openForm(tester, <String>[
      'فيتامين سي',
      'فيتامينات',
      '٩٠,٥',
      '٣',
    ]);

    expect(product, isNotNull);
    expect(product!.price, 90.5);
    expect(product.quantity, 3);
  });

  testWidgets('الأرقام الإنجليزي بتحفظ المنتج', (WidgetTester tester) async {
    final Product? product = await openForm(tester, <String>[
      'كمامات',
      'مستلزمات',
      '60',
      '12',
    ]);

    expect(product, isNotNull);
    expect(product!.price, 60);
    expect(product.quantity, 12);
  });
}
