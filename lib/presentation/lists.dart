part of 'home.dart';

class Pantry extends StatelessWidget {
  final KitchenWM wm;
  const Pantry(this.wm, {super.key});
  @override
  Widget build(BuildContext context) {
    final available = wm.state.value.pantry;
    final matches = wm.modelMatches;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Мои запасы', style: heading(32)),
        gap,
        Text(
          'Дома есть · ${available.length} из ${wm.products.length}. Отметьте продукты, которых хватит на выбранные блюда.',
        ),
        gap,
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final p in wm.products)
              FilterChip(
                label: Text(p),
                selected: available.contains(p),
                onSelected: (_) => wm.toggleHome(p),
              ),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          matches.isEmpty
              ? 'Почти готово'
              : 'Можно приготовить · ${matches.length}',
          style: heading(26),
        ),
        gap,
        for (final r in (matches.isEmpty ? wm.visible.take(3) : matches))
          ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: () => wm.open(r),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox.square(dimension: 52, child: photo(r.id)),
            ),
            title: Text(r.title),
            subtitle: Text(
              matches.isEmpty
                  ? 'Докупить · ${r.missing(available)}'
                  : '${r.minutes} мин',
            ),
            trailing: const Icon(Icons.arrow_forward),
          ),
      ],
    );
  }
}

class Shopping extends StatelessWidget {
  final KitchenWM wm;
  const Shopping(this.wm, {super.key});
  @override
  Widget build(BuildContext context) {
    final k = wm.state.value;
    final list = wm.list;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Покупки', style: heading(34)),
        gap,
        if (k.plan.isEmpty) ...[
          const Text(
            'Выберите блюда и порции. Здесь появится общий список недостающих продуктов.',
          ),
          gap,
          FilledButton(
            onPressed: () => wm.navigate(0),
            child: const Text('Выбрать блюда'),
          ),
        ] else ...[
          for (final r in wm.recipes.where((r) => k.plan.containsKey(r.id)))
            Card(
              elevation: 0,
              color: mint,
              child: ListTile(
                onTap: () => wm.open(r),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(dimension: 52, child: photo(r.id)),
                ),
                title: Text(r.title),
                subtitle: Text('Порций · ${k.plan[r.id]}'),
                trailing: IconButton(
                  tooltip: 'Убрать блюдо',
                  onPressed: () => wm.servings(r, 0),
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          gap,
          if (list.isEmpty)
            Text('Всё есть дома', style: heading(24))
          else ...[
            Text(
              'Куплено · ${k.bought.length} из ${list.length}',
              style: heading(24),
            ),
            gap,
            LinearProgressIndicator(value: k.bought.length / list.length),
            gap,
            for (final e in list.entries)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: k.bought.contains(e.key),
                onChanged: (_) => wm.check(e.key),
                title: Text(
                  e.key,
                  style: TextStyle(
                    decoration: k.bought.contains(e.key)
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                secondary: Text(e.value.toString()),
              ),
            gap,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (k.bought.isNotEmpty)
                  FilledButton(
                    onPressed: wm.stock,
                    child: const Text('Перенести в запасы'),
                  ),
                if (list.length > k.bought.length)
                  OutlinedButton.icon(
                    onPressed: wm.copyList,
                    icon: const Icon(Icons.copy),
                    label: const Text('Скопировать остаток'),
                  ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}
