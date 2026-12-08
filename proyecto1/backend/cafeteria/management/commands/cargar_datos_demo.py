from django.core.management.base import BaseCommand

from cafeteria.models import Producto


PRODUCTOS = [
    {
        "nombre": "Finca La Esperanza",
        "origen": "Chiapas, México",
        "proceso": "Lavado",
        "perfil_sabor": "chocolate",
        "tueste": "medio",
        "notas": "Cacao, piloncillo y naranja.",
        "precio": "185.00",
        "metodos_disponibles": ["aeropress", "cold_brew", "espresso", "prensa_francesa", "v60"],
        "tamanos_disponibles": ["chico", "mediano", "grande"],
    },
    {
        "nombre": "El Mirador",
        "origen": "Huila, Colombia",
        "proceso": "Honey",
        "perfil_sabor": "frutal",
        "tueste": "claro",
        "notas": "Mandarina, miel y frutos rojos.",
        "precio": "210.00",
        "metodos_disponibles": ["aeropress", "cold_brew", "prensa_francesa", "v60"],
        "tamanos_disponibles": ["chico", "mediano", "grande"],
    },
    {
        "nombre": "Nube de Acatenango",
        "origen": "Sacatepéquez, Guatemala",
        "proceso": "Natural",
        "perfil_sabor": "floral",
        "tueste": "claro",
        "notas": "Jazmín, durazno y cacao ligero.",
        "precio": "225.00",
        "metodos_disponibles": ["aeropress", "cold_brew", "prensa_francesa", "v60"],
        "tamanos_disponibles": ["chico", "mediano", "grande"],
    },
    {
        "nombre": "Serra do Caparao",
        "origen": "Minas Gerais, Brasil",
        "proceso": "Natural",
        "perfil_sabor": "nuez",
        "tueste": "oscuro",
        "notas": "Avellana, chocolate amargo y caramelo.",
        "precio": "195.00",
        "metodos_disponibles": ["aeropress", "cold_brew", "espresso", "prensa_francesa"],
        "tamanos_disponibles": ["chico", "mediano"],
    },
    {
        "nombre": "Bosque de Neblina",
        "origen": "Veracruz, México",
        "proceso": "Lavado",
        "perfil_sabor": "floral",
        "tueste": "medio",
        "notas": "Pera, caramelo y flores blancas.",
        "precio": "205.00",
        "metodos_disponibles": ["aeropress", "cold_brew", "espresso", "prensa_francesa", "v60"],
        "tamanos_disponibles": ["chico", "mediano", "grande"],
    },
]


class Command(BaseCommand):
    help = "Carga o actualiza el catálogo de demostración de la cafetería."

    def handle(self, *args, **options):
        for datos in PRODUCTOS:
            nombre = datos["nombre"]
            Producto.objects.update_or_create(nombre=nombre, defaults=datos)
        self.stdout.write(self.style.SUCCESS(f"Catálogo cargado: {len(PRODUCTOS)} productos."))
