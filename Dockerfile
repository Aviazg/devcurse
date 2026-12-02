# מפגש 4 — Dockerfile
#
# המתכון לבניית ה-image של האפליקציה. שורה אחרי שורה, בסדר הזה בכוונה.
#
# לבנייה:
#   docker build -t flask-demo:1.0 .
# להרצה:
#   docker run -d --name flask-demo -p 8080:5000 flask-demo:1.0

# בסיס רזה — נושא איתו פייתון וכמעט כלום מלבדו.
FROM python:3.11-slim

# כל הפקודות הבאות ירוצו מתוך /app שבתוך ה-image.
WORKDIR /app

# שימו לב לסדר: קודם requirements.txt לבד, ואז pip install.
# ככה, כשתשנו את app.py ותבנו מחדש, Docker ישתמש בשכבת התלויות מה-cache
# ולא יתקין את Flask מאפס. זה ההבדל בין build של שנייה לבין build של דקה.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# ורק עכשיו הקוד עצמו — החלק שמשתנה הרבה, ולכן הוא נכנס אחרון.
COPY app.py .

# הצהרה בלבד: האפליקציה מאזינה על 5000 בתוך ה-container.
# היא לא פותחת שום פורט מבחוץ — את זה עושה ה-p- ב-docker run.
EXPOSE 5000

CMD ["python", "app.py"]
