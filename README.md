# Tarea 2 · Portafolio de prácticas y proyecto individual de Docker

**Bioinformática (CUCEI, 2026B)** · Eduardo Robles Valverde

Este repositorio reúne las 7 prácticas de Docker del curso y un proyecto individual de Machine Learning servido con FastAPI dentro de un contenedor. Todo se ejecutó en macOS con Apple Silicon (arm64) y Docker Desktop.

## Estructura

```
.
├── practica1-instalacion/        # verificación de Docker y hello-world
├── practica2-python-pandas/      # Dockerfile básico, imagen vs contenedor, save/load
├── practica3-flask-mysql/        # Docker Compose: Flask + MySQL, puertos y volúmenes
├── practica4-multietapa/         # build multietapa: R genera datos, Python los analiza
├── practica5-cmd-entrypoint/     # diferencia entre CMD y ENTRYPOINT
├── practica6-tensorflow/         # clasificación de imágenes con MobileNetV2 + volumen
├── practica7-optimizacion/       # tamaño de imagen: completa vs alpine vs multietapa
├── proyecto-ml/                  # proyecto individual: API de predicción con FastAPI
├── generar_evidencias.sh         # corre todo y guarda la salida en evidencias/
└── evidencias/                   # salida de terminal de cada práctica
```

## Ejecución

```bash
bash generar_evidencias.sh        # todas las prácticas y el proyecto
bash generar_evidencias.sh 3      # solo una práctica (1-7)
bash generar_evidencias.sh ml     # solo el proyecto de ML
```

## Prácticas

| # | Práctica | Concepto de Docker | Comandos principales |
| --- | --- | --- | --- |
| 1 | Instalación | Cliente/servidor, imágenes públicas | `docker run hello-world` |
| 2 | Python + Pandas | Dockerfile, imagen vs contenedor, `.dockerignore`, `save`/`load` | `docker build -t python-script .` |
| 3 | Flask + MySQL | Compose, red interna (`db`), puerto `5001:5000`, volumen persistente | `docker compose up -d --build` |
| 4 | Multietapa | `FROM … AS build` y `COPY --from=build` | `docker build -t proyecto4-multietapa .` |
| 5 | CMD vs ENTRYPOINT | Comando reemplazable vs comando fijo con argumentos | `docker run --rm proyecto5-entrypoint hola mundo` |
| 6 | TensorFlow | `ENTRYPOINT` con argumentos y volumen de solo lectura | `docker run -v "$(pwd)/imagenes:/app/imagenes:ro" …` |
| 7 | Optimización | Imagen base completa vs `alpine` vs multietapa | `docker images` (comparar tamaños) |

**Adaptaciones para Apple Silicon:**
- **Práctica 3:** usa `mysql:8.0` en lugar de `mysql:5.7`, porque 5.7 no tiene imagen ARM. Además publica Flask en el puerto `5001` de la Mac (`5001:5000`), porque en macOS el 5000 lo ocupa el receptor de AirPlay.
- **Práctica 6:** usa `python:3.11-slim` e instala TensorFlow con pip, porque `tensorflow/tensorflow:latest` solo existe para x86. El modelo y el script son los mismos.

## Proyecto individual: predicción de la progresión de la diabetes

**Problema:** regresión. A partir de 10 variables clínicas basales (edad, sexo, IMC, presión arterial y 6 mediciones en sangre), predice un índice cuantitativo de la progresión de la diabetes un año después.

**Dataset:** [Diabetes de scikit-learn](https://scikit-learn.org/stable/datasets/toy_dataset.html#diabetes-dataset) (Efron et al., 2004), con 442 pacientes y valores en unidades originales.

**Modelo:** `StandardScaler` + `GradientBoostingRegressor` (200 árboles de profundidad 2). Supera claramente a la línea base, que predice siempre el promedio.

El proyecto toma como guía el tutorial de Machine Learning Mastery, pero cambia el problema (regresión en lugar de clasificación de vinos), el dataset, el modelo y el flujo de entrenamiento: aquí el modelo también se entrena dentro de un contenedor.

```
Dataset → train.py (contenedor diabetes-train, volumen ./model)
        → model.joblib → API FastAPI → Dockerfile → imagen diabetes-api:1.0
        → contenedor (-p 8000:8000) → POST /predict
```

```bash
cd proyecto-ml
docker build -f Dockerfile.train -t diabetes-train .
docker run --rm -v "$(pwd)/model:/app/model" -v "$(pwd)/data:/app/data" diabetes-train
docker build -t diabetes-api:1.0 .
docker run -d --name diabetes-api -p 8000:8000 diabetes-api:1.0
curl -X POST http://localhost:8000/predict -H 'Content-Type: application/json' -d @ejemplo_paciente.json
docker logs diabetes-api
```

| Endpoint | Función |
| --- | --- |
| `GET /` | Información de la API |
| `GET /health` | Estado del modelo |
| `GET /model` | Métricas del entrenamiento |
| `POST /predict` | Predicción para un paciente (validada con Pydantic) |
| `GET /docs` | Documentación interactiva generada por FastAPI |

| Archivo | Función |
| --- | --- |
| `train.py` | Entrena el modelo, lo evalúa y guarda `model/model.joblib` y `model/metrics.json` |
| `app/main.py` | API FastAPI que carga el modelo al iniciar |
| `requirements.txt` | Dependencias con versiones fijas |
| `Dockerfile.train` | Imagen para entrenar |
| `Dockerfile` | Imagen de la API (uvicorn en el puerto 8000) |
| `.dockerignore` | Excluye caché, datos y archivos innecesarios del contexto de construcción |
| `ejemplo_paciente.json` | Ejemplo de entrada para `/predict` |
