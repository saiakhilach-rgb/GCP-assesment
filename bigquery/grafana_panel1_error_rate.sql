-- Grafana panel 1 (BigQuery data source). $__timeFilter limits rows to the dashboard time range.
SELECT
  TIMESTAMP_TRUNC(timestamp, HOUR) AS time,
  ROUND(100 * SAFE_DIVIDE(COUNTIF(httpRequest.status >= 400), COUNT(*)), 2) AS error_pct
FROM `project-3809ec9e-25dc-4085-ac7.gke_logs.requests`
WHERE httpRequest.status IS NOT NULL
  AND $__timeFilter(timestamp)
GROUP BY time
ORDER BY time
