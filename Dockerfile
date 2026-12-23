# Etapa 1: Build de la aplicación con Node.js 24
FROM node:24-alpine3.25 AS builder

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY src/ ./src/
RUN npm run build
RUN npm prune --omit=dev

# Etapa 2: Imagen antigua exclusivamente para demostrar el Gatekeeper.
# NO publicar ni ejecutar como imagen productiva.
FROM node:14-alpine AS production

WORKDIR /app

ENV NODE_ENV=production

COPY --from=builder --chown=node:node /app/package.json ./
COPY --from=builder --chown=node:node /app/node_modules ./node_modules
COPY --from=builder --chown=node:node /app/dist ./dist

USER node

RUN node --version

EXPOSE 3000

CMD ["node", "dist/index.js"]
