# Terraform Infrastructure as Code

**Cloud Computing Laboratory · Individual experiment · Vaishnavi K**

## Aim

Demonstrate the Infrastructure as Code (IaC) lifecycle by creating, modifying, verifying and destroying a local text file using Terraform. No cloud account, virtual machine or cloud infrastructure is required.

## Architecture

```mermaid
flowchart LR
    A[main.tf: desired configuration] --> B[Terraform CLI]
    B --> C[HashiCorp local provider]
    C --> D[Managed student.txt]
    B <--> E[Terraform state]
```

Terraform reads the declared configuration, compares it with its tracked state and the real resource, and generates an execution plan. After confirmation, the local provider performs the specified operations. Terraform records the resulting state to support later comparisons and resource cleanup.

## Environment

| Component | Actual setup |
|---|---|
| Operating system | Windows |
| Terminal | Windows PowerShell 5.1 |
| Terraform | v1.17.3, installed with Windows Package Manager |
| Provider | `hashicorp/local`, constraint `~> 2.9` |
| Resource | `local_file.student_file` |
| Managed file | `student.txt` in the experiment directory |

The provider's exact selected version and checksum lock file were generated on the college PC. They were not supplied separately for this archive, so no lock file has been fabricated. Retain the genuine `.terraform.lock.hcl` created by `terraform init` when present.

## Repository structure

```text
Terraform-Infrastructure-as-Code/
├── README.md
├── .gitignore
├── main.tf
├── main.initial.tf.example
├── results/
│   ├── created-file-content.txt
│   ├── modified-file-content.txt
│   ├── destruction-verification.txt
│   └── lifecycle-results.csv
└── screenshots/
    ├── initialization-validation-plan.png
    ├── resource-creation-and-verification.png
    ├── configuration-modification-and-replacement.png
    ├── no-change-plan.png
    └── resource-destruction-and-verification.png
```

`main.tf` preserves the final modified configuration from the practical. The initial configuration is retained with a non-active `.example` extension to prevent duplicate Terraform resource definitions. The results files reproduce the observed file content, destruction check and lifecycle counts from the supplied screenshots. Original plan and initialization transcripts already saved on the college PC can be retained in `results/`. The provider cache, Terraform executable, state files and generated managed file are deliberately excluded.

## Implementation

### Initial configuration and initialization

Run the commands in the experiment folder in PowerShell. Terraform must already be installed. Save a temporary copy of the modified configuration, then restore the initial configuration for a repeat of the full demonstration:

```powershell
Copy-Item main.tf main.modified.tf.example
Copy-Item main.initial.tf.example main.tf -Force

terraform version
terraform init -no-color | Tee-Object results\initialization.txt
terraform validate -no-color
terraform plan -no-color | Tee-Object results\initial-plan.txt
```

The provider is downloaded during initialization. The initial resource definition declares the managed filename relative to the module directory and its desired content. The configuration validated successfully, and Terraform planned one resource for creation.

![Initialization, validation and plan](screenshots/initialization-validation-plan.png)

### Create the resource

```powershell
terraform apply -no-color
```

Review the creation plan; enter `yes` when prompted. After Terraform finishes:

```powershell
Get-Content .\student.txt | Tee-Object results\created-file-content.txt
terraform state list
```

**Actual output:** Terraform added one resource, with zero changes or destructions. The file contained the following three lines, and `local_file.student_file` was listed in Terraform state.

```text
Welcome to Infrastructure as Code!
Created using Terraform.
This file is managed by Terraform.
```

![Resource creation and verified text](screenshots/resource-creation-and-verification.png)

### Modify the resource

```powershell
Copy-Item main.modified.tf.example main.tf -Force
terraform plan -no-color | Tee-Object results\modified-plan.txt
terraform apply -no-color
```

Review the replacement plan and enter `yes`. When Terraform finishes:

```powershell
Get-Content .\student.txt | Tee-Object results\modified-file-content.txt
```

**Actual output:** Terraform reported that the content change forced resource replacement. It removed the original managed file and recreated it with the new content rather than updating it in place.

```text
Welcome to Terraform!
Infrastructure as Code is powerful.
Modified using Terraform.
Experiment completed successfully.
```

![Configuration change, resource replacement and updated content](screenshots/configuration-modification-and-replacement.png)

### Verify unchanged state

```powershell
terraform plan -no-color | Tee-Object results\no-change-plan.txt
terraform state list
```

**Actual output:** Terraform reported no changes. The configuration matched the existing managed resource, demonstrating that another unchanged plan would require no resource action.

![No-change plan](screenshots/no-change-plan.png)

### Destroy the resource

Check that the state list contains only `local_file.student_file`. Only then run:

```powershell
terraform destroy -no-color
```

Review that exactly one experiment resource will be destroyed. Enter `yes` at the confirmation prompt and wait for completion. Do not enter PowerShell commands while Terraform is waiting for this answer.

```powershell
Test-Path .\student.txt | Tee-Object results\destruction-verification.txt
terraform state list
```

**Actual output:** Terraform reported one resource destroyed. `Test-Path` returned `False`, and the state list was empty.

![Successful destruction and final verification](screenshots/resource-destruction-and-verification.png)

## Results

| Stage | Added | Changed | Destroyed | Observation |
|---|---:|---:|---:|---|
| Initialization and validation | — | — | — | Successful |
| Initial plan | 1 | 0 | 0 | Creation preview |
| Initial apply | 1 | 0 | 0 | File created |
| Modified plan | 1 | 0 | 1 | Replacement preview |
| Modified apply | 1 | 0 | 1 | File replaced with updated content |
| Subsequent plan | 0 | 0 | 0 | No changes |
| Destroy | 0 | 0 | 1 | Managed file removed |
| Final state | — | — | — | `Test-Path = False`; no managed resources listed |

See [lifecycle result data](results/lifecycle-results.csv), [initial file content](results/created-file-content.txt), [modified file content](results/modified-file-content.txt) and [destruction check](results/destruction-verification.txt).

## Key learnings

- IaC expresses the desired resource state in versionable configuration.
- Terraform providers translate configuration into operations for a platform or service.
- `terraform init` initializes provider dependencies and working-directory metadata.
- `terraform plan` previews changes before they occur.
- `terraform apply` executes the confirmed plan and tracks managed resources.
- A local-file content change caused replacement in this experiment.
- A no-change plan demonstrated convergence to the desired configuration.
- `terraform destroy` removes the selected managed resources after explicit confirmation.

## Limitations and cleanup

This demonstration provisioned one local file, not a VM, cloud server, network or container. It establishes the general Terraform lifecycle without making claims about cloud performance or cost. The first destroy confirmation was cancelled when a shell command was pasted into the confirmation prompt; the retried destroy succeeded. The five submitted screenshots are cropped actual evidence, not recreated outputs.

After verifying the managed resource has been destroyed, the local `.terraform/` cache can be regenerated with `terraform init`; it is not part of the repository. Preserve the genuine provider lock file. Do not remove state files for any other experiment or active managed resource.

## Conclusion

The Terraform IaC lifecycle was demonstrated successfully: initialized and validated the configuration, planned and created a resource, replaced it after a configuration change, verified that no further changes were necessary, and destroyed the managed resource. The final file absence and empty state list confirm successful cleanup.

## References

- Course lab manual: *Terraform Infrastructure as Code Experiment — Windows PowerShell*.
- [Terraform installation](https://developer.hashicorp.com/terraform/install)
- [Terraform CLI commands](https://developer.hashicorp.com/terraform/cli/commands)
- [Local file resource](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file)
