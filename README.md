# api-demo - Microservicio Express

[![CI Pipeline](https://github.com/ganchipi/api-demo/actions/workflows/ci.yml/badge.svg)](https://github.com/ganchipi/api-demo/actions/workflows/ci.yml)
[![CD Pipeline](https://github.com/ganchipi/api-demo/actions/workflows/cd.yml/badge.svg)](https://github.com/ganchipi/api-demo/actions/workflows/cd.yml)

Microservicio Express simple que demuestra la integración con plantillas corporativas de CI/CD del repositorio [`ganchipi/ci-central`](https://github.com/ganchipi/ci-central).

---

## 📋 Descripción

API REST minimalista con dos endpoints, diseñada como ejemplo de aplicación para el TP Final del curso CI/CD.

### Endpoints disponibles

| Método | Ruta | Respuesta |
|--------|------|-----------|
| `GET` | `/` | `{"message": "CI/CD Pipeline - ganchipi", "version": "1.0.0"}` |
| `GET` | `/health` | `{"status": "ok", "uptime": <segundos>}` |

---

## 🚀 Correr localmente

### Prerequisitos

- Node.js 20+
- npm

### Instalación

```bash
# Clonar el repositorio
git clone https://github.com/ganchipi/api-demo.git
cd api-demo

# Instalar dependencias
npm install

# Correr tests
npm test

# Iniciar el servidor
npm start
```

El servidor quedará disponible en `http://localhost:3000`

### Probar los endpoints

```bash
# Endpoint raíz
curl http://localhost:3000/

# Health check
curl http://localhost:3000/health
```

---

## 🔧 Integración CI/CD

Este proyecto consume las plantillas corporativas del repositorio [`ganchipi/ci-central`](https://github.com/ganchipi/ci-central), lo cual permite:

- **Configuración mínima:** Solo dos archivos de workflow (ci.yml y cd.yml)
- **Consistencia:** Mismo proceso de build/test/deploy que otros proyectos de la organización
- **Mantenimiento centralizado:** Las mejoras en ci-central se propagan automáticamente

### Workflows implementados

#### 1. `ci.yml` - Pipeline de Integración Continua

Se ejecuta en cada push a `main` y en pull requests.

**Incluye:**
- **Build y Test:** Usa `reusable-node-build.yml` con Node.js 20
  - Checkout del código
  - Setup de Node.js con caché de npm
  - Ejecución de tests con Jest
  - Build de la aplicación (`npm run build`)
  - Subida del artefacto `dist/`

- **Compatibilidad de versiones:** Usa `reusable-node-matrix.yml`
  - Tests en Node.js 18, 20 y 22 en paralelo
  - Validación de compatibilidad cross-version

#### 2. `cd.yml` - Pipeline de Despliegue Continuo

Se ejecuta manualmente o automáticamente cuando el CI pasa en `main`.

**Incluye:**
- **Build de imagen Docker:** Usa `reusable-docker-trivy.yml`
  - Build con Docker Buildx
  - Escaneo de vulnerabilidades con Trivy (CRITICAL y HIGH)
  - Push a GitHub Container Registry (GHCR)
  - Tags: `latest` y `sha-xxxxxxx`

---

## 🐳 Imagen Docker

La imagen está publicada en GitHub Container Registry:

```bash
# Pull de la imagen
docker pull ghcr.io/ganchipi/api-demo:latest

# Correr el contenedor
docker run -p 3000:3000 ghcr.io/ganchipi/api-demo:latest
```

---

## 🧪 Testing

Tests implementados con Jest y Supertest:

```bash
npm test
```

**Cobertura:**
- `GET /` retorna 200 y el mensaje correcto
- `GET /health` retorna 200 y status ok

---

## 📦 Stack Tecnológico

- **Runtime:** Node.js 20
- **Framework:** Express.js 4.18
- **Testing:** Jest 29 + Supertest 7
- **CI/CD:** GitHub Actions con plantillas de `ganchipi/ci-central`
- **Registry:** GitHub Container Registry (GHCR)
- **Seguridad:** Trivy scan en pipeline CD

---

## 🔒 Seguridad

- Escaneo automático de vulnerabilidades con Trivy en cada build
- Imagen base: `node:20-alpine` (minimal surface)
- Multi-stage Dockerfile para reducir tamaño de imagen
- Usuario no-root en el contenedor

---

## 📝 Notas de Implementación

### Consumo de plantillas externas

Los workflows referencian plantillas del repositorio `ganchipi/ci-central` usando:

```yaml
uses: ganchipi/ci-central/.github/workflows/WORKFLOW_NAME@main
```

**Ventajas:**
- Separación de responsabilidades (plantillas vs código de aplicación)
- Reutilización de lógica de CI/CD entre proyectos
- Actualizaciones centralizadas sin tocar repos de aplicaciones

### Configuración de permisos

El workflow `cd.yml` requiere permisos para escribir en GHCR:

```yaml
permissions:
  contents: read
  packages: write
```

---

## 👤 Autor

**Gabriela Anchipi** (@ganchipi)  
TP Final - Curso CI/CD - UTN.BA

---

## 📄 Licencia

Este proyecto es parte del material educativo del curso CI/CD y está disponible como ejemplo de referencia.
