// ignore_for_file: camel_case_types, prefer_typing_uninitialized_variables

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebviewPage extends StatefulWidget {
  const WebviewPage({Key? key}) : super(key: key);

  @override
  State<WebviewPage> createState() => _WebviewPageState();
}

class _WebviewPageState extends State<WebviewPage> {
  WebViewController? _controller;
  bool _showStartupLogo = true;

  // Pede ao Android uma notificação local de teste pelo canal Flutter.
  Future<void> _scheduleTestNotification() async {
    String message;
    try {
      final scheduled = await const MethodChannel(
        'sgi/notifications',
      ).invokeMethod<bool>('scheduleTest');
      message = scheduled == true
          ? 'Notificação de teste em 5 segundos.'
          : 'Ativa as notificações da SGI - RC nas definições do Android.';
    } on PlatformException {
      message = 'Não foi possível agendar o teste.';
    } on MissingPluginException {
      message = 'Reinicia a app para ativar o teste de notificações.';
    }
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _hideStartupLogo() {
    if (mounted && _showStartupLogo) {
      setState(() => _showStartupLogo = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading bar.
          },
          onPageStarted: (String url) {},
          onPageFinished: (String url) => _hideStartupLogo(),
          onWebResourceError: (WebResourceError error) {
            // Um erro no documento principal também deve libertar o ecrã de abertura.
            if (error.isForMainFrame != false) {
              _hideStartupLogo();
            }
          },
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.startsWith('https://www.youtube.com/')) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse('http://sgi.domain.local/'));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('SGI - RC'),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                tooltip: 'Alertas',
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Alertas'),
                      content: const Text(
                        'As notificações do SGI ainda não estão configuradas.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const Text('Fechar'),
                        ),
                        if (!kIsWeb &&
                            defaultTargetPlatform == TargetPlatform.android)
                          TextButton(
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                              _scheduleTestNotification();
                            },
                            child: const Text('Enviar teste'),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          body: WebViewWidget(controller: _controller!),
        ),
        // A WebView carrega atrás do logótipo desde o primeiro ecrã.
        if (_showStartupLogo)
          ColoredBox(
            color: Colors.white,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/main_logo.png',
                    width: 220,
                    semanticLabel: 'VNC Group',
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Release Candidate Version',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black87),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
