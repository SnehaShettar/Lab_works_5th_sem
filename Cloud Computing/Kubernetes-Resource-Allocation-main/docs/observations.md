
# Experiment Observations

## 1. Cluster Configuration

| Component | Configuration |
|---|---|
| Cluster type | KIND |
| Control-plane nodes | 1 |
| Worker nodes | 2 |
| Total nodes | 3 |
| Kubernetes version | v1.37.0 |
| Node status | All three nodes Ready |

The control-plane node had a `NoSchedule` taint. Application Pods were scheduled on the two worker nodes.

## 2. Pod Scheduling and Distribution

| Stage | Replicas | Worker 1 | Worker 2 |
|---|---:|---:|---:|
| Initial deployment | 6 | 3 | 3 |
| Scaled deployment | 12 | 6 | 6 |

The application Pods were distributed equally across both worker nodes in the observed experiment.

## 3. Resource Configuration Per Pod

| Resource | Request | Limit |
|---|---:|---:|
| CPU | 100m | 200m |
| Memory | 64Mi | 128Mi |

### Aggregate Resource Configuration

| Replicas | CPU Requests | Memory Requests | CPU Limits | Memory Limits |
|---|---:|---:|---:|---:|
| 6 | 600m | 384Mi | 1200m | 768Mi |
| 12 | 1200m | 768Mi | 2400m | 1536Mi |

These values represent configured resource requests and limits, not actual resource consumption.

## 4. Initial Node Resource Utilization

**Capture stage:** Before deploying NGINX.

| Node | CPU Usage | CPU (%) | Memory Usage | Memory (%) |
|---|---:|---:|---:|---:|
| kind-control-plane | 193m | 1% | 873Mi | 23% |
| kind-worker | 64m | 0% | 459Mi | 12% |
| kind-worker2 | 50m | 0% | 401Mi | 10% |

The control-plane showed the highest initial resource utilization.

## 5. Node Resource Allocation at 12 Replicas

Values recorded from the `Allocated resources` section of `kubectl describe nodes`.

| Node | CPU Requests | CPU Limits | Memory Requests | Memory Limits |
|---|---:|---:|---:|---:|
| Control-plane | 950m (7%) | 0 (0%) | 290Mi (7%) | 340Mi (9%) |
| Worker 1 | 800m (6%) | 1200m (10%) | 634Mi (16%) | 768Mi (20%) |
| Worker 2 | 700m (5%) | 1200m (10%) | 434Mi (11%) | 768Mi (20%) |

These allocation figures include system workloads and other Pods running on the nodes, not just `resource-demo`.

## 6. Load Balancing Test

| Parameter | Observed Result |
|---|---|
| Backend replicas | 12 |
| HTTP requests sent | 30 |
| Client | BusyBox Pod |
| Service | nginx-service |
| Backend identities observed | 12 different Pod names |
| Failed requests visible in captured output | 0 |

All twelve backend Pod identities were observed responding through the Kubernetes Service.

The test demonstrated traffic distribution across multiple endpoints, not equal request distribution.

## 7. Application Connectivity

| Test | Result |
|---|---|
| Direct KIND node IP access from Windows | Timed out |
| Port-forwarding | Successful |
| Application URL | `http://localhost:8080` |
| Application response | NGINX successfully accessible |

Direct access timed out because the KIND node network was not directly exposed to Windows.

Application access was successfully verified using Kubernetes port-forwarding.

## 8. Final Observation

The experiment demonstrated:

- Successful verification of all three cluster nodes.
- CPU and memory resource configuration.
- Pod scheduling across two worker nodes.
- Scaling from six to twelve replicas.
- Resource utilization and node allocation analysis.
- Service endpoint discovery.
- Traffic distribution across twelve observed backend Pod identities.
- Successful application connectivity through port-forwarding.

## 9. Result

Resource allocation, Pod scheduling, horizontal scaling, and Service-based load balancing were successfully analyzed in the three-node KIND Kubernetes cluster.

The NGINX Deployment was scaled from six to twelve replicas, and the Service successfully routed HTTP requests across multiple backend endpoints.
