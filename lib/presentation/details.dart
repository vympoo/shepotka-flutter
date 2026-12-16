part of 'home.dart';

class Details extends StatefulWidget {
  final Recipe dish;
  final KitchenWM wm;
  const Details(this.dish, this.wm, {super.key});
  @override
  State<Details> createState() => _DetailsState();
}

class _DetailsState extends State<Details> {
  late int people = widget.wm.state.value.plan[widget.dish.id] ?? 2;

  @override
  Widget build(BuildContext context) {
    final r = widget.dish, wm = widget.wm;
    return ValueListenableBuilder(
      valueListenable: wm.state,
      builder: (context, k, _) {
        final added = k.plan[r.id] == people;
        return Scaffold(
          appBar: AppBar(
            title: Text(r.meal),
            actions: [
              pillIcon(
                k.favorites.contains(r.id)
                    ? Icons.favorite
                    : Icons.favorite_border,
                'В избранное',
                () => wm.favorite(r),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1020),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final wide = c.maxWidth >= 740;
                      final info = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(26),
                            child: AspectRatio(
                              aspectRatio: 1.3,
                              child: photo(r.id),
                            ),
                          ),
                          gap,
                          Text(r.title, style: heading(34)),
                          gap,
                          Text(
                            '${r.minutes} мин   ·   Шагов · ${r.steps.length}',
                            style: label,
                          ),
                          gap,
                          Text(
                            r.about,
                            style: const TextStyle(height: 1.55, fontSize: 17),
                          ),
                          gap,
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: const Color(0xfff7e6d6),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'НА ЗАМЕТКУ',
                                  style: label.copyWith(color: orange),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  r.tip,
                                  style: const TextStyle(height: 1.45),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                      final ingredients = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('Порции', style: heading(21)),
                              const Spacer(),
                              IconButton(
                                onPressed: people > 1
                                    ? () => setState(() => people--)
                                    : null,
                                icon: const Icon(Icons.remove),
                              ),
                              Text('$people', style: heading(21)),
                              IconButton(
                                onPressed: people < 12
                                    ? () => setState(() => people++)
                                    : null,
                                icon: const Icon(Icons.add),
                              ),
                            ],
                          ),
                          gap,
                          const Text(
                            'Отметьте продукты, которые уже есть дома.',
                          ),
                          gap,
                          for (final e in r.ingredients.entries)
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              title: Text(e.key),
                              secondary: Text(e.value.times(people).toString()),
                              value: k.pantry.contains(e.key),
                              onChanged: (_) => wm.toggleHome(e.key),
                            ),
                          gap,
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () {
                                if (added) {
                                  Navigator.popUntil(
                                    context,
                                    (route) => route.isFirst,
                                  );
                                  wm.navigate(3);
                                } else {
                                  wm.servings(r, people);
                                }
                              },
                              icon: const Icon(Icons.shopping_basket_outlined),
                              label: Text(
                                added
                                    ? 'Перейти к покупкам'
                                    : k.plan.containsKey(r.id)
                                    ? 'Обновить порции'
                                    : 'В список покупок',
                              ),
                            ),
                          ),
                          gap,
                        ],
                      );
                      final suggestions = wm.related(r);
                      final shopping = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ингредиенты', style: heading(26)),
                          gap,
                          ingredients,
                        ],
                      );
                      final similar = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Похожие рецепты', style: heading(24)),
                          gap,
                          for (final other in suggestions)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                onTap: () => wm.open(other),
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: SizedBox.square(
                                    dimension: 56,
                                    child: photo(other.id),
                                  ),
                                ),
                                title: Text(other.title),
                                subtitle: Text(
                                  '${other.meal} · ${other.minutes} мин',
                                ),
                                trailing: const Icon(
                                  Icons.north_east,
                                  size: 18,
                                ),
                              ),
                            ),
                        ],
                      );
                      return wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [info, gap, Cooking(r)],
                                  ),
                                ),
                                const SizedBox(width: 32),
                                Expanded(
                                  child: Column(
                                    children: [shopping, gap, similar],
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                info,
                                gap,
                                shopping,
                                Cooking(r),
                                gap,
                                similar,
                              ],
                            );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
