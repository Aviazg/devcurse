# מפגש 8 — מודול web
#
# אותם שני משאבים שיש ב-main.tf הראשי, אבל עטופים כמודול.
# מודול הוא פשוט תיקייה עם קוד Terraform שאפשר לקרוא לה כמה פעמים
# עם ערכים שונים — במקום להעתיק את אותו קוד לכל סביבה.
#
# איך קוראים לו — ראו את ה-README בתיקיית terraform.

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

resource "docker_image" "nginx" {
  name = "nginx:1.27-alpine"
}

resource "docker_container" "web" {
  name  = var.container_name
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = var.external_port
  }
}
