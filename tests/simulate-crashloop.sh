#!/usr/bin/env bash
set -euo pipefail

echo "[$(date '+%H:%M:%S')] Deploying faulty pod to trigger CrashLoopBackOff..."
kubectl apply -f - <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: crashloop-sim
  namespace: demo
  labels:
    app: crashloop-sim
spec:
  restartPolicy: Always
  containers:
    - name: nginx
      image: nginx
      imagePullPolicy: Never
      command: ["/bin/sh", "-c", "echo 'FATAL: missing /etc/app/config.yaml - exiting'; exit 1"]
YAML

echo "[$(date '+%H:%M:%S')] Waiting 20s to observe restarts..."
sleep 20
kubectl get pod crashloop-sim -n demo
kubectl logs crashloop-sim -n demo --previous || true
