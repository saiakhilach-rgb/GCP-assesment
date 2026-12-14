# Failover test

This test shows that the global load balancer moves traffic to the other region when Web App B stops answering in one cluster.
It was run twice. Run 2 came after the Service annotation fix and the redeploy by build 883450b4.

## Procedure

Run from Cloud Shell. The `primary` context points at `gke-primary`. `scripts/failover-test.sh` runs all five steps.

1. **Baseline.** Send six requests and note which cluster answers:

```
for i in $(seq 1 6); do curl -s http://34.117.154.249/b; echo; done
```

2. **Fail the primary.** Scale Web App B to zero on the primary cluster:

```
kubectl --context=primary scale deployment/web-app-b -n app-b --replicas=0
```

3. **Test.** The plan is to wait about 60 seconds for the health check (10 second interval, 3 failures), then send ten requests. They should come from `gke-secondary`:

```
for i in $(seq 1 10); do curl -s http://34.117.154.249/b; echo; done
```

4. **Restore.** Scale back to 3 replicas and check the pods:

```
kubectl --context=primary scale deployment/web-app-b -n app-b --replicas=3
kubectl --context=primary get pods -n app-b
```

5. **Check the return.** Repeat the six-request loop. The replies should come from `gke-primary` again.

## Results of two runs

| Step | Run 1 | Run 2 |
| --- | --- | --- |
| Baseline | Six requests, all from `gke-primary` | Six requests, all from `gke-primary`, spread across three pods (names ending `p798c`, `ddfg6`, `2vqq4`) |
| After scaling to zero | Ten requests. Every successful reply came from `gke-secondary`, across three pods (`2b4l6`, `q6ldx`, `sj8l2`). One request failed with `upstream connect error ... connection timeout` | Ten requests, all from `gke-secondary`, across three pods (`hmzjn`, `2hf6m`, `r98br`). No failed request |
| Restore | Three pods Running 1/1 within about a minute. `get-health` showed 3 HEALTHY endpoints in each zone | Three pods Running 1/1, 0 restarts, 46 seconds old (`gfjmz`, `qd979`, `xhb4c`) |
| Traffic back on the primary | Yes: six requests, all from `gke-primary` | Not captured in the screenshots |

## Result

In both runs the load balancer answered from the secondary cluster after Web App B was removed from the primary.
The one failed request in run 1 reached a primary endpoint before the health check removed it. With a 10 second interval and 3 failures the window is about 30 seconds.
A shorter interval would shrink it, at the cost of more check traffic and a higher risk of false alarms.

Run 2 showed no failed request. Why the two runs differ was not investigated, and run 2's screenshots show the scale-down and the requests one after the other, so the wait between them is not shown.
Web App A uses the same backend pattern but was not tested separately.

## Run 2 screenshots

![Six requests to /b, all answered by gke-primary from three pods](../evidence/31-failover-run2-baseline.png)

*Run 2 baseline: six requests, all answered by `gke-primary`.*

![Web App B scaled to zero on the primary, then ten requests all answered by gke-secondary](../evidence/32-failover-run2-secondary-answers.png)

*Run 2 failover: Web App B scaled to zero on the primary, then ten requests, all answered by `gke-secondary`.*

![Web App B scaled back to 3 and three pods Running 1/1](../evidence/33-failover-run2-restore.png)

*Run 2 restore: scaled back to 3 replicas, three pods Running 1/1 with 0 restarts.*
