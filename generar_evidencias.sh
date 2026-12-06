#!/usr/bin/env bash
# ==========================================================
# Tarea 2 · Docker — corre cada práctica y guarda la evidencia de terminal
# Uso:
#   bash generar_evidencias.sh          # todas (1-7 y proyecto)
#   bash generar_evidencias.sh 3        # solo la práctica 3
#   bash generar_evidencias.sh ml       # solo el proyecto de ML
# Cada sección queda en evidencias/<seccion>.txt (comando + salida).
# En los pasos con navegador el script hace una pausa para tomar la captura.
# ==========================================================
set -u
cd "$(dirname "$0")"
RAIZ="$(pwd)"
mkdir -p evidencias
SOLO="${1:-todas}"
ARCHIVO=""

seccion () { ARCHIVO="$RAIZ/evidencias/$1.txt"; : > "$ARCHIVO"; echo; echo "=================== $1 ==================="; }
run () {
    { echo; echo "\$ $*"; } | tee -a "$ARCHIVO"
    eval "$@" 2>&1 | tee -a "$ARCHIVO"
}
nota () { echo "## $*" | tee -a "$ARCHIVO"; }
pausa () { echo; echo ">>> CAPTURA: $*"; read -r -p ">>> Presiona Enter cuando la tomes... " _; }
esperar_url () {   # esperar_url URL segundos  (espera una respuesta HTTP 200)
    for _ in $(seq 1 "$2"); do curl -sf -o /dev/null "$1" && return 0; sleep 1; done
    echo "La URL $1 no respondió en $2 s" | tee -a "$ARCHIVO"
}
esperar_mysql () {   # espera a que MySQL termine init.sql y acepte la contraseña
    for _ in $(seq 1 150); do
        docker compose exec -T db mysql -uroot -pexample test_db -e 'SELECT 1 FROM usuarios LIMIT 1' >/dev/null 2>&1 && return 0
        sleep 1
    done
    echo "MySQL no respondió en 150 s" | tee -a "$ARCHIVO"
}
toca () { [ "$SOLO" = "todas" ] || [ "$SOLO" = "$1" ]; }

# ----------------------------------------------------------
if toca 1; then
seccion practica1-instalacion
run "docker --version"
run "docker compose version"
run "docker info --format 'Servidor: {{.ServerVersion}} | SO: {{.OperatingSystem}} | Arquitectura: {{.Architecture}} | CPUs: {{.NCPU}} | Memoria: {{.MemTotal}}'"
run "docker run --name hola-docker hello-world"
run "docker ps -a --filter name=hola-docker"
run "docker images hello-world"
run "docker rm hola-docker"
fi

# ----------------------------------------------------------
if toca 2; then
seccion practica2-python-pandas
cd "$RAIZ/practica2-python-pandas"
run "find . -type f | sort"
run "docker build --progress=plain -t python-script ."
run "docker images python-script"
run "docker run --rm python-script"
nota "Contenedor con nombre: termina al acabar el análisis (Exited (0))"
run "docker run --name analisis-datos python-script"
run "docker ps -a --filter name=analisis-datos"
run "docker rm analisis-datos"
nota "Exportar e importar la imagen"
run "docker save -o python-script.tar python-script"
run "ls -lh python-script.tar"
run "docker rmi python-script"
run "docker load -i python-script.tar"
run "docker run --rm python-script"
run "rm -f python-script.tar"
cd "$RAIZ"
fi

# ----------------------------------------------------------
if toca 3; then
seccion practica3-flask-mysql
cd "$RAIZ/practica3-flask-mysql"
run "find . -type f | sort"
run "docker compose down -v --remove-orphans"
run "docker compose up -d --build"
nota "Esperando a que MySQL ejecute init.sql y Flask responda..."
esperar_mysql
esperar_url "http://localhost:5001" 60
run "docker compose ps"
run "docker ps"
run "curl -s http://localhost:5001"
run "docker compose exec -T db mysql -uroot -pexample test_db -e 'SELECT * FROM usuarios;'"
run "docker volume ls"
nota "Persistencia: se agrega un usuario, se baja y se vuelve a subir Compose"
run "docker compose exec -T db mysql -uroot -pexample test_db -e \"INSERT INTO usuarios (nombre, edad) VALUES ('Eduardo', 22);\""
run "docker compose down"
run "docker compose up -d"
esperar_mysql
esperar_url "http://localhost:5001" 60
run "curl -s http://localhost:5001"
pausa "abre http://localhost:5001 en el navegador (debe aparecer Eduardo - 22 años); guárdala como evidencias/p3_flask.png"
run "docker compose logs web | tail -n 15"
run "docker compose down -v"
cd "$RAIZ"
fi

# ----------------------------------------------------------
if toca 4; then
seccion practica4-multietapa
cd "$RAIZ/practica4-multietapa"
run "find . -type f | sort"
run "docker build --progress=plain -t proyecto4-multietapa:latest ."
run "docker images proyecto4-multietapa"
run "docker images r-base"
run "docker run --rm proyecto4-multietapa:latest"
run "docker run --rm proyecto4-multietapa:latest cat /app/resultado.csv"
run "docker run --rm --entrypoint sh proyecto4-multietapa:latest -c \"command -v R || echo 'R no está instalado en la imagen final'\""
cd "$RAIZ"
fi

