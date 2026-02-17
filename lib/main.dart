import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  runApp(const SapoChileApp());
}

class SapoChileApp extends StatelessWidget {
  const SapoChileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

class SapoItem {
  final String title;
  final String image;
  final String url;

  SapoItem(this.title, this.image, this.url);
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Acerca de SAPO Chile"),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text("Sistema de Alerta, Predicción y Observación."),
                SizedBox(height: 20),
                Text("Versión 1.0.0"),
                SizedBox(height: 10),
                Text("Desarrollado por:"),
                SizedBox(height: 10),
                Text("Departamento de Oceanografía y Medio Ambiente, IFOP."),
                SizedBox(height: 10),
                Text(
                  "© 2026 Todos los derechos reservados.",
                  style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cerrar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      SapoItem(
          "Temperatura superficial",
          "assets/images/sapo1.png",
          "https://sapogis.ifop.cl/movil/tsm?token=DOMA_IFOP_777"),
      SapoItem(
          "Anomalía temp. superficial",
          "assets/images/sapo2.png",
          "https://sapogis.ifop.cl/movil/atsm?token=DOMA_IFOP_777"),
      SapoItem(
          "Clorofila",
          "assets/images/sapo3.png",
          "https://sapogis.ifop.cl/movil/clo?token=DOMA_IFOP_777"),
      SapoItem(
          "Vientos",
          "assets/images/sapo4.png",
          "https://sapogis.ifop.cl/movil/vientos?token=DOMA_IFOP_777"),
      SapoItem(
          "Corrientes",
          "assets/images/sapo5.png",
          "https://sapogis.ifop.cl/movil/corrientes?token=DOMA_IFOP_777"),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "SAPO Chile",
          style: TextStyle(
            color: Colors.blue, // Título en color azul
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Acerca de SAPO Chile',
            onPressed: () {
              _showAboutDialog(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Sistema de Alerta, Predicción y Observación (SAPO) surge como una solución innovadora e integrada para enfrentar problemáticas de Cambio Climático. Este sistema ofrece capacidades avanzadas de monitoreo en tiempo real, predicción climática y análisis de datos para optimizar la gestión sostenible de las pesquerías en la región del GEMCH.",
            style: TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          // Tarjetas
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: items.map((item) {
              return SizedBox(
                width: MediaQuery.of(context).size.width / 2 - 24,
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WebViewScreen(url: item.url),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 6,
                    child: Column(
                      children: [
                        Image.asset(item.image, fit: BoxFit.cover),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            item.title,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 30),

          // Botones inferiores
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () async {
                  final Uri email = Uri(
                    scheme: 'mailto',
                    path: 'ifopdoma@gmail.com',
                    query: 'subject=APP Consulta',
                  );
                  await launchUrl(email);
                },
                icon: const Icon(Icons.email),
                label: const Text("Contáctanos"),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Share.share(
                    'Descarga la App SAPO Chile aquí:\n'
                        'https://sapogis.ifop.cl/descargas/sapo-ifop.apk',
                    subject: 'App SAPO Chile',
                  );
                },
                icon: const Icon(Icons.share),
                label: const Text("Compartir App"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WebViewScreen extends StatefulWidget {
  final String url;

  const WebViewScreen({super.key, required this.url});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  InAppWebViewController? controller;

  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
  }

  Future<void> _requestLocationPermission() async {
    await Permission.location.request();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("SAPO Chile")),
      body: InAppWebView(
        initialUrlRequest: URLRequest(
          url: WebUri(widget.url),
        ),
        initialOptions: InAppWebViewGroupOptions(
          crossPlatform: InAppWebViewOptions(
            javaScriptEnabled: true,
            useShouldOverrideUrlLoading: true,
          ),
          android: AndroidInAppWebViewOptions(
            useHybridComposition: true,
            geolocationEnabled: true,
          ),
          ios: IOSInAppWebViewOptions(
            allowsInlineMediaPlayback: true,
          ),
        ),
        onWebViewCreated: (c) {
          controller = c;
        },
        androidOnGeolocationPermissionsShowPrompt:
            (controller, origin) async {
          return GeolocationPermissionShowPromptResponse(
            origin: origin,
            allow: true,
            retain: true,
          );
        },
      ),
    );
  }
}
