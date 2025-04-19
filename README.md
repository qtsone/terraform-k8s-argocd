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
[![semantic-release-badge]][semantic-release]

## Usage

Basic usage of this module:

---
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.3 |
| <a name="requirement_kubectl"></a> [kubectl](#requirement\_kubectl) | ~> 1.19 |
| <a name="requirement_kustomization"></a> [kustomization](#requirement\_kustomization) | ~> 0.9 |
## Resources

| Name | Type |
|------|------|
| [kubectl_manifest.application](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kubectl_manifest.configmap](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kubectl_manifest.init_p0](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kubectl_manifest.init_p1](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kubectl_manifest.init_p2](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kubectl_manifest.project](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kubectl_manifest.secrets](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kustomization_overlay.init](https://registry.terraform.io/providers/kbst/kustomization/latest/docs/data-sources/overlay) | data source |
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_config"></a> [config](#input\_config) | (Required) Module configuration | <pre>object({<br/>    # (Required) ArgoCD kustomize base URL<br/>    argocd_base_url = string<br/>    # (Required) Organisation name<br/>    organisation = object({<br/>      # (Required) Organisation name<br/>      name = string<br/>      # (Required) Git repository URL<br/>      repo_url = string<br/>      # (Required) Git repository path<br/>      repo_path = optional(string, "./")<br/>      # (Required) Git repository branch<br/>      branch = string<br/>      # (Required) Git repository environment<br/>      environment = string<br/>    })<br/><br/>    #? (Required) ConfigMaps<br/>    configmaps = list(object({<br/>      name        = string<br/>      namespace   = string<br/>      labels      = optional(map(string), {})<br/>      annotations = optional(map(string), {})<br/>      data        = optional(map(string), {})<br/>    }))<br/><br/>    #? (Required) Secrets<br/>    secrets = list(object({<br/>      name        = string<br/>      namespace   = string<br/>      labels      = optional(map(string), {})<br/>      annotations = optional(map(string), {})<br/>      data        = optional(map(string), {})<br/>      stringData  = optional(map(string), {})<br/>    }))<br/>  })</pre> | n/a | yes |
| <a name="input_module_depends_on"></a> [module\_depends\_on](#input\_module\_depends\_on) | Enable dependencies | `any` | `[]` | no |
## Outputs

| Name | Description |
|------|-------------|
| <a name="output_configmaps"></a> [configmaps](#output\_configmaps) | n/a |
| <a name="output_secrets"></a> [secrets](#output\_secrets) | n/a |
---
[semantic-release-badge]: https://img.shields.io/badge/%20%20%F0%9F%93%A6%F0%9F%9A%80-semantic--release-e10079.svg
[conventional-commits]: https://www.conventionalcommits.org/
[semantic-release]: https://semantic-release.gitbook.io
[semantic-release-badge]: https://img.shields.io/badge/%20%20%F0%9F%93%A6%F0%9F%9A%80-semantic--release-e10079.svg
[vscode-conventional-commits]: https://marketplace.visualstudio.com/items?itemName=vivaxy.vscode-conventional-commits
<!-- END_TF_DOCS -->

## License

See [LICENSE](LICENSE) for full details.

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request
