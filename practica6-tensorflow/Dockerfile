# La práctica original usa tensorflow/tensorflow:latest, que solo existe para
# procesadores x86 y falla en Apple Silicon (chip M). Se usa Python oficial
# (multiarquitectura) e instala TensorFlow con pip, que sí tiene versión ARM.
FROM python:3.11-slim
WORKDIR /app
RUN pip install --no-cache-dir tensorflow pillow
COPY model.py .
# ENTRYPOINT: la ruta de la imagen se pasa como argumento a docker run
ENTRYPOINT ["python", "model.py"]
