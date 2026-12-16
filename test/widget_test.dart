import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shepotka/data/local_kitchen.dart';
import 'package:shepotka/data/recipes.dart';
import 'package:shepotka/domain/kitchen.dart';
import 'package:shepotka/presentation/model.dart';
import 'package:shepotka/main.dart';

void main() {
  const planner = MealPlanner(dishes);
  test('Целостность каталога и подборок', () {
    expect(dishes.length, 18);
    expect(dishes.map((r) => r.id).toSet().length, 18);
    final units = <String, String>{};
    for (final r in dishes) {
      expect(r.steps.length, greaterThanOrEqualTo(4));
      expect(
        r.steps.every(
          (s) => s.minutes > 0 && s.heat.isNotEmpty && s.instruction.isNotEmpty,
        ),
        true,
      );
      expect(planner.related(r).length, 3);
      expect(planner.related(r).contains(r), false);
      for (final e in r.ingredients.entries) {
        expect(units.putIfAbsent(e.key, () => e.value.unit), e.value.unit);
      }
    }
  });
  test('Общие продукты суммируются, запасы исключаются', () {
    final s = const Kitchen(plan: {0: 2, 4: 1}, pantry: {'Фета'});
    expect(planner.groceries(s)['Помидоры']!.quantity, 420);
    expect(planner.groceries(s).containsKey('Фета'), false);
  });
  test('Изменение порций сохраняет независимые отметки', () {
    final s = const Kitchen(plan: {0: 2, 4: 1}, bought: {'Помидоры', 'Фета'});
    expect(planner.replan(s, 0, 3).bought, {'Фета'});
  });
  test('Поиск по продуктам и запасам', () {
    final s = Kitchen(pantry: dishes[1].ingredients.keys.toSet());
    expect(planner.find(s, query: ' аВОкадо ', quick: true, ready: true), [
      dishes[1],
    ]);
    expect(planner.find(s).first, dishes[1]);
  });
  test('Восстановление списка', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await LocalKitchen(prefs)
        .save(const Kitchen(plan: {2: 4}, favorites: {5}, bought: {'Мука'}));
    final saved = LocalKitchen(prefs).load();
    expect(saved.plan, {2: 4});
    expect(saved.favorites, {5});
    expect(saved.bought, {'Мука'});
  });
  for (final width in [320.0, 390.0, 960.0, 1280.0]) {
    testWidgets('Путь от рецепта до запасов $width', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(width, 850);
      addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({});
      final repo = LocalKitchen(await SharedPreferences.getInstance());
      await t.pumpWidget(app(KitchenModel(repo)));
      await t.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await t.ensureVisible(f.first);
        await t.pumpAndSettle();
        await t.tap(f.first);
        await t.pumpAndSettle();
      }

      await tap(find.text('Открыть рецепт'));
      await tap(find.byIcon(Icons.favorite_border));
      await tap(find.text('Все шаги'));
      await tap(find.byIcon(Icons.play_arrow));
      await t.pump(const Duration(seconds: 2));
      await tap(find.byIcon(Icons.pause));
      expect(find.text('04:58'), findsOneWidget);
      await tap(find.text('Далее'));
      expect(find.text('09:00'), findsOneWidget);
      await tap(find.byIcon(Icons.add));
      await tap(find.text('В список покупок'));
      await tap(find.text('Перейти к покупкам'));
      expect(find.text('270 г'), findsOneWidget);
      await tap(find.text('Спагетти'));
      await tap(find.text('Перенести в запасы'));
      expect(repo.load().pantry, contains('Спагетти'));
      expect(repo.load().favorites, contains(0));
      await tap(find.text('Запасы'));
      expect(find.text('Спагетти'), findsOneWidget);
      await tap(find.text('Любимое'));
      expect(find.text('Паста с черри'), findsOneWidget);
    });
  }
}
