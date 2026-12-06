# Imagen de la API de predicción (FastAPI + modelo ya entrenado)
FROM python:3.11-slim

# Variables para logs inmediatos y sin archivos .pyc
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# 1) Dependencias primero: esta capa se reutiliza de la caché si solo cambia el código
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 2) Código de la API y modelo entrenado
COPY app/ app/
COPY model/ model/

# Puerto en el que escucha uvicorn dentro del contenedor
EXPOSE 8000

# Servidor ASGI: 0.0.0.0 para aceptar conexiones desde fuera del contenedor
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
