import csv
from pathlib import Path

import joblib
from sklearn.ensemble import RandomForestClassifier
from sklearn.feature_extraction import DictVectorizer
from sklearn.metrics import accuracy_score
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline

from cafeteria.ml.generar_dataset import DESTINO, generar


CARPETA_MODELOS = Path(__file__).resolve().parents[1] / "modelos"
CAMPOS_ENTRADA = [
    "perfil_sabor",
    "tueste",
    "intensidad",
    "temperatura",
    "con_leche",
]


def leer_dataset():
    if not DESTINO.exists():
        generar()
    with DESTINO.open(newline="", encoding="utf-8") as archivo:
        filas = list(csv.DictReader(archivo))
    entradas = [{campo: fila[campo] for campo in CAMPOS_ENTRADA} for fila in filas]
    return entradas, filas


def entrenar_clasificador(entradas, etiquetas):
    x_entrenamiento, x_prueba, y_entrenamiento, y_prueba = train_test_split(
        entradas,
        etiquetas,
        test_size=0.25,
        random_state=42,
        stratify=etiquetas,
    )
    modelo = Pipeline(
        [
            ("vectorizador", DictVectorizer(sparse=False)),
            (
                "clasificador",
                RandomForestClassifier(
                    n_estimators=120,
                    min_samples_leaf=2,
                    class_weight="balanced",
                    random_state=42,
                ),
            ),
        ]
    )
    modelo.fit(x_entrenamiento, y_entrenamiento)
    return modelo, accuracy_score(y_prueba, modelo.predict(x_prueba))


def main():
    entradas, filas = leer_dataset()
    modelo_metodo, exactitud_metodo = entrenar_clasificador(
        entradas, [fila["metodo"] for fila in filas]
    )
    modelo_tamano, exactitud_tamano = entrenar_clasificador(
        entradas, [fila["tamano"] for fila in filas]
    )

    CARPETA_MODELOS.mkdir(parents=True, exist_ok=True)
    joblib.dump(
        {
            "metodo": modelo_metodo,
            "tamano": modelo_tamano,
            "metricas": {
                "exactitud_metodo": round(float(exactitud_metodo), 4),
                "exactitud_tamano": round(float(exactitud_tamano), 4),
            },
        },
        CARPETA_MODELOS / "recomendador.joblib",
    )
    print(f"Exactitud método (prueba): {exactitud_metodo:.3f}")
    print(f"Exactitud tamaño (prueba): {exactitud_tamano:.3f}")
    print(f"Modelo guardado en {CARPETA_MODELOS / 'recomendador.joblib'}")


if __name__ == "__main__":
    main()
