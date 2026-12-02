# תיקיית terraform — מפגש 8

עד כאן הרצתם `docker run` בעצמכם. מכאן אתם רק **מתארים** מה אתם רוצים,
ו-Terraform דואג שהמצב בפועל יתאים לתיאור. ההבדל הזה הוא כל הרעיון של
Infrastructure as Code.

התיקייה מקימה container אחד של nginx על המחשב שלכם. לא יותר מזה בכוונה —
המטרה היא ללמוד את מחזור החיים של Terraform, לא את nginx.

## ⚠️ הדבר החשוב ביותר בדף הזה

**בסוף המעבדה, לפני שאתם עוברים למפגש 9, הריצו:**

```bash
terraform destroy
```

ה-container שנוצר כאן, `tf-web`, יושב על פורט **8080** — אותו פורט שהאפליקציה
צריכה במעבדת הניטור של מפגש 9. אם תשאירו אותו רץ, מפגש 9 ייפול לכם עם שגיאת
"port is already allocated" ותבזבזו עשרים דקות על לחפש למה.

`destroy` הוא לא ניקיון שאחר כך. הוא חלק מהמעבדה.

## מה יש כאן

| קובץ | מה זה |
|---|---|
| `main.tf` | ה-provider ושני המשאבים — image ו-container |
| `variables.tf` | הקלט: `container_name` ו-`external_port` |
| `outputs.tf` | הפלט: `container_id` ו-`url` |
| `staging.tfvars` | ערכים לסביבת staging |
| `prod.tfvars` | ערכים לסביבת production |
| `modules/web/` | אותם משאבים, כמודול לשימוש חוזר |

## מחזור החיים — ארבע פקודות

```bash
terraform init
```

מוריד את ה-provider של Docker. רצה פעם אחת בתיקייה, ושוב רק אם שיניתם providers.

```bash
terraform plan
```

מראה מה **הולך** לקרות, בלי לעשות כלום. אמור להציג `2 to add`.
תרגלו לקרוא את הפלט הזה — זו הפקודה שמצילה אותך מטעויות בפרודקשן.

```bash
terraform apply
```

מבצע. מבקש אישור, ומדפיס בסוף את ה-outputs. פתחו את הכתובת שהוא מדפיס.

```bash
terraform destroy
```

מפרק הכל. קראו את הסעיף עם האזהרה למעלה.

## בדיקה שזה באמת עלה

```bash
docker ps
```

אמורה להופיע שורה עם `tf-web` ועם `0.0.0.0:8080->80/tcp`. שימו לב שזה אותו
`docker ps` שהכרתם במפגש 3 — Terraform לא המציא Docker חדש, הוא רק מפעיל אותו
במקומכם.

## סביבות — אותו קוד, ערכים שונים

```bash
terraform apply -var-file=staging.tfvars
```

```bash
terraform apply -var-file=prod.tfvars
```

`staging` יעלה כ-`web-staging` על פורט 8081, ו-`prod` כ-`web-prod` על פורט 80.
הקוד לא השתנה בכלל. זו הסיבה שמוציאים ערכים למשתנים.

> להריץ את שניהם אחד אחרי השני על אותו state לא יקים שתי סביבות במקביל —
> Terraform פשוט ישנה את ה-container הקיים. לשתי סביבות במקביל צריך מודול,
> וזה בדיוק הסעיף הבא.

## שימוש במודול

המודול שב-`modules/web` מאפשר להקים שתי סביבות בבת אחת מאותו קוד.
כך זה נראה:

```hcl
module "web_staging" {
  source         = "./modules/web"
  container_name = "web-staging"
  external_port  = 8081
}

module "web_prod" {
  source         = "./modules/web"
  container_name = "web-prod"
  external_port  = 8082
}
```

כל בלוק `module` הוא קריאה נפרדת לאותו קוד, עם ערכים אחרים. אחרי שמוסיפים
בלוקים כאלה צריך להריץ `terraform init` שוב, כדי ש-Terraform יזהה את המודול.

## סודות ו-Git

שני דברים בתיקייה הזו לא נכנסים ל-Git, ויש להם `.gitignore` משלהם:

- **`.terraform/`** — תיקיית העבודה. כבדה, ונוצרת מחדש בכל `init`.
- **`*.tfstate`** — כאן Terraform זוכר מה הוא הקים. הקובץ הזה **עלול להכיל
  ערכים רגישים בטקסט גלוי**, ולכן הוא לא נדחף. בעבודת צוות מנהלים אותו
  ב-backend מרוחק, וזה נושא למפגש אחר.

אם אתם צריכים להעביר סיסמה ל-Terraform, השם המקובל לקובץ הוא
`secrets.auto.tfvars` — הוא כבר חסום ב-`.gitignore` כאן.

## נתקעתם?

| מה שרואים | למה | מה עושים |
|---|---|---|
| `Error: port is already allocated` | פורט 8080 תפוס — קרוב לוודאי מ-container קודם | `docker ps`, ואז `docker rm -f <שם>` או `terraform destroy` |
| `Cannot connect to the Docker daemon` | Docker Desktop לא רץ | להפעיל אותו ולנסות שוב |
| `Could not retrieve the list of available versions` | אין רשת, או `init` לא רץ | לוודא חיבור ולהריץ `terraform init` |
| `plan` מראה 0 שינויים ואין container | מישהו מחק את ה-container מחוץ ל-Terraform | `terraform refresh` ואז `plan` שוב |
