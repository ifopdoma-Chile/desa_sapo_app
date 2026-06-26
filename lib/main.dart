import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_app_installer/flutter_app_installer.dart';

// const Color primaryBlue = Colors.blue;
const Color primaryBlue = Color(0xFF002E5D);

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

////////////////////////////////////////////////////////////
/// AUTO UPDATE CON PROGRESO
////////////////////////////////////////////////////////////

Future<void> checkForUpdate(BuildContext context) async {
  try {
    final response = await http.get(
      Uri.parse("https://giscc.ifop.cl/descargas/versionv2.json"),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      String latestVersion = data["version"];
      String apkUrl = data["apk_url"];

      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      String currentVersion = packageInfo.version;

      if (latestVersion != currentVersion) {
        if (!context.mounted) return;
        _showUpdateDialog(context, apkUrl);
      }
    }
  } catch (e) {
    debugPrint("Error checking update: $e");
  }
}

void _showUpdateDialog(BuildContext context, String apkUrl) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      title: const Text("Actualización disponible"),
      content: const Text(
          "Hay una nueva versión disponible.\n\n¿Desea descargarla ahora?"),
      actions: [
        TextButton(
          child: const Text("Actualizar"),
          onPressed: () {
            Navigator.pop(context);
            _downloadWithProgress(context, apkUrl);
          },
        ),
      ],
    ),
  );
}

Future<void> _showErrorDialog(BuildContext context, String message) {
  if (!context.mounted) return Future.value();
  return showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Error"),
      content: Text(message),
      actions: [
        TextButton(
          child: const Text('Cerrar'),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  );
}

Future<void> _downloadWithProgress(BuildContext context, String url) async {
  final dir = await getExternalStorageDirectory();
  final filePath = "${dir!.path}/update.apk";

  double progress = 0;
  StateSetter? dialogSetState;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) {
      return StatefulBuilder(
        builder: (context, setState) {
          dialogSetState = setState;
          return AlertDialog(
            title: const Text("Descargando actualización"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(
                  value: progress,
                  color: primaryBlue,
                  backgroundColor: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text("${(progress * 100).toStringAsFixed(0)} %"),
              ],
            ),
          );
        },
      );
    },
  );

  try {
    await Dio().download(
      url,
      filePath,
      onReceiveProgress: (received, total) {
        if (total != -1) {
          if (dialogSetState != null) {
            dialogSetState!(() {
              progress = received / total;
            });
          }
        }
      },
    );
  } catch (e) {
    debugPrint("Error downloading APK: $e");
    if (context.mounted) {
      Navigator.pop(context);
      _showErrorDialog(context, "Error al descargar la actualización:\n$e");
    }
    return;
  }

  if (context.mounted) {
    Navigator.pop(context); // cerrar diálogo progreso
  }

  // Pequeño delay para que se cierre el diálogo antes de abrir el APK
  await Future.delayed(const Duration(milliseconds: 300));

  // Intentar instalar con flutter_app_installer
  try {
    await FlutterAppInstaller().installApk(
      filePath: filePath,
      silently: false,
    );
    // Si llegamos aquí, la instalación se inició correctamente
    await Future.delayed(const Duration(seconds: 1));
    exit(0);
  } catch (e) {
    debugPrint("Error installing APK with flutter_app_installer: $e");
    // Fallback: abrir el APK con el instalador del sistema usando Process
    if (context.mounted) {
      _showErrorDialog(context,
        "La descarga se completó pero no se pudo iniciar la instalación automática.\n\n"
        "Por favor, busca el archivo 'update.apk' en tus descargas e instálalo manualmente.\n\n"
        "Error: $e"
      );
    }
  }
}


////////////////////////////////////////////////////////////
/// MODELO
////////////////////////////////////////////////////////////

class SapoItem {
  final String title;
  final String image;
  final String url;

  SapoItem(this.title, this.image, this.url);
}

////////////////////////////////////////////////////////////
/// HOME SCREEN
////////////////////////////////////////////////////////////

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _version = "";

  @override
  void initState() {
    super.initState();
    _loadVersion();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkForUpdate(context);
    });
  }

  Future<void> _loadVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _version =
      "${packageInfo.version} (${packageInfo.buildNumber})";
    });
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Acerca de SIOM Chile"),
        content: SingleChildScrollView(
          child: ListBody(
            children: [
              const Text(
                  "Sistema Integrado de Observación Marina."),
              const SizedBox(height: 20),
              Text("Versión $_version"),
              const SizedBox(height: 10),
              const Text("Desarrollado por:"),
              const SizedBox(height: 10),
              const Text(
                  "Departamento de Oceanografía y Medio Ambiente, IFOP."),
              const SizedBox(height: 10),
              const Text(
                "© 2026 Todos los derechos reservados.",
                style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cerrar'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      SapoItem(
          "TSM",
          "assets/images/sapo1.png",
          "https://sapogis.ifop.cl/movil/tsm?token=DOMA_IFOP_777"),
      SapoItem(
          "Anomalía TSM",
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
        backgroundColor: primaryBlue,
        title: const Text(
          "SIOM Chile",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        // 🔵 ICONO DE INFORMACIÓN
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: "Acerca de",
            onPressed: () => _showAboutDialog(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "El Sistema Integrado de Observación Marina (SIOM) es una plataforma integrada que combina monitoreo ambiental en tiempo real, pronósticos climáticos y análisis de datos para apoyar la gestión sostenible de las pesquerías y la toma de decisiones en la región de la Gran Ecosistema Marino de la Corriente de Humboldt (GEMCH).",
            style: TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),

          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: items.map((item) {
              return SizedBox(
                width:
                MediaQuery.of(context).size.width / 2 - 24,
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WebViewScreen(
                          url: item.url,
                          title: item.title,
                        ),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 6,
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                      children: [
                        AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.asset(
                            item.image,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Padding(
                          padding:
                          const EdgeInsets.all(8.0),
                          child: Text(
                            item.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: primaryBlue,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 10),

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
                style: ElevatedButton.styleFrom(
                  foregroundColor: primaryBlue, // 🔵 texto azul
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Share.share(
                    'Descarga la App SIOM Chile aquí:\n'
                        'https://giscc.ifop.cl/descargas/siom_chile.apk',
                    subject: 'App SIOM Chile',
                  );
                },
                icon: const Icon(Icons.share),
                label: const Text("Compartir App"),
                style: ElevatedButton.styleFrom(
                  foregroundColor: primaryBlue, // 🔵 texto azul
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// WEBVIEW (GEOLOCATION FIX ANDROID 12+)
////////////////////////////////////////////////////////////

class WebViewScreen extends StatefulWidget {
  final String url;
  final String title;

  const WebViewScreen({
    super.key,
    required this.url,
    required this.title,
  });

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  InAppWebViewController? _controller;

  @override
  void initState() {
    super.initState();
    _initPermissions();
  }

  Future<void> _initPermissions() async {
    // Verifica si el servicio de ubicación está activo
    var status = await Permission.location.status;

    if (!status.isGranted) {
      await Permission.location.request();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryBlue,
        title: Text(
          widget.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: InAppWebView(
        initialUrlRequest: URLRequest(
          url: WebUri(widget.url),
        ),
        initialSettings: InAppWebViewSettings(
          javaScriptEnabled: true,
          geolocationEnabled: true,
          mediaPlaybackRequiresUserGesture: false,
        ),

        onWebViewCreated: (controller) {
          _controller = controller;
        },

        // 🔥 ESTA ES LA CLAVE DEL FIX 🔥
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

