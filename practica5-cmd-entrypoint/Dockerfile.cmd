FROM python:3.12-slim
WORKDIR /app
COPY programa.py .
# CMD: comando por defecto, se REEMPLAZA si se pasan argumentos a docker run
CMD ["python", "programa.py"]
