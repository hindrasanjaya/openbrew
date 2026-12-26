import 'package:material_ui/material_ui.dart';

const periwinkle = Color(0xffa1adff);
const midnight = Color(0xff141518);

ThemeData brewTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  Color pair(int day, int night) => Color(dark ? night : day);
  final paper = pair(0xfff3f4f7, 0xff101114);
  final card = pair(0xffffffff, 0xff1d1f24);
  final ink = pair(0xff141518, 0xfffafafb);
  final muted = pair(0xff606471, 0xffb6bac5);
  final accent = pair(0xff404bac, 0xffb6beff);
  final wash = pair(0xffe9ebff, 0xff292e54);
  final line = pair(0xffe5e6eb, 0xff33353c);
  final colors = ColorScheme.fromSeed(
    seedColor: periwinkle,
    brightness: brightness,
    surface: paper,
    onSurface: ink,
    onSurfaceVariant: muted,
    primary: accent,
    onPrimary: pair(0xffffffff, 0xff13193d),
    primaryContainer: wash,
    onPrimaryContainer: accent,
    secondaryContainer: wash,
    onSecondaryContainer: accent,
    outlineVariant: line,
    outline: muted,
    surfaceContainerLow: card,
    surfaceContainer: card,
    surfaceContainerHigh: pair(0xffeceef2, 0xff282a30),
    surfaceContainerHighest: pair(0xffe4e6ec, 0xff373941),
    inverseSurface: midnight,
    onInverseSurface: Colors.white,
    inversePrimary: const Color(0xffb6beff),
  );
  return ThemeData(
    fontFamily: 'Manrope',
    colorScheme: colors,
    scaffoldBackgroundColor: paper,
    dividerColor: line,
    appBarTheme: AppBarThemeData(
      backgroundColor: paper,
      scrolledUnderElevation: 0,
    ),

    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ink,
        foregroundColor: paper,
        minimumSize: const Size(48, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    textTheme: TextTheme(
      headlineMedium: TextStyle(
        fontSize: 30,
        letterSpacing: -1.1,
        fontWeight: FontWeight.w800,
        color: ink,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        letterSpacing: -.35,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: muted,
      ),
    ),
  );
}

class BrewSurface extends StatelessWidget {
  const BrewSurface({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      boxShadow: const [
        BoxShadow(
          color: Color(0x080d162b),
          offset: Offset(0, 5),
          blurRadius: 14,
        ),
      ],
    ),
    child: Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    ),
  );
}
