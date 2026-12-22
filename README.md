# Mis turnos

Calendario de turnos de trabajo para el móvil, al estilo de Shifter.

- Pinta tus turnos en el mes (mañana, tarde, noche, partido, libre, vacaciones…), con horario, € por hora y € fijo.
- Festivos nacionales, de Castilla y León y locales de León en rojo (con opción de añadir los tuyos).
- Importa el cuadrante del equipo desde Excel y ve con quién coincides cada día.
- Resumen: horas, saldo anual, reparto del año frente al equipo, cambios de turno y nómina estimada.
- 20 plantillas de colores, tiempo opcional en el calendario, exportación .ics.
- App Android: sincroniza con el calendario del móvil (Google / Samsung), widget de agenda, avisos y cambio de sonido al entrar y salir del turno.

## Usarla

- **En el navegador:** https://alexisvergaraarias-hue.github.io/mis-turnos/
- **En Android:** descarga [`descargas/Mis-turnos.apk`](descargas/Mis-turnos.apk) e instálalo.

Los datos se guardan solo en tu dispositivo.

## Código

- `index.html`: toda la app web en un único archivo.
- `android/`: proyecto Android (apktool + smali). `android/build.sh` mete la web en el APK y lo firma con tu propia clave.
