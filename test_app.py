"""
בדיקות לאפליקציה — קורס DevOps, Sprint Tech Academy

הקובץ הזה קיים כדי שיהיה מה להריץ בצינור ה-CI במפגש 7.
שתי בדיקות בלבד, בכוונה: המטרה היא ללמוד את הצינור, לא לכתוב מערך בדיקות.

להרצה מקומית:
    pytest -q

מה שאמור לקרות:
    ..                                    [100%]
    2 passed in 0.15s
"""

from app import app


def test_home_returns_200():
    """העמוד הראשי עונה בהצלחה."""
    client = app.test_client()
    response = client.get("/")
    assert response.status_code == 200


def test_home_returns_text():
    """העמוד הראשי מחזיר תוכן, ולא תשובה ריקה."""
    client = app.test_client()
    response = client.get("/")
    assert len(response.data) > 0


def test_home_says_hello_ci():
    client = app.test_client()
    response = client.get("/")
    assert response.data == b"Hello CI!"


# ---------------------------------------------------------------------------
# תרגיל למי שרוצה לראות צינור אדום (מפגש 7, מודול 2):
#
# בטלו את ההערה מהבדיקה שלמטה. היא מצפה לטקסט מסוים,
# וכנראה תיכשל — וזה בדיוק העניין. דחפו, וצפו בצינור נצבע אדום,
# קראו את ה-logs, ואז תקנו: או את הבדיקה, או את הטקסט ב-app.py.
#
# def test_home_says_hello_ci():
#     client = app.test_client()
#     response = client.get("/")
#     assert response.data == b"Hello CI!"
# ---------------------------------------------------------------------------
