# Week 9: Advanced CI/CD & Deployment Strategies

**DevOps Internship | Davine Technologies | Release Date: 7 September 2026**

## Objective

Move code automatically from commit to deployment: build, test, package as a Docker image, push to a registry, deploy with a rolling update, verify and roll back safely. Study blue-green and rolling deployment strategies.

## Topics Covered

- CI/CD Pipeline Optimization, Jenkins Advanced Concepts
- Pipeline as Code, Jenkinsfile, Pipeline Stages
- Build Automation, Environment Variables, Automated Testing
- Docker Image Build & Push
- Deployment Automation
- Blue-Green Deployment, Rolling Deployment, Rollback Strategies

---

## Weekly Task

| # | Exercise | Where |
|---|----------|-------|
| 1 | Set up Jenkins, connect GitHub | `Task/Task.txt` steps 1-3 |
| 2 | Pipeline with a Jenkinsfile: Checkout, Build, Test, Package | [`Task/Jenkinsfile.task`](Task/Jenkinsfile.task), [`cicd-app/Jenkinsfile`](cicd-app/Jenkinsfile) |
| 3 | Build a Docker image through Jenkins | `Docker Build` stage, [`Dockerfile`](cicd-app/Dockerfile) |
| 4 | Push the image to a container registry | `Docker Push` stage (Docker Hub) |
| 5 | Environment variables | `environment { ... }` block |
| 6 | Basic automated test stage | [`test/app.test.js`](cicd-app/test/app.test.js) |
| 7 | Study Blue-Green and Rolling | [`k8s/blue-green/`](cicd-app/k8s/blue-green), table below |
| 8 | Short PDF report | [`Task/Report.pdf`](Task/Report.pdf) |

---

## Hands-on Activity: Safe Releases

**Scenario:** As a DevOps Engineer, reduce deployment downtime and provide a safe way to release and roll back new versions.

### Pipeline Flow

![Pipeline architecture](Activity/pipeline-architecture-diagram.png)

```
GitHub -> Jenkins -> Build -> Test -> Docker -> Deploy -> Verify -> Rollback
```

### Pipeline Stages

| Stage | What it does |
|-------|--------------|
| Checkout | Pulls the code from GitHub |
| Build | `npm run build` |
| Test | `npm test` (4 tests) |
| Docker Build / Push | Builds `<user>/cicd-app:<build>` and pushes it to Docker Hub |
| Deploy (Rolling Update) | Applies the Deployment with the new image, waits for `rollout status` |
| Verify | Checks that the running pod reports the new version |
| Rollback (`post { failure }`) | Runs `kubectl rollout undo` if Deploy or Verify fails |

### Controlled Deployment Issue

The pipeline has an `INJECT_FAULT` parameter. When ticked, the new version's `/health` returns HTTP 500. Readiness probes keep the broken pods out of service, the rollout fails and the pipeline rolls back automatically. Details: [`Activity/Deployment-Report.md`](Activity/Deployment-Report.md).

### Implementation Summary

Connected the application repository to Jenkins and built a pipeline that builds, tests, packages the app as a Docker image, pushes it to Docker Hub and deploys it to Kubernetes with a zero-downtime rolling update. A Verify stage confirms the running version. A controlled deployment issue was introduced; readiness probes protected users, the rollout failed and the pipeline rolled back automatically.

---

## Rolling vs Blue-Green

| | Rolling Deployment | Blue-Green Deployment |
|---|--------------------|-----------------------|
| How | Replace pods gradually, a few at a time | Run a full new environment (green) beside the old (blue), then switch traffic |
| Downtime | None (with readiness probes) | None; instant switch |
| Extra resources | Small (`maxSurge`) | Double capacity during release |
| Rollback | Re-roll the old version (`rollout undo`) | Instant: switch traffic back to blue |
| Risk | Old and new versions run together briefly | Higher cost; database changes need care |
| Demo here | `k8s/deployment.yaml` | `k8s/blue-green/` + `switch.sh` |

## Files in This Folder

| File | Description |
|------|-------------|
| [`Task/Report.pdf`](Task/Report.pdf) | Short PDF report |
| [`Task/Task.txt`](Task/Task.txt) | Task steps and commands |
| [`Task/Jenkinsfile.task`](Task/Jenkinsfile.task) | Checkout, Build, Test, Package pipeline |
| [`Activity/Activity.txt`](Activity/Activity.txt) | Activity steps and summary |
| [`Activity/Deployment-Report.md`](Activity/Deployment-Report.md) | Release, failure and rollback walkthrough |
| [`Activity/pipeline-architecture-diagram.png`](Activity/pipeline-architecture-diagram.png) | Pipeline diagram |
| [`cicd-app/`](cicd-app) | App, tests, `Dockerfile`, `Jenkinsfile`, `k8s/` manifests |

## Key Learnings

- Automation removes manual deployment steps and the errors that come with them.
- Readiness probes plus `maxUnavailable: 0` make rolling updates safe.
- A good pipeline tests, verifies and has an automatic recovery path.
- Secrets stay in Jenkins credentials, never in the Jenkinsfile or repository.
- Tag images with the build number so every release is traceable and can be rolled back.

## Challenges & Fixes

- *(Add any issue you faced, for example "permission denied" on the Docker socket fixed with `usermod -aG docker jenkins`, or ImagePullBackOff fixed by making the Docker Hub repository public.)*

---

**Previous:** [Week 8](../Week_8/README.md) | **Next:** [Week 10](../Week_10/README.md)
