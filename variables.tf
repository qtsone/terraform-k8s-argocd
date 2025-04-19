variable "config" {
  description = "(Required) Module configuration"
  type = object({
    # (Required) ArgoCD kustomize base URL
    argocd_base_url = string
    # (Required) Organisation name
    organisation = object({
      # (Required) Organisation name
      name = string
      # (Required) Git repository URL
      repo_url = string
      # (Required) Git repository path
      repo_path = optional(string, "./")
      # (Required) Git repository branch
      branch = string
      # (Required) Git repository environment
      environment = string
    })

    #? (Required) ConfigMaps
    configmaps = list(object({
      name        = string
      namespace   = string
      labels      = optional(map(string), {})
      annotations = optional(map(string), {})
      data        = optional(map(string), {})
    }))

    #? (Required) Secrets
    secrets = list(object({
      name        = string
      namespace   = string
      labels      = optional(map(string), {})
      annotations = optional(map(string), {})
      data        = optional(map(string), {})
      stringData  = optional(map(string), {})
    }))
  })
}

variable "module_depends_on" {
  description = "Enable dependencies"
  type        = any
  default     = []
}
