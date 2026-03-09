# sapo_chile

A new Flutter project.
Andrés García F.

## GIT Server

Comandos:
Revisar: git status

Actualizar hacia el servidor:
git add .
git commit -m "Actualización: descripción del cambio o mejoras"
git push

Actualizar desde el servidor:
git pull

Actualizar Versión:
Cambiar versión en versionv2.json: el número de la versión
Aumentar número de versión en: pubspec.yaml

Generar APK:
flutter clean 
flutter pub get
flutter build apk --release

Publicar APK:
scp ./versionv2.json agarcia@10.10.10.193:/Data/sapo2024/Sitio_web/descargas/versionv2.json
scp ./build/app/outputs/flutter-apk/app-release.apk agarcia@10.10.10.193:/Data/sapo2024/Sitio_web/descargas/sapo_chile.apk