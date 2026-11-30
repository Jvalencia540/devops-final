# Proyecto Final DevOps – estudiante26

API de tareas (Flask + Gunicorn) con base de datos PostgreSQL, desplegada con Docker Compose
en el servidor 178.128.14.98.

**API en línea:** http://178.128.14.98:8026/health

## Arquitectura
- `est26_api`: API Flask, puerto interno 5000, publicada en 8026.
- `est26_db`: PostgreSQL 16, **sin puertos publicados**, solo accesible desde la red interna `estudiante26_default`.
- Volumen persistente `estudiante26_db_data` para los datos.
- Las credenciales están en `.env` (no se sube a GitHub; ver `.env.example`).

## Endpoints
| Método | Ruta | Descripción |
|---|---|---|
| GET | `/` | Información del servicio |
| GET | `/health` | Estado de la API y la base de datos |
| GET/POST/PUT/DELETE | `/tareas` | CRUD de tareas |

## Comandos Linux utilizados (en orden)
1. `ssh estudiante26@178.128.14.98` – conexión al servidor.
2. `pwd` / `ls -la` – ubicación y contenido de mi carpeta.
3. `git config --global user.name ...` / `user.email` – identidad de Git.
4. `git clone https://github.com/Jvalencia540/devops-final.git` – clonar mi fork.
5. `cd devops-final` – entrar al proyecto.
6. `cp .env.example .env` – crear archivo de variables.
7. `nano .env` – editar variables.
8. `chmod 600 .env` – solo mi usuario puede leer el archivo con contraseñas.
9. `nano docker-compose.yml` – crear el compose.
10. `docker compose config` – validar sintaxis.
11. `docker compose up -d --build` – construir y levantar.
12. `docker compose ps` / `docker compose ls` / `docker volume ls` – verificar.
13. `curl http://localhost:8026/health` – probar la API.
14. `nano seguridad.sh` / `chmod +x seguridad.sh` – crear y dar permiso de ejecución.
15. `./seguridad.sh` – ejecutar análisis y monitoreo.
16. `git add` / `git commit` / `git push` – versionar cambios.
(agrega aquí cualquier otro comando que hayas usado)

## Cómo desplegar
    cp .env.example .env   # y editar valores
    docker compose up -d --build

## DevSecOps (`./seguridad.sh seguridad`)
| Herramienta | Reporte | Resultado |
|---|---|---|
| Gitleaks | reportes/gitleaks.json | 0 secretos encontrados |
| Semgrep | reportes/semgrep.json | 0 hallazgos en app.py y requirements.txt |
| Syft | reportes/sbom.json | SBOM SPDX de la imagen |
| Trivy | reportes/trivy.txt | 54 HIGH/CRITICAL en la base Debian; 0 en paquetes Python |
| Hadolint | reportes/hadolint.txt | DL3066 (info, USER no numerico). DL3025 corregido: HEALTHCHECK en formato JSON |

## Monitoreo (`./seguridad.sh monitorear`)
Verifica `/health`, muestra el estado de los contenedores `est26_*` y los últimos 15 logs,
y lo registra con fecha en `monitoreo.log`.

**Hallazgo:** se registro un WORKER TIMEOUT de Gunicorn (no URI read) causado por una conexion anticipada del navegador. Gunicorn reemplazo el worker automaticamente y la API siguio respondiendo 200.
