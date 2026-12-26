import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import 'brew.dart';
import 'palette.dart';

class SourceLink extends StatelessWidget {
  const SourceLink(
    this.url, {
    super.key,
    this.label = 'Open source',
    this.showHost = true,
  });

  final String url, label;
  final bool showHost;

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
    label: Text(
      showHost
          ? '$label · ${Uri.parse(url).host.replaceFirst('www.', '')}'
          : label,
    ),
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

class RecipeCredits extends StatelessWidget {
  const RecipeCredits(this.recipe, {super.key});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final video = recipe.videoId;
    final videoUrl = video == null
        ? null
        : 'https://www.youtube.com/watch?v=$video';
    return BrewSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recipe by',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(recipe.author, style: theme.textTheme.titleMedium),
                if (recipe.notes case final notes?) ...[
                  const SizedBox(height: 10),
                  Text(
                    notes,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ],
              ],
            ),
          ),
          if (video != null) ...[
            RecipeVideo(video, key: ValueKey(video)),
            if (recipe.videoAuthor != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
                child: Text(
                  'Video by ${recipe.videoAuthor}',
                  style: theme.textTheme.labelLarge,
                ),
              ),
          ],
          if (recipe.source case final source?)
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
              child: Wrap(
                children: [
                  if (source != videoUrl)
                    SourceLink(source, label: 'Original recipe'),
                  if (videoUrl != null)
                    SourceLink(
                      videoUrl,
                      label: 'Open on YouTube',
                      showHost: false,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class RecipeVideo extends StatelessWidget {
  const RecipeVideo(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) {
    // Remove the native player when another route covers the recipe.
    final visible = ModalRoute.isCurrentOf(context) ?? true;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 210),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: Colors.black,
          child: visible ? _InlinePlayer(id) : const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _InlinePlayer extends StatefulWidget {
  const _InlinePlayer(this.id);
  final String id;

  @override
  State<_InlinePlayer> createState() => _InlinePlayerState();
}

class _InlinePlayerState extends State<_InlinePlayer> {
  WebViewController? controller;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    // Detaching a native view alone can leave its audio playing.
    if (controller case final player?) unawaited(_stop(player));
    super.dispose();
  }

  Future<void> _stop(WebViewController player) async {
    try {
      await player.loadHtmlString('<html></html>');
    } on PlatformException {
      // The native view may already have been released.
    }
  }

  Future<void> _load() async {
    if (WebViewPlatform.instance == null) {
      failed = true;
      return;
    }
    try {
      final params = WebViewPlatform.instance is WebKitWebViewPlatform
          ? WebKitWebViewControllerCreationParams(
              allowsInlineMediaPlayback: true,
            )
          : const PlatformWebViewControllerCreationParams();
      final player = WebViewController.fromPlatformCreationParams(params);
      await player.setJavaScriptMode(JavaScriptMode.unrestricted);
      if (!mounted) return;
      await player.loadHtmlString(
        '''<!doctype html>
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>body{margin:0;background:black}iframe{width:100%;height:100vh;border:0;display:block}</style>
<iframe src="https://www.youtube-nocookie.com/embed/${widget.id}?playsinline=1"
  title="Recipe video" allow="encrypted-media; picture-in-picture"></iframe>''',
        baseUrl: 'https://io.github.nseytgxm.openbrew/',
      );
      if (mounted) setState(() => controller = player);
    } on PlatformException {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (failed) {
      return const Center(
        child: Text(
          'Inline video unavailable',
          style: TextStyle(color: Colors.white),
        ),
      );
    }
    if (controller case final player?) return WebViewWidget(controller: player);
    return const Center(child: CircularProgressIndicator());
  }
}
