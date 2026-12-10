# OmniWM Pomodoro Widget

Implement a native OmniShell Pomodoro widget for macOS, with a branded interface and installation guidance.

## Specs

S1. "crea una aplicacion pomodoro que permita tener sesiones de trabajo"
S2. "incluye sonidos, imagen de marca"
S3. "sube a github y cuando este lista dame el link para instalarla"
S4. "Widget nativo para OmniWM"
S5. "quiero un icono de color y llamativo, algo asi https://www.flaticon.com/free-icon/fruit_15625362?related_id=15625362"
S6. "este no me agrada, quitalo,  - Desde 5:00: indicador ECG visual, pero esto si:  - Desde 1:00: pulso visual más intenso y tic cada segundo, si y solo si los ultimos  tic cada 5 s."
S7. "los ultimos 5 min deben empezar con un tic, tic, tic y como un contador de signos vitales, y finaliza con el sonido final"
S8. "procede con los cambios"
S9. "debo poder adelantar un descanso corto/largo y/o dependiendo adelantar trabajo (esto por el tema de imprevistos)"
S10. "Comenzar de inmediato"
S11. "el boton skyp no funciona"
S12. "y los botones work short y long tampoco"
S13. "tengo recet phase y reset all (diferencia)"

## Tasks

- T1 — S1,S4 — Research OmniShell widget APIs and define the widget architecture — evidence: OmniWM 0.9.0 API review complete
- T2 — S1,S2,S4 — Implement timer state, controls, macOS notification bridge, and visual branding — commit: `28a020a`
- T3 — S3 — Write installation documentation, validate, and publish to GitHub — commit: `c0eeea8`
- T4 — S6,S7 — Adjust progressive urgency: remove the five-minute ECG visual; retain five-second ticks and apply visual pulse plus one-second ticks in the final minute — commit: `7af8bee`
- T5 — S5 — Replace the brand asset with the user-selected, attributed Flaticon asset — blocked: waiting for the user-downloaded source file
- T6 — S8 — Adopt selected SketchyBar reference patterns: distinct long-break state, compact break emphasis, reset current phase, and add five minutes — route: inline — commit: `9d916d7`
- T7 — S9,S10 — Add immediate manual jumps to work, short break, and long break without incrementing completed sessions — route: inline — commit: `6ae70bf`
- T8 — S11,S12 — Repair all configuration commands invoked from widget buttons — route: inline — commit: `e287661`

## Log

L1. acabo de instalar omniWM en mi mac y quiero saber si en Styles & Wiudgets puedo crear un pomodoro para que se sincronice con mi menu bar
L2. muy bien con esta base bien definida por favor crea una aplicacion pomodoro que permita tener sesiones de trabajo, incluye sonidos, imagen de marca, sube a github y cuando este lista dame el link para instalarla
L3. Widget nativo para OmniWM
L4. El usuario eligió notificaciones de macOS para el aviso sonoro si la integración disponible lo permite.
L5. Investigación: OmniWM 0.9.0 permite que un widget invoque un comando configurado con `fromWidgets = true`; el comando puede usar `omniwm.notify(text)`. La API no permite seleccionar ni garantizar un sonido de notificación.
L6. Validación: `python3 tests/check_package.py`, `bash -n install.sh`, `git diff --check` y el instalador en sandbox pasaron. El widget se instaló en `~/.config/omniwm/shell/widgets/pomodoro/` y `omniwmctl query shell-widgets` lo informó como `loaded`, sin problemas.
L7. Publicación: repositorio público en `https://github.com/statick88/omniwm-pomodoro`, con la rama predeterminada `feature/omniwm-pomodoro`.
L8. quiero un icono de color y llamativo, algo asi https://www.flaticon.com/free-icon/fruit_15625362?related_id=15625362, y empecemos con efectos, cuando estamos a 1 minuto de terminar los 25 min de trabajo debe empezar a resaltar, parpadear o algo por el estilo, y los ultimos 5 min deben empezar con un tic, tic, tic y como un contador de signos vitales, y finaliza con el sonido final
L9. Decisión del usuario: usar el icono Fruit 15625362 de Flaticon con atribución, una vez que entregue el archivo descargado; aplicar cadencia progresiva: ECG desde 5:00, tic cada 5 s, tic cada segundo durante el último minuto y alarma final.
L10. Validación: pruebas estructurales, instalador en sandbox y diagnóstico de OmniWM pasaron. Revisión nativa aprobada (lineage `review-adc682a5a32d2c36`); dejó una advertencia informativa sobre que las pruebas son inspecciones estructurales y no ejecutan los límites temporales de Luau.
L11. este no me agrada, quitalo,  - Desde 5:00: indicador ECG visual, pero esto si:  - Desde 1:00: pulso visual más intenso y tic cada segundo, si y solo si los ultimos  tic cada 5 s.
L12. Corrección de ejecución: OmniShell rechazó `omniwm.run` durante renderizado y callbacks de `omniwm.after`. El controlador de tics, transiciones y sonido se movió a un temporizador de `~/.config/omniwm/init.luau`, que tiene autoridad documentada para ejecutar efectos y leer/escribir el estado durable compartido.
L13. Validación: el widget recargado figura como `loaded` en `omniwmctl query shell-widgets`; las pruebas estructurales y del instalador pasan. La revisión nativa `review-9e07173b84f42a8d` fue aprobada, con advertencia informativa: la cadencia no está cubierta con una prueba ejecutable de timer/controlador.
L14. procede con los cambios
L15. Implementación de S8: el widget ahora diferencia descanso largo con `bed.double.fill`, muestra una etiqueta compacta `BREAK` o `LONG` en la barra, permite sumar cinco minutos, reiniciar la fase actual y reiniciar todas las fases. Validación estructural, del instalador y recarga de OmniWM pasaron; revisión nativa `review-d72a0d8e2c27b9f5` aprobada. La revisión dejó como seguimiento informativo que las pruebas de controles siguen siendo estructurales, no ejecutables contra el runtime de Luau.
L16. debo poder adelantar un descanso corto/largo y/o dependiendo adelantar trabajo (esto por el tema de imprevistos)
L17. Comenzar de inmediato
L18. Implementación de S9-S10: los controles Work, Short y Long delegan a comandos configurados de OmniWM. Cada salto inicia inmediatamente la duración completa elegida y no modifica `sessions`. Validación estructural, del instalador y recarga de OmniWM pasaron; revisión nativa `review-e46eba21323ceefe` aprobada. Seguimiento informativo: la prueba automatizada confirma estructura, no ejecuta una transición de Luau que demuestre la conservación del contador.
L19. el boton skyp no funciona
L20. y los botones work short y long tampoco
L21. tengo recet phase y reset all (diferencia)
L22. Primera corrección de S11-S12: Skip, Work, Short y Long usaron cadenas de acción directas. La validación manual informó que seguían sin funcionar.
L23. Diagnóstico: las cadenas de acción se resuelven como acciones de OmniShell; los comandos de configuración `fromWidgets` requieren `omniwm.invokeFlexCommand("<nombre exacto>")` dentro del manejador de clic. Se sustituyeron los cuatro manejadores y el widget volvió a cargar como `loaded` sin problemas de shell. Revisión nativa `review-7666e106ad081b82` aprobada. Pendiente: verificación manual de los clics nativos.
