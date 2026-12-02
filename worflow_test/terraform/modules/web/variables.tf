# מפגש 8 — הקלט של המודול
#
# למודול אין ערכי ברירת מחדל בכוונה: מי שקורא לו חייב להחליט
# איך תיקרא הסביבה ועל איזה פורט היא תשב.

variable "container_name" {
  description = "שם ה-container שהמודול יקים"
  type        = string
}

variable "external_port" {
  description = "הפורט המקומי שדרכו ניגשים ל-container"
  type        = number
}
