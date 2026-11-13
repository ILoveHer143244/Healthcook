"""HealthCook ML service.
  POST /detect         YOLOv8 ingredient detection (ML #1)
  POST /rank           similarity ranking of already-safe recipes (ML #2)
  POST /suggest-foods  closeness to a dietitian-approved target profile (ML #3)
Run:  python app.py      (port 5000)
Only the Node.js backend should call this service, never the app directly.
"""
import io
import os

from flask import Flask, jsonify, request
from PIL import Image

from recommender.ranker import rank_recipes
from recommender.suggest import suggest_foods

app = Flask(__name__)

MODEL_PATH = os.path.join(os.path.dirname(__file__), "detection", "models", "best.pt")
CONF_THRESHOLD = 0.35   # tune this after you evaluate the model
_model = None


def get_model():
    """Load the model once. Returns None until you copy best.pt into models/."""
    global _model
    if _model is None and os.path.exists(MODEL_PATH):
        from ultralytics import YOLO  # imported here so the server starts even without a model
        _model = YOLO(MODEL_PATH)
    return _model


@app.get("/health")
def health():
    return jsonify(status="ok", model_loaded=os.path.exists(MODEL_PATH))


@app.post("/detect")
def detect():
    model = get_model()
    if model is None:
        return jsonify(error="Model not found. Copy best.pt into ml-service/detection/models/"), 503

    file = request.files.get("image")
    if file is None:
        return jsonify(error="Send the photo as form-data field 'image'"), 400

    image = Image.open(io.BytesIO(file.read())).convert("RGB")
    result = model.predict(image, conf=CONF_THRESHOLD, verbose=False)[0]

    # Keep the best confidence per ingredient so the app shows each name once.
    best = {}
    for box in result.boxes:
        name = result.names[int(box.cls)]
        conf = float(box.conf)
        if conf > best.get(name, 0):
            best[name] = conf

    detections = [{"ingredient": n, "confidence": round(c, 3)} for n, c in best.items()]
    detections.sort(key=lambda d: -d["confidence"])
    return jsonify(detections=detections)


def _recipes_from(body):
    recipes = body.get("recipes")
    if not isinstance(recipes, list) or not all(isinstance(r, dict) and "id" in r for r in recipes):
        return None
    return recipes


@app.post("/rank")
def rank():
    body = request.get_json(silent=True) or {}
    recipes = _recipes_from(body)
    user = body.get("userIngredients")
    if recipes is None or not isinstance(user, list):
        return jsonify(error="Send JSON: userIngredients (list) and recipes (list of {id, ingredients})"), 400
    return jsonify(ranking=rank_recipes(user, recipes, int(body.get("topN", 20))))


@app.post("/suggest-foods")
def suggest():
    body = request.get_json(silent=True) or {}
    recipes = _recipes_from(body)
    target = body.get("targetProfile")
    if recipes is None or not isinstance(target, dict):
        return jsonify(error="Send JSON: targetProfile (object) and recipes (list of {id, nutrition})"), 400
    return jsonify(ranking=suggest_foods(target, recipes, int(body.get("topN", 10))))


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
