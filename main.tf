data "kustomization_overlay" "init" {
  resources = [
    var.config.argocd_base_url
  ]
}

resource "kubectl_manifest" "init_p0" {
  for_each      = data.kustomization_overlay.init.ids_prio[0]
  yaml_body     = data.kustomization_overlay.init.manifests[each.key]
  ignore_fields = ["metadata", "data", "spec"]
  depends_on    = [var.module_depends_on]
}

resource "kubectl_manifest" "init_p1" {
  for_each      = data.kustomization_overlay.init.ids_prio[1]
  yaml_body     = data.kustomization_overlay.init.manifests[each.key]
  ignore_fields = ["metadata", "data", "spec"]
  depends_on    = [kubectl_manifest.init_p0]
}

resource "kubectl_manifest" "init_p2" {
  for_each      = data.kustomization_overlay.init.ids_prio[2]
  yaml_body     = data.kustomization_overlay.init.manifests[each.key]
  ignore_fields = ["metadata", "data", "spec"]
  depends_on    = [kubectl_manifest.init_p1]
}

resource "kubectl_manifest" "configmap" {
  for_each   = local.configmaps
  yaml_body  = each.value
  depends_on = [kubectl_manifest.init_p0]
}

resource "kubectl_manifest" "secrets" {
  for_each   = local.secrets
  yaml_body  = each.value
  depends_on = [kubectl_manifest.init_p0]
}

resource "kubectl_manifest" "project" {
  yaml_body  = local.project_manifest
  depends_on = [kubectl_manifest.init_p2]
}

resource "kubectl_manifest" "application" {
  yaml_body  = local.application_manifest
  depends_on = [kubectl_manifest.project]
}
