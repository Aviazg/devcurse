# מפגש 8 — Terraform, התצורה הראשית
#
# מה שקורה כאן: במקום להריץ docker run בעצמנו, אנחנו מתארים בקובץ
# איזה container אנחנו רוצים, ו-Terraform דואג שהמצב בפועל יתאים לתיאור.
#
# להרצה:
#   terraform init
#   terraform plan
#   terraform apply
#   terraform destroy     # חובה בסוף! ראו README

terraform {
  required_providers {
    # ה-provider של Docker אינו של HashiCorp אלא של kreuzwerker,
    # ולכן צריך לציין את ה-source במפורש.
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

# בלי הגדרות: ה-provider מתחבר ל-Docker המקומי שרץ על המחשב שלכם.
provider "docker" {}

# המשאב הראשון — ה-image. Terraform ימשוך אותה אם היא לא קיימת מקומית.
resource "docker_image" "nginx" {
  name = "nginx:1.27-alpine"
}

# והמשאב השני — ה-container עצמו, שמשתמש ב-image שלמעלה.
resource "docker_container" "web" {
  name  = var.container_name
  image = docker_image.nginx.image_id

  ports {
    internal = 80                # הפורט שבתוך ה-container
    external = var.external_port # הפורט על המחשב שלכם
  }
}
