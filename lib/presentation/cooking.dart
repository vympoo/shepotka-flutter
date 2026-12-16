part of 'home.dart';

class Cooking extends StatefulWidget {
  final Recipe recipe;
  const Cooking(this.recipe, {super.key});
  @override
  State<Cooking> createState() => _CookingState();
}

class _CookingState extends State<Cooking> {
  int index = 0;
  bool expanded = false;
  @override
  Widget build(BuildContext context) {
    final steps = widget.recipe.steps;
    final current = steps[index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 20,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Приготовление', style: heading(26)),
            TextButton.icon(
              icon: Icon(
                expanded
                    ? Icons.view_carousel_outlined
                    : Icons.format_list_numbered,
              ),
              onPressed: () => setState(() => expanded = !expanded),
              label: Text(expanded ? 'По шагам' : 'Все шаги'),
            ),
          ],
        ),
        gap,
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: mint,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ШАГ ${index + 1} ИЗ ${steps.length}', style: label),
              gap,
              Row(
                children: [
                  for (int i = 0; i < steps.length; i++)
                    Expanded(
                      child: Container(
                        height: 5,
                        margin: const EdgeInsets.only(right: 4),
                        color: i <= index ? pine : Colors.white,
                      ),
                    ),
                ],
              ),
              gap,
              Text(
                '${current.minutes} мин  ·  ${current.heat}',
                style: heading(18, orange),
              ),
              gap,
              Text(
                current.instruction,
                style: const TextStyle(fontSize: 17, height: 1.45),
              ),
              gap,
              StepTimer(current.minutes, key: ValueKey(index)),
              const Divider(height: 26),
              Wrap(
                spacing: 6,
                children: [
                  IconButton(
                    onPressed: index == 0
                        ? null
                        : () => setState(() => index--),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  FilledButton(
                    onPressed: () =>
                        setState(() => index = (index + 1) % steps.length),
                    child: Text(
                      index == steps.length - 1 ? 'Сначала' : 'Далее',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (expanded)
          for (final (i, s) in steps.indexed) ...[
            gap,
            Text(
              '${i + 1}.  ${s.heat}  ·  ${s.minutes} мин',
              style: heading(17),
            ),
            const SizedBox(height: 6),
            Text(s.instruction, style: const TextStyle(height: 1.45)),
          ],
        gap,
        Text(
          'Время указано для одной партии. При переходе к другому шагу таймер сбрасывается.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class StepTimer extends StatefulWidget {
  final int minutes;
  const StepTimer(this.minutes, {super.key});
  @override
  State<StepTimer> createState() => _StepTimerState();
}

class _StepTimerState extends State<StepTimer> {
  Timer? ticker;
  late int left = widget.minutes * 60;
  void stop() {
    ticker?.cancel();
    ticker = null;
  }

  void toggle() {
    if (ticker != null) {
      setState(stop);
      return;
    }
    if (left == 0) left = widget.minutes * 60;
    final start = left;
    setState(() {
      ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          left = max(0, start - timer.tick);
          if (left == 0) stop();
        });
      });
    });
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 4,
    children: [
      IconButton.filled(
        onPressed: toggle,
        tooltip: ticker == null ? 'Запустить таймер' : 'Пауза',
        icon: Icon(ticker == null ? Icons.play_arrow : Icons.pause),
      ),
      Text(
        left == 0
            ? 'Время вышло'
            : '${(left ~/ 60).toString().padLeft(2, '0')}:${(left % 60).toString().padLeft(2, '0')}',
        style: heading(20),
      ),
      IconButton(
        onPressed: () => setState(() {
          stop();
          left = widget.minutes * 60;
        }),
        tooltip: 'Сбросить таймер',
        icon: const Icon(Icons.refresh),
      ),
    ],
  );
}
