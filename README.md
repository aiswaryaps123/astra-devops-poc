\# Astra DevOps PoC — K3s, Helm, CI/CD \& Observability



A complete single-node Kubernetes proof of concept deploying the \*\*`astra-status-app`\*\* microservice on \*\*K3s\*\*, packaged with \*\*Helm\*\*, automated via \*\*GitHub Actions CI/CD\*\*, monitored with \*\*Prometheus\*\*, \*\*Grafana\*\*, and \*\*Loki/Promtail\*\*, and validated through three live \*\*failure simulations\*\* with full \*\*5-Why RCAs\*\*, an \*\*operational runbook\*\*, and \*\*security documentation\*\*.



\---



\## Table of Contents



1\. \[Objective](#objective)

2\. \[Architecture Overview](#architecture-overview)

3\. \[Environment \& Technology Stack](#environment--technology-stack)

4\. \[Repository Structure](#repository-structure)

5\. \[Setup \& Deployment](#setup--deployment)

6\. \[CI/CD Pipeline (GitHub Actions)](#cicd-pipeline-github-actions)

7\. \[Observability, Dashboards \& Alerting](#observability-dashboards--alerting)

8\. \[Failure Simulations](#failure-simulations)

9\. \[Incident Response \& Documentation](#incident-response--documentation)

10\. \[Security \& Secrets Handling](#security--secrets-handling)

11\. \[Teardown](#teardown)

12\. \[Delivery Info, Assumptions \& Deviations](#delivery-info-assumptions--deviations)



\---



\## Objective



This PoC demonstrates end-to-end DevOps capability across:

\- \*\*System provisioning \& orchestration:\*\* Single-node K3s cluster on Linux with NodePort exposure.

\- \*\*Containerization \& packaging:\*\* Custom Nginx-based microservice packaged into a reusable Helm chart with ConfigMaps, Secret placeholders, health probes, and resource requests/limits.

\- \*\*CI/CD automation:\*\* GitHub Actions pipeline to build and push images to GitHub Container Registry (`ghcr.io`) and deploy via Helm.

\- \*\*Observability:\*\* Metrics scraping, alerting rules, custom Grafana dashboards, and centralized log aggregation using Loki and Promtail.

\- \*\*Resilience \& incident response:\*\* Execution of three failure scenarios with documented timelines, 5-Why RCAs, corrective actions, and an operational runbook.



\---



\## Architecture Overview



```text

+-----------------------+       push to main / release       +-----------------------------------+

|   GitHub Repository   | ---------------------------------> |  GitHub Actions (.github/)        |

|  (App + Helm + Docs)  |                                    |  1. build-and-push -> ghcr.io     |

+-----------------------+                                    |  2. deploy-to-k3s (self-hosted)\*  |

&#x20;                                                            +-----------------------------------+

&#x20;                                                                              |

&#x20;                                                                              v

+-------------------------------------------------------------------------------------------------+

|  Single-Node K3s Cluster — Host: Astra (192.168.178.139) | Rocky Linux 9.7 | v1.37.4+k3s1       |

|                                                                                                 |

|  Namespace: demo                                                                                |

|    └── astra-status-app (Nginx microservice, NodePort 30088, resource limits \& probes)          |

|        ├── GET /            -> Web status dashboard UI                                          |

|        └── GET /api/status  -> JSON health \& status endpoint                                    |

|                                                                                                 |

|  Namespace: monitoring                                                                          |

|    ├── prometheus (kube-prometheus-stack-96.9.5 | v0.96.0)                                      |

|    │     ├── Prometheus Server  -> Metric scraping \& alerting rules                             |

|    │     └── Grafana (NodePort 30030) -> Service Health \& Cluster Metrics dashboards            |

|    └── loki (loki-stack-2.10.3 | v2.9.3)                                                        |

|          ├── Loki     -> Centralized log aggregation                                            |

|          └── Promtail -> DaemonSet shipping pod logs to Loki                                    |

+-------------------------------------------------------------------------------------------------+

\* The deploy-to-k3s job is gated by repository variable ENABLE\_K3S\_DEPLOY=true.

```



\---



\## Environment \& Technology Stack



| Component | Details |

| :--- | :--- |

| \*\*Host / OS\*\* | `Astra` (`192.168.178.139`) — Rocky Linux 9.7 |

| \*\*Kubernetes\*\* | K3s `v1.37.4+k3s1` (`containerd` runtime) |

| \*\*Package Manager\*\* | Helm 3 |

| \*\*Application\*\* | `astra-status-app` (Nginx microservice with HTML status UI \& `/api/status`) |

| \*\*CI/CD \& Registry\*\* | GitHub Actions \& GitHub Container Registry (`ghcr.io`) |

| \*\*Metrics \& Alerting\*\* | `kube-prometheus-stack-96.9.5` (Prometheus `v0.96.0` + Grafana) |

| \*\*Log Aggregation\*\* | `loki-stack-2.10.3` (Loki `v2.9.3` + Promtail) |



\---



\## Repository Structure



```text

.

├── .github/

│   └── workflows/

│       └── ci-cd.yml                  # Build, push to GHCR, and Helm deploy workflow

├── astra-status-app/

│   ├── Dockerfile                     # Container build definition

│   ├── default.conf                   # Nginx configuration \& /api/status JSON route

│   ├── index.html                     # Status dashboard frontend

│   └── deployment.yaml                # Standalone manifest reference

├── astra-helm/

│   └── astra-status-app/

│       ├── Chart.yaml                 # Helm chart metadata

│       ├── values.yaml                # Configurable chart values

│       └── templates/

│           ├── configmap.yaml         # Runtime configuration

│           ├── deployment.yaml        # Deployment with probes \& CPU/memory limits

│           ├── secret.yaml            # Secret placeholders (no real credentials)

│           └── service.yaml           # NodePort 30088 service

├── monitoring/

│   ├── astra-alert-rules.yaml         # Prometheus alerting rules

│   ├── loki-values.yaml               # Exported Helm values for loki-stack

│   ├── prometheus-values.yaml         # Exported Helm values for kube-prometheus-stack

│   └── dashboards/

│       ├── astra-service-health.json  # Custom service health Grafana dashboard

│       └── k3s-cluster-metrics.json   # Custom K3s cluster metrics Grafana dashboard

├── tests/

│   ├── simulate-crashloop.sh          # Scenario 1: Pod CrashLoopBackOff

│   ├── simulate-log-flood.sh          # Scenario 2: Excess logging / log flood

│   └── simulate-high-cpu.sh           # Scenario 3: High CPU saturation

├── docs/

│   ├── rca-crashloop.md               # 5-Why RCA \& postmortem (CrashLoopBackOff)

│   ├── rca-log-flood.md               # 5-Why RCA \& postmortem (Log Flood)

│   ├── rca-high-cpu.md                # 5-Why RCA \& postmortem (High CPU)

│   ├── runbook.md                     # Operational incident-response playbook

│   └── security.md                    # Security notes \& secrets-handling policy

└── README.md

```



\---



\## Setup \& Deployment



\### Prerequisites

\- Linux VM with K3s installed and `kubectl` configured.

\- Helm 3 installed (`helm version`).



\### 1. Deploy the Application via Helm

```bash

helm upgrade --install astra-status-app ./astra-helm/astra-status-app \\

&#x20; --namespace demo --create-namespace



kubectl get pods,svc -n demo

```



\### 2. Deploy the Observability Stack via Helm

```bash

helm repo add prometheus-community \[https://prometheus-community.github.io/helm-charts](https://prometheus-community.github.io/helm-charts)

helm repo add grafana \[https://grafana.github.io/helm-charts](https://grafana.github.io/helm-charts)

helm repo update



helm upgrade --install prometheus prometheus-community/kube-prometheus-stack \\

&#x20; --namespace monitoring --create-namespace \\

&#x20; -f monitoring/prometheus-values.yaml



helm upgrade --install loki grafana/loki-stack \\

&#x20; --namespace monitoring \\

&#x20; -f monitoring/loki-values.yaml



kubectl apply -f monitoring/astra-alert-rules.yaml -n monitoring

```



\### 3. Verify Deployed Releases

```bash

helm list -n monitoring

kubectl get pods -n monitoring

```



\---



\## CI/CD Pipeline (GitHub Actions)



Configured in `.github/workflows/ci-cd.yml` and triggered automatically on pushes to `main`/`release` or manually via `workflow\_dispatch`:



1\. \*\*`build-and-push`\*\* (`ubuntu-latest`)

&#x20;  - Checks out the repository.

&#x20;  - Authenticates to `ghcr.io` using `${{ secrets.GITHUB\_TOKEN }}`.

&#x20;  - Builds the image from `./astra-status-app/Dockerfile` and pushes both `:<commit-sha>` and `:latest` tags.

2\. \*\*`deploy-to-k3s`\*\* (`self-hosted`, `linux`)

&#x20;  - Runs when repository variable `ENABLE\_K3S\_DEPLOY` is set to `true`.

&#x20;  - Executes `helm upgrade --install` to deploy the newly built image into the `demo` namespace.



\---



\## Observability, Dashboards \& Alerting



\### Access URLs

| Service | URL |

| :--- | :--- |

| \*\*Astra Status App (UI)\*\* | `http://192.168.178.139:30088` |

| \*\*Astra Status API (JSON)\*\* | `http://192.168.178.139:30088/api/status` |

| \*\*Grafana\*\* | `http://192.168.178.139:30030` |



\### Importing Custom Grafana Dashboards

1\. Open Grafana at `http://192.168.178.139:30030` and sign in (admin password is stored in the `prometheus-grafana` secret in the `monitoring` namespace).

2\. Go to \*\*Dashboards -> New -> Import\*\*.

3\. Upload or paste each JSON file from `monitoring/dashboards/`:

&#x20;  - \*\*`astra-service-health.json`\*\* (`Astra Status App - Service Health`): Displays running pods in `demo`, container restarts, pod CPU usage (cores), and pod memory working set.

&#x20;  - \*\*`k3s-cluster-metrics.json`\*\* (`Astra K3s - Cluster Metrics`): Displays node CPU %, node memory %, root disk %, and running pods by namespace.

4\. Select \*\*Prometheus\*\* as the datasource and click \*\*Import\*\*.



\### Viewing Logs in Loki

1\. Open Grafana -> \*\*Explore\*\*.

2\. Select the \*\*Loki\*\* datasource.

3\. Run a LogQL query such as `{namespace="demo"}` to inspect application logs shipped by Promtail.



\### Alerting Rules

\- Custom alerting rules are stored in `monitoring/astra-alert-rules.yaml`.

\- Built-in `kube-prometheus-stack` rules are active in the `monitoring` namespace (including `CPUThrottlingHigh`, verified during Scenario 3).



\---



\## Failure Simulations



Three failure scenarios were executed and documented (exceeding the minimum requirement of two):



```bash

chmod +x tests/\*.sh



\# Scenario 1: Pod CrashLoopBackOff (invalid startup command)

./tests/simulate-crashloop.sh



\# Scenario 2: Excess Logging / Log Flood (200-request burst to /api/status)

./tests/simulate-log-flood.sh



\# Scenario 3: High CPU Saturation (500m CPU limit triggering CPUThrottlingHigh)

./tests/simulate-high-cpu.sh

```



| Scenario | Script | Observation | RCA |

| :--- | :--- | :--- | :--- |

| \*\*Pod Crash Loop\*\* | `tests/simulate-crashloop.sh` | Entered `CrashLoopBackOff` with exponential restart backoff; cleaned up after verification | \[docs/rca-crashloop.md](docs/rca-crashloop.md) |

| \*\*Log Flood\*\* | `tests/simulate-log-flood.sh` | 200-request burst ingested by Promtail and verified in Loki | \[docs/rca-log-flood.md](docs/rca-log-flood.md) |

| \*\*High CPU\*\* | `tests/simulate-high-cpu.sh` | Saturated `500m` CPU limit; `CPUThrottlingHigh` fired and appeared on Grafana | \[docs/rca-high-cpu.md](docs/rca-high-cpu.md) |



\---



\## Incident Response \& Documentation



\- \[RCA 1 — Pod CrashLoopBackOff](docs/rca-crashloop.md)

\- \[RCA 2 — Excess Logging / Log Flood](docs/rca-log-flood.md)

\- \[RCA 3 — High CPU Saturation](docs/rca-high-cpu.md)

\- \[Operational Runbook](docs/runbook.md) — Quick procedures for pod restarts, scaling, Helm rollbacks, `CrashLoopBackOff` triage, and CPU throttling checks.

\- \[Security Notes \& Secrets Handling](docs/security.md)



\---



\## Security \& Secrets Handling



\- \*\*No hard-coded secrets:\*\* No passwords, access tokens, or kubeconfig files are committed to this repository.

\- \*\*Scoped CI/CD permissions:\*\* `.github/workflows/ci-cd.yml` uses `${{ secrets.GITHUB\_TOKEN }}` with `permissions: contents: read, packages: write`.

\- \*\*Namespace isolation:\*\* Application workloads run in `demo`, isolated from `monitoring` and `kube-system`.

\- \*\*Minimal external exposure:\*\* Only `astra-status-app` (`30088`) and Grafana (`30030`) are exposed via NodePort; internal components communicate over ClusterIP.

\- \*\*Recommended hardening:\*\* Add Trivy container image scanning in CI before pushing to `ghcr.io` and enforce Kubernetes NetworkPolicies.



\---



\## Teardown



To remove all deployed workloads and release resources:



```bash

helm uninstall astra-status-app -n demo

helm uninstall loki -n monitoring

helm uninstall prometheus -n monitoring

kubectl delete namespace demo

```



\---



\## Delivery Info, Assumptions \& Deviations



\- \*\*Candidate:\*\* Aiswarya P S

\- \*\*Estimated Final Delivery:\*\* December 25, 2026, 7:00 PM GMT+5:30

\- \*\*OS \& VM:\*\* Rocky Linux 9.7 on host `Astra` (`192.168.178.139`) instead of Ubuntu 22.04.

\- \*\*Container Registry:\*\* GitHub Container Registry (`ghcr.io`).

\- \*\*Offline HTTPS Workaround:\*\* Outbound HTTPS is blocked on the `Astra` VM, so local K3s deployments use the cached `nginx` image with `imagePullPolicy: Never`. In GitHub Actions, the `build-and-push` job runs in the cloud while `deploy-to-k3s` is configured for a self-hosted runner gated by `ENABLE\_K3S\_DEPLOY=true`.

\- \*\*Prometheus Alert Label Note:\*\* The custom `HighPodCPU` rule in `monitoring/astra-alert-rules.yaml` lacked the `release: prometheus` selector label expected by `kube-prometheus-stack`, so the built-in `CPUThrottlingHigh` alert fired and was captured during Scenario 3 (documented in \[docs/rca-high-cpu.md](docs/rca-high-cpu.md)).



