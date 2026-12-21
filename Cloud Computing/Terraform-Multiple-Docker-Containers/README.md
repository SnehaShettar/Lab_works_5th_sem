# Provisioning Multiple Docker Containers Using Terraform

**Cloud Computing Laboratory | Vaishnavi K**

## Aim

Use Terraform Infrastructure as Code (IaC) to provision multiple Docker containers, verify their services, observe idempotence, and manage a configuration change declaratively.

## Environment

| Component | Configuration observed |
|---|---|
| Host | Windows with Linux / WSL2 |
| Terraform | v1.17.3, linux_amd64 |
| Docker Engine | v29.1.3 |
| Terraform Docker provider | kreuzwerker/docker v3.9.0 |
| NGINX image | nginx:alpine |
| Python image | python:3.12-slim |
| Docker connection | Local Unix socket |

## Architecture

```mermaid
flowchart LR
    TF[Terraform configuration] --> P[Docker provider]
    P --> D[Local Docker Engine]
    D --> N[NGINX container]
    D --> PY[Python HTTP server]
    N --> NPORT["127.0.0.1:18080 → 80"]
    PY --> PYPORT["127.0.0.1:8081 → 8000"]
```

Terraform manages two Docker image resources and two container resources. The container image references establish implicit dependencies. The services are bound to the local loopback address rather than exposed to the wider network.

## Configuration

[main.tf](main.tf) contains the final working configuration. The NGINX container publishes container port 80 on host port 18080. The Python container runs the standard-library HTTP server on container port 8000 and publishes host port 8081; it serves its own /tmp directory. The Docker images are retained locally by setting `keep_locally = true`.

The first successful deployment used NGINX host port 8080. An unrelated Windows application was already responding on that port in the Windows browser, although the NGINX response was available within WSL. The lab configuration was changed to port 18080, leaving the unrelated application untouched. The final configuration incorporates this correction.

## Procedure

Execute the following commands in the **WSL terminal**, from this experiment directory. Docker must be running. The lab machine uses a portable Linux Terraform executable located outside the project.

```bash
cd /mnt/c/Users/PowerX/Desktop/Vaishnavi-CC-Lab/Terraform-Multiple-Docker-Containers
TF="$HOME/.local/share/vaishnavi-cc-lab-tools/terraform"
mkdir -p results screenshots
"$TF" version
sudo docker version
```

If reproducing on a different Linux machine where Terraform is already installed, set `TF="$(command -v terraform)"` instead. The portable executable used in this lab was downloaded from HashiCorp's release server and checked against the published SHA256SUMS before execution.

### 1. Initialize, format and validate

```bash
sudo -H "$TF" init -no-color
sudo -H "$TF" fmt
sudo -H "$TF" validate -no-color
sudo -H "$TF" plan -no-color
```

Inspect the plan. In a fresh directory without an existing state, Terraform should propose four resources: two images and two containers. Do not overwrite the original state when repeating the lab.

### 2. Provision the resources

```bash
sudo -H "$TF" apply -no-color
```

Review the proposed changes, then enter `yes` when prompted.

### 3. Verify the containers and services

```bash
sudo docker ps --filter name=terraform-nginx --filter name=terraform-python
sudo -H "$TF" state list
curl -fsS http://127.0.0.1:18080/
curl -fsS http://127.0.0.1:8081/
```

Open the following addresses in the Windows browser on the lab machine:

- `http://localhost:18080/` — NGINX welcome page.
- `http://localhost:8081/` — Python HTTP directory listing. An empty directory listing is expected for an empty /tmp directory.

### 4. Verify declarative behavior

```bash
sudo -H "$TF" plan -no-color
```

With both resources running and no additional edits, no changes should be proposed. In the original run, repeating `terraform apply` produced zero additions, changes and destructions.

The original run also changed the NGINX external port from 8080 to 18080. After applying that configuration change, the NGINX container ID changed and the Python container ID remained the same. The source in this folder already uses port 18080; no edit is required on a fresh reproduction.

## Experimental results

| Verification | Actual observation |
|---|---|
| Initial plan | 4 to add, 0 to change, 0 to destroy |
| First apply | 4 added, 0 changed, 0 destroyed |
| Repeat apply | 0 added, 0 changed, 0 destroyed |
| NGINX after port adjustment | Running; container ID prefix 00644adf9cb5 |
| Python after port adjustment | Running; container ID prefix d4d22c35faa7 |
| Terraform state | Four managed resources listed |
| NGINX HTTP response | Welcome to nginx! |
| Python HTTP response | Directory listing for / |

The port adjustment replaced NGINX's initial container (0af63a7289dc) with the final one (00644adf9cb5), without replacing the Python container.

The following records summarize actual terminal output and supplied screenshots:

- [Container verification](results/container-verification.csv)
- [Resource lifecycle](results/lifecycle-results.csv)
- [Final Terraform state list](results/terraform-state-list.txt) (text evidence, not the state database)
- [Port adjustment](results/port-change.csv)

The summaries do not invent missing plan or apply counts for the port adjustment. Raw logs generated directly on the lab machine remain in its existing results directory; extracting this archive merges the documentation and screenshot evidence into that folder.

## Screenshots

| Evidence | Screenshot |
|---|---|
| Terraform executable checksum/version and Python image pull | [Terraform and image verification](screenshots/terraform-and-image-verification.png) |
| Four-resource initial plan | [Initial plan](screenshots/four-resource-plan.png) |
| Successful apply and repeated no-change apply | [Apply and no change](screenshots/apply-and-no-change.png) |
| Running containers, ports and Terraform state list | [Final container status](screenshots/final-container-status.png) |
| NGINX service in the browser | [NGINX browser verification](screenshots/nginx-browser-18080.png) |
| Python HTTP service in the browser | [Python browser verification](screenshots/python-browser-8081.png) |

All six screenshots are cropped from real lab captures. The unrelated Oracle browser page is excluded.

## State and optional cleanup

The containers were running at the end of the recorded experiment. Destruction was not performed or verified. The archive intentionally excludes the Terraform binary, provider downloads, and private runtime state. Preserve the original state and the genuine dependency lock file on the lab machine. Do not delete state while the resources remain active.

If the services are no longer required, and only after verifying that the state belongs to this experiment, review and execute:

```bash
sudo -H "$TF" state list
sudo -H "$TF" plan -destroy -no-color
sudo -H "$TF" destroy -no-color
sudo docker ps --filter name=terraform-nginx --filter name=terraform-python
sudo -H "$TF" state list
```

Confirm destruction only after checking the plan. This should remove the experiment's containers, while the images are retained locally. The preexisting Kubernetes cluster and other applications are not part of the configuration.

## Conclusion

Terraform successfully provisioned and tracked two independently accessible Docker containers. A second application of the same configuration was idempotent. A port configuration change replaced only the affected NGINX container while preserving the Python service. This demonstrates declarative resource provisioning, dependency management, state tracking and selective replacement in a local Docker environment.
