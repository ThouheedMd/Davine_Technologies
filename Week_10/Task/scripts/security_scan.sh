#!/bin/bash
# security_scan.sh - Run the available security scanners and save the results.
# Usage: ./security_scan.sh <project-dir> [image-name]
# Tools used when installed: npm audit, checkov, trivy, hadolint.  A secret scan always runs.

DIR="${1:-.}"; IMAGE="$2"
cd "$DIR" || exit 1
OUT="$(pwd)/scan-results"; mkdir -p "$OUT"
FAIL=0

echo "== 1. Hard-coded secret scan =="
if grep -rEn --include='*.js' --include='*.json' --include='*.yaml' --include='*.yml' --include='*.sh' --include='Jenkinsfile' -i \
     "(password|secret|api[_-]?key|token)[\"' ]*[:=][\"' ]*[A-Za-z0-9/+_-]{6,}" --exclude-dir=node_modules --exclude-dir=scan-results . | tee "$OUT/secrets.txt" | grep -q .; then
  echo "  Possible secrets found (see $OUT/secrets.txt)"; FAIL=1
else echo "  none found"; fi

echo "== 2. Dependency audit (npm audit) =="
if [ -f package.json ] && command -v npm >/dev/null; then
  [ -f package-lock.json ] || npm install --package-lock-only >/dev/null 2>&1
  npm audit --audit-level=high 2>&1 | tee "$OUT/npm-audit.txt" || FAIL=1
else echo "  skipped"; fi

echo "== 3. Dockerfile / Kubernetes misconfiguration scan (checkov) =="
if command -v checkov >/dev/null; then
  checkov -d . --framework dockerfile kubernetes --compact --quiet 2>/dev/null | tee "$OUT/checkov.txt" | tail -5
else echo "  skipped (pip install checkov)"; fi

echo "== 4. Dockerfile lint (hadolint) =="
if command -v hadolint >/dev/null && [ -f Dockerfile ]; then hadolint Dockerfile | tee "$OUT/hadolint.txt"; else echo "  skipped"; fi

echo "== 5. Container image vulnerability scan (trivy) =="
if [ -n "$IMAGE" ] && command -v trivy >/dev/null; then
  trivy image --severity HIGH,CRITICAL --exit-code 1 "$IMAGE" | tee "$OUT/trivy-image.txt" || FAIL=1
else echo "  skipped (needs trivy and an image name)"; fi

echo; [ $FAIL -eq 0 ] && echo "SCAN PASSED" || echo "SCAN FOUND ISSUES"
exit $FAIL
