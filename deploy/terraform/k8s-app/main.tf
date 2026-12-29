resource "kubernetes_namespace" "tf_lab" {
  metadata { name = "tf-lab" }
}

resource "kubernetes_config_map" "app_config" {
  metadata {
    name      = "my-app-config"
    namespace = kubernetes_namespace.tf_lab.metadata[0].name
  }
  data = {
    APP_VERSION = "v1"
    APP_ENV     = "terraform-local"
    SPRING_DATASOURCE_URL      = "jdbc:mysql://mysql:3306/reservation?allowPublicKeyRetrieval=true&useSSL=false"
    SPRING_DATASOURCE_USERNAME = "db_username"
  }
}

resource "kubernetes_deployment" "my_app" {
  metadata {
    name      = "my-app"
    namespace = kubernetes_namespace.tf_lab.metadata[0].name
    labels    = { app = "my-app", managed_by = "terraform" }
  }
  spec {
    replicas = 2
    selector { match_labels = { app = "my-app" } }
    template {
      metadata { labels = { app = "my-app" } }
      spec {
        container {
          name              = "my-app"
          image             = "my-app:v1"
          image_pull_policy = "IfNotPresent"
          port { container_port = 8080 }
          env_from {
            config_map_ref { name = kubernetes_config_map.app_config.metadata[0].name }
          }
          env {
            name  = "SPRING_DATASOURCE_PASSWORD"
            value = db sql_password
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

resource "kubernetes_service" "my_app_svc" {
  metadata {
    name      = "my-app-svc"
    namespace = kubernetes_namespace.tf_lab.metadata[0].name
  }
  spec {
    type     = "ClusterIP"
    selector = { app = "my-app" }
    port {
      name        = "http"
      port        = 80
      target_port = 8080
    }
  }
}

resource "kubernetes_ingress_v1" "my_app_ingress" {
  metadata {
    name      = "my-app-ingress"
    namespace = kubernetes_namespace.tf_lab.metadata[0].name
  }
  spec {
    ingress_class_name = "nginx"
    rule {
      host = "tf.localhost"
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service.my_app_svc.metadata[0].name
              port { number = 80 }
            }
          }
        }
      }
    }
  }
}
variable "db_password" {
  type      = string
  sensitive = true
}

resource "kubernetes_deployment" "mysql" {
  metadata {
    name      = "mysql"
    namespace = "tf-lab"
  }
  spec {
    replicas = 1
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
            value = var.db_password
          }
          env {
            name  = "MYSQL_DATABASE"
            value = "reservation"
          }
          port {
            container_port = 3306
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "mysql" {
  metadata {
    name      = "mysql"
    namespace = "tf-lab"
  }
  spec {
    selector = { app = "mysql" }
    port {
      port        = 3306
      target_port = 3306
    }
  }
}