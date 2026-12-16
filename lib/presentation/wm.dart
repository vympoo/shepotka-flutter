part of 'home.dart';

class KitchenWM extends WidgetModel<Home, KitchenModel> {
  KitchenWM(super.model);
  final state = ValueNotifier(const Kitchen());
  final tab = ValueNotifier(0);
  final query = TextEditingController();
  final revision = ValueNotifier(0);
  String meal = 'Все';
  bool quick = false, ready = false;
  int featured = 0;
  Future<void> queue = Future.value();
  List<Recipe> related(Recipe recipe) => model.planner.related(recipe);
  List<Recipe> get recipes => model.planner.recipes;
  List<String> get products =>
      recipes.expand((r) => r.ingredients.keys).toSet().toList()..sort();
  List<Recipe> get modelMatches => model.planner.find(state.value, ready: true);
  List<Recipe> get visible => model.planner.find(
    state.value,
    query: query.text,
    meal: meal,
    quick: quick,
    ready: ready,
    saved: tab.value == 2,
  );
  Map<String, Amount> get list => model.shopping(state.value);
  @override
  void initWidgetModel() {
    super.initWidgetModel();
    try {
      state.value = model.load();
    } catch (_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notice('Не удалось прочитать сохранённые данные');
      });
    }
  }

  void notice(String message) {
    if (isMounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void update(Kitchen next) {
    state.value = next;
    queue = queue.then((_) async {
      try {
        await model.save(next);
      } catch (_) {
        notice('Изменения не сохранены. Проверьте доступ к хранилищу.');
      }
    });
  }

  Set<T> flip<T>(Set<T> values, T value) {
    final copy = {...values};
    if (!copy.remove(value)) copy.add(value);
    return copy;
  }

  void favorite(Recipe r) =>
      update(state.value.copy(favorites: flip(state.value.favorites, r.id)));
  void toggleHome(String key) => update(
    state.value.copy(
      pantry: flip(state.value.pantry, key),
      bought: {...state.value.bought}..remove(key),
    ),
  );
  void check(String key) =>
      update(state.value.copy(bought: flip(state.value.bought, key)));
  void stock() => update(model.stock(state.value));
  void servings(Recipe r, int n) =>
      update(model.changeServings(state.value, r, n));
  void filters({String? group, bool? fast, bool? available}) {
    meal = group ?? meal;
    quick = fast ?? quick;
    ready = available ?? ready;
    revision.value++;
  }

  void reset() {
    query.clear();
    filters(group: 'Все', fast: false, available: false);
  }

  void navigate(int i) {
    if (i != tab.value) {
      reset();
      tab.value = i;
    }
  }

  void surprise() {
    featured =
        (featured + 1 + Random().nextInt(recipes.length - 1)) % recipes.length;
    revision.value++;
  }

  Future<void> copyList() async {
    await Clipboard.setData(
      ClipboardData(
        text: list.entries
            .where((e) => !state.value.bought.contains(e.key))
            .map((e) => '${e.key} — ${e.value}')
            .join('\n'),
      ),
    );
    notice('Список скопирован');
  }

  void open(Recipe recipe) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => Details(recipe, this)),
  );
  @override
  void dispose() {
    state.dispose();
    tab.dispose();
    query.dispose();
    revision.dispose();
    super.dispose();
  }
}
