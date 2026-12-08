from functools import lru_cache
from pathlib import Path

import joblib


ARCHIVO_MODELO = Path(__file__).resolve().parent / "modelos" / "recomendador.joblib"

METODOS = {
    "aeropress": "AeroPress",
    "cold_brew": "Cold brew",
    "espresso": "Espresso",
    "prensa_francesa": "Prensa francesa",
    "v60": "V60",
}

TAMANOS = {
    "chico": "Chico (8 oz)",
    "mediano": "Mediano (12 oz)",
    "grande": "Grande (16 oz)",
}


class ModeloNoDisponible(Exception):
    pass


class CatalogoIncompatible(Exception):
    pass


@lru_cache(maxsize=1)
def cargar_modelos():
    if not ARCHIVO_MODELO.is_file():
        raise ModeloNoDisponible(
            "No existe el modelo. Ejecuta python -m cafeteria.ml.entrenar desde backend."
        )
    try:
        return joblib.load(ARCHIVO_MODELO)
    except (OSError, EOFError, ValueError, ImportError) as error:
        raise ModeloNoDisponible(f"No se pudo cargar el modelo: {error}") from error


def _ranking(modelo, entradas):
    probabilidades = modelo.predict_proba([entradas])[0]
    return sorted(
        [
            {"opcion": str(clase), "confianza": round(float(probabilidad), 4)}
            for clase, probabilidad in zip(modelo.classes_, probabilidades)
        ],
        key=lambda item: item["confianza"],
        reverse=True,
    )


def _etiqueta(opcion):
    return METODOS.get(opcion) or TAMANOS.get(opcion) or opcion


def _resultado(ranking, disponibles, forzado=None, limite=None):
    ranking_presentado = [
        {
            **item,
            "disponible": (
                item["opcion"] in disponibles
                and (limite is None or item["opcion"] in limite)
            ),
        }
        for item in ranking
    ]
    permitidas = [
        item
        for item in ranking_presentado
        if item["opcion"] in disponibles
        and (limite is None or item["opcion"] in limite)
    ]
    if not permitidas:
        raise CatalogoIncompatible(
            "El producto no tiene opciones disponibles para estas preferencias."
        )

    original = ranking[0]
    final = next(
        (item for item in permitidas if item["opcion"] == forzado),
        permitidas[0],
    )
    corregido = final["opcion"] != original["opcion"]
    motivo = None
    if corregido:
        if forzado and final["opcion"] == forzado:
            motivo = f"Se aplicó la regla de compatibilidad: {forzado}."
        else:
            motivo = "La sugerencia del modelo no está disponible para este producto."

    return {
        "sugerido_por_modelo": {
            "valor": original["opcion"],
            "etiqueta": _etiqueta(original["opcion"]),
            "confianza": original["confianza"],
        },
        "recomendado": final["opcion"],
        "etiqueta": _etiqueta(final["opcion"]),
        "confianza_recomendacion": next(
            item["confianza"] for item in ranking if item["opcion"] == final["opcion"]
        ),
        "corregido_por_reglas": corregido,
        "motivo_regla": motivo,
        "ranking": ranking_presentado,
    }


def recomendar(producto, preferencias):
    modelos = cargar_modelos()
    entradas = {
        "perfil_sabor": producto.perfil_sabor,
        "tueste": producto.tueste,
        "intensidad": preferencias["intensidad"],
        "temperatura": preferencias["temperatura"],
        "con_leche": "si" if preferencias["con_leche"] else "no",
    }

    ranking_metodos = _ranking(modelos["metodo"], entradas)
    if preferencias["temperatura"] == "fria" and "cold_brew" in producto.metodos_disponibles:
        metodo_forzado = "cold_brew"
    elif (
        preferencias["con_leche"]
        and preferencias["temperatura"] == "caliente"
        and "espresso" in producto.metodos_disponibles
    ):
        metodo_forzado = "espresso"
    else:
        metodo_forzado = None

    metodo = _resultado(
        ranking_metodos,
        producto.metodos_disponibles,
        forzado=metodo_forzado,
    )

    ranking_tamanos = _ranking(modelos["tamano"], entradas)
    tamanos_permitidos = list(producto.tamanos_disponibles)
    if metodo["recomendado"] == "espresso":
        tamanos_permitidos = [
            tamano for tamano in tamanos_permitidos if tamano != "grande"
        ]
    tamano = _resultado(ranking_tamanos, tamanos_permitidos)

    return {
        "metodo": metodo,
        "tamano": tamano,
        "corregido_por_reglas": (
            metodo["corregido_por_reglas"] or tamano["corregido_por_reglas"]
        ),
    }
