# Plan Guau 2.0 — paquete de actualización

## Qué contiene
- `index.html`: versión ampliada basada en la versión anterior de Plan Guau.
- `supabase_schema.sql`: esquema inicial para cuentas y datos multiusuario en Supabase.

## Importante antes de publicar
Esta entrega amplía la interfaz y añade módulos funcionales locales: perfiles múltiples, calendario existente, alimentación, peso, gastos, ficha de emergencia, alerta compartible, propuestas de establecimientos, comunidad local de demostración y lista de cuidadores.

**El registro de cuentas está preparado para Supabase, pero todavía no está conectado a un proyecto real.** La sincronización de mascotas, documentos, viajes, publicaciones y cuidadores entre distintos usuarios/dispositivos tampoco está activada. Los módulos que muestran el aviso de demostración guardan datos solo en el navegador de ese dispositivo. No se deben introducir contraseñas reales ni documentos sensibles hasta terminar la conexión y las pruebas de seguridad.

La búsqueda automática de establecimientos, revisión editorial, publicación verificada, chat privado, notificaciones push, pagos Premium y conexión con fabricantes GPS requieren servicios e integraciones adicionales. Esta versión incluye la estructura visual y formularios iniciales, no esos servicios externos.

## Publicar primero la interfaz
1. No borres el repositorio ni los archivos actuales.
2. Descarga y descomprime el ZIP.
3. En GitHub abre el repositorio `plan-guau` y entra en `index.html`.
4. Usa el lápiz **Edit** o la opción de subir archivo para sustituir únicamente `index.html` por este archivo.
5. Conserva `manifest.webmanifest` (o `manifest.json`), `sw.js` / `service-worker.js`, la carpeta `icons` y los demás archivos PWA existentes.
6. Haz Commit changes. Después abre la web y actualiza la página. Si aparece la versión anterior, prueba borrar la caché del sitio o cerrar y volver a abrir la PWA.

## Activar registro real con Supabase
1. Crea un proyecto en https://supabase.com/.
2. En el panel, abre SQL Editor y ejecuta el contenido de `supabase_schema.sql`.
3. En Project Settings → API copia Project URL y la clave **anon/public** (nunca la `service_role`).
4. En `index.html`, busca estas líneas al final:
   `window.PG_SUPABASE_URL = "";`
   `window.PG_SUPABASE_ANON_KEY = "";`
   y pega los dos valores entre comillas.
5. En Authentication → URL Configuration configura la URL de tu web publicada y sus redirect URLs.
6. Prueba registro, confirmación por correo e inicio de sesión.

El formulario de registro crea usuarios en Supabase una vez configuradas las claves. Antes de abrirlo al público, hay que completar la sincronización de cada módulo con las tablas, el almacenamiento privado de archivos, las políticas de cuidadores y las herramientas de moderación. No publiques la `service_role` en el HTML.

## Próxima etapa técnica
- Sincronización de todos los módulos con Supabase y migración segura de datos locales.
- Almacenamiento privado de documentos y adjuntos de viajes.
- Roles y permisos reales de cuidadores.
- Comunidad multiusuario con comentarios, denuncias, bloqueos y moderación.
- Panel editorial para investigar, verificar y actualizar establecimientos.
- Suscripciones y GPS tras elegir proveedores compatibles.
