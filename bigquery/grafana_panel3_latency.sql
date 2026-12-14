-- Grafana panel 3 (BigQuery data source).
SELECT
  TIMESTAMP_TRUNC(timestamp, HOUR) AS time,
  ROUND(APPROX_QUANTILES(httpRequest.latency, 100)[OFFSET(50)], 4) AS p50,
  ROUND(APPROX_QUANTILES(httpRequest.latency, 100)[OFFSET(95)], 4) AS p95,
  ROUND(APPROX_QUANTILES(httpRequest.latency, 100)[OFFSET(99)], 4) AS p99
FROM `project-3809ec9e-25dc-4085-ac7.gke_logs.requests`
WHERE httpRequest.latency IS NOT NULL
  AND $__timeFilter(timestamp)
GROUP BY time
ORDER BY time
