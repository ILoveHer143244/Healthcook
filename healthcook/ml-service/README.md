# ml-service (Python + Flask): the machine learning part

    cd ml-service
    python -m venv venv
    venv\Scripts\activate            (Mac/Linux: source venv/bin/activate)
    pip install -r requirements.txt
    python app.py                     (runs on http://localhost:5000)
    python -m unittest discover -s tests -v

Endpoints: GET /health, POST /detect (YOLOv8, needs ultralytics + detection/models/best.pt),
POST /rank, POST /suggest-foods.

VS Code: press Ctrl+Shift+P, choose "Python: Select Interpreter", and pick the one inside ml-service/venv.
Until you do that and install the requirements, VS Code shows "Import could not be resolved" for flask,
sklearn, pandas and ultralytics. That is expected and goes away after `pip install -r requirements.txt`.
/detect needs best.pt (your trained model). Without it, /detect answers 503 and everything else still works.
