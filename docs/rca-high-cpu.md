\# RCA 3: High CPU Saturation (`cpu-stress-sim`)



\- \*\*Scenario:\*\* Stress workload (`cpu-stress-sim`) saturating a `500m` CPU limit in namespace `demo`.

\- \*\*Reproduction:\*\* Run `tests/simulate-high-cpu.sh`.

\- \*\*Timeline:\*\*

&#x20; - T+0m (\~13:20): `cpu-stress-sim` started; `kubectl top pods` showed `501m` CPU usage.

&#x20; - T+5m: Built-in Prometheus alert `CPUThrottlingHigh` fired and appeared in Prometheus \& Grafana (`Astra Status App - Service Health` dashboard).

&#x20; - T+15m (\~13:35): Stress pod deleted; CPU dropped immediately back to idle baseline.

\- \*\*5-Why Analysis:\*\*

&#x20; 1. Why did `CPUThrottlingHigh` fire? Pod hit its `500m` CFS CPU quota continuously.

&#x20; 2. Why didn't custom `HighPodCPU` fire? `astra-alert-rules.yaml` lacked the `release: prometheus` selector label.

&#x20; 3. Why did throttling stay sustained? Single replica with no HPA could not scale out.

&#x20; 4. Why was detection still successful? `kube-prometheus-stack` built-in throttling rules caught it.

&#x20; 5. What prevents recurrence? Proper rule labeling, resource right-sizing, and autoscaling.

\- \*\*Corrective Actions:\*\* Add `release: prometheus` label to `astra-alert-rules.yaml`, tune CPU requests/limits, and add HPA for production workloads (Owner: Platform Team, Target: Sprint +1).





