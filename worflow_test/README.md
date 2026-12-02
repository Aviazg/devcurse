# מאגר התרגול — קורס DevOps

**Sprint Tech Academy · חיינן קבולי**

זה המאגר שמלווה את הקורס מתחילתו ועד סופו. אותה אפליקציה קטנה אחת עוברת איתנו
דרך כל הכלים: ב-Git מנהלים אותה, ב-Docker אורזים אותה, ב-Kubernetes מריצים אותה,
ובהמשך גם נאטמט את כל הדרך.

הבחירה באפליקציה אחת קטנה היא בכוונה. המטרה היא ללמוד את **הכלים**, ולא להיאבק
בקוד — ולכן האפליקציה עצמה היא שרת Flask שמחזיר שורת טקסט, וזה כל מה שהיא עושה.

---

## מה יש כאן

```
.
├── app.py                  # שרת Flask, מאזין על פורט 5000
├── requirements.txt        # התלויות
├── Dockerfile              # מתכון לבניית ה-image
├── .dockerignore           # מה לא נשלח ל-build context
├── test_app.py             # שתי בדיקות, בשביל הצינור במפגש 7
├── setup.cfg               # הגדרות flake8
├── .gitignore              # מה לא נכנס ל-Git
├── k8s/                    # מניפסטים של Kubernetes
│   ├── 01-deployment.yaml
│   ├── 02-service.yaml
│   ├── 03-configmap.yaml
│   ├── 04-secret.example.yaml
│   ├── 05-deployment-with-config.yaml
│   ├── 06-hpa.yaml
│   └── README.md
├── .github/
│   └── workflows/
│       └── ci.yml          # צינור ה-CI — מפגש 7
├── terraform/              # תשתית כקוד — מפגש 8
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── staging.tfvars
│   ├── prod.tfvars
│   ├── modules/web/        # אותם משאבים, כמודול לשימוש חוזר
│   └── README.md
├── monitoring/             # ניטור והתראות — מפגש 9
│   ├── docker-compose.yml
│   ├── prometheus.yml
│   ├── alert.rules.yml
│   ├── alertmanager.yml
│   ├── app_with_metrics.py
│   ├── grafana-dashboard.json
│   └── README.md
└── README.md               # הקובץ הזה
```

לכל אחת משלוש התיקיות `k8s`, `terraform` ו-`monitoring` יש README משלה,
עם הפקודות, הפלט הצפוי, וטבלת תקלות. התחילו משם כשאתם מגיעים למפגש שלה.

## מה שייך לאיזה מפגש

| מפגש | נושא | מה נוגעים בו כאן |
|---|---|---|
| 2 | Git | `git clone`, ענפים, commits — על המאגר הזה עצמו |
| 3 | Docker: יסודות | מריצים images מוכנות. לא נוגעים בקוד |
| 4 | Docker: בנייה | `Dockerfile`, `docker build`, `docker run` |
| 5 | Kubernetes: יסודות | `k8s/01-deployment.yaml`, `k8s/02-service.yaml` |
| 6 | Kubernetes: הפעלה | `k8s/03`–`k8s/06` — הגדרות, סודות, קנה מידה |
| 7 | CI/CD | `.github/workflows/ci.yml` — הצינור שמריץ הכל אוטומטית |
| 8 | Terraform | `terraform/` — תשתית כקוד, `plan` ו-`apply` |
| 9 | ניטור והתראות | `monitoring/` — Prometheus, Grafana, Alertmanager |

הטבלה הזו גם אומרת לכם מה **לא** צריך להבין עדיין. אם אתם במפגש 4 ותיקיית `k8s`
נראית לכם סתומה — זה בסדר גמור, היא לא בשבילכם עדיין.

---

## סדר הרצה

המעבדות בנויות אחת על השנייה, ולכן הסדר לא שרירותי:

| # | מפגש | מה מריצים | לפני שממשיכים |
|---|---|---|---|
| 1 | 4 | `docker build` ואז `docker run -p 8080:5000` | `docker stop flask-demo && docker rm flask-demo` |
| 2 | 5–6 | `kubectl apply -f k8s/...` | `kubectl delete -f k8s/` |
| 3 | 7 | לדחוף לענף ולראות את הצינור ב-GitHub | — |
| 4 | 8 | `terraform init` → `plan` → `apply` | **`terraform destroy` — חובה** |
| 5 | 9 | `docker compose up -d` בתיקיית `monitoring` | `docker compose down` |

### ⚠️ ה-`destroy` שבין מפגש 8 למפגש 9

זה השלב היחיד בקורס שדילוג עליו ישבור לכם את המעבדה הבאה.

ה-container שמפגש 8 מקים, `tf-web`, יושב על פורט **8080** — אותו פורט שהאפליקציה
צריכה במפגש 9. ואם עשיתם את מודול 2 של מפגש 8 והחלפתם את הפורט ל-**9090**,
זה בדיוק הפורט של Prometheus.

