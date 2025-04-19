# Terraform Kubernetes ArgoCD Module

This Terraform module deploys and configures ArgoCD applications, projects, ConfigMaps, and Secrets in a Kubernetes cluster using the GitOps approach.

## Overview

This module helps automate the deployment of the following resources:
- ArgoCD applications
- ArgoCD projects
- Kubernetes ConfigMaps
- Kubernetes Secrets

The module uses Kustomize overlays and kubectl to deploy these resources to your Kubernetes cluster.

## Requirements

- Terraform >= 0.13.x
- Kubernetes cluster with ArgoCD installed
- kubectl provider
- kustomization provider

## Usage

```hcl
variable "cluster" {
  default = "k0s-dev-1"
}

variable "environment" {
  default = "development"
}

variable "dns_root" {
  default = "example.com"
}

variable "github" {
  type = object({
    organisation    = string
    server_url      = optional(string, "https://github.com")
    application_id  = number
    installation_id = number
    private_key_path = string
  })
}

module "argocd" {
  source = "github.com/qtsone/terraform-k8s-argocd"

  config = {
    argocd_base_url = "https://github.com/<my-org>/argo//services/argocd/base?ref=v1.0.0"
    organisation = {
      name        = "<my-org>"
      repo_url    = "https://github.com/<my-org>/organisation.git"
      repo_path   = "./"
      branch      = "main"
      environment = "development"
    }

    configmaps = [
      {
        name      = "cluster-config"
        namespace = "argocd"
        data = {
          rootDNSZoneName      = var.dns_root
          clusterDNSZoneName   = "${var.cluster}.${var.dns_root}"
          github_organisation  = var.github.organisation
          address-pool         = "192.168.0.10-192.168.0.20"
          cluster-issuer       = "letsencrypt-prod"
          cluster_name         = var.cluster_name
          letsencrypt_email    = "<e-mail>"
        }
      }
    ]

    secrets = [
      {
        name      = "github-org-credentials"
        namespace = "argocd"
        labels = {
          "argocd.argoproj.io/secret-type" = "repo-creds"
          "argocd.argoproj.io/secret-type" = "repository"
          "app.kubernetes.io/name" = "github-org-credentials"
        }
        stringData = {
          type                    = "github"
          url                     = "${var.github.server_url}/${var.github.organisation}"
          organisation            = var.github.organisation
          githubAppID             = var.github.application_id
          githubAppInstallationID = var.github.installation_id
          githubAppPrivateKey     = file(var.github.private_key_path)
        }
      }
    ]
  }
}
```
<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Required |
|------|-------------|------|----------|
| config | Module configuration | object | yes |
| config.argocd_base_url | ArgoCD kustomize base URL | string | yes |
| config.organisation | Organisation details | object | yes |
| config.organisation.name | Organisation name | string | yes |
| config.organisation.repo_url | Git repository URL | string | yes |
| config.organisation.repo_path | Git repository path | string | no (default: "./") |
| config.organisation.branch | Git repository branch | string | yes |
| config.organisation.environment | Git repository environment | string | yes |
| config.configmaps | List of ConfigMaps to create | list(object) | yes |
| config.secrets | List of Secrets to create | list(object) | yes |
| module_depends_on | Enable dependencies | any | no |

### ConfigMap Object

```hcl
{
  name        = string
  namespace   = string
  labels      = map(string)  # Optional
  annotations = map(string)  # Optional
  data        = map(string)  # Optional
}
```

### Secret Object

```hcl
{
  name        = string
  namespace   = string
  labels      = map(string)  # Optional
  annotations = map(string)  # Optional
  data        = map(string)  # Optional
  stringData  = map(string)  # Optional
}
```

## Outputs

| Name | Description |
|------|-------------|
| configmaps | Map of ConfigMaps created by the module |
| secrets | Map of Secrets created by the module |
<!-- END_TF_DOCS -->

## License

See [LICENSE](LICENSE) for full details.

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request 
