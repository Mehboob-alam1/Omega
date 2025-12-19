import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const JobContractApp());
}

class JobContractApp extends StatelessWidget {
  const JobContractApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JobContract WebView',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const JobContractWebViewPage(),
    );
  }
}

class JobContractWebViewPage extends StatefulWidget {
  const JobContractWebViewPage({super.key});

  @override
  State<JobContractWebViewPage> createState() => _JobContractWebViewPageState();
}

class _JobContractWebViewPageState extends State<JobContractWebViewPage> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFFFFFFF))
      // Forza il layout mobile del sito usando uno user-agent da browser mobile
      ..setUserAgent(
        'Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Mobile Safari/537.36',
      )
      ..enableZoom(true)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            // Prova a ridurre lo zoom della pagina per mostrare più contenuto orizzontale,
            // così le tabelle/fatture e i bottoni download sono visibili
            // e aggiungi un po' di spazio tra il menu e il titolo \"Admin dashboard\".
            _controller.runJavaScript("""
              try {
                // Zoom globale e scroll orizzontale
                document.body.style.zoom = '0.85';
                document.documentElement.style.overflowX = 'auto';
                document.body.style.overflowX = 'auto';

                // Aggiungi spazio tra il bottone menu e il titolo nella top bar
                const header = document.querySelector('header, [role=\"banner\"]');
                if (header) {
                  const firstButton = header.querySelector('button');
                  if (firstButton) {
                    firstButton.style.marginRight = '12px';
                  }
                }
              } catch (e) {}
            """);
            setState(() => _isLoading = false);
          },
        ),
      )
      ..loadRequest(
        Uri.parse('https://task-manager-mvp.netlify.app/'),
      );
  }

  Future<bool> _onWillPop() async {
    if (await _controller.canGoBack()) {
      _controller.goBack();
      return false; // Non chiudere l'app, vai indietro nella WebView
    }
    return true; // Chiudi l'app se non c'è storia
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              if (await _controller.canGoBack()) {
                _controller.goBack();
              } else {
                // Se non può tornare indietro nella WebView, non chiudiamo la schermata principale.
                // Puoi cambiare questo comportamento se vuoi chiudere l'app.
              }
            },
          ),
          title: SizedBox(
            height: 32,
            child: Image.asset(
              'assets/images/task_logo.png',
              fit: BoxFit.contain,
            ),
          ),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
}
