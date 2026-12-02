# מפגש 8 — הפלט של המודול
#
# מה שהמודול מחזיר למי שקרא לו.

output "container_id" {
  description = "המזהה של ה-container שהמודול הקים"
  value       = docker_container.web.id
}
