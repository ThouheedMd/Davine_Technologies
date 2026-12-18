# Production Readiness Checklist

Application: CI/CD demo app (Node.js, Docker, Kubernetes, Jenkins) | Reviewer: DevOps Intern

Legend: ✅ done | ⚠️ accepted risk / follow-up | ⬜ not applicable

## 1. Source Code & Version Control
- [x] Code in Git with meaningful commit messages
- [x] `.gitignore` excludes secrets, `node_modules`, state files
- [x] No hard-coded secrets (secret scan: none found)
- [ ] Branch protection and required reviews on `main` (set up in GitHub settings)

## 2. CI/CD Pipeline (Automation)
- [x] Pipeline defined as code (`Jenkinsfile`)
- [x] Triggered automatically by a GitHub webhook (no manual builds)
- [x] Build and automated tests run on every change
- [x] Docker image tagged with the build number (traceable)
- [x] Deploy is automated (no manual `kubectl` steps)
- [x] Verify stage confirms the running version
- [x] Automatic rollback when Deploy or Verify fails
- [x] Concurrent builds disabled to avoid conflicting deployments

## 3. Security (DevSecOps)
- [x] Dependency audit (`npm audit`): 0 vulnerabilities
- [x] Dockerfile and Kubernetes scan (checkov): 14 findings reduced to 1
- [x] Image vulnerability scan stage (Trivy) fails on HIGH/CRITICAL
- [x] Containers run as non-root (UID 10001)
- [x] Read-only root filesystem, no privilege escalation, all capabilities dropped
- [x] Seccomp profile `RuntimeDefault`
- [x] Secrets stored in Jenkins credentials / Kubernetes Secrets, never in code
- [x] NetworkPolicy restricts inbound traffic
- [ ] ⚠️ Image pinned by digest (CKV_K8S_43): accepted for the lab; do it in production
- [ ] Remove the `latest` tag from deployments (tag by build number only)

## 4. Linux / Server Hardening
- [x] SSH: root login disabled, key-only authentication, `MaxAuthTries 3`
- [x] Firewall (UFW) enabled: default deny incoming
- [x] Fail2ban installed
- [x] Automatic security updates enabled
- [x] Kernel network hardening (sysctl)
- [x] File permissions reviewed (`/etc/shadow` 640)

## 5. Reliability
- [x] 3 replicas with rolling update (`maxUnavailable: 0`)
- [x] Readiness and liveness probes
- [x] Resource requests and limits
- [x] PodDisruptionBudget (`minAvailable: 2`)
- [x] Rollback tested (controlled failure in Week 9)
- [ ] Backups of persistent data tested (database volume)

## 6. Monitoring & Logging
- [x] Prometheus + Node Exporter + Grafana dashboard
- [x] Alerts for CPU, memory, disk and instance down
- [x] Application and system logs reviewed
- [ ] Alert notifications routed to email/Slack (Alertmanager)
- [ ] Centralised log collection (ELK/Loki)

## 7. Infrastructure as Code & Configuration
- [x] Terraform for provisioning; state not committed
- [x] Ansible playbooks idempotent
- [x] YAML reviewed and validated (see `Task/Updated-YAML/`)

## 8. Documentation
- [x] README with setup, workflow and architecture diagram
- [x] Troubleshooting and rollback documented
- [x] Security scan and improvement reports

## Result

**Ready for production with follow-ups:** digest pinning, branch protection, alert notifications, centralised logging and backup testing.
