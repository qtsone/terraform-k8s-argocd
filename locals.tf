locals {
  configmaps = {
    for idx, configmap in var.config.configmaps : "${configmap.name}" => templatefile("${path.module}/templates/k8s.configmap.tftpl",
      {
        configmap = configmap
      }
    )
  }

  secrets = {
    for idx, secret in var.config.secrets : "${secret.name}" => templatefile("${path.module}/templates/k8s.secret.tftpl",
      {
        secret = secret
      }
    )
  }

  project_manifest = templatefile("${path.module}/templates/project.tftpl",
    {}
  )

  application_manifest = templatefile("${path.module}/templates/application.tftpl",
    {
      organisation = var.config.organisation
    }
  )
}
