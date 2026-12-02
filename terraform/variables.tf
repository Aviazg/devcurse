# מפגש 8 — משתנים
#
# כל מה שיכול להשתנות בין סביבה לסביבה יוצא מ-main.tf לכאן.
# ככה אותו קוד בדיוק מקים staging ומקים prod, ורק הערכים מתחלפים.

variable "container_name" {
  description = "שם ה-container שיוקם"
  type        = string
  default     = "tf-web"
}

variable "external_port" {
  description = "הפורט על המחשב המקומי שדרכו ניגשים ל-container"
  type        = number
  default     = 8080
}
