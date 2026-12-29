# Casa do Chopp — Landing page

Landing page estática de Casa do Chopp (Ciudad del Este, PY).

## Contenido

- `index.html` — landing principal
- `support.js` — runtime del documento (no editar a mano)
- `assets/` — imágenes y video

## Conexión con el ERP

El formulario de reserva manda la solicitud al ERP de Casa do Chopp
(`casadochopp.neura.com.py`), donde cae en **Alquiler de equipos › Solicitudes**. Una solicitud no
reserva ninguna chopera: el operador verifica la disponibilidad, le asigna la máquina y recién ahí
se vuelve reserva. El calendario además apaga los días en los que no queda ninguna chopera libre.

Para que funcione hay que cargar el token en `index.html`:

```js
const ERP_URL = 'https://casadochopp.neura.com.py';
const ERP_TOKEN = '';   // ← ERP › Alquiler de equipos › Solicitudes › Formulario web
```

Con `ERP_TOKEN` vacío el sitio queda en modo demostración: el formulario muestra un código pero no
envía nada, y lo dice en pantalla. El token es público (viaja en este HTML): solo habilita enviar
una solicitud y consultar qué días están llenos. Se puede regenerar o apagar desde el ERP.

El panel interno de demostración se retiró: las solicitudes y la agenda de entregas se ven en el
ERP, que ya tiene esas pantallas con usuarios y permisos de verdad.

## Modo mantenimiento

**Ahora mismo el sitio está en mantenimiento**: todo responde `mantenimiento.html` con código
`503`, que es el correcto para una caída temporal — Google no reemplaza el sitio por este aviso y
Cloudflare no lo cachea.

El interruptor está en `nginx.conf`, en el bloque marcado al principio del archivo.

**Para volver a publicar el sitio:**

1. en `nginx.conf`, comentar el `location /` que hace `return 503` y el `location = /index.html`
   que lo acompaña;
2. descomentar el `location /` con `try_files` y el `location = /index.html` con `Cache-Control`;
3. commit y push: Coolify despliega solo.

## Deploy

Coolify despliega esta rama (`main`) en cada push, a través de la aplicación de GitHub
`coolify-neura`. Antes el repo estaba cargado como "Public GitHub", que clona pero no recibe
avisos de GitHub, así que cada publicación había que dispararla a mano desde el panel — y era
fácil pushear un cambio y creer que ya estaba en el aire.

El healthcheck del Dockerfile pega a `/healthz`, que responde `200` siempre — también en
mantenimiento. Si apuntara a `/` recibiría el `503` y Coolify revertiría el deploy.

Los `assets/` y los iconos se siguen sirviendo durante el mantenimiento, porque la página usa el
logo. Para ver el sitio real mientras tanto, se levanta en local (ver más abajo): el modo
mantenimiento vive en nginx, no en el HTML.

## Deploy en Vercel

Es un sitio 100% estático, sin build. Al importar el repo en Vercel:

- **Framework Preset:** Other
- **Build Command:** (vacío)
- **Output Directory:** `.` (raíz)
- **Install Command:** (vacío)

## Local

```bash
npx serve .
```
