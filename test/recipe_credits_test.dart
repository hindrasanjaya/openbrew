import 'package:brewcadence/source_links.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart' show WebViewWidget;
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'fixture.dart';

class _PlayerPlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) => _Controller(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => _Player(params);
}

class _Controller extends PlatformWebViewController {
  _Controller(super.params) : super.implementation();
  String html = '';

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {
    this.html = html;
  }
}

class _Player extends PlatformWebViewWidget {
  _Player(super.params) : super.implementation();
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

void main() {
  testWidgets(
    'inline player loads without a tap, changes recipes and leaves with the page',
    (tester) async {
      WebViewPlatform.instance = _PlayerPlatform();
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> show(String name) async {
        final recipe = recipes.firstWhere((r) => r.name.contains(name));
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: ListView(children: [RecipeCredits(recipe)])),
          ),
        );
        await tester.pumpAndSettle();
      }

      String html() =>
          (tester
                      .widget<WebViewWidget>(find.byType(WebViewWidget))
                      .platform
                      .params
                      .controller
                  as _Controller)
              .html;
      await show('Sherrycipe');
      expect(find.text('Sherry Hsu'), findsOneWidget);
      expect(find.text('Video by The Coffee Chronicler'), findsOneWidget);
      expect(find.byType(SourceLink), findsOneWidget);
      expect(
        html(),
        contains('youtube-nocookie.com/embed/wCNxPYyGWoo?playsinline=1'),
      );
      expect(html(), isNot(contains('autoplay=1')));
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
      await tester.pumpAndSettle();
      expect(find.byType(WebViewWidget, skipOffstage: false), findsNothing);
      nav.pop();
      await tester.pumpAndSettle();
      await show('Devil');
      expect(html(), contains('/embed/gC8K40kZ_6E'));
      expect(find.text('Video by Tetsu Kasuya'), findsOneWidget);
      await show('Four pours');
      expect(find.text('u/StGrikus'), findsOneWidget);
      expect(find.byType(RecipeVideo), findsNothing);
      expect(find.byType(SourceLink), findsOneWidget);
      await show('Morning press');
      expect(find.text('BrewCadence'), findsOneWidget);
      expect(find.byType(SourceLink), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
