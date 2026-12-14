# Troubleshooting log

Four problems that shaped the build, with symptom, cause and fix. The letters are the labels used in the report.
Problem J is written up in full below the table.

| # | Symptom | Cause | Fix |
| --- | --- | --- | --- |
| J | Web App B pods in `ImagePullBackOff`, events show `403 Forbidden` from Artifact Registry | The nodes' default Compute Engine service account had no read access to the private registry | `roles/artifactregistry.reader` on the `web-images` repository only |
| K | After `rollout restart`, a pod stays Pending: "Insufficient memory", "GCE quota exceeded" | A rolling restart starts an extra pod first, and free-trial quota stopped Autopilot adding a node | `kubectl rollout undo`. Avoid surge restarts on a free trial |
| S | One request fails during the failover test: "upstream connect error ... connection timeout" | The request reached a primary endpoint before the health check removed it | Expected: failover takes about 30 seconds (10 second interval, 3 failures). A shorter interval would shorten it |
| L | `gcloud compute security-policies create` fails: `Quota 'SECURITY_POLICIES' exceeded. Limit: 0.0` | The free trial allows no Cloud Armor policies | Skipped and documented; the design is in the report |

## Problem J in detail

- **Symptom:** the pipeline finished with all six steps green, but the Web App B pods showed `ImagePullBackOff`.
- **Diagnosis:** `kubectl get events -n app-b --sort-by=.lastTimestamp` showed `failed to authorize ... 403 Forbidden` when pulling from `us-central1-docker.pkg.dev/.../web-images/web-app-b`. The image existed. `gcloud container clusters describe` confirmed the nodes run as the project's default Compute Engine service account.
- **Cause:** that account had no read access to the private registry. Earlier grants covered only pushing, by `cicd-sa`.
- **Fix:** a read-only grant on the one repository, not the whole project:

```
gcloud artifacts repositories add-iam-policy-binding web-images --location=us-central1 \
  --member="serviceAccount:PROJECT_NUMBER-compute@developer.gserviceaccount.com" \
  --role="roles/artifactregistry.reader"
```

- **Result:** the original pods recovered and reached Running with 1/1 ready. A `kubectl rollout restart` run right afterwards was not needed and caused problem K.

Screenshots: `evidence/T01-J-image-pull-backoff.png` and `evidence/T02-K-pod-unschedulable.png`.
