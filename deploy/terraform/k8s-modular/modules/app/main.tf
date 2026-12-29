resource "kubernetes_namespace" "this" {
  metadata { name = var.namespace }
}

resource "kubernetes_config_map" "this" {
  metadata {
    name      = "${var.app_name}-config"
    namespace = kubernetes_namespace.this.metadata[0].name
  }
  data = { APP_VERSION = var.app_version, APP_ENV = var.namespace }
}

resource "kubernetes_deployment" "this" {
  metadata {
    name      = var.app_name
    namespace = kubernetes_namespace.this.metadata[0].name
    labels    = { app = var.app_name, managed_by = "terraform-module" }
  }
  spec {
    replicas = var.replicas
    selector { match_labels = { app = var.app_name } }
    template {
      metadata { labels = { app = var.app_name } }
      spec {
        container {
          name              = var.app_name
          image             = var.image
          image_pull_policy = "IfNotPresent"
          port { container_port = 8080 }
          env_from {
            config_map_ref { name = kubernetes_config_map.this.metadata[0].name }
          }
          env {
                name  = "SPRING_DATASOURCE_URL"
                value = "jdbc:mysql://mysql:3306/reservation?allowPublicKeyRetrieval=true&useSSL=false"
              }
          env {
                name  = "SPRING_DATASOURCE_USERNAME"
                value = "val.sql.username"
              }
          env {
                name  = "SPRING_DATASOURCE_PASSWORD"
                value = val.sql.password
          }
          readiness_probe {
            http_get {
              path = "/actuator/health"
              port = 8080
            }
            initial_delay_seconds = 10
            period_seconds        = 5
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "this" {
  metadata {
    name      = "${var.app_name}-svc"
    namespace = kubernetes_namespace.this.metadata[0].name
  }
  spec {
    type     = "ClusterIP"
    selector = { app = var.app_name }
    port {
      port        = 80
      target_port = 8080
    }
  }
}

resource "kubernetes_ingress_v1" "this" {
  metadata {
    name      = "${var.app_name}-ingress"
    namespace = kubernetes_namespace.this.metadata[0].name
  }
  spec {
    ingress_class_name = "nginx"
    rule {
      host = var.ingress_host
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service.this.metadata[0].name
              port { number = 80 }
            }
          }
        }
      }
    }
  }
}
resource "kubernetes_deployment" "mysql" {
  metadata {
    name      = "mysql"
    namespace = var.namespace
  }
  spec {
    selector {
      match_labels = { app = "mysql" }
    }
    template {
      metadata {
        labels = { app = "mysql" }
      }
      spec {
        container {
          name  = "mysql"
          image = "mysql:8.4"
          env {
            name  = "MYSQL_ROOT_PASSWORD"
            value = 1234
          }
          env {
            name  = "MYSQL_DATABASE"
            value = "reservation"
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "mysql" {
  metadata {
    name      = "mysql"
    namespace = var.namespace
  }
  spec {
    selector = { app = "mysql" }
    port {
      port = 3306
    }
  }
}