variable "namespace" {
  type = string
}

variable "app_name" {
  type    = string
  default = "my-app"
}

variable "image" {
  type    = string
  default = "my-app:v1"
}

variable "replicas" {
  type    = number
  default = 2
}

variable "app_version" {
  type    = string
  default = "v1"
}

variable "ingress_host" {
  type = string
}