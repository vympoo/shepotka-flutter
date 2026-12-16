import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/local_kitchen.dart';
import 'presentation/home.dart';
import 'presentation/model.dart';
import 'presentation/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = LocalKitchen(await SharedPreferences.getInstance());
  runApp(app(KitchenModel(store)));
}

Widget app(KitchenModel model) => MaterialApp(
  title: 'Щепотка',
  debugShowCheckedModeBanner: false,
  locale: const Locale('ru'),
  supportedLocales: const [Locale('ru')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  theme: ThemeData(
    scaffoldBackgroundColor: cream,
    colorScheme: ColorScheme.fromSeed(seedColor: pine).copyWith(
      primary: pine,
      surface: cream,
      onSurface: pine,
      secondaryContainer: mint,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 22),
      ),
    ),
  ),
  home: Home((_) => KitchenWM(model)),
);
