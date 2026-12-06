# Utilizar una imagen que ya contiene Python 3.9.
FROM python:3.9-slim

# Establecer /app como directorio de trabajo dentro de la imagen.
WORKDIR /app

# Copiar requirements.txt e instalar las dependencias.
COPY requirements.txt .
RUN pip install -r requirements.txt

# Copiar el contenido del proyecto hacia /app.
COPY . .

# Ejecutar el programa cuando inicie el contenedor.
CMD ["python", "process_data.py"]
