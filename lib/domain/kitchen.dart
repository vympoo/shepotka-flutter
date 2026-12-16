class Amount {
  final num quantity;
  final String unit;
  const Amount(this.quantity, this.unit);
  Amount times(int n) => Amount(quantity * n, unit);
  @override
  String toString() =>
      '${quantity.toString().replaceFirst(RegExp(r"\.0$"), "").replaceAll(".", ",")} $unit';
}

class Recipe {
  final int id, minutes;
  final String title, meal;
  final Map<String, Amount> ingredients;
  final List<String> steps;
  const Recipe(
    this.id,
    this.title,
    this.meal,
    this.minutes,
    this.ingredients,
    this.steps,
  );
  int missing(Set<String> pantry) =>
      ingredients.keys.where((k) => !pantry.contains(k)).length;
}

class Kitchen {
  final Set<String> pantry, bought;
  final Set<int> favorites;
  final Map<int, int> plan;
  const Kitchen({
    this.pantry = const {},
    this.bought = const {},
    this.favorites = const {},
    this.plan = const {},
  });
  Kitchen copy({
    Set<String>? pantry,
    Set<String>? bought,
    Set<int>? favorites,
    Map<int, int>? plan,
  }) => Kitchen(
    pantry: pantry ?? this.pantry,
    bought: bought ?? this.bought,
    favorites: favorites ?? this.favorites,
    plan: plan ?? this.plan,
  );
}

abstract interface class KitchenRepository {
  List<Recipe> get recipes;
  Kitchen load();
  Future<void> save(Kitchen value);
}

class MealPlanner {
  final List<Recipe> recipes;
  const MealPlanner(this.recipes);
  List<Recipe> find(
    Kitchen state, {
    String query = '',
    String meal = 'Все',
    bool quick = false,
    bool ready = false,
    bool saved = false,
  }) {
    final q = query.trim().toLowerCase();
    final result = recipes
        .where(
          (r) =>
              (meal == 'Все' || meal == r.meal) &&
              (!quick || r.minutes <= 20) &&
              (!ready || r.missing(state.pantry) == 0) &&
              (!saved || state.favorites.contains(r.id)) &&
              [
                r.title,
                ...r.ingredients.keys,
              ].any((v) => v.toLowerCase().contains(q)),
        )
        .toList();
    if (state.pantry.isNotEmpty) {
      result.sort((a, b) {
        final diff = (a.missing(state.pantry) / a.ingredients.length).compareTo(
          b.missing(state.pantry) / b.ingredients.length,
        );
        return diff == 0 ? a.id.compareTo(b.id) : diff;
      });
    }
    return result;
  }

  Map<String, Amount> groceries(Kitchen state) {
    final list = <String, Amount>{};
    for (final r in recipes) {
      final count = state.plan[r.id] ?? 0;
      if (count < 1) continue;
      for (final e in r.ingredients.entries) {
        if (state.pantry.contains(e.key)) continue;
        final portion = e.value.times(count);
        list[e.key] = Amount(
          (list[e.key]?.quantity ?? 0) + portion.quantity,
          portion.unit,
        );
      }
    }
    return list;
  }

  Kitchen replan(Kitchen state, int id, int count) {
    final next = {...state.plan};
    if (count <= 0) {
      next.remove(id);
    } else {
      next[id] = count.clamp(1, 12);
    }
    final old = groceries(state);
    final updated = state.copy(plan: next);
    final now = groceries(updated);
    return updated.copy(
      bought: state.bought
          .where(
            (k) => now.containsKey(k) && now[k]!.quantity == old[k]?.quantity,
          )
          .toSet(),
    );
  }
}
