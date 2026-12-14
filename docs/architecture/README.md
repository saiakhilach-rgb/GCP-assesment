# Architecture diagrams

Five diagrams, from the overall picture to the detail. Each is available as SVG (editable text) and PNG.

| Diagram | Shows |
| --- | --- |
| `01-overview` | Customers, the global load balancer, two clusters in one VPC, delivery and observability |
| `02-governance-identity` | Organization, folder and project, billing, five service accounts, Secret Manager |
| `03-network` | `gke-vpc` with its four subnets in two regions, pod and service ranges, Cloud NAT, firewall rules, private DNS, Private Service Access and Private Google Access |
| `04-request-flow` | DNS, the global load balancer and its certificate, the URL map, two backend services, four endpoint groups and the health check |
| `05-delivery-observability` | GitHub to Cloud Build to both clusters, and logs and metrics to Cloud Logging, BigQuery, Cloud Monitoring and Grafana |

Colours: purple is the request path and clusters, teal is delivery and storage, amber is identity and security, blue is hierarchy and Grafana, grey is everything else.
The diagrams show what was actually built in project `project-3809ec9e-25dc-4085-ac7`. Items that were designed but not built (Cloud Armor, service mesh) are not drawn.
