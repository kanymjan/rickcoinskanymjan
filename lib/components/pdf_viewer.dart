import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PDFViewScreen extends StatefulWidget {
  final String? url;
  final String? title;
  final String? authorId;

  const PDFViewScreen({super.key, this.url, this.title, this.authorId});

  @override
  State<PDFViewScreen> createState() => _PDFViewScreenState();
}

class _PDFViewScreenState extends State<PDFViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;

  static const _darkBg = Color(0xFF1A1A2E);
  static const _cardBg = Color(0xFF16213E);
  static const _accent = Color(0xFFE94560);

  @override
  void initState() {
    super.initState();
    final rawUrl = widget.url ?? '';
    if (rawUrl.isEmpty) {
      _hasError = true;
      _isLoading = false;
      return;
    }
    // Google Docs PDF viewer — works for any PDF URL
    final viewerUrl =
        'https://docs.google.com/viewer?url=${Uri.encodeComponent(rawUrl)}&embedded=true';

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(_darkBg)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) => setState(() => _isLoading = true),
        onPageFinished: (_) => setState(() => _isLoading = false),
        onWebResourceError: (_) =>
            setState(() { _hasError = true; _isLoading = false; }),
      ))
      ..loadRequest(Uri.parse(viewerUrl));
  }

  Future<void> _openExternal() async {
    final url = widget.url;
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkBg,
      appBar: AppBar(
        backgroundColor: _cardBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.title ?? 'PDF',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.open_in_browser_rounded, color: _accent),
            tooltip: "Открыть в браузере",
            onPressed: _openExternal,
          ),
          if (!_isLoading)
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Colors.white54),
              onPressed: () {
                setState(() { _hasError = false; _isLoading = true; });
                _controller.reload();
              },
            ),
        ],
      ),
      body: _hasError ? _errorView() : Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            Container(
              color: _darkBg,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: _accent),
                    const SizedBox(height: 20),
                    const Text("Загрузка PDF...", style: TextStyle(color: Colors.white60)),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _openExternal,
                      child: const Text("Открыть в браузере", style: TextStyle(color: _accent)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _errorView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.picture_as_pdf_rounded, color: Colors.white24, size: 80),
          const SizedBox(height: 20),
          const Text("Не удалось загрузить PDF", style: TextStyle(color: Colors.white60, fontSize: 16)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _openExternal,
            style: ElevatedButton.styleFrom(backgroundColor: _accent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
            icon: const Icon(Icons.open_in_browser_rounded, color: Colors.white),
            label: const Text("Открыть в браузере", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    ),
  );
}
