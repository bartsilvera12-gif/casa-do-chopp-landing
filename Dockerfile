# Sitio estático de Casa do Chopp servido con nginx, para Coolify.
#
# No hay nada que compilar: el sitio es index.html, support.js y la carpeta assets.
# Se copia tal cual sobre la imagen oficial de nginx.
#
# En Coolify, al crear la app:
#   · Build Pack: Dockerfile
#   · Dominio: http://casadochopp.com.py   (sin la "s": Cloudflare pone el TLS)
#   · Port / Ports exposes: 80             (Coolify lo deja en 3000 por defecto y no enruta)
FROM nginx:1.27-alpine

# Config propia: URLs sin .html (como hacía cleanUrls de Vercel) y caché de los assets.
COPY nginx.conf /etc/nginx/conf.d/default.conf

COPY --chown=nginx:nginx . /usr/share/nginx/html
# Lo que no es del sitio no tiene por qué viajar en la imagen.
RUN rm -rf /usr/share/nginx/html/Dockerfile \
           /usr/share/nginx/html/nginx.conf \
           /usr/share/nginx/html/vercel.json \
           /usr/share/nginx/html/README.md \
           /usr/share/nginx/html/.dockerignore

EXPOSE 80

# Coolify mira esto para saber si la app levantó. Pega a /healthz y no a /, porque
# en modo mantenimiento / responde 503 y wget sale con error: Coolify daba el
# contenedor por enfermo y revertía el deploy. /healthz responde 200 siempre.
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1/healthz >/dev/null 2>&1 || exit 1
