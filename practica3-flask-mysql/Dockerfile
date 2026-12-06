# Imagen base con Python 3.9.
FROM python:3.9-slim

WORKDIR /app

# Dependencias: Flask y mysql-connector-python (se instalan en docker build).
COPY requirements.txt .
RUN pip install -r requirements.txt

# Código, plantillas y archivos estáticos.
COPY . .

# Comando por defecto: python app.py
CMD ["python", "app.py"]
