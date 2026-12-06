"""
API de predicción: progresión de la diabetes a un año.
Carga el modelo entrenado (model/model.joblib) al iniciar y expone:
  GET  /         información de la API
  GET  /health   estado del modelo
  GET  /model    métricas del entrenamiento
  POST /predict  predicción para un paciente
  GET  /docs     documentación interactiva (Swagger UI, generada por FastAPI)
"""
import json
import logging
from pathlib import Path

import joblib
import pandas as pd
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("diabetes-api")

MODEL_PATH = Path("model/model.joblib")
METRICS_PATH = Path("model/metrics.json")

app = FastAPI(
    title="Diabetes Progression API",
    description="Predice la progresión de la diabetes un año después a partir de 10 variables clínicas basales.",
    version="1.0.0",
)

model = None
metrics = {}


@app.on_event("startup")
def load_model():
    global model, metrics
    model = joblib.load(MODEL_PATH)
    metrics = json.loads(METRICS_PATH.read_text())
    log.info("Modelo cargado: %s | R2 prueba = %s", metrics["model"], metrics["test_r2"])


class Patient(BaseModel):
    age: float = Field(..., ge=0, le=120, description="Edad (años)", examples=[50])
    sex: int = Field(..., ge=1, le=2, description="Sexo codificado (1 o 2)", examples=[2])
    bmi: float = Field(..., gt=0, description="Índice de masa corporal", examples=[32.1])
    bp: float = Field(..., gt=0, description="Presión arterial media (mm Hg)", examples=[101.0])
    tc: float = Field(..., description="Colesterol total (mg/dL)", examples=[157])
    ldl: float = Field(..., description="Colesterol LDL (mg/dL)", examples=[93.2])
    hdl: float = Field(..., description="Colesterol HDL (mg/dL)", examples=[38])
    tch: float = Field(..., description="Colesterol total / HDL", examples=[4])
    ltg: float = Field(..., description="log de triglicéridos séricos", examples=[4.8598])
    glu: float = Field(..., description="Glucosa en sangre (mg/dL)", examples=[87])


class Prediction(BaseModel):
    progression: float
    interpretation: str
    model: str


@app.get("/")
def root():
    return {"message": "Diabetes Progression API", "endpoints": ["/health", "/model", "/predict", "/docs"]}


@app.get("/health")
def health():
    return {"status": "ok" if model is not None else "sin modelo", "model_loaded": model is not None}


@app.get("/model")
def model_info():
    return metrics


@app.post("/predict", response_model=Prediction)
def predict(patient: Patient):
    if model is None:
        raise HTTPException(status_code=503, detail="Modelo no cargado")
    row = pd.DataFrame([patient.model_dump()])[metrics["features"]]
    value = float(model.predict(row)[0])
    level = "baja" if value < 100 else "media" if value < 200 else "alta"
    log.info("Predicción solicitada: %s -> %.1f", patient.model_dump(), value)
    return Prediction(progression=round(value, 1),
                      interpretation=f"Progresión {level} (escala del dataset: ~25 a 346)",
                      model=metrics["model"])
