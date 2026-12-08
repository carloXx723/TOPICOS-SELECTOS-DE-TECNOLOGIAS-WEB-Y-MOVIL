from django.urls import path

from . import views


urlpatterns = [
    path("catalogo/", views.catalogo, name="catalogo"),
    path("catalogo/<int:producto_id>/", views.detalle_producto, name="detalle_producto"),
    path("recomendaciones/", views.crear_recomendacion, name="crear_recomendacion"),
    path("pedidos/", views.listar_pedidos, name="listar_pedidos"),
    path("pedidos/<str:folio>/", views.buscar_pedido, name="buscar_pedido"),
]
