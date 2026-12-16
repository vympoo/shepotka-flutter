import 'dart:async';
import 'dart:math';

import 'package:elementary/elementary.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/kitchen.dart';
import 'model.dart';
import 'theme.dart';
part 'wm.dart';
part 'details.dart';
part 'cooking.dart';
part 'lists.dart';

const sections = ['Рецепты', 'Запасы', 'Любимое', 'Покупки'];
const icons = [
  Icons.restaurant_menu,
  Icons.kitchen_outlined,
  Icons.favorite_outline,
  Icons.shopping_basket_outlined,
];

class Home extends ElementaryWidget<KitchenWM> {
  const Home(super.wmFactory, {super.key});
  @override
  Widget build(KitchenWM wm) => ListenableBuilder(
    listenable: Listenable.merge([wm.state, wm.tab, wm.revision]),
    builder: (context, _) {
      final wide = MediaQuery.sizeOf(context).width >= 920;
      final i = wm.tab.value;
      final content = switch (i) {
        1 => Pantry(wm),
        3 => Shopping(wm),
        _ => Browse(wm),
      };
      return Scaffold(
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                height: 68,
                selectedIndex: i,
                onDestinationSelected: wm.navigate,
                destinations: [
                  for (int j = 0; j < 4; j++)
                    NavigationDestination(
                      icon: Icon(icons[j]),
                      label: sections[j],
                    ),
                ],
              ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1340),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: wide ? 40 : 16),
                child: Column(
                  children: [
                    SizedBox(
                      height: wide ? 90 : 66,
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () {
                              wm.navigate(0);
                              wm.reset();
                            },
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  backgroundColor: orange,
                                  foregroundColor: cream,
                                  child: Icon(Icons.spa),
                                ),
                                const SizedBox(width: 9),
                                Text('щепотка', style: heading(wide ? 30 : 25)),
                              ],
                            ),
                          ),
                          if (wide)
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: FittedBox(
                                  child: Row(
                                    children: [
                                      for (int j = 0; j < 4; j++)
                                        TextButton.icon(
                                          onPressed: () => wm.navigate(j),
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.all(18),
                                            backgroundColor: i == j
                                                ? pine
                                                : null,
                                            foregroundColor: i == j
                                                ? cream
                                                : pine,
                                          ),
                                          icon: Icon(icons[j], size: 19),
                                          label: Text(
                                            sections[j] +
                                                (j == 3
                                                    ? '  ·  ${wm.list.length}'
                                                    : ''),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          else ...[
                            const Spacer(),
                            IconButton(
                              onPressed: () => wm.navigate(3),
                              icon: Badge.count(
                                count: wm.list.length,
                                isLabelVisible: wm.list.isNotEmpty,
                                child: const Icon(
                                  Icons.shopping_basket_outlined,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        key: ValueKey(i),
                        padding: const EdgeInsets.only(bottom: 44),
                        child: content,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class Browse extends StatelessWidget {
  final KitchenWM wm;
  const Browse(this.wm, {super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = c.maxWidth, large = w >= 740;
      final selected = wm.recipes[wm.featured];
      final results = wm.visible;
      final saved = wm.tab.value == 2;
      final showCover =
          !saved &&
          wm.query.text.isEmpty &&
          wm.meal == 'Все' &&
          !wm.quick &&
          !wm.ready;
      final columns = w > 1040
          ? 4
          : w > 700
          ? 3
          : w > 430
          ? 2
          : 1;
      final width = (w - (columns - 1) * 18) / columns;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showCover) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: SizedBox(
                height: large ? 374 : 346,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(
                      color: pine,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: SizedBox(
                          width: large ? w * .58 : w,
                          height: double.infinity,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            layoutBuilder: (child, prev) => Stack(
                              fit: StackFit.expand,
                              children: [...prev, ?child],
                            ),
                            child: KeyedSubtree(
                              key: ValueKey(selected.id),
                              child: photo(selected.id),
                            ),
                          ),
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: large
                              ? const [pine, pine, Colors.transparent]
                              : const [
                                  Color(0xee0a271b),
                                  Color(0x990a271b),
                                  Colors.transparent,
                                ],
                          stops: large
                              ? const [0, .42, .69]
                              : const [0, .55, 1],
                          begin: large
                              ? Alignment.centerLeft
                              : Alignment.bottomCenter,
                          end: large
                              ? Alignment.centerRight
                              : Alignment.topCenter,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.all(large ? 36 : 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: cream,
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 8,
                                      horizontal: 14,
                                    ),
                                    child: Text('ИДЕЯ ДНЯ', style: label),
                                  ),
                                ),
                                const Spacer(),
                                pillIcon(
                                  Icons.shuffle,
                                  'Другой рецепт',
                                  wm.surprise,
                                ),
                              ],
                            ),
                            const Spacer(),
                            SizedBox(
                              width: large ? w * .45 : w,
                              child: Text(
                                selected.title,
                                style: heading(
                                  large
                                      ? (w > 950 ? 44 : 34)
                                      : (w < 360 ? 23 : 29),
                                  cream,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${selected.meal}   /   ${selected.minutes} мин   /   Продукты · ${selected.ingredients.length}',
                              style: const TextStyle(color: cream),
                            ),
                            gap,
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: orange,
                              ),
                              onPressed: () => wm.open(selected),
                              label: const Text('Открыть рецепт'),
                              icon: const Icon(Icons.arrow_forward, size: 18),
                              iconAlignment: IconAlignment.end,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),
          ],
          Wrap(
            spacing: 18,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                saved ? 'Любимое' : 'Что приготовить?',
                style: heading(large ? 34 : 27),
              ),
              SizedBox(
                width: min(w, 365),
                child: TextField(
                  controller: wm.query,
                  onChanged: (_) => wm.filters(),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'Блюдо или продукт',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: wm.query.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: wm.reset,
                            icon: const Icon(Icons.close),
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
          gap,
          Wrap(
            spacing: 8,
            children: [
              for (final group in ['Все', 'Завтрак', 'Обед', 'Ужин'])
                ChoiceChip(
                  shape: const StadiumBorder(),
                  label: Text(group),
                  selected: wm.meal == group,
                  showCheckmark: false,
                  onSelected: (_) => wm.filters(group: group),
                ),
              FilterChip(
                label: const Text('До 20 минут'),
                selected: wm.quick,
                onSelected: (v) => wm.filters(fast: v),
              ),
              FilterChip(
                label: const Text('Всё есть дома'),
                selected: wm.ready,
                onSelected: (v) => wm.filters(available: v),
              ),
              if (!showCover)
                TextButton(onPressed: wm.reset, child: const Text('Сбросить')),
            ],
          ),
          gap,
          if (results.isEmpty) ...[
            Text(
              saved && wm.state.value.favorites.isEmpty
                  ? 'Сохраняйте рецепты сердечком на фотографии.'
                  : 'Нет подходящих блюд. Измените фильтры или отметьте продукты в запасах.',
            ),
            TextButton(
              onPressed: () => wm.navigate(wm.ready ? 1 : 0),
              child: Text(wm.ready ? 'Отметить продукты' : 'Все рецепты'),
            ),
          ],
          Wrap(
            spacing: 18,
            runSpacing: 22,
            children: [
              for (final dish in results)
                SizedBox(width: width, child: RecipeCard(wm, dish)),
            ],
          ),
        ],
      );
    },
  );
}

class RecipeCard extends StatelessWidget {
  final KitchenWM wm;
  final Recipe dish;
  const RecipeCard(this.wm, this.dish, {super.key});
  @override
  Widget build(BuildContext context) {
    final home = wm.state.value.pantry;
    final missing = dish.missing(home);
    return InkWell(
      onTap: () => wm.open(dish),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: AspectRatio(
              aspectRatio: 1.45,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  photo(dish.id),
                  Positioned(
                    bottom: 10,
                    left: 10,
                    child: Container(
                      decoration: BoxDecoration(
                        color: cream,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.schedule, size: 15),
                          const SizedBox(width: 5),
                          Text(
                            '${dish.minutes} мин',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: pillIcon(
                      wm.state.value.favorites.contains(dish.id)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      'В избранное',
                      () => wm.favorite(dish),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(dish.title, style: heading(21)),
          const SizedBox(height: 6),
          Text(
            'Шагов · ${dish.steps.length}   /   ${home.isEmpty
                ? dish.meal
                : missing == 0
                ? 'Всё есть'
                : 'Докупить $missing'}',
            style: const TextStyle(color: Color(0xff526458)),
          ),
        ],
      ),
    );
  }
}
