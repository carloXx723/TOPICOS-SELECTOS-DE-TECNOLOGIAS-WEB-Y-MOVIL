from .models import Pedido, Producto


class ProductoRepository:
    @staticmethod
    def listar_activos():
        return Producto.objects.filter(activo=True)

    @staticmethod
    def obtener_activo(producto_id):
        return Producto.objects.filter(id=producto_id, activo=True).first()


class PedidoRepository:
    @staticmethod
    def crear(folio, producto, entradas, recomendacion):
        return Pedido.objects.create(
            folio=folio,
            producto=producto,
            entradas=entradas,
            recomendacion=recomendacion,
        )

    @staticmethod
    def obtener_por_folio(folio):
        return Pedido.objects.select_related("producto").filter(folio=folio).first()

    @staticmethod
    def listar_recientes(limite=50):
        return Pedido.objects.select_related("producto").order_by("-creado_en")[:limite]
