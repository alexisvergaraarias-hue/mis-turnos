# Mis turnos

Calendario de turnos de trabajo para el móvil, al estilo de Shifter.

- Pinta tus turnos en el mes (mañana, tarde, noche, partido, libre, vacaciones…), con horario, € por hora y € fijo.
- Festivos nacionales, autonómicos y locales en rojo (con opción de añadir los tuyos).
- Importa el cuadrante del equipo desde Excel y ve con quién coincides cada día.
- Resumen: horas, saldo anual, reparto del año frente al equipo, cambios de turno y nómina estimada.
- 32 plantillas de colores, tiempo opcional en el calendario, exportación .ics.
- App Android: sincroniza con el calendario del móvil (Google / Samsung), widget de agenda, avisos y cambio de sonido al entrar y salir del turno.

## Descargar

Última versión: **[Mis-turnos.apk](https://github.com/alexisvergaraarias-hue/mis-turnos/releases/latest/download/Mis-turnos.apk)** (Android).

Los datos se guardan en tu móvil. Solo salen de él si activas la copia en Google Drive o el envío a Google Calendar; si tienes la copia de seguridad de Android, también va en ella. La app consulta el tiempo en Open-Meteo (con la localidad que elijas) y las versiones nuevas en GitHub.

## Código

- `src/turnos.html`: toda la app en un único archivo.
- `android/`: proyecto Android (apktool + smali). `android/mkweb.py` mete la app dentro del APK.
- Cada cambio subido a `main` compila el APK con GitHub Actions, lo firma y lo publica en *Releases*.