# ----------------------------------------------------------
if toca 5; then
seccion practica5-cmd-entrypoint
cd "$RAIZ/practica5-cmd-entrypoint"
run "find . -type f | sort"
run "cat Dockerfile.cmd"
run "cat Dockerfile.entrypoint"
run "docker build --progress=plain -f Dockerfile.cmd -t proyecto5-cmd ."
run "docker build --progress=plain -f Dockerfile.entrypoint -t proyecto5-entrypoint ."
run "docker images --filter=reference='proyecto5-*'"
nota "Sin argumentos: ambos ejecutan python programa.py"
run "docker run --rm proyecto5-cmd"
run "docker run --rm proyecto5-entrypoint"
nota "Con argumentos: ENTRYPOINT los agrega; CMD queda reemplazado"
run "docker run --rm proyecto5-entrypoint hola mundo"
run "docker run --rm proyecto5-cmd hola mundo"
run "docker run --rm proyecto5-cmd python programa.py hola mundo"
run "docker run --rm proyecto5-entrypoint 10 20 30"
cd "$RAIZ"
fi

# ----------------------------------------------------------
if toca 6; then
seccion practica6-tensorflow
cd "$RAIZ/practica6-tensorflow"
[ -f imagenes/perro.jpg ] || curl -sSL -o imagenes/perro.jpg \
    "https://storage.googleapis.com/download.tensorflow.org/example_images/YellowLabradorLooking_new.jpg"
[ -f imagenes/gato.jpg ] || curl -sSL -o imagenes/gato.jpg \
    "https://storage.googleapis.com/download.tensorflow.org/example_images/320px-Felis_catus-cat_on_snow.jpg"
run "find . -type f | sort"
run "docker build --progress=plain -t clasificador-tensorflow:latest ."
run "docker images clasificador-tensorflow"
nota "La carpeta imagenes/ se monta como volumen de solo lectura (no está dentro de la imagen)"
run "docker run --rm -v \"\$(pwd)/imagenes:/app/imagenes:ro\" clasificador-tensorflow:latest imagenes/perro.jpg"
run "docker run --rm -v \"\$(pwd)/imagenes:/app/imagenes:ro\" clasificador-tensorflow:latest imagenes/gato.jpg"
nota "Sin argumento: el ENTRYPOINT muestra el mensaje de uso"
run "docker run --rm clasificador-tensorflow:latest"
cd "$RAIZ"
fi

# ----------------------------------------------------------
if toca 7; then
seccion practica7-optimizacion
cd "$RAIZ/practica7-optimizacion"
run "find . -type f | sort"
run "docker build --progress=plain -f Dockerfile.normal -t proyecto7-normal ."
run "docker build --progress=plain -f Dockerfile.alpine -t proyecto7-alpine ."
run "docker build --progress=plain -t proyecto7-multietapa ."
nota "Comparación de tamaños"
run "docker images --format 'table {{.Repository}}\t{{.Tag}}\t{{.Size}}' | grep -E 'REPOSITORY|proyecto7'"
run "docker run --rm proyecto7-normal"
run "docker run --rm proyecto7-alpine"
run "docker run --rm proyecto7-multietapa"
cd "$RAIZ"
fi

# ----------------------------------------------------------
if toca ml; then
seccion proyecto-ml
cd "$RAIZ/proyecto-ml"
docker rm -f diabetes-api >/dev/null 2>&1
run "find . -type f -not -path './model/*' -not -path './data/*' | sort"
nota "1) Entrenamiento dentro de un contenedor; el modelo se guarda en ./model mediante un volumen"
run "docker build --progress=plain -f Dockerfile.train -t diabetes-train ."
run "docker run --rm -v \"\$(pwd)/model:/app/model\" -v \"\$(pwd)/data:/app/data\" diabetes-train"
run "ls -lh model data"
nota "2) Imagen de la API con el modelo entrenado"
run "cat Dockerfile"
run "cat .dockerignore"
run "docker build --progress=plain -t diabetes-api:1.0 ."
run "docker images diabetes-api"
nota "3) Contenedor con el puerto 8000 publicado"
run "docker run -d --name diabetes-api -p 8000:8000 diabetes-api:1.0"
esperar_url "http://localhost:8000/health" 60
run "docker ps --filter name=diabetes-api"
run "curl -s http://localhost:8000/"
run "curl -s http://localhost:8000/health"
run "curl -s http://localhost:8000/model"
nota "4) Predicción"
run "curl -s -X POST http://localhost:8000/predict -H 'Content-Type: application/json' -d @ejemplo_paciente.json"
run "curl -s -X POST http://localhost:8000/predict -H 'Content-Type: application/json' -d '{\"age\": 35, \"sex\": 1, \"bmi\": 22.0, \"bp\": 85, \"tc\": 170, \"ldl\": 100, \"hdl\": 60, \"tch\": 3, \"ltg\": 4.2, \"glu\": 85}'"
nota "Validación: un paciente incompleto devuelve 422"
run "curl -s -o /dev/null -w 'HTTP %{http_code}\n' -X POST http://localhost:8000/predict -H 'Content-Type: application/json' -d '{\"age\": 50}'"
pausa "abre http://localhost:8000 y http://localhost:8000/docs; en /docs usa POST /predict > Try it out > Execute"
nota "5) Logs del contenedor"
run "docker logs diabetes-api"
cd "$RAIZ"
fi

echo
echo "Listo. Evidencias en evidencias/. El contenedor diabetes-api sigue activo (docker stop diabetes-api para detenerlo)."
