#!/bin/bash
# Pobiera JRE 8 (OpenJDK 8 pod Android 4.4, ARM32) z releasu Google61/PojavLauncher-android4,
# odchudza je i zapisuje jako app/src/main/assets/jre8-arm.tar.gz
set -e
cd "$(dirname "$0")"
W=$(mktemp -d)
curl -fL --retry 3 --retry-delay 5 -o "$W/full.apk" https://github.com/Google61/PojavLauncher-android4/releases/download/ics_old/app-debug.apk
unzip -q "$W/full.apk" assets/components/jre/bin-arm.tar.xz -d "$W"
mkdir "$W/jre"
tar xJf "$W/assets/components/jre/bin-arm.tar.xz" -C "$W/jre"
cd "$W/jre"
rm -rf man lib/images lib/fonts lib/jfr lib/jfr.jar lib/applet lib/jvm.hprof.txt
# symlink -> zwykly plik (nasz rozpakowywacz tar pomija dowiazania symboliczne)
rm -f lib/aarch32/client/libjsig.so; cp lib/aarch32/libjsig.so lib/aarch32/client/libjsig.so
# sprawdzenie, ze JRE jest kompletne
for f in bin/java lib/aarch32/jli/libjli.so lib/aarch32/client/libjvm.so lib/aarch32/libjava.so lib/rt.jar; do
  [ -f "$f" ] || { echo "BRAK $f w JRE!"; exit 1; }
done
find . -type l | while read l; do echo "UWAGA: dowiazanie $l"; done
cd - >/dev/null
mkdir -p app/src/main/assets
tar --owner=0 --group=0 -C "$W/jre" -cf - . | gzip -9 > app/src/main/assets/jre8-arm.tar.gz
ls -la app/src/main/assets/jre8-arm.tar.gz
# server.jar 1.12.2 w APK (Android 4.4 nie dogaduje sie z HTTPS Mojanga)
curl -fL --retry 3 --retry-delay 5 -o app/src/main/assets/server.jar https://piston-data.mojang.com/v1/objects/886945bfb2b978778c3a0288fd7fab09d315b25f/server.jar
echo "886945bfb2b978778c3a0288fd7fab09d315b25f  app/src/main/assets/server.jar" | sha1sum -c -
ls -la app/src/main/assets
rm -rf "$W"
