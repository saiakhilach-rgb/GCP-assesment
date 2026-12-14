-- How many requests did the load balancer log? (result: 16,814)
SELECT COUNT(*) AS total_requests
FROM `project-3809ec9e-25dc-4085-ac7.gke_logs.requests`;
