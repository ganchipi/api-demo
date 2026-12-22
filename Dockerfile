# Etapa 1: build
FROM node:20-alpine AS builder
WORKDIR /app

# Copiar dependencias primero para aprovechar la caché de Docker
COPY package*.json ./
RUN npm ci --only=production

# Copiar fuentes y construir
COPY src/ ./src/
RUN mkdir -p dist && cp -r src/* dist/

# Etapa 2: imagen de producción
FROM node:20-alpine AS production
WORKDIR /app

# Solo dependencias de producción
COPY package*.json ./
RUN npm ci --only=production

# Copiar el build
COPY --from=builder /app/dist ./dist

EXPOSE 3000
CMD ["node", "dist/index.js"]
