import json

from django.test import TestCase

from .models import Pedido, Producto
from .recomendador import cargar_modelos


class CatalogoApiTests(TestCase):
    @classmethod
    def setUpTestData(cls):
        cls.producto = Producto.objects.create(
            nombre="Cafe de prueba",
            origen="Oaxaca, Mexico",
            proceso="Lavado",
            perfil_sabor="frutal",
            tueste="claro",
            notas="Durazno y miel.",
            precio="180.00",
            metodos_disponibles=["aeropress", "cold_brew", "espresso", "v60"],
            tamanos_disponibles=["chico", "mediano", "grande"],
        )

    def test_listar_catalogo_y_detalle(self):
        lista = self.client.get("/api/catalogo/")
        detalle = self.client.get(f"/api/catalogo/{self.producto.id}/")

        self.assertEqual(lista.status_code, 200)
        self.assertEqual(len(lista.json()["productos"]), 1)
        self.assertEqual(detalle.json()["nombre"], "Cafe de prueba")

    def test_recomendacion_entrenada_se_guarda_y_se_recupera_por_folio(self):
        cargar_modelos.cache_clear()
        response = self.client.post(
            "/api/recomendaciones/",
            data=json.dumps(
                {
                    "producto_id": self.producto.id,
                    "intensidad": "media",
                    "temperatura": "fria",
                    "con_leche": False,
                }
            ),
            content_type="application/json",
        )

        self.assertEqual(response.status_code, 201, response.content)
        pedido = response.json()
        self.assertEqual(pedido["recomendacion"]["metodo"]["recomendado"], "cold_brew")
        self.assertFalse(pedido["recomendacion"]["metodo"]["corregido_por_reglas"])
        self.assertEqual(Pedido.objects.count(), 1)

        lista_pedidos = self.client.get("/api/pedidos/")
        self.assertEqual(lista_pedidos.status_code, 200)
        self.assertEqual(len(lista_pedidos.json()["pedidos"]), 1)
        self.assertEqual(lista_pedidos.json()["pedidos"][0]["folio"], pedido["folio"])
        self.assertEqual(
            lista_pedidos.json()["pedidos"][0]["producto"]["nombre"],
            self.producto.nombre,
        )

        seguimiento = self.client.get(f"/api/pedidos/{pedido['folio'].lower()}/")
        self.assertEqual(seguimiento.status_code, 200)
        self.assertEqual(seguimiento.json()["folio"], pedido["folio"])

    def test_regla_corrige_metodo_que_no_ofrece_el_producto(self):
        self.producto.metodos_disponibles = ["aeropress"]
        self.producto.save(update_fields=["metodos_disponibles"])

        response = self.client.post(
            "/api/recomendaciones/",
            data=json.dumps(
                {
                    "producto_id": self.producto.id,
                    "intensidad": "media",
                    "temperatura": "caliente",
                    "con_leche": False,
                }
            ),
            content_type="application/json",
        )

        self.assertEqual(response.status_code, 201, response.content)
        metodo = response.json()["recomendacion"]["metodo"]
        self.assertEqual(metodo["sugerido_por_modelo"]["valor"], "v60")
        self.assertEqual(metodo["recomendado"], "aeropress")
        self.assertTrue(metodo["corregido_por_reglas"])
        self.assertIn("no está disponible", metodo["motivo_regla"])
        alternativa_v60 = next(
            opcion for opcion in metodo["ranking"] if opcion["opcion"] == "v60"
        )
        self.assertFalse(alternativa_v60["disponible"])

    def test_entradas_invalidas_no_crean_pedido(self):
        response = self.client.post(
            "/api/recomendaciones/",
            data=json.dumps(
                {
                    "producto_id": self.producto.id + 0.5,
                    "intensidad": "extrema",
                }
            ),
            content_type="application/json",
        )

        self.assertEqual(response.status_code, 400)
        self.assertIn("producto_id", response.json()["campos"])
        self.assertEqual(Pedido.objects.count(), 0)
