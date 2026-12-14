# BigQuery log analysis

Logs reach BigQuery through the Cloud Logging sink `gke-logs-sink` into the dataset `gke_logs` (location US, partitioned tables).
Filter: `k8s_container`, `k8s_cluster`, `k8s_pod`, `k8s_node`, `http_load_balancer`.

| Table | Content |
| --- | --- |
| `requests` | Load balancer request logs (`httpRequest.status`, `.latency`, `.requestUrl`, ...) |
| `stdout`, `stderr` | Pod output and errors |
| `events` | Kubernetes events (`jsonPayload.reason`, `jsonPayload.involvedobject.*`) |
| `cloudaudit_googleapis_com_activity` | Audit trail of changes made in the project |

Schema notes: `httpRequest.latency` is `FLOAT64` in seconds, `httpRequest.status` is `INT64`, and field names inside
`jsonPayload` are lowercase in the `events` table. A sink copies only logs written after it exists.

Queries `01` to `06` run in the BigQuery console or with `bq query --use_legacy_sql=false`.
The two `grafana_*` files are the versions used by the dashboard panels.
