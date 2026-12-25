\# RCA 1: Pod CrashLoopBackOff (`crashloop-sim`)



\- \*\*Scenario:\*\* Pod Crash Loop caused by a bad startup command/configuration.

\- \*\*Reproduction:\*\* Run `tests/simulate-crashloop.sh`.

\- \*\*Timeline:\*\*

&#x20; - T+0m: Pod deployed; container immediately exits with non-zero status.

&#x20; - T+1m: Kubernetes enters `CrashLoopBackOff` with exponential backoff restarts.

&#x20; - T+5m: Verified via `kubectl get pods -n demo` and `kubectl describe pod`.

&#x20; - Mitigation: Deleted failing simulation pod and verified `demo` returned to healthy state.

\- \*\*5-Why Analysis:\*\*

&#x20; 1. Why did the pod enter `CrashLoopBackOff`? Container kept crashing on startup.

&#x20; 2. Why did it crash? Startup command/config was intentionally invalid.

&#x20; 3. Why was it not caught earlier? No pre-deployment validation ran.

&#x20; 4. Why did retries delay recovery? Kubelet applies exponential backoff on repeated failures.

&#x20; 5. Why was there no automated rollback? Test pod ran outside Helm atomic rollout checks.

\- \*\*Corrective Actions:\*\* Add `helm lint` / `--dry-run` in CI, use `--atomic` on Helm upgrades, and configure readiness/liveness probes (Owner: Platform Team, Target: Sprint +1).



