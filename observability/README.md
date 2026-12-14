# Grafana dashboard

Grafana Cloud stack `miniswan946.grafana.net`, dashboard **GKE Observability** (`GKE_Observability.json`, exported from Grafana's newer dashboard schema).
The export contains no credentials. Import it through Dashboards > New > Import, then pick your own data sources.

| # | Panel | Data source | Query |
| --- | --- | --- | --- |
| 1 | Application error rate (%) over time | Google BigQuery | `bigquery/grafana_panel1_error_rate.sql` |
| 2 | Pod restart counts by namespace | Google Cloud Monitoring | metric `kubernetes.io/container/restart_count`, group by `namespace_name`, no alignment (it plots the raw cumulative counter per container; the `delta` aligner would show restarts per interval instead) |
| 3 | Request latency (p50, p95, p99) | Google BigQuery | `bigquery/grafana_panel3_latency.sql`, unit seconds |
| 4 | Resource utilization (CPU and memory) | Google Cloud Monitoring | `kubernetes.io/container/cpu/request_utilization` and the memory equivalent, group by `namespace_name`, query A is CPU and query B is `kubernetes.io/container/memory/request_utilization`, both grouped by `namespace_name` with the mean as alignment and grouping function |

## Data source setup

- Read-only service account `grafana-sa` with `roles/bigquery.dataViewer`, `roles/bigquery.jobUser`, `roles/monitoring.viewer`.
- BigQuery data source: Google authentication with the read-only account, processing location `US` (it must match the dataset location).
- Cloud Monitoring data source: the same read-only account.
- Enable `cloudresourcemanager.googleapis.com` and `bigquery.googleapis.com`, otherwise Save and test fails with "Cloud Resource Manager API has not been used".
- Grouped Monitoring queries need an alignment function, otherwise the API answers "Request was missing field aggregation.perSeriesAligner".

## Access status

The dashboard was built and screenshotted while Grafana read BigQuery and Cloud Monitoring through the read-only account above.
That access has since been removed, so the data sources no longer connect and the panels no longer load live data.
The screenshots in `evidence/` and the JSON export show the dashboard working. To use it again, create new data sources with your own read-only access and import the JSON.

The Grafana Cloud account was on a 14 day trial of paid features when the dashboard was built.
