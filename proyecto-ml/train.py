"""
Entrenamiento del modelo: progresión de la diabetes (regresión).

Dataset: Diabetes (Efron et al., 2004), incluido en scikit-learn.
  442 pacientes, 10 variables clínicas basales y la progresión de la
  enfermedad un año después (variable continua, ~25-346).
Modelo: GradientBoostingRegressor dentro de un Pipeline con StandardScaler.
Salidas: model/model.joblib, model/metrics.json y data/diabetes.csv
"""
import json
from datetime import datetime, timezone
from pathlib import Path

import joblib
import pandas as pd
from sklearn.datasets import load_diabetes
from sklearn.ensemble import GradientBoostingRegressor
from sklearn.metrics import mean_absolute_error, r2_score
from sklearn.model_selection import cross_val_score, train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler

MODEL_DIR = Path("model")
DATA_DIR = Path("data")
MODEL_DIR.mkdir(exist_ok=True)
DATA_DIR.mkdir(exist_ok=True)

# 1. Dataset en unidades originales (scaled=False): edad en años, IMC, presión, etc.
data = load_diabetes(as_frame=True, scaled=False)
df = data.frame.rename(columns={
    "s1": "tc", "s2": "ldl", "s3": "hdl", "s4": "tch", "s5": "ltg", "s6": "glu",
    "target": "progression",
})
df.to_csv(DATA_DIR / "diabetes.csv", index=False)
features = [c for c in df.columns if c != "progression"]
X, y = df[features], df["progression"]
print(f"Dataset: {len(df)} pacientes, {len(features)} variables -> {features}")

# 2. División entrenamiento / prueba
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=7)

# 3. Modelo
model = Pipeline([
    ("scaler", StandardScaler()),
    ("gbr", GradientBoostingRegressor(n_estimators=200, learning_rate=0.05, max_depth=2,
                                      subsample=0.8, random_state=7)),
])
cv = cross_val_score(model, X_train, y_train, cv=5, scoring="r2")
model.fit(X_train, y_train)

# 4. Evaluación
pred = model.predict(X_test)
metrics = {
    "dataset": "sklearn diabetes (442 pacientes)",
    "model": "StandardScaler + GradientBoostingRegressor",
    "features": features,
    "n_train": len(X_train),
    "n_test": len(X_test),
    "cv_r2_mean": round(float(cv.mean()), 4),
    "test_r2": round(float(r2_score(y_test, pred)), 4),
    "test_mae": round(float(mean_absolute_error(y_test, pred)), 2),
    "baseline_mae": round(float(mean_absolute_error(y_test, [y_train.mean()] * len(y_test))), 2),
    "trained_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
}
print(json.dumps(metrics, indent=2, ensure_ascii=False))

# 5. Guardar el modelo entrenado
joblib.dump(model, MODEL_DIR / "model.joblib")
(MODEL_DIR / "metrics.json").write_text(json.dumps(metrics, indent=2, ensure_ascii=False))
print(f"Modelo guardado en {MODEL_DIR / 'model.joblib'}")
