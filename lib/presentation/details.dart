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
  int step = 0;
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
                            '${r.minutes} мин   ·   ${r.ingredients.length} продуктов',
                            style: label,
                          ),
                          gap,
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              color: mint,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ШАГ ${step + 1} ИЗ ${r.steps.length}',
                                  style: label,
                                ),
                                gap,
                                LinearProgressIndicator(
                                  value: (step + 1) / r.steps.length,
                                ),
                                gap,
                                Text(
                                  r.steps[step],
                                  style: const TextStyle(
                                    fontSize: 18,
                                    height: 1.4,
                                  ),
                                ),
                                gap,
                                Wrap(
                                  spacing: 6,
                                  children: [
                                    IconButton(
                                      onPressed: step == 0
                                          ? null
                                          : () => setState(() => step--),
                                      icon: const Icon(Icons.arrow_back),
                                    ),
                                    FilledButton(
                                      onPressed: () => setState(
                                        () =>
                                            step = (step + 1) % r.steps.length,
                                      ),
                                      child: Text(
                                        step == r.steps.length - 1
                                            ? 'Сначала'
                                            : 'Далее',
                                      ),
                                    ),
                                  ],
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
                                  Navigator.pop(context);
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
                      return wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: info),
                                const SizedBox(width: 32),
                                Expanded(child: ingredients),
                              ],
                            )
                          : Column(children: [info, gap, ingredients]);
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
