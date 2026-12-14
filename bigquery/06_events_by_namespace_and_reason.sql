-- Kubernetes events by namespace and reason. Field names under jsonPayload are lowercase in this table.
SELECT
  jsonPayload.involvedobject.namespace AS namespace,
  jsonPayload.involvedobject.kind AS kind,
  jsonPayload.type AS type,
  jsonPayload.reason AS reason,
  COUNT(*) AS events
FROM `project-3809ec9e-25dc-4085-ac7.gke_logs.events`
GROUP BY namespace, kind, type, reason
ORDER BY events DESC;
