
# Etapa 1: Build de la aplicación
FROM node:22-alpine AS builder

WORKDIR /app

# Copiar dependencias para aprovechar la caché de Docker
COPY package.json package-lock.json ./

# Instalar dependencias de desarrollo y producción
RUN npm ci

# Copiar el código fuente
COPY src/ ./src/

# Ejecutar el build de la aplicación
RUN npm run build

# Eliminar las dependencias de desarrollo
RUN npm prune --omit=dev

# Etapa 2: Imagen de producción
FROM node:22-alpine AS production

WORKDIR /app

ENV NODE_ENV=production

# Copiar únicamente los archivos necesarios para producción
COPY --from=builder --chown=node:node /app/package.json ./
COPY --from=builder --chown=node:node /app/node_modules ./node_modules
COPY --from=builder --chown=node:node /app/dist ./dist

# Ejecutar la aplicación con un usuario no root
USER node

EXPOSE 3000

CMD ["node", "dist/index.js"]
