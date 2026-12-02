# תיקיית monitoring — מפגש 9

עד עכשיו ידענו שהאפליקציה רצה כי פתחנו דפדפן וראינו שהיא עונה. מכאן אנחנו
מודדים אותה: כמה בקשות, כמה שגיאות, כמה זמן כל בקשה לוקחת — ומקבלים התראה
כשמשהו נשבר, בלי שנצטרך להסתכל.

## ⚠️ לפני שמתחילים — שני דברים

**1. הריצו `terraform destroy` בתיקיית `terraform`.**
ה-container `tf-web` ממפגש 8 יושב על פורט 8080, שהוא הפורט שהאפליקציה צריכה
כאן. ואם עשיתם את מודול 2 של מפגש 8 והחלפתם את הפורט ל-9090 — זה בדיוק הפורט
של Prometheus. שתי ההתנגשויות ייעלמו עם `destroy` אחד.

**2. האפליקציה צריכה לרוץ עם מטריקות.**
Prometheus אוסף מ-`host.docker.internal:8080`. אם אין שם כלום, היעד `flask-app`
יופיע בממשק כ-`DOWN`. ראו את הסעיף "מריצים את האפליקציה" למטה.

## מה יש כאן

| קובץ | מה זה |
|---|---|
| `docker-compose.yml` | שלושת השירותים: Prometheus, Grafana, Alertmanager |
| `prometheus.yml` | מה לאסוף, כל כמה זמן, ולאן לשלוח התראות |
| `alert.rules.yml` | הכלל `HighErrorRate` |
| `alertmanager.yml` | לאן ההתראה נשלחת בסוף |
| `grafana-dashboard.json` | לוח עם ארבעה פאנלים, מוכן לייבוא |
| `app_with_metrics.py` | גרסת ההשוואה של האפליקציה, עם המטריקות |

## סדר ההרצה

### 1. מריצים את האפליקציה עם מטריקות

במודול 2 אתם מוסיפים את `prometheus-flask-exporter` ל-`app.py` בעצמכם.
**נסו קודם.** אחר כך אפשר להשוות ל-`app_with_metrics.py` שכאן.

```bash
pip install -r ../requirements.txt
```

```bash
python app_with_metrics.py
```

בטרמינל אחר, בדיקה שהמטריקות נחשפות:

```bash
curl localhost:5000/metrics
```

אמורות לחזור עשרות שורות של מטריקות. אם קיבלתם 404 — הספרייה לא מחוברת.

> האפליקציה מאזינה על 5000, אבל Prometheus מחפש אותה על 8080. אם אתם מריצים
> את האפליקציה ישירות בפייתון (ולא ב-container עם `-p 8080:5000`), שנו את היעד
> ב-`prometheus.yml` ל-`host.docker.internal:5000`, או הריצו אותה ב-Docker.

### 2. מרימים את מערך הניטור

```bash
docker compose up -d
```

```bash
docker compose ps
```

שלושה שירותים אמורים להיות `Up`.

### 3. פותחים את שלושת הממשקים

| מה | כתובת | מה מחפשים שם |
|---|---|---|
| Prometheus | <http://localhost:9090> | Status → Targets, ששני היעדים `UP` |
| Grafana | <http://localhost:3000> | כניסה ראשונה: `admin` / `admin` |
| Alertmanager | <http://localhost:9093> | רשימת ההתראות שהתקבלו |

### 4. מחברים את Grafana ל-Prometheus

ב-Grafana: **Connections → Data sources → Add data source → Prometheus**,
ובשדה ה-URL:

```
http://prometheus:9090
```

**לא** `localhost:9090`. מתוך ה-container של Grafana, `localhost` הוא Grafana
עצמו. `prometheus` הוא שם השירות ב-`docker-compose.yml`, ו-Docker מתרגם אותו
לכתובת הנכונה. זו הטעות הנפוצה ביותר בכל המעבדה הזו.

### 5. מייבאים את הלוח

**Dashboards → New → Import**, ומעלים את `grafana-dashboard.json`.

ארבעה פאנלים: למעלה אחוז שגיאות והשהיה, למטה בקשות בשנייה וניצול משאבים.
אם הפאנלים ריקים — צרו תנועה. כמה עשרות בקשות:

```bash
for i in $(seq 1 50); do curl -s localhost:8080/ > /dev/null; done
```

### 6. מכבים

