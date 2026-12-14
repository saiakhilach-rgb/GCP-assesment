-- Status code breakdown (result: 200 = 15,954; 400 = 839; 307 = 17; 502 = 4)
SELECT httpRequest.status AS status, COUNT(*) AS requests
FROM `project-3809ec9e-25dc-4085-ac7.gke_logs.requests`
GROUP BY status
ORDER BY requests DESC;
