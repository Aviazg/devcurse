# מפגש 8 — פלטים
#
# פלטים הם מה ש-Terraform מדפיס בסוף apply. השימוש בהם הוא לא קוסמטי:
# ככה אתם מקבלים ערכים שנוצרו בזמן ההקמה, בלי לחפש אותם ב-docker ps.

output "container_id" {
  description = "המזהה של ה-container שהוקם"
  value       = docker_container.web.id
}

output "url" {
  description = "הכתובת שבה האפליקציה זמינה בדפדפן"
  value       = "http://localhost:${var.external_port}"
}
