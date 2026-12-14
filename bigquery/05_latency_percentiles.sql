-- Latency percentiles per hour, in seconds (httpRequest.latency is FLOAT64). Basis of Grafana panel 3.
SELECT
  TIMESTAMP_TRUNC(timestamp, HOUR) AS hour,
  COUNT(*) AS requests,
  ROUND(APPROX_QUANTILES(httpRequest.latency, 100)[OFFSET(50)], 4) AS p50_seconds,
  ROUND(APPROX_QUANTILES(httpRequest.latency, 100)[OFFSET(95)], 4) AS p95_seconds,
  ROUND(APPROX_QUANTILES(httpRequest.latency, 100)[OFFSET(99)], 4) AS p99_seconds
FROM `project-3809ec9e-25dc-4085-ac7.gke_logs.requests`
WHERE httpRequest.latency IS NOT NULL
GROUP BY hour
ORDER BY hour DESC
LIMIT 24;
