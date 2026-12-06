# ---------- Etapa 1: instalar dependencias ----------
FROM python:3.12-slim AS build
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# ---------- Etapa 2: imagen final mínima ----------
FROM python:3.12-slim
WORKDIR /app
COPY --from=build /install /usr/local
COPY script.py .
COPY data.csv .
CMD ["python", "script.py"]
