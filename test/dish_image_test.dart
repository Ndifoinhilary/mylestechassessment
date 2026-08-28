import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mylestechassessment/core/widgets/dish_image.dart';
import 'package:mylestechassessment/features/recommendations/data/dish_imagery.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('survives a zero-width layout pass', (tester) async {
    await _pump(
      tester,
      const SizedBox(
        width: 0,
        height: 200,
        child: DishImage(image: DishImagery.jollofRice, seed: 'zero-width'),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('survives a zero-height layout pass', (tester) async {
    await _pump(
      tester,
      const SizedBox(
        width: 200,
        height: 0,
        child: DishImage(image: DishImagery.sushi, seed: 'zero-height'),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('survives an unbounded width', (tester) async {
    await _pump(
      tester,
      const Row(
        children: [
          SizedBox(
            height: 200,
            child: DishImage(image: DishImagery.pasta, seed: 'unbounded'),
          ),
        ],
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('falls back to a plate when the asset is missing', (
    tester,
  ) async {
    await _pump(
      tester,
      const SizedBox(
        width: 200,
        height: 200,
        child: DishImage(image: 'assets/images/does_not_exist.jpg', seed: 'x'),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.ramen_dining_rounded), findsOneWidget);
  });
}
