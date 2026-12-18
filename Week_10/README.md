# Week 10: DevOps Best Practices, DevSecOps, AI for DevOps & Career Preparation

**DevOps Internship | Davine Technologies | Final week**

## Objective

Review the DevOps workflow built during the internship and make it production ready: improve YAML and pipelines, harden Linux and containers, scan for vulnerabilities, apply DevSecOps, use AI as an engineering assistant, and prepare a resume and interview answers.

## Topics Covered

- DevOps Best Practices, YAML, SDLC
- Linux Hardening, Security Scanning, DevSecOps
- AI for DevOps
- Resume and Interview Preparation

---

## Weekly Task: Submission

| Required item | File |
|---------------|------|
| Updated YAML Configuration | [`Task/Updated-YAML/`](Task/Updated-YAML) |
| Security Scan Report | [`Task/Security-Scan-Report.pdf`](Task/Security-Scan-Report.pdf) |
| DevSecOps Improvement Report | [`Task/DevSecOps-Improvement-Report.pdf`](Task/DevSecOps-Improvement-Report.pdf) |
| Updated Resume | [`Task/Resume.docx`](Task/Resume.docx) (and [`Resume.pdf`](Task/Resume.pdf)) |
| Interview Preparation Document | [`Task/Interview-Preparation.pdf`](Task/Interview-Preparation.pdf) |

Supporting scripts in [`Task/scripts/`](Task/scripts): `linux_audit.sh` (read-only audit), `harden.sh` (apply hardening, with `--dry-run`), `security_scan.sh` (secret scan, npm audit, checkov, hadolint, trivy).

### Security Scan Results (checkov on the Week 9 Dockerfile and Deployment)

| | Before | After |
|---|--------|-------|
| Passed checks | 106 | 119 |
| **Failed checks** | **14** | **1** (image digest, accepted as a follow-up) |
| `npm audit` | 0 vulnerabilities | 0 vulnerabilities |
| Hard-coded secrets | none | none |

Raw output: [`Activity/scan-results/`](Activity/scan-results).

### What Was Improved

| Area | Change |
|------|--------|
| Kubernetes | Non-root UID 10001, read-only root filesystem, no privilege escalation, all capabilities dropped, seccomp `RuntimeDefault`, no service-account token, `imagePullPolicy: Always` |
| Added manifests | `networkpolicy.yaml` (ingress only on 3000), `pdb.yaml` (minAvailable 2) |
| Dockerfile | `HEALTHCHECK`, `--chown` copies, cache cleaned, production env |
| Docker Compose | No default passwords, database not published, pinned versions, `no-new-privileges`, `cap_drop`, resource limits |
| Linux | Key-only SSH, no root login, UFW, Fail2ban, automatic updates, sysctl hardening |

---

## Hands-on Activity: Production Readiness Review

**Scenario:** As a DevOps Engineer, review an application that already runs through a CI/CD pipeline before it is released to production.

### Workflow

![Production readiness workflow](Activity/production-readiness-workflow.png)

```
Application -> CI/CD Review -> Security Scan -> Identify Issues -> AI Analysis -> Improvements -> Final Deployment
```

### Steps

1. Reviewed the application and Jenkins pipeline from Week 9.
2. Checked for manual steps (manual manifest applies, no security stages, `latest` tag).
3. Audited Linux configuration with `linux_audit.sh`.
4. Scanned the Dockerfile and Kubernetes YAML with checkov, plus `npm audit` and a secret scan.
5. Identified security, automation and reliability gaps.
6. Used AI to explain and prioritise the findings; tested each suggestion before using it.
7. Implemented the improvements and added security stages to [`pipeline/Jenkinsfile.hardened`](Activity/pipeline/Jenkinsfile.hardened).
8. Re-ran the pipeline and re-scanned.
9. Produced the [Production Readiness Checklist](Activity/Production-Readiness-Checklist.md).

### Implementation Summary

Scanned the Dockerfile and Kubernetes manifest (14 failed checks), plus `npm audit` (0 vulnerabilities) and a secret scan (none found). The main gaps were root containers, a writable filesystem, no security context, no NetworkPolicy and no security stages in the pipeline. After AI-assisted prioritisation, the Dockerfile and Deployment were hardened, a NetworkPolicy and PodDisruptionBudget were added, and secret, dependency, configuration and image-scan stages were added to the Jenkins pipeline. Re-scanning left one accepted finding (image digest). The pipeline was re-run and a Production Readiness Checklist was produced.

---

## Files in This Folder

| File | Description |
|------|-------------|
| [`Task/Task.txt`](Task/Task.txt) | Task steps and submission checklist |
| [`Task/Updated-YAML/`](Task/Updated-YAML) | Hardened Deployment, NetworkPolicy, PDB, Dockerfile, Compose |
| [`Task/scripts/`](Task/scripts) | `linux_audit.sh`, `harden.sh`, `security_scan.sh` |
| [`Task/Security-Scan-Report.pdf`](Task/Security-Scan-Report.pdf) | Scan findings and fixes |
| [`Task/DevSecOps-Improvement-Report.pdf`](Task/DevSecOps-Improvement-Report.pdf) | SDLC, gaps, improvements, AI usage |
| [`Task/Resume.docx`](Task/Resume.docx) | DevOps resume (fill in the placeholders) |
| [`Task/Interview-Preparation.pdf`](Task/Interview-Preparation.pdf) | Interview Q&A |
| [`Activity/Activity.txt`](Activity/Activity.txt) | Activity steps and summary |
| [`Activity/Production-Readiness-Checklist.md`](Activity/Production-Readiness-Checklist.md) | Final checklist |
| [`Activity/pipeline/Jenkinsfile.hardened`](Activity/pipeline/Jenkinsfile.hardened) | Pipeline with security stages |
| [`Activity/production-readiness-workflow.png`](Activity/production-readiness-workflow.png) | Workflow diagram |
| [`Activity/scan-results/`](Activity/scan-results) | Raw checkov output (before and after) |

### To Use the Hardened Pipeline

Copy these into your `cicd-app` repository (Week 9) and push:

```
Task/Updated-YAML/deployment.yaml     ->  cicd-app/k8s/deployment.yaml   (replace)
Task/Updated-YAML/networkpolicy.yaml  ->  cicd-app/k8s/networkpolicy.yaml
Task/Updated-YAML/pdb.yaml            ->  cicd-app/k8s/pdb.yaml
Task/Updated-YAML/Dockerfile.hardened ->  cicd-app/Dockerfile            (replace)
Activity/pipeline/Jenkinsfile.hardened -> cicd-app/Jenkinsfile           (replace)
```

The `after` Deployment uses the placeholders `DOCKERHUB_USER_PLACEHOLDER` and `IMAGE_TAG`, which the hardened Jenkinsfile replaces automatically.

## Key Learnings

- Production-ready DevOps means security, automation, reliability and maintainability, not only a successful deployment.
- Shift-left security finds problems early: scan on every commit.
- Hardening is cheap: a few `securityContext` lines remove most container risks.
- AI speeds up analysis, but every suggestion must be understood and tested.
- Accepted risks should be documented as follow-ups, not ignored.

## Challenges & Fixes

- *(Add any issue you faced, for example a read-only filesystem breaking the app until `/tmp` was mounted as `emptyDir`, or locking yourself out of SSH after disabling passwords.)*

---

**Previous:** [Week 9](../Week_9/README.md) | **Back to** [main README](../README.md)
