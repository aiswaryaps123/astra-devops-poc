\# Security Notes \& Secrets Handling



\- \*\*No Hard-Coded Secrets:\*\* Repository contains zero credentials, tokens, or kubeconfigs. CI/CD uses `${{ secrets.GITHUB\_TOKEN }}` for GHCR and expects Kubernetes secrets via GitHub Secrets / Secret Manager.

\- \*\*Least-Privilege Permissions:\*\* GitHub Actions explicitly scopes `permissions: contents: read, packages: write`.

\- \*\*RBAC \& Namespaces:\*\* Application workloads are isolated in the `demo` namespace separate from `monitoring` and `kube-system`.

\- \*\*Network Segmentation:\*\* Only required NodePorts (`30088` app, `30030` Grafana) are exposed; internal services use ClusterIP.

\- \*\*Image Scanning:\*\* Recommended next step is adding a Trivy scan step in `.github/workflows/ci-cd.yml` prior to pushing to GHCR.



