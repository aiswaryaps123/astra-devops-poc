\# Operational Runbook



\## 1. Restart Unhealthy Pod

```bash

kubectl rollout restart deployment/astra-status-app -n demo

kubectl rollout status deployment/astra-status-app -n demo

```



\## 2. Scale Deployment

```bash

kubectl scale deployment/astra-status-app --replicas=3 -n demo

```



\## 3. Rollback Helm Release

```bash

helm history astra-status-app -n demo

helm rollback astra-status-app <REVISION> -n demo

```



\## 4. Triage CrashLoopBackOff

```bash

kubectl describe pod <pod-name> -n demo

kubectl logs <pod-name> -n demo --previous

```



\## 5. High CPU / Throttling

```bash

kubectl top pods -n demo

kubectl get prometheusrule -n monitoring

```



