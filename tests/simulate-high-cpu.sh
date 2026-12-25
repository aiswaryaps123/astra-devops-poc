#!/usr/bin/env bash
set -euo pipefail

echo "[$(date '+%H:%M:%S')] Deploying CPU stress pod in namespace demo..."
kubectl apply -f - <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: cpu-stress-sim
  namespace: demo
  labels:
    app: cpu-stress-sim
spec:
  restartPolicy: Never
  containers:
    - name: stress
      image: nginx
      imagePullPolicy: Never
      command: ["/bin/sh", "-c", "while true; do :; done"]
      resources:
        requests:
          cpu: 100m
          memory: 32Mi
        limits:
          cpu: 500m
          memory: 64Mi
YAML

echo "[$(date '+%H:%M:%S')] Waiting 15s for pod to start burning CPU..."
sleep 15
kubectl get pod cpu-stress-sim -n demo
