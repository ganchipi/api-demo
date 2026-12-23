
# Etapa 1: Build de la aplicación con Node.js 24
FROM node:24-alpine3.25 AS builder

WORKDIR /app

# Copiar dependencias para aprovechar la caché de Docker
COPY package.json package-lock.json ./

# Instalar dependencias de desarrollo y producción
RUN npm ci

# Copiar el código fuente
COPY src/ ./src/

# Ejecutar el build de la aplicación
RUN npm run build

# Eliminar dependencias de desarrollo
RUN npm prune --omit=dev

# Etapa 2: Imagen de producción mínima, sin npm ni Yarn
FROM alpine:3.25 AS production

WORKDIR /app

ENV NODE_ENV=production

# Instalar únicamente las librerías necesarias para el runtime
RUN apk add --no-cache \
    libstdc++ \
    libatomic \
    ca-certificates \
    dumb-init

# Crear un usuario sin privilegios de root
RUN addgroup -g 1000 node && \
    adduser -u 1000 -G node -s /bin/sh -D node

# Copiar únicamente el ejecutable de Node.js 24
COPY --from=builder /usr/local/bin/node /usr/local/bin/node

# Copiar los archivos necesarios para producción
COPY --from=builder --chown=node:node /app/package.json ./
COPY --from=builder --chown=node:node /app/node_modules ./node_modules
COPY --from=builder --chown=node:node /app/dist ./dist

# Ejecutar la aplicación con un usuario no root
USER node

# Verificar que el runtime funciona correctamente
RUN node --version

EXPOSE 3000

CMD ["dumb-init", "node", "dist/index.js"]
