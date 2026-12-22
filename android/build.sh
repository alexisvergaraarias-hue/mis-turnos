#!/bin/sh
# Construye el APK de Mis turnos.
# Necesita: Java, apktool.jar y uber-apk-signer (uber.jar) en esta carpeta,
# y tu propia clave: KS=ruta.jks KS_PASS=contraseña ./build.sh
set -e
cd "$(dirname "$0")"
python3 mkweb.py
java -jar apktool.jar b app -o unsigned.apk
java -jar uber.jar -a unsigned.apk --ks "$KS" --ksAlias misturnos --ksPass "$KS_PASS" --ksKeyPass "$KS_PASS" -o out
cp out/unsigned-aligned-signed.apk ../descargas/Mis-turnos.apk
