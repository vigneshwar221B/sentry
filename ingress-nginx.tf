locals {
  ingress_nginx_chart_version     = "4.5.2"
  ingress_nginx_container_version = "1.6.4"
  ingress_nginx_container_name    = "controller"
}

resource "kubernetes_namespace" "ingress_nginx" {
  metadata {
    name = "ingress-nginx"
  }
}

resource "helm_release" "ingress_nginx" {
  name = "ingress-nginx"

  repository        = "https://kubernetes.github.io/ingress-nginx"
  chart             = "ingress-nginx"
  version           = local.ingress_nginx_chart_version
  namespace         = kubernetes_namespace.ingress_nginx.metadata[0].name
  timeout           = 600
  wait              = true
  dependency_update = true

  set {
    name  = "controller.image.tag"
    value = "v${local.ingress_nginx_container_version}"
    type  = "string"
  }
  set {
    name  = "controller.containerName"
    value = local.ingress_nginx_container_name
    type  = "string"
  }
  set {
    name  = "controller.service.type"
    value = "LoadBalancer"
    type  = "string"
  }
  set {
    name  = "controller.service.externalTrafficPolicy"
    value = "Local"
    type  = "string"
  }
  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-cross-zone-load-balancing-enabled"
    value = "true"
    type  = "string"
  }
  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-name"
    value = "${local.name}-eks-lb"
    type  = "string"
  }
  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-type"
    value = "nlb"
    type  = "string"
  }
  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-scheme"
    value = "internet-facing"
    type  = "string"
  }
  set {
    name  = "controller.config.proxy-body-size"
    value = "20m"
    type  = "string"
  }

  depends_on = [
    module.eks_lb_controller
  ]
}

data "kubernetes_service" "ingress_nginx_controller" {
  metadata {
    name      = "${helm_release.ingress_nginx.name}-${local.ingress_nginx_container_name}"
    namespace = kubernetes_namespace.ingress_nginx.metadata[0].name
  }
  depends_on = [
    helm_release.ingress_nginx
  ]
}

data "aws_lb" "ingress_nginx_controller" {
  name = "${local.name}-eks-lb"

  depends_on = [
    helm_release.ingress_nginx,
    data.kubernetes_service.ingress_nginx_controller
  ]
}
