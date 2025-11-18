resource "helm_release" "cert_manager" {
  name       = "cert-manager"
  namespace  = "cert-manager"
  create_namespace = true

  chart      = "cert-manager"
  repository = "oci://quay.io/jetstack/charts"
  version    = "v1.19.1"

  set {
    name  = "crds.enabled"
    value = true
  }
}
