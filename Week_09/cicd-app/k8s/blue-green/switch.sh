#!/bin/bash
# Blue-green cutover: point the Service at the chosen colour (instant switch / instant rollback).
# Usage: ./switch.sh green      (rollback: ./switch.sh blue)
set -e
COLOR="${1:?Usage: $0 blue|green}"
NS=bluegreen-demo
kubectl rollout status deployment/app-$COLOR -n $NS --timeout=60s
kubectl patch service demo-service -n $NS -p "{\"spec\":{\"selector\":{\"app\":\"demo\",\"color\":\"$COLOR\"}}}"
echo "Traffic now goes to: $COLOR"
kubectl get endpoints demo-service -n $NS
echo "Server header (shows nginx version):"
curl -sI "$(minikube service demo-service -n $NS --url)" | grep -i '^server'