לכן, בסוף מעבדת Terraform:

```bash
cd terraform && terraform destroy
```

בלי זה, מפגש 9 יקבל אותך עם `port is already allocated`, ותבזבזו רבע שעה
על לחפש למה. `destroy` הוא לא ניקיון של אחר כך — הוא חלק מהמעבדה, והוא גם
מלמד את החצי השני של מחזור החיים של Terraform.

---

## לפני שמתחילים — בדיקת מוכנות

שתי פקודות שמאמתות שהסביבה מוכנה. הריצו אותן לפני מפגש 4:

```bash
docker --version
```

```bash
kubectl version --client
```

שתיהן צריכות להחזיר מספר גרסה. אם `docker` לא מוכר — Docker Desktop לא מותקן
או לא רץ. אם `kubectl` לא מוכר — הוא מגיע יחד עם Docker Desktop, ולפעמים
צריך לסגור ולפתוח את הטרמינל מחדש.

> `kubectl` נדרש רק ממפגש 5. אין בעיה להתחיל בלעדיו.

---

## הרצה מהירה — Docker (מפגשים 3–4)

בונים את ה-image:

```bash
docker build -t flask-demo:1.0 .
```

מריצים אותה כ-container ברקע, עם מיפוי פורט:

```bash
docker run -d --name flask-demo -p 8080:5000 flask-demo:1.0
```

ופותחים דפדפן ל-<http://localhost:8080>.

בדיקה מה רץ, ואיך מנקים:

```bash
docker ps
docker logs flask-demo
docker stop flask-demo && docker rm flask-demo
```

## הרצה מהירה — Kubernetes (מפגשים 5–6)

מריצים על אשכול מקומי (Kubernetes של Docker Desktop):

```bash
kubectl apply -f k8s/01-deployment.yaml
kubectl apply -f k8s/02-service.yaml
kubectl port-forward svc/flask-demo 8080:5000
```

ושוב לדפדפן, <http://localhost:8080>.

**לתרגול המלא — עם הפלט הצפוי מכל פקודה ומה לעשות כשמשהו נראה אחר —
ראו את דף המעבדה של מפגשים 5–6.** הוא מכסה גם את הפעלת האשכול מאפס.

---

## שני מוסכמות שכדאי להכיר

**התג הוא `1.0`, לא `latest`.** זו לא קפדנות. כשהתג הוא `latest`, Kubernetes
מנסה כברירת מחדל למשוך את ה-image מהאינטרנט — וייכשל, כי ה-image שבניתם
קיימת רק על המחשב שלכם. תג מפורש פותר את זה. בהמשך, כשנדבר על גרסאות,
נראה שזו גם פרקטיקה נכונה בפני עצמה.

**סודות לא נכנסים למאגר. אף פעם.** הקובץ `k8s/04-secret.example.yaml` הוא תבנית
עם ערך מציין-מקום. אל תשימו בו סיסמה אמיתית. יש `.gitignore` בתיקיית `k8s`
שחוסם `secret.yaml`, והדרך המומלצת לתרגיל היא ליצור את הסוד בפקודה, בלי קובץ בכלל:

```bash
kubectl create secret generic db-secret --from-literal=DB_PASSWORD=s3cr3t
```

הסיבה שאני מדגיש את זה כאן, ולא רק במפגש 6: היסטוריית Git זוכרת הכל.
סוד שנדחף פעם אחת נשאר שם גם אחרי שמוחקים את הקובץ.

---

## איך לעבוד עם המאגר

הקורס הוא קורס וידאו, ולכן ההמלצה שלי היא לא לצפות ואז לתרגל, אלא **לעצור באמצע**:
בסוף כל מודול, עצרו את הסרטון, פתחו טרמינל, והריצו את מה שראיתם. גם אם זה
מרגיש איטי — זה ההבדל בין להבין איך Kubernetes עובד לבין לדעת להפעיל אותו.

מומלץ לעבוד על ענף משלכם ולא על `main`:

```bash
git checkout -b my-practice
```

ככה אתם יכולים לשבור, למחוק ולנסות בלי לדאוג. ואם משהו הסתבך לגמרי,
תמיד אפשר להתחיל ענף חדש מ-`main` הנקי.

---

## נתקעתם?

הדרך היעילה לבקש עזרה, ובכלל לאבחן בעצמכם, היא לאסוף שלושה דברים:

1. הפקודה המדויקת שהרצתם
2. הפלט המלא שקיבלתם — לא תיאור שלו, אלא העתקה
3. ואם זה נוגע ל-Kubernetes, גם הפלט של:

```bash
kubectl describe pod <שם-ה-Pod>
```

עם שלושת אלה אפשר לאבחן כמעט כל תקלה. בדף המעבדה יש טבלת תקלות שמכסה
את מה שנופל בפועל — כולל כל מצבי ה-Pod ומה לעשות בכל אחד.
