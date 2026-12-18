# Davine Technologies: DevOps Internship (Weeks 1 to 12)
 
**Intern:** Mohammed Thouheed
**Program:** DevOps & Cloud Engineering Internship, Davine Technologies
**Duration:** 12 weeks (10 weeks of learning and hands-on tasks, 2 weeks of capstone project)
 
This repository holds my weekly tasks, hands-on activities, reports and the final capstone project. The weeks build on each other: Linux and Git first, then automation, containers, CI/CD, infrastructure as code, Kubernetes, observability, security, and finally one project that combines all of them.
 
---
 
## Roadmap
 
| Week | Theme | Main tools | Folder |
|------|-------|-----------|--------|
| 1 | Linux fundamentals, administration & networking | Ubuntu, bash, users/groups, permissions, SSH | [Week_01](Week_01/) |
| 2 | Git, GitHub & collaboration | Git, GitHub, branching, pull requests | [Week_02](Week_02/) |
| 3 | Shell scripting, automation & web servers | Bash, cron, Apache, Nginx, log management | [Week_03](Week_03/) |
| 4 | Docker & Docker Compose | Dockerfile, images, volumes, networks, Compose | [Week_04](Week_04/) |
| 5 | Jenkins, CI/CD & GitHub integration | Jenkins, declarative pipelines, webhooks | [Week_05](Week_05/) |
| 6 | Infrastructure as Code & configuration management | Terraform, Ansible | [Week_06](Week_06/) |
| 7 | Kubernetes & container orchestration | Pods, Deployments, Services, ConfigMaps, Secrets, Ingress, Helm | [Week_07](Week_07/) |
| 8 | Monitoring, logging & observability | Prometheus, Grafana, Node Exporter, ELK | [Week_08](Week_08/) |
| 9 | Advanced CI/CD & deployment strategies | Jenkins pipelines, image build and push, blue-green, rolling, rollback | [Week_09](Week_09/) |
| 10 | DevOps best practices, DevSecOps, AI for DevOps & career prep | Hardening, security scans, resume, interview prep | [Week_10](Week_10/) |
| 11 to 12 | Capstone project | Everything above, combined | [ai-ecommerce-devops](ai-ecommerce-devops/) |
 
---
 
## Week summaries
 
**Week 1: Linux.** File system hierarchy, file and directory management, users and groups, permissions and ownership, package management, processes, environment variables, networking commands and SSH. Activity: prepare a Linux server with a DevOps directory structure, a `developers` group, group-based permissions, hostname and a compressed backup.
 
**Week 2: Git and GitHub.** Version control concepts, commits, branches, merging, rebase basics, pull requests and `.gitignore`. Activity: a collaborative workflow with feature branches and pull requests.
 
**Week 3: Shell scripting and web servers.** Variables, input, conditions, loops, functions, file operations, cron jobs, Apache and Nginx configuration, log management. Scripts include backup and log-cleanup automation.
 
**Week 4: Docker.** Architecture, images and containers, Docker Hub, Dockerfiles, volumes, networks, port mapping, environment variables, multi-container applications with Compose, and best practices.
 
**Week 5: Jenkins.** Installation, jobs and builds, credentials, GitHub integration and webhooks, freestyle projects, declarative pipelines and the `Jenkinsfile`, build and test automation, troubleshooting.
 
**Week 6: IaC.** Terraform providers, variables, outputs, state, modules and the `init`, `plan`, `apply`, `destroy` cycle; Ansible inventory, playbooks and modules; a combined Terraform plus Ansible workflow.
 
**Week 7: Kubernetes.** Pods, Deployments, Services, ConfigMaps, Secrets, namespaces, `kubectl`, an introduction to Helm and Ingress, plus a blue-green switch script.
 
**Week 8: Observability.** Monitoring fundamentals, Prometheus, Grafana dashboards, Node Exporter, alert rules, Linux logs and an ELK overview.
 
**Week 9: Advanced CI/CD.** Pipeline as code, automated tests, image build and push, deployment automation, blue-green and rolling deployments, and rollback strategies.
 
**Week 10: Best practices and security.** YAML and SDLC practices, Linux hardening, security scanning, DevSecOps improvements, AI for DevOps, production-readiness checklist, resume and interview preparation.
 
---
 
## Capstone (Weeks 11 and 12): AI-Powered E-Commerce DevOps & Cloud-Native Delivery Platform
 
An online store (**ShopSphere**: Nginx storefront, Node.js API, PostgreSQL) delivered through a complete automated platform.
 
| Area | What it covers |
|------|----------------|
| Application | Catalogue, search, accounts, cart, checkout with atomic stock control, health, readiness and metrics endpoints, JSON logs |
| Docker | Multi-stage images, non-root runtime, Compose stack with Prometheus and Grafana |
| Jenkins | Test, secret and IaC scans, build, image scan, push, deploy, verify, automatic rollback |
| Terraform (AWS) | VPC, restricted security group, encrypted EC2 host, Elastic IP |
| Ansible | Server hardening, Docker install, deployment, nightly backups |
| Kubernetes and Helm | Rolling, blue-green and canary releases, probes, NetworkPolicies, PDB, HPA |
| Monitoring | Prometheus alert rules and a Grafana dashboard |
| Logging | Filebeat, Logstash, Elasticsearch, Kibana |
| DevSecOps | Secret scan, checkov, Trivy, npm audit, host hardening |
| AI | Incident analyzer: classification, severity, root cause, investigation and remediation steps |
 
Project documents: the 30-page project report (`Project_Report_AI_Ecommerce_DevOps.pdf`) and the screenshots in `screenshots/`.
 
---
 
## Repository layout
 
```
Davine_Technologies/
├── README.md                  <- this file
├── Week_01/ ... Week_10/      <- each: README.md, Task/, Activity/, reports, scripts
├── ai-ecommerce-devops/       <- capstone repository (has its own README)
├── Project_Report/            <- final project report PDF
└── screenshots/               <- evidence images
```
 
Each weekly folder follows the same pattern:
 
| Item | Purpose |
|------|---------|
| `README.md` | Objective, topics, task table, activity steps, learnings |
| `Task/` | Weekly task notes and the PDF report |
| `Activity/` | Hands-on activity steps, commands and supporting files |
 
---
 
## Skills demonstrated
 
Linux administration, Git workflows, Bash automation, containerisation, CI/CD pipelines, infrastructure as code, configuration management, Kubernetes operations, observability, DevSecOps, and AI-assisted incident analysis.
 
## Notes on security
 
No passwords, tokens, keys or Terraform state are committed. Examples use placeholders; real values belong in `.env` files (ignored), Kubernetes Secrets, Ansible Vault or Jenkins credentials.
 
---
 
*Davine Technologies DevOps Internship, 2026.*
 