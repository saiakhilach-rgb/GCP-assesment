-- Most requested URLs. Shows scanner probes (/etc/passwd, /wp-admin/..., /manager/html) for host sandbox.spark.ai
SELECT httpRequest.requestUrl AS url, COUNT(*) AS requests
FROM `project-3809ec9e-25dc-4085-ac7.gke_logs.requests`
GROUP BY url
ORDER BY requests DESC
LIMIT 10;