```bash
docker compose down
```

## למה ההתראה שלי לא הגיעה לאף אחד

הסעיף הזה לא מכוסה במצגת, וכדאי לקרוא אותו.

כלל התראה שכתבתם בקובץ הוא לא התראה. בין הכלל לבין הודעה שמגיעה למישהו
יש שני רכיבים:

**א. `rule_files` ב-`prometheus.yml`.** Prometheus לא סורק תיקיות ולא מחפש
קבצי כללים מעצמו. בלי השורה שמצביעה על `alert.rules.yml`, הקובץ שכתבתם הוא
טקסט על הדיסק וזה הכל. בדיקה שהכלל אכן נטען:

```bash
curl -s localhost:9090/api/v1/rules
```

אם `HighErrorRate` לא מופיע שם — הוא לא נטען. אחרי כל שינוי בקובץ הכללים:

```bash
docker compose restart prometheus
```

**ב. Alertmanager.** Prometheus מחשב מתי כלל אמיתי ומראה אותו בממשק שלו
(לשונית Alerts), אבל הוא **לא שולח כלום בעצמו**. השליחה היא תפקידו של
Alertmanager, ולכן `prometheus.yml` מכיל בלוק `alerting` שמצביע עליו,
וה-compose מרים אותו.

התוצאה: תלמיד שרואה התראה "יורה" בממשק של Prometheus ותוהה למה אף אחד לא
קיבל הודעה — כנראה חסר לו אחד משני אלה. במאגר הזה שניהם קיימים, וההתראה
כן מגיעה עד Alertmanager. משם, ב-`alertmanager.yml`, היא נשלחת ל-webhook
בכתובת דמה — בסביבה אמיתית מחליפים אותה ב-Slack או במייל.

מסלול ההתראה במלואו:

```
alert.rules.yml → rule_files → Prometheus → alerting → Alertmanager → receiver
```

## אם Prometheus לא עולה

הסימן: `docker compose up -d` נכשל, או ש-`docker compose ps` מראה את
`prometheus` כ-`Exited`.

הסיבה הכי נפוצה: **פורט 9090 תפוס.** במפגש 8, מודול 2, החלפנו את הפורט של
`tf-web` ל-9090 — ואם אותו container עוד רץ, הוא מחזיק את הפורט.

בדיקה מה מחזיק אותו:

```bash
docker ps
```

אם אתם רואים שם `tf-web` (או `web-staging` / `web-prod`), זה האשם.
השחרור הנקי הוא מתיקיית `terraform`:

```bash
cd ../terraform && terraform destroy
```

ואם אתם מעדיפים ידנית:

```bash
docker rm -f tf-web
```

לראות את השגיאה המדויקת של Prometheus:

```bash
docker compose logs prometheus
```

## נתקעתם?

| מה שרואים | למה | מה עושים |
|---|---|---|
| היעד `flask-app` מופיע `DOWN` | האפליקציה לא רצה, או רצה על פורט אחר | לבדוק `curl localhost:8080/metrics` |
| `port is already allocated` | פורט 9090 / 3000 / 9093 תפוס | `docker ps`, ואז `terraform destroy` או `docker rm -f` |
| הפאנלים ב-Grafana ריקים | אין תנועה, או שמקור הנתונים לא מחובר | ליצור בקשות, ולבדוק את ה-URL של מקור הנתונים |
| פאנל "אחוז שגיאות" מציג `No data` | **זה מצב תקין** — אין אף בקשה שהחזירה 5xx, ולכן למונה של השבר אין נתונים בכלל | לא לתקן כלום. הפאנל יתמלא ברגע שתהיה שגיאת שרת ראשונה |
| הפאנלים ריקים דקה אחרי `up -d` | `rate` צריך לפחות שתי דגימות, ו-`scrape_interval` הוא 15s | לחכות חצי דקה ולרענן |
| ב-Grafana: `Bad Gateway` / `connection refused` | ה-URL הוא `localhost:9090` במקום `prometheus:9090` | לתקן את מקור הנתונים |
| `HighErrorRate` לא מופיע ב-API של הכללים | הקובץ לא נטען | `docker compose restart prometheus`, ולבדוק את `rule_files` |
| מטריקות `flask_http_request_total` לא קיימות | הספרייה לא מחוברת לאפליקציה | להשוות ל-`app_with_metrics.py` |
