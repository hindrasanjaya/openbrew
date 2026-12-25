import 'package:material_ui/material_ui.dart';

ThemeData brewTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  Color pair(int day, int night) => Color(dark ? night : day);
  final paper = pair(0xfff6f5f2, 0xff151515);
  final card = pair(0xffffffff, 0xff211f1e);
  final ink = pair(0xff262320, 0xfff4f0eb);
  final accent = pair(0xff94482e, 0xffefae8c);
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xffae684c),
    brightness: brightness,
    surface: paper,
    onSurface: ink,
    onSurfaceVariant: pair(0xff655f5a, 0xffc4bdb7),
    primary: accent,
    onPrimary: pair(0xffffffff, 0xff412315),
    primaryContainer: pair(0xfff5e4da, 0xff483027),
    onPrimaryContainer: pair(0xff713620, 0xffffd9c6),
    secondaryContainer: pair(0xffefe0d6, 0xff49352d),
    onSecondaryContainer: pair(0xff6b351f, 0xffffd9c6),
    outlineVariant: pair(0xffe5e0db, 0xff393532),
    surfaceContainerLow: card,
    surfaceContainer: card,
    surfaceContainerHigh: pair(0xffefece8, 0xff2a2725),
    surfaceContainerHighest: pair(0xffeae6e1, 0xff34302e),
    inverseSurface: pair(0xff282421, 0xff302a26),
    onInverseSurface: const Color(0xfffffaf4),
    inversePrimary: const Color(0xffefb99b),
  );
  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: paper,
    listTileTheme: ListTileThemeData(tileColor: card),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      height: 72,
      elevation: 0,
      indicatorColor: colors.secondaryContainer,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textTheme: TextTheme(
      headlineMedium: TextStyle(
        fontSize: 31,
        letterSpacing: -1.1,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
    ),
  );
}
