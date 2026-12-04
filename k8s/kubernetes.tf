data "aws_db_instance" "ou" {
  tags = {
    environment = "prod"
    role = "database"
  }
}

data "aws_efs_file_system" "app_fs" {
  creation_token = "eks-shared-storage"
}

resource "kubernetes_secret" "app" {
  metadata {
    name      = "hpp-secrets"
    namespace = "prod"
  }

  data = {
    DATABASE_URL = "postgresql://admin1:admin123@${data.aws_db_instance.ou.endpoint}/hhpdb?schema=public&sslmode=require"
    SEED_ADMIN_EMAIL = "adminuser@gmail.com"
    SEED_ADMIN_PASSWORD = "amarri2004"
    EXPO_PUBLIC_API_URL = "http://backend:3000/api"
    JWT_ACCESS_SECRET  = "IJotO0rzhj5m64Ybyb/g4/O9sbhyuphiNjGeGDDqZp8="
    JWT_REFRESH_SECRET = "CxXYGfnc21S5wkWjjKlXrnJH1PrA0ecRCP5jedJqFr0="

  }

  type = "Opaque"
}

output "db_endpoint" {
  value = data.aws_db_instance.ou.endpoint
  
}
resource "kubernetes_namespace" "prod"  {
  metadata {
    name = "prod"
  }
}

resource "kubernetes_persistent_volume_claim" "app" {
  metadata {
    name      = "hpp-pvc"
    namespace = kubernetes_namespace.prod.metadata[0].name
  }

  spec {
    access_modes = ["ReadWriteOnce"]

    resources {
      requests = {
        storage = "1Gi"
      }
    }
  }
}

resource "kubernetes_persistent_volume" "app" {
  metadata {
    name = "hpp-pv"
  }

  spec {
    capacity = {
      storage = "2Gi"
    }

    access_modes = ["ReadWriteOnce"]

    persistent_volume_reclaim_policy = "Retain"

    persistent_volume_source {
      csi {
        driver = "efs.csi.aws.com"
        volume_handle = data.aws_efs_file_system.app_fs.id
      }
    }
  }
}