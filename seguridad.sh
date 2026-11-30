NUM="26"
PUERTO="8026"
IMAGEN="estudiante26-api"
REPORTES="reportes"
mkdir -p "$REPORTES"

seguridad() {
  echo "[1/5] Gitleaks - busca secretos en el repositorio"
  docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/repo" zricethezav/gitleaks:latest \
    detect --source=/repo --report-format json --report-path /repo/$REPORTES/gitleaks.json || true

  echo "[2/5] Semgrep - análisis estático del código"
  docker run --rm -v "$PWD:/src" semgrep/semgrep \
    semgrep scan --config auto --json /src/app > "$REPORTES/semgrep.json" || true

  echo "[3/5] Syft - SBOM de la imagen"
  docker run --rm -v /var/run/docker.sock:/var/run/docker.sock anchore/syft:latest \
    "$IMAGEN" -o spdx-json > "$REPORTES/sbom.json" || true

   echo "[4/5] Trivy - vulnerabilidades de la imagen"
  mkdir -p "$HOME/.cache/trivy"
  docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
    -v "$HOME/.cache/trivy:/root/.cache/trivy" aquasec/trivy:latest \
    image --severity HIGH,CRITICAL "$IMAGEN" > "$REPORTES/trivy.txt" 2>&1 || trueo


  echo "[5/5] Hadolint - buenas prácticas del Dockerfile"
  docker run --rm -i hadolint/hadolint < Dockerfile > "$REPORTES/hadolint.txt" || true

  echo "Reportes guardados en $REPORTES/"
}

monitorear() {
  {
    echo "===== $(date '+%Y-%m-%d %H:%M:%S') ====="
    if curl -fsS --max-time 5 "http://localhost:${PUERTO}/health"; then
      echo; echo "ESTADO API: OK"
    else
      echo "ESTADO API: NO RESPONDE"
    fi
    echo "--- Contenedores ---"
    docker ps -a --filter "name=est${NUM}_" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    echo "--- Ultimos logs API ---"
    docker logs --tail 15 "est${NUM}_api" 2>&1
    echo
  } | tee -a monitoreo.log
}

case "$1" in
  seguridad)  seguridad ;;
  monitorear) monitorear ;;
  *)          seguridad; monitorear ;;
esac
