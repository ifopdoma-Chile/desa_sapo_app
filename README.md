# sapo_chile

A new Flutter project.
Andrés García F.

## GIT Server

Comandos:
Revisar: git status
# Ver la URL exacta del remoto
git remote -v

# Ver en qué rama estás y cuál es el upstream
git branch -vv

# Confirmar que tus últimos commits realmente están en origin/master
git log --oneline --decorate -n 5
git ls-remote --heads origin



Actualizar hacia el servidor:
git add .
git commit -m "Actualización: descripción del cambio o mejoras"
git push

Actualizar desde el servidor:
git pull

Actualizar Versión:
Cambiar versión en:
pubspec.yaml
versionv2.json: el número de la versión
Aumentar número de versión en: pubspec.yaml

Generar APK:
flutter clean
flutter pub get
flutter build apk --release

## Probar en Móvil Conectado

**Revisar dispositivos:**
```bash
flutter devices
```

**Ejecutar directamente:**
```bash
flutter run
```

**Instalar APK manualmente (si ya existe):**
```bash
# Desinstalar versión previa (si da error de firmas)
adb uninstall com.example.sapo_chile

# Instalar nueva versión debug
adb install build/app/outputs/flutter-apk/app-debug.apk
```

Publicar APK en servidor 10.10.10.152:
scp ./versionv2.json agarcia@10.10.10.152:/Data/python/sapo2024/Sitio_web/descargas/versionv2.json
scp ./build/app/outputs/flutter-apk/app-release.apk agarcia@10.10.10.152:/Data/python/sapo2024/Sitio_web/descargas/sapo_chile.apk

scp ./versionv2.json agarcia@10.10.10.193:/Data/sapo2024/Sitio_web/descargas/versionv2.json
scp ./build/app/outputs/flutter-apk/app-release.apk agarcia@10.10.10.193:/Data/sapo2024/Sitio_web/descargas/sapo_chile.apk