import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/kitchen.dart';
import 'recipes.dart';

class LocalKitchen implements KitchenRepository {
  final SharedPreferences prefs;
  LocalKitchen(this.prefs);
  static const key = 'kitchen.v1';
  @override
  List<Recipe> get recipes => dishes;
  @override
  Kitchen load() {
    final raw = prefs.getString(key);
    if (raw == null) return const Kitchen();
    final d = jsonDecode(raw) as Map;
    return Kitchen(
      pantry: Set<String>.from(d['home']),
      favorites: Set<int>.from(d['stars']),
      bought: Set<String>.from(d['done']),
      plan: {for (final item in d['plan']) item[0] as int: item[1] as int},
    );
  }

  @override
  Future<void> save(Kitchen value) async {
    if (!await prefs.setString(
      key,
      jsonEncode({
        'home': value.pantry.toList(),
        'stars': value.favorites.toList(),
        'done': value.bought.toList(),
        'plan': [
          for (final e in value.plan.entries) [e.key, e.value],
        ],
      }),
    )) {
      throw StateError('Не удалось сохранить');
    }
  }
}
