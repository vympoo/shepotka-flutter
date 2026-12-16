import 'package:elementary/elementary.dart';

import '../domain/kitchen.dart';

class KitchenModel extends ElementaryModel {
  final KitchenRepository _store;
  final MealPlanner planner;
  KitchenModel(this._store) : planner = MealPlanner(_store.recipes);
  Kitchen load() => _store.load();
  Future<void> save(Kitchen state) => _store.save(state);
  Kitchen changeServings(Kitchen s, Recipe r, int n) =>
      planner.replan(s, r.id, n);
  Map<String, Amount> shopping(Kitchen s) => planner.groceries(s);
  Kitchen stock(Kitchen s) =>
      s.copy(pantry: {...s.pantry, ...s.bought}, bought: {});
}
