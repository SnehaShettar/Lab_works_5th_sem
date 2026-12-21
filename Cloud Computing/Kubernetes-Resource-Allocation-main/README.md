
# Kubernetes Practical – Resource Allocation, Scheduling and Load Balancing in a Three-Node Cluster

## 1. Aim

To analyze resource allocation, Pod scheduling, and load balancing in a three-node Kubernetes cluster by deploying applications, configuring CPU and memory requests and limits, observing Pod distribution, and testing Service-based load balancing.

## 2. Cluster Configuration

| Component | Configuration |
|---|---|
| Cluster type | KIND |
| Control-plane nodes | 1 |
| Worker nodes | 2 |
| Total nodes | 3 |
| Kubernetes version | v1.37.0 |

All three nodes were in the Ready state. The control-plane node had a `NoSchedule` taint, so application Pods were scheduled on the worker nodes.

## 3. Resource Allocation

Resource allocation refers to assigning CPU and memory resources to application containers.

Kubernetes provides two important configurations:

- **Resource Requests:** The amount of CPU and memory requested by a container. The scheduler uses these values when selecting a suitable node.
- **Resource Limits:** The maximum CPU and memory consumption allowed for a container.

### Resource Configuration Per Pod

| Resource | Request | Limit |
|---|---:|---:|
| CPU | 100m | 200m |
| Memory | 64Mi | 128Mi |

### Aggregate Resource Configuration

| Replicas | CPU Requests | Memory Requests | CPU Limits | Memory Limits |
|---:|---:|---:|---:|---:|
| 6 | 600m | 384Mi | 1200m | 768Mi |
| 12 | 1200m | 768Mi | 2400m | 1536Mi |

Increasing the number of replicas increases the total configured resource requests and limits.

## 3. Kubernetes Architecture Diagram

![Kubernetes Architecture](./Kubernetes-architecture.png)

*Figure 1: Architecture of the three-node Kubernetes
cluster showing resource allocation, Pod scheduling,
and Service-based load balancing.*



## 5. Pod Scheduling

Pod scheduling is the process of selecting a suitable node to run a Pod. The Kubernetes Scheduler considers available resources, resource requests, node conditions, and scheduling constraints.

### Initial Deployment – 6 Replicas

| Node | Number of Pods |
|---|---:|
| Worker 1 | 3 |
| Worker 2 | 3 |
| Total | 6 |

### Scaled Deployment – 12 Replicas

| Node | Number of Pods |
|---|---:|
| Worker 1 | 6 |
| Worker 2 | 6 |
| Total | 12 |

The Deployment was scaled from six to twelve replicas. Kubernetes successfully scheduled the additional Pods across the two worker nodes.

The equal distribution was the observed result in this experiment, not a guaranteed scheduling rule.

## 6. Resource Monitoring

The `kubectl top nodes` command was used to monitor CPU and memory utilization.

### Initial Node Resource Utilization

*Captured before deploying Nginx.*

| Node | CPU Usage | CPU % | Memory Usage | Memory % |
|---|---:|---:|---:|---:|
| Control-plane | 193m | 1% | 873Mi | 23% |
| Worker 1 | 64m | 0% | 459Mi | 12% |
| Worker 2 | 50m | 0% | 401Mi | 10% |

The control-plane showed higher resource utilization because it also runs Kubernetes management components and other system workloads.

### Node Resource Allocation at 12 Replicas

The `kubectl describe nodes` command was used to inspect allocated resources.

| Node | CPU Requests | CPU Limits | Memory Requests | Memory Limits |
|---|---:|---:|---:|---:|
| Control-plane | 950m | 0 | 290Mi | 340Mi |
| Worker 1 | 800m | 1200m | 634Mi | 768Mi |
| Worker 2 | 700m | 1200m | 434Mi | 768Mi |

These figures include system workloads and other Pods running on the nodes, not just the Nginx application.

**Difference:**
- `kubectl top nodes` displays actual resource utilization.
- `kubectl describe nodes` displays node information, including allocated resource requests and limits.

## 7. Kubernetes Service and Load Balancing

Load balancing is the process of distributing incoming network connections across multiple application instances.

A Kubernetes Service provides a stable network endpoint to access a group of Pods.

In this experiment, a NodePort Service named `nginx-service` was created.

### Service Configuration

| Configuration | Value |
|---|---|
| Service name | nginx-service |
| Service type | NodePort |
| Port | 80 |
| Target Port | 80 |
| NodePort | 30080 |
| Pod selector | app: resource-demo |

The Service uses the label selector `app: resource-demo` to identify eligible application Pods and register them as backend endpoints.

### Commands Used

```bash
kubectl get services
kubectl get endpoints nginx-service
kubectl get endpointslices
```

These commands were used to inspect the Service and its backend endpoints.

## 8. Load Balancing Test Results

A BusyBox Pod was used as a client to send HTTP requests through the Kubernetes Service.

| Parameter | Result |
|---|---|
| Backend replicas | 12 |
| HTTP requests sent | 30 |
| Client | BusyBox Pod |
| Service | nginx-service |
| Backend identities observed | 12 different Pod names |
| Visible failed requests | 0 |

All twelve backend Pod identities were observed responding through the Kubernetes Service.

This demonstrates traffic distribution across multiple backend endpoints, but does not establish equal request distribution among all Pods.

## 9. Application Connectivity

Direct access to the KIND node IP from Windows timed out because the KIND node network was not directly exposed to the Windows host.

Application connectivity was successfully verified using Kubernetes port-forwarding.

Command:

```bash
kubectl port-forward service/nginx-service 8080:80
```

Application URL:

```text
http://localhost:8080
```

The Nginx application was successfully accessible through port-forwarding.

## 10. Important Kubernetes Concepts

| Concept | Explanation |
|---|---|
| Pod | Smallest deployable unit in Kubernetes |
| Deployment | Manages application Pods and replicas |
| Replica | An instance of an application Pod |
| Scheduler | Selects a suitable node for a Pod |
| Resource Request | Resource amount requested by a container |
| Resource Limit | Maximum permitted resource consumption |
| Service | Provides a stable network endpoint for Pods |
| NodePort | Exposes a Service through a port on cluster nodes |
| Load Balancing | Distributes connections across backend instances |
| Horizontal Scaling | Increasing or decreasing application replicas |

## 11. Result

The experiment successfully demonstrated resource allocation, Pod scheduling, horizontal scaling, and Service-based load balancing in a three-node KIND Kubernetes cluster.

Initially, six Nginx replicas were deployed and subsequently scaled to twelve replicas. The Pods were distributed across the two worker nodes. Resource requests, limits, node allocation, and utilization were examined. The Kubernetes Service successfully routed HTTP requests to multiple backend Pod endpoints, and application connectivity was verified using port-forwarding.

## 11. Important Commands

| Command | Purpose |
|---|---|
| `kubectl get nodes -o wide` | Display cluster nodes |
| `kubectl top nodes` | Monitor node utilization |
| `kubectl top pods` | Monitor Pod utilization |
| `kubectl apply -f deployment.yaml` | Create Deployment |
| `kubectl get pods -o wide` | Observe Pod distribution |
| `kubectl describe nodes` | Inspect node allocation |
| `kubectl scale deployment resource-demo --replicas=12` | Scale replicas |
| `kubectl apply -f service.yaml` | Create Service |
| `kubectl get services` | Display Services |
| `kubectl get endpoints nginx-service` | Display backend endpoints |
| `kubectl port-forward service/nginx-service 8080:80` | Access application locally |
| `kubectl delete service nginx-service` | Delete Service |
| `kubectl delete deployment resource-demo` | Delete Deployment |

