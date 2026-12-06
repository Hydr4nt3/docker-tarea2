from flask import Flask, render_template
import mysql.connector

app = Flask(__name__)

print("Valor de __name__:", __name__)
print("Ruta raíz detectada por Flask:", app.root_path)
print("Carpeta de templates:", app.template_folder)
print("Carpeta static:", app.static_folder)


def get_db_connection():
    # "db" es el nombre del servicio definido en docker-compose.yml;
    # Docker Compose lo resuelve como hostname dentro de su red.
    return mysql.connector.connect(
        host="db",
        user="root",
        password="example",
        database="test_db",
    )


@app.route("/")
def usuarios():
    connection = get_db_connection()
    cursor = connection.cursor()
    cursor.execute("SELECT nombre, edad FROM usuarios")
    resultados = cursor.fetchall()
    cursor.close()
    connection.close()
    return render_template("usuarios.html", usuarios=resultados)


if __name__ == "__main__":
    # 0.0.0.0 permite recibir conexiones desde fuera del contenedor (puerto 5000).
    app.run(host="0.0.0.0")
