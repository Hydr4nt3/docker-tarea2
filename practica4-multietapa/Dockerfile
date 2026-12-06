# ---------- Etapa 1: build (R) ----------
FROM r-base:latest AS build
WORKDIR /app
COPY generar.R .
# El CSV se genera durante docker build
RUN Rscript generar.R

# ---------- Etapa 2: imagen final (solo Python) ----------
FROM python:3.12-slim
WORKDIR /app
COPY analizar.py .
# Solo se copia el resultado; R no llega a la imagen final
COPY --from=build /app/resultado.csv .
CMD ["python", "analizar.py"]
