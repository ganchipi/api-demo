# API Demo — Microservicio Express

[![CI Pipeline](https://github.com/ganchipi/api-demo/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/ganchipi/api-demo/actions/workflows/ci.yml)
[![CD Pipeline](https://github.com/ganchipi/api-demo/actions/workflows/cd.yml/badge.svg?branch=main)](https://github.com/ganchipi/api-demo/actions/workflows/cd.yml)

> **Trabajo Práctico Integrador · Curso CI/CD · UTN.BA**

API REST desarrollada con Node.js y Express que demuestra la integración con workflows reutilizables, automatización de CI/CD, optimización de builds y controles de seguridad mediante Trivy.

**Autora:** [Gabriela Laura Anchipi (@ganchipi)](https://github.com/ganchipi)

---

## 📋 Descripción de la API

| Método | Ruta | Respuesta |
| --- | --- | --- |
| GET | `/` | `{"message":"CI/CD Pipeline - ganchipi","version":"1.0.0"}` |
| GET | `/health` | Estado del servicio y tiempo de actividad (`uptime`) |

## 🏗️ Arquitectura

La solución se divide en dos repositorios:

| Repositorio | Responsabilidad |
| --- | --- |
| [ci-central](https://github.com/ganchipi/ci-central) | Composite Actions y workflows reutilizables |
| [api-demo](https://github.com/ganchipi/api-demo) | Código de la aplicación, Dockerfile y workflows consumidores |

```mermaid
flowchart TD
    A[Push a main] --> B[CI Pipeline]
    B --> C[Build y Test Node.js 24]
    B --> D[Matrix Node.js 22 y 24]
    C --> E{CI exitoso}
    D --> E
    E -->|No| F[No ejecutar CD]
    E -->|Sí| G[CD Pipeline]
    G --> H[Docker Build local]
    H --> I{Trivy Security Gate}
    I -->|CRITICAL| J[Bloquear publicación]
    I -->|Sin CRITICAL| K[Publicar en GHCR]
```

La lógica de los pipelines se mantiene en `ci-central`, aplicando el principio DRY y separando las responsabilidades de la aplicación y la infraestructura de CI/CD.

---

## 🚀 Ejecución local

### Requisitos

- Node.js 24.
- npm.

```bash
git clone https://github.com/ganchipi/api-demo.git
cd api-demo
npm ci
npm test
npm run build
npm start
```

El servidor queda disponible en `http://localhost:3000`.

**Probar los endpoints:**

```bash
curl http://localhost:3000/
curl http://localhost:3000/health
```

---

## 🔧 Integración CI/CD

### 1. Integración continua — `ci.yml`

Se ejecuta ante un push a `main`, pull requests hacia `main` o mediante ejecución manual.

| Job | Workflow reutilizable |
| --- | --- |
| Build y Test | `reusable-node-build.yml` |
| Compatibilidad de versiones | `reusable-node-matrix.yml` |

Incluye checkout, Setup Node.js, caché de npm, instalación reproducible, tests, compilación y publicación de artefactos.

La matrix valida **Node.js 22 y 24** en paralelo. Con `concurrency` y `cancel-in-progress: true` se cancelan las ejecuciones anteriores del mismo grupo.

### 2. Entrega continua — `cd.yml`

Se activa mediante `workflow_run` cuando finaliza el CI. Solo procede si la ejecución es exitosa, corresponde a `main` del mismo repositorio y fue iniciada por push o ejecución manual.

Consume `reusable-docker-trivy.yml` y pasa el SHA exacto del commit validado por CI.

1. Descargar el commit validado.
2. Construir la imagen Docker localmente.
3. Escanear la imagen con Trivy.
4. Si supera el escaneo, autenticarse en GHCR.
5. Publicar la misma imagen escaneada, con SHA completo y, cuando corresponde, `latest`.

---

## 🐳 Dockerfile multi-stage

| Etapa | Imagen base | Responsabilidad |
| --- | --- | --- |
| Builder | `node:24-alpine3.25` | Instalar dependencias, compilar y eliminar dependencias de desarrollo |
| Production | `alpine:3.25` | Ejecutar la aplicación con el runtime Node.js 24 y solo los componentes necesarios |

La etapa de producción no incluye npm ni Yarn. El proceso se ejecuta con un usuario no root y utiliza `dumb-init`.

La imagen se publica en GitHub Container Registry:

```text
ghcr.io/ganchipi/api-demo
```

Si el paquete es público, o luego de autenticarse con permisos de lectura si es privado:

```bash
docker pull ghcr.io/ganchipi/api-demo:latest
docker run --rm -p 3000:3000 ghcr.io/ganchipi/api-demo:latest
```

## 🧪 Tests automatizados

Los tests con Jest y Supertest validan los endpoints de la API.

```bash
npm test
```

- `GET /`: respuesta HTTP 200 y mensaje esperado.
- `GET /health`: respuesta HTTP 200 y estado del servicio.

---

## 🛡️ Security Gate

Trivy analiza vulnerabilidades del sistema operativo y de las librerías. Si detecta una vulnerabilidad crítica, el workflow termina con código 1 y no publica la imagen.

| Parámetro | Valor |
| --- | --- |
| Severidad | CRITICAL |
| Exit code | 1 |
| Ignore unfixed | false |

La autenticación y el push ocurren únicamente después del escaneo exitoso.

### Prueba del Gatekeeper

- Una ejecución anterior del CD evidenció un bloqueo real de seguridad.
- La migración a Node.js 24 y la eliminación de npm de la imagen productiva permitieron obtener una ejecución exitosa.
- Para reproducir el ejercicio de la consigna se puede utilizar temporalmente `node:14-alpine` en la etapa de producción y activar `gatekeeper_demo: true` en el caller. El resultado esperado es que falle el paso de Trivy; una protección adicional evita publicar la imagen de prueba si la detección esperada no se produce.
- Después de la prueba se restaura el Dockerfile seguro y se desactiva el modo de demostración.

## ⚡ Optimización y trazabilidad

- Caché de npm y capas Docker.
- Instalación reproducible con `npm ci`.
- Matrix paralela y control de concurrencia.
- Imagen Docker multi-stage.
- Permisos explícitos y autenticación mediante `GITHUB_TOKEN`.
- Tags basados en el SHA completo del commit y metadata OCI.
- Publicación de la misma imagen que superó el escaneo.

---

## 📊 Evidencias del proyecto

| Ejecución | Resultado | Enlace |
| --- | --- | --- |
| CD #9 | ❌ Security Gate bloqueado | [Ver ejecución](https://github.com/ganchipi/api-demo/actions/runs/51201227162) |
| CI #4 | ✅ Build y tests exitosos | [Ver ejecución](https://github.com/ganchipi/api-demo/actions/runs/51203925350) |
| CD #10 | ✅ Build, escaneo y publicación exitosos | [Ver ejecución](https://github.com/ganchipi/api-demo/actions/runs/51204037786) |

[Ver historial completo de GitHub Actions](https://github.com/ganchipi/api-demo/actions)

## 📦 Stack tecnológico

| Componente | Tecnología |
| --- | --- |
| Runtime | Node.js 24 |
| Framework | Express |
| Testing | Jest y Supertest |
| CI/CD | GitHub Actions |
| Build y contenedores | Docker y Docker Buildx |
| Escaneo de seguridad | Trivy |
| Registry | GitHub Container Registry |

---

## 👤 Autora

**Gabriela Laura Anchipi** · [@ganchipi](https://github.com/ganchipi)

TP Integrador — Curso CI/CD — UTN.BA · Diciembre 2026

Proyecto desarrollado con fines educativos.
