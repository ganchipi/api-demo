# API Demo ¡ª Proyecto Integrador CI/CD

Aplicaci¨®n API REST desarrollada con Node.js y Express para
demostrar la implementaci¨®n de un pipeline de CI/CD automatizado,
reutilizable, optimizado y seguro mediante GitHub Actions.

**Autora:** Gabriela Laura Anchipi

## Arquitectura

El proyecto utiliza dos repositorios:

- [ci-central](https://github.com/ganchipi/ci-central):
  Composite Actions y workflows reutilizables.

- [api-demo](https://github.com/ganchipi/api-demo):
  Aplicaci¨®n consumidora de los workflows centralizados.

Esta arquitectura permite separar el c¨®digo de la aplicaci¨®n
de la l¨®gica de CI/CD y aplicar el principio DRY.

## Tecnolog¨ªas utilizadas

- Node.js 24.
- Express.
- npm.
- GitHub Actions.
- Docker y Docker Buildx.
- Trivy.
- GitHub Container Registry (GHCR).

## Ejecuci¨®n local

Requisitos:

- Node.js 24.
- npm.

Instalar las dependencias:

```bash
npm ci
```

Ejecutar los tests:

```bash
npm test
```

Compilar la aplicaci¨®n:

```bash
npm run build
```

Iniciar la aplicaci¨®n:

```bash
npm start
```

La aplicaci¨®n utiliza el puerto 3000.

Endpoints:

- GET /
- GET /health

## Integraci¨®n Continua (CI)

El workflow ci.yml se ejecuta ante:

- Push a main.
- Pull requests hacia main.
- Ejecuci¨®n manual mediante workflow_dispatch.

Consume los siguientes workflows de ci-central:

- reusable-node-build.yml.
- reusable-node-matrix.yml.

El pipeline realiza:

- Checkout del c¨®digo.
- Configuraci¨®n de Node.js mediante Composite Action.
- Instalaci¨®n de dependencias con cach¨¦.
- Ejecuci¨®n de tests automatizados.
- Compilaci¨®n de la aplicaci¨®n.
- Validaci¨®n de compatibilidad con Node.js 22 y 24.
- Generaci¨®n de artefactos de compilaci¨®n.

La configuraci¨®n concurrency permite cancelar ejecuciones
anteriores del mismo grupo cuando llega una ejecuci¨®n nueva.

## Entrega Continua (CD)

El workflow cd.yml se ejecuta mediante workflow_run cuando
finaliza el pipeline de CI.

El proceso de publicaci¨®n solo contin¨²a cuando el CI finaliza
correctamente y corresponde a una ejecuci¨®n autorizada de main.

Consume el workflow:

- reusable-docker-trivy.yml.

Etapas:

1. Descarga del commit validado por CI.
2. Construcci¨®n local de la imagen Docker.
3. Escaneo obligatorio de vulnerabilidades con Trivy.
4. Autenticaci¨®n en GitHub Container Registry.
5. Publicaci¨®n de la imagen escaneada.

## Dockerfile multi-stage

La imagen Docker utiliza dos etapas independientes.

### Builder

- Imagen base Node.js 24 sobre Alpine.
- Instalaci¨®n de dependencias mediante npm ci.
- Compilaci¨®n de la aplicaci¨®n.
- Eliminaci¨®n de dependencias de desarrollo.

### Production

- Imagen base Alpine.
- Inclusi¨®n del runtime Node.js y de las dependencias productivas.
- Exclusi¨®n de npm y herramientas innecesarias de construcci¨®n.
- Ejecuci¨®n mediante un usuario sin privilegios de root.

Este dise?o reduce el tama?o de la imagen y la superficie de ataque.

## Security Gate

Trivy analiza las vulnerabilidades del sistema operativo
y las librer¨ªas de la imagen Docker.

La pol¨ªtica de seguridad establece:

- Severidad: CRITICAL.
- Exit code: 1.
- Evaluaci¨®n de vulnerabilidades con y sin correcci¨®n disponible.

Si se encuentra una vulnerabilidad cr¨ªtica, el pipeline falla
antes de publicar la imagen.

El proceso de desarrollo permiti¨® comprobar el funcionamiento
del Gatekeeper mediante una ejecuci¨®n fallida real.

Posteriormente se migr¨® a Node.js 24 y se elimin¨® npm de la
imagen productiva, obteniendo una ejecuci¨®n exitosa.

## Publicaci¨®n y trazabilidad

Registry:

```text
ghcr.io/ganchipi/api-demo
```

La imagen se publica con dos tags:

- SHA completo del commit.
- latest, para la versi¨®n correspondiente a main.

Tambi¨¦n se generan metadatos OCI que permiten identificar
la revisi¨®n exacta del c¨®digo fuente.

## Evidencias de ejecuci¨®n

| Ejecuci¨®n | Resultado | Evidencia |
|---|---|---|
| CD Pipeline #9 | Bloqueado | [Ver ejecuci¨®n](https://github.com/ganchipi/api-demo/actions/runs/51201227162) |
| CI Pipeline #4 | Exitoso | [Ver ejecuci¨®n](https://github.com/ganchipi/api-demo/actions/runs/51203925350) |
| CD Pipeline #10 | Exitoso | [Ver ejecuci¨®n](https://github.com/ganchipi/api-demo/actions/runs/51204037786) |

## Conceptos aplicados

- Integraci¨®n Continua.
- Entrega Continua.
- Principio DRY.
- Composite Actions.
- Workflows reutilizables.
- Matrix de versiones.
- Cach¨¦ de dependencias.
- Cach¨¦ de capas Docker.
- Concurrencia de pipelines.
- Docker multi-stage.
- Security Gate.
- Gesti¨®n de permisos.
- Trazabilidad mediante Git SHA.
- Publicaci¨®n automatizada en GHCR.

## Trabajo Pr¨¢ctico Integrador

Proyecto desarrollado como aplicaci¨®n pr¨¢ctica de los conceptos
aprendidos durante el curso de CI/CD con GitHub Actions.


## ðŸ‘¤ Autor

**Gabriela** (@ganchipi)  
TP Final - Curso CI/CD - UTN.BA

---

## ðŸ“„ Licencia

Este proyecto es parte del material educativo del curso CI/CD y estÃ¡ disponible como ejemplo de referencia.
