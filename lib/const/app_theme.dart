import 'package:material_ui/material_ui.dart';

/// アプリ全体の色を一括指定するぞという意気込み。(seedColor: Colors.green)で自動生成すると全体的に緑がかった感じで好みではないので結局個別に指定することに…
final zundaGreenTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.white).copyWith(
    primary: Colors.green.shade200,
    secondary: Colors.green.shade400, // primaryだと視認性が悪いときに使うつもり
    surface: Colors.white,
  ),
  appBarTheme: AppBarTheme(
    foregroundColor: Colors.black54,
    backgroundColor: Colors.white.withAlpha(230),
    surfaceTintColor: Colors.grey,
    iconTheme: IconThemeData(color: Colors.black87),
  ),
  textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: Colors.black87)),
  progressIndicatorTheme: ProgressIndicatorThemeData(linearTrackColor: Colors.grey.shade300),
  navigationBarTheme: NavigationBarThemeData(indicatorColor: Colors.green.shade100),
  navigationRailTheme: NavigationRailThemeData(
    indicatorColor: Colors.green.shade100,
    backgroundColor: ColorScheme.fromSeed(seedColor: Colors.white).surfaceContainer, // navigationBarのときと同じにする
  ),
);
