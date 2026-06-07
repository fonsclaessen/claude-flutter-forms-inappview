import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

const _zohoFormUrl =
    'https://forms.zohopublic.eu/dortonline1/form/producten/formperma/HnqTcVmppA7Q_CBhdIj9MCXA-oaJRVFwxllBKKBMES4';

class WebViewPage extends StatefulWidget {
  const WebViewPage({super.key});

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  InAppWebViewController? _controller;
  bool _loading = true;

  final _settings = InAppWebViewSettings(
    javaScriptEnabled: true,
    domStorageEnabled: true,
    mediaPlaybackRequiresUserGesture: false,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zoho Form'),
        leading: BackButton(onPressed: () => Navigator.pop(context)),
      ),
      body: Stack(
        children: [
          InAppWebView(
            initialUrlRequest: URLRequest(url: WebUri(_zohoFormUrl)),
            initialSettings: _settings,
            onWebViewCreated: (controller) {
              _controller = controller;
              _registerJsBridge(controller);
            },
            onLoadStart: (_, url) {
              debugPrint('[WebView] loadStart: $url');
              setState(() => _loading = true);
            },
            onLoadStop: (_, url) {
              debugPrint('[WebView] loadStop: $url');
              setState(() => _loading = false);
            },
            onReceivedError: (_, request, error) {
              debugPrint('[WebView] error: ${error.description} (${request.url})');
              setState(() => _loading = false);
            },
            onReceivedHttpError: (_, request, response) {
              debugPrint('[WebView] HTTP ${response.statusCode}: ${request.url}');
            },
            onConsoleMessage: (_, msg) {
              debugPrint('[WebView console] ${msg.messageLevel}: ${msg.message}');
            },
          ),
          if (_loading)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }

  void _registerJsBridge(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'flutterBridge',
      callback: (args) {
        debugPrint('[JS→Flutter] $args');
        // Return value is sent back to JS as the resolved promise value.
        return {'status': 'ok', 'received': args};
      },
    );
  }
}
