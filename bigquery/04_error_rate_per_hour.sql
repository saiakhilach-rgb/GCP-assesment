-- Error rate per hour (status 400 and above). Basis of Grafana panel 1.
SELECT
  TIMESTAMP_TRUNC(timestamp, HOUR) AS hour,
  COUNT(*) AS total,
  COUNTIF(httpRequest.status >= 400) AS errors,
  ROUND(100 * SAFE_DIVIDE(COUNTIF(httpRequest.status >= 400), COUNT(*)), 2) AS error_pct
FROM `project-3809ec9e-25dc-4085-ac7.gke_logs.requests`
WHERE httpRequest.status IS NOT NULL
GROUP BY hour
ORDER BY hour DESC
LIMIT 24;
