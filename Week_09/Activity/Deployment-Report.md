# Deployment Flow: Rolling Update and Rollback

## Pipeline

```
GitHub -> Jenkins -> Build -> Test -> Docker -> Deploy -> Verify -> Rollback
```

## 1. Successful Release (build #2)

| Stage | Result |
|-------|--------|
| Checkout / Build / Test | Passed (4 tests) |
| Docker Build / Push | `<user>/cicd-app:2` pushed to Docker Hub |
| Deploy (Rolling Update) | New pods started one at a time; `rollout status` reported success |
| Verify | `/version` returned `version=2` |

Rolling update behaviour (`maxSurge: 1`, `maxUnavailable: 0`):

1. Kubernetes starts 1 new pod (4 pods exist).
2. The new pod passes its readiness probe (`/health`).
3. One old pod is terminated (3 pods).
4. Repeat until all 3 pods run the new version, so **at least 3 ready pods at all times**.

## 2. Controlled Deployment Issue (build #3, `INJECT_FAULT=true`)

The new version returns HTTP 500 from `/health`.

| Observation | Detail |
|-------------|--------|
| New pods | `0/1 Running`, never Ready (readiness probe failing) |
| Old pods | Still 3 ready pods from build #2, **users not affected** |
| Rollout | Stalled, then `rollout status` timed out (progress deadline) |
| Pipeline | Deploy stage **failed** |

```bash
kubectl get pods -n cicd-app
kubectl describe pod <new-pod> -n cicd-app     # Readiness probe failed: HTTP probe failed with statuscode: 500
```

## 3. Rollback

`post { failure }` ran automatically:

```bash
kubectl rollout undo deployment/web-app -n cicd-app
kubectl rollout status deployment/web-app -n cicd-app
```

Result: all pods back on the build #2 version.

```bash
kubectl rollout history deployment/web-app -n cicd-app
curl $(minikube service web-service -n cicd-app --url)/version     # version=2
```

## 4. Lessons Learned

- Readiness probes are what make a rolling update safe: bad pods never receive traffic.
- `maxUnavailable: 0` keeps full capacity during a release.
- A pipeline should verify the deployment and provide a recovery path automatically.
- Keep revision history (`revisionHistoryLimit`) so rollback is always possible.
- Read the logs and `kubectl describe` before re-running a failed pipeline.
