import csv
import itertools
from pathlib import Path


DESTINO = Path(__file__).resolve().parent / "datos_recomendacion.csv"
PERFILES = ["chocolate", "floral", "frutal", "nuez"]
TUESTE = ["claro", "medio", "oscuro"]
INTENSIDAD = ["suave", "media", "intensa"]
TEMPERATURA = ["caliente", "fria"]
LECHE = ["no", "si"]


def etiquetar(perfil, tueste, intensidad, temperatura, con_leche):
    if temperatura == "fria":
        metodo = "cold_brew"
    elif con_leche == "si":
        metodo = "espresso"
    elif perfil in {"frutal", "floral"} and tueste == "claro":
        metodo = "v60"
    elif intensidad == "intensa" or tueste == "oscuro":
        metodo = "prensa_francesa"
    else:
        metodo = "aeropress"

    if intensidad == "intensa":
        tamano = "chico"
    elif temperatura == "fria" and intensidad == "suave":
        tamano = "grande"
    else:
        tamano = "mediano"
    return metodo, tamano


def generar():
    filas = []
    combinaciones = itertools.product(
        PERFILES, TUESTE, INTENSIDAD, TEMPERATURA, LECHE
    )
    for perfil, tueste, intensidad, temperatura, con_leche in combinaciones:
        metodo, tamano = etiquetar(perfil, tueste, intensidad, temperatura, con_leche)
        filas.append(
            {
                "perfil_sabor": perfil,
                "tueste": tueste,
                "intensidad": intensidad,
                "temperatura": temperatura,
                "con_leche": con_leche,
                "metodo": metodo,
                "tamano": tamano,
            }
        )

    with DESTINO.open("w", newline="", encoding="utf-8") as archivo:
        escritor = csv.DictWriter(archivo, fieldnames=filas[0].keys())
        escritor.writeheader()
        escritor.writerows(filas)
    return len(filas)


if __name__ == "__main__":
    print(f"Dataset sintético generado: {generar()} ejemplos en {DESTINO}")
