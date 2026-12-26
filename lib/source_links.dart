import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class SourceLink extends StatelessWidget {
  const SourceLink(this.url, {super.key, this.label = 'Open source'});

  final String url, label;

  Future<void> _open(BuildContext context) async {
    try {
      if (await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } on PlatformException {
      // Keep the citation available even without a browser.
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Couldn’t open link'),
        content: SelectableText(url),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
    icon: const Icon(Icons.open_in_new, size: 18),
    label: Text('$label · ${Uri.parse(url).host.replaceFirst('www.', '')}'),
    onPressed: () => _open(context),
    onLongPress: () async {
      await Clipboard.setData(ClipboardData(text: url));
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Link copied')));
      }
    },
  );
}

class RecipeVideo extends StatelessWidget {
  const RecipeVideo(this.id, {super.key});
  final String id;

  void _show(BuildContext context) {
    // Create a player only on request. Closing the sheet removes the WebView.
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadHtmlString(
        '''<!doctype html>
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>body{margin:0;background:black}iframe{width:100%;height:100vh;border:0;display:block}</style>
<iframe src="https://www.youtube-nocookie.com/embed/$id?playsinline=1"
  title="Recipe video" allow="encrypted-media; picture-in-picture"></iframe>''',
        baseUrl: 'https://io.github.nseytgxm.openbrew/',
      );
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Align(
                alignment: Alignment.centerRight,
                child: CloseButton(),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 210),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: WebViewWidget(controller: controller),
                ),
              ),
              SourceLink(
                'https://www.youtube.com/watch?v=$id',
                label: 'Open video',
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    icon: const Icon(Icons.play_circle_outline),
    label: const Text('Watch video'),
    onPressed: () => _show(context),
  );
}
