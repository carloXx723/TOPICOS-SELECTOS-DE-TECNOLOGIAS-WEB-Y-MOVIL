from django.db import models


class Producto(models.Model):
    nombre = models.CharField(max_length=100, unique=True)
    origen = models.CharField(max_length=100)
    proceso = models.CharField(max_length=80)
    perfil_sabor = models.CharField(max_length=30)
    tueste = models.CharField(max_length=20)
    notas = models.TextField()
    precio = models.DecimalField(max_digits=7, decimal_places=2)
    metodos_disponibles = models.JSONField(default=list)
    tamanos_disponibles = models.JSONField(default=list)
    activo = models.BooleanField(default=True)

    class Meta:
        ordering = ["nombre"]

    def __str__(self):
        return self.nombre


class Pedido(models.Model):
    folio = models.CharField(max_length=12, unique=True)
    producto = models.ForeignKey(Producto, on_delete=models.PROTECT)
    entradas = models.JSONField()
    recomendacion = models.JSONField()
    creado_en = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-creado_en"]

    def __str__(self):
        return self.folio
