\# RCA 2: Excess Logging / Log Flood (`simulate-log-flood.sh`)



\- \*\*Scenario:\*\* High-volume HTTP burst (200 requests) against `/api/status` to test Loki ingestion.

\- \*\*Reproduction:\*\* Run `tests/simulate-log-flood.sh`.

\- \*\*Timeline:\*\*

&#x20; - T+0m: Burst script triggered 200 rapid requests to NodePort `30088`.

&#x20; - T+1m: Promtail shipped log lines into Loki; burst verified in Grafana Explore / Loki logs.

&#x20; - T+3m: Burst stopped; ingestion rate returned to baseline.

\- \*\*5-Why Analysis:\*\*

&#x20; 1. Why did Loki ingestion spike? 200 rapid requests generated dense access logs.

&#x20; 2. Why were all requests logged identically? Default Nginx access logging logs every hit.

&#x20; 3. Why could this impact storage? No per-tenant rate limit or strict retention cap was configured.

&#x20; 4. Why was it tolerated here? Burst was short and controlled on a single-node PoC.

&#x20; 5. What stops production impact? Rate limiting, log sampling, and Loki retention policies.

\- \*\*Corrective Actions:\*\* Configure Loki `retention\_period` and ingestion rate limits; filter healthcheck logs from Nginx access logs (Owner: Observability Team, Target: Sprint +1).



