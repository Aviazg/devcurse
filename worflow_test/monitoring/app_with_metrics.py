"""
מפגש 9 — גרסת ההשוואה של האפליקציה, עם מטריקות

זו אותה app.py שבשורש המאגר, עם שתי שורות נוספות בלבד.

⚠️  נסו קודם בעצמכם. במודול 2 של מפגש 9 אתם מוסיפים את
    prometheus-flask-exporter ל-app.py שבשורש. פתחו את הקובץ הזה רק אחר כך,
    כדי להשוות — זה שווה יותר מלהעתיק.

השורות שנוספו מסומנות למטה. זה הכל: הספרייה מוסיפה לבדה נקודת קצה /metrics
ומודדת כל בקשה שעוברת ב-Flask, בלי שנגענו בשום route.

להרצה:
    pip install -r ../requirements.txt
    python app_with_metrics.py

ואז לבדוק שהמטריקות באמת נחשפות:
    curl localhost:5000/metrics
"""

from flask import Flask, jsonify
from prometheus_flask_exporter import PrometheusMetrics   # ← שורה שנוספה

app = Flask(__name__)
metrics = PrometheusMetrics(app)                          # ← שורה שנוספה


@app.get("/")
def home():
    return """
    <!doctype html>
    <html lang="en">
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Docker Demo</title>
      </head>
      <body>
        <h1>Docker Demo</h1>
        <p>The application is running successfully.</p>
      </body>
    </html>
    """


@app.get("/health")
def health():
    return jsonify(status="ok")


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
