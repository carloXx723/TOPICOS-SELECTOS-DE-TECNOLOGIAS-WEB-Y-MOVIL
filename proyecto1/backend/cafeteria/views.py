import json
from json import JSONDecodeError
from uuid import uuid4

from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_http_methods

from .recomendador import (
    CatalogoIncompatible,
    ModeloNoDisponible,
    recomendar,
)
from .repositories import PedidoRepository, ProductoRepository


INTENSIDADES = {"suave", "media", "intensa"}
TEMPERATURAS = {"caliente", "fria"}


def _producto_json(producto):
    return {
        "id": producto.id,
        "nombre": producto.nombre,
        "origen": producto.origen,
        "proceso": producto.proceso,
        "perfil_sabor": producto.perfil_sabor,
        "tueste": producto.tueste,
        "notas": producto.notas,
        "precio": str(producto.precio),
        "metodos_disponibles": producto.metodos_disponibles,
        "tamanos_disponibles": producto.tamanos_disponibles,
    }


def _pedido_json(pedido):
    return {
        "folio": pedido.folio,
        "producto": _producto_json(pedido.producto),
        "entradas": pedido.entradas,
        "recomendacion": pedido.recomendacion,
        "creado_en": pedido.creado_en.isoformat(),
    }


@require_http_methods(["GET"])
def catalogo(request):
    productos = ProductoRepository.listar_activos()
    return JsonResponse({"productos": [_producto_json(p) for p in productos]})


@require_http_methods(["GET"])
def detalle_producto(request, producto_id):
    producto = ProductoRepository.obtener_activo(producto_id)
    if producto is None:
        return JsonResponse({"error": "No se encontró el producto."}, status=404)
    return JsonResponse(_producto_json(producto))


@csrf_exempt
@require_http_methods(["POST"])
def crear_recomendacion(request):
    try:
        data = json.loads(request.body)
    except (JSONDecodeError, UnicodeDecodeError):
        return JsonResponse({"error": "El cuerpo debe ser JSON válido."}, status=400)
    if not isinstance(data, dict):
        return JsonResponse({"error": "El cuerpo debe ser un objeto JSON."}, status=400)

    errores = {}
    producto_id = data.get("producto_id")
    try:
        if isinstance(producto_id, bool):
            raise ValueError
        if isinstance(producto_id, str):
            if not producto_id.isdecimal():
                raise ValueError
            producto_id = int(producto_id)
        elif not isinstance(producto_id, int):
            raise ValueError
    except (TypeError, ValueError):
        errores["producto_id"] = "Debe ser el identificador de un producto."

    intensidad = data.get("intensidad")
    if not isinstance(intensidad, str) or intensidad not in INTENSIDADES:
        errores["intensidad"] = f"Usa uno de estos valores: {', '.join(sorted(INTENSIDADES))}."

    temperatura = data.get("temperatura")
    if not isinstance(temperatura, str) or temperatura not in TEMPERATURAS:
        errores["temperatura"] = f"Usa uno de estos valores: {', '.join(sorted(TEMPERATURAS))}."

    con_leche = data.get("con_leche")
    if not isinstance(con_leche, bool):
        errores["con_leche"] = "Debe ser true o false."

    if errores:
        return JsonResponse({"error": "Entradas inválidas.", "campos": errores}, status=400)

    producto = ProductoRepository.obtener_activo(producto_id)
    if producto is None:
        return JsonResponse({"error": "No se encontró el producto."}, status=404)

    entradas = {
        "intensidad": intensidad,
        "temperatura": temperatura,
        "con_leche": con_leche,
    }
    try:
        resultado = recomendar(producto, entradas)
    except ModeloNoDisponible as error:
        return JsonResponse({"error": str(error)}, status=503)
    except CatalogoIncompatible as error:
        return JsonResponse({"error": str(error)}, status=409)

    folio = uuid4().hex[:10].upper()
    pedido = PedidoRepository.crear(folio, producto, entradas, resultado)
    return JsonResponse(_pedido_json(pedido), status=201)


@require_http_methods(["GET"])
def listar_pedidos(request):
    pedidos = PedidoRepository.listar_recientes()
    return JsonResponse({"pedidos": [_pedido_json(pedido) for pedido in pedidos]})


@require_http_methods(["GET"])
def buscar_pedido(request, folio):
    pedido = PedidoRepository.obtener_por_folio(folio.strip().upper())
    if pedido is None:
        return JsonResponse({"error": "No se encontró un pedido con ese folio."}, status=404)
    return JsonResponse(_pedido_json(pedido))
