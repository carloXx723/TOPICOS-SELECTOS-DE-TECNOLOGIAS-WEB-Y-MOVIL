# Proyecto 1 — Recomendador para cafetería de especialidad

Aplicación individual con Django, SQLite y Flutter. El backend recomienda método
de preparación y tamaño, aplica reglas del catálogo y guarda la solicitud con folio.
Flutter consume únicamente la API JSON.

## Decisiones iniciales del dominio

- Entradas: perfil y tueste del café seleccionado, intensidad, temperatura y si se
  desea leche.
- Salidas del modelo: método de preparación y tamaño (`8`, `12` o `16 oz`).
- Reglas: se respeta la disponibilidad de métodos y tamaños de cada producto; las
  bebidas frías priorizan cold brew, las bebidas calientes con leche priorizan
  espresso y espresso no ofrece el tamaño grande.
- Los datos y las etiquetas actuales son **sintéticos para la demostración**. Deben
  revisarse con datos/criterios de la cafetería antes de presentar la recomendación
  como una preferencia real de consumidores.
- La exactitud reportada evalúa si el modelo reproduce las etiquetas sintéticas
  generadas por la política del ejemplo; no es una medición de satisfacción de clientes.

## Backend

Requiere Python y `venv`. En PowerShell:

```powershell
cd C:\Proyectos\paqueteria\proyecto1\backend
py -3.14 -m venv ..\.venv
..\.venv\Scripts\python.exe -m pip install -r requirements.txt
..\.venv\Scripts\python.exe -m cafeteria.ml.generar_dataset
..\.venv\Scripts\python.exe -m cafeteria.ml.entrenar
..\.venv\Scripts\python.exe manage.py makemigrations cafeteria
..\.venv\Scripts\python.exe manage.py migrate
..\.venv\Scripts\python.exe manage.py cargar_datos_demo
..\.venv\Scripts\python.exe manage.py runserver 0.0.0.0:8000
```

La app publica:

- `GET /api/catalogo/`
- `GET /api/catalogo/<id>/`
- `POST /api/recomendaciones/`
- `GET /api/pedidos/` (50 pedidos más recientes)
- `GET /api/pedidos/<folio>/`

Ejemplo de recomendación:

```json
{
  "producto_id": 1,
  "intensidad": "media",
  "temperatura": "fria",
  "con_leche": false
}
```

Entrenar guarda `cafeteria/modelos/recomendador.joblib` y muestra exactitud de
prueba para ambos objetivos. El archivo se regenera con el script, por lo que no
se versiona el binario. `db.sqlite3` también se genera localmente.
Con el dataset sintético actual se obtuvo exactitud `1.000` para método y tamaño;
esta cifra solo indica que el modelo reproduce las etiquetas de ejemplo.

Pruebas:

```powershell
..\.venv\Scripts\python.exe manage.py test cafeteria
```

## Ejecutar la aplicación

### Backend y frontend en navegador

1. Abre una terminal para el backend y déjala ejecutándose:

   ```powershell
   cd C:\Proyectos\paqueteria\proyecto1\backend
   ..\.venv\Scripts\python.exe manage.py runserver 0.0.0.0:8000
   ```

2. Abre otra terminal para Flutter. La primera vez, descarga las dependencias; luego
   inicia la app en Edge:

   ```powershell
   cd C:\Proyectos\paqueteria\proyecto1\app_flutter
   flutter pub get
   flutter run -d edge --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
   ```

### Backend y frontend en Android Studio

1. Abre `C:\Proyectos\paqueteria\proyecto1\app_flutter` en Android Studio.
2. Inicia el emulador desde **Tools > Device Manager**.
3. En la terminal integrada de Android Studio, inicia Django y deja esa terminal
   ejecutándose:

   ```powershell
   cd C:\Proyectos\paqueteria\proyecto1\backend
   ..\.venv\Scripts\python.exe manage.py runserver 0.0.0.0:8000
   ```

4. Abre una segunda terminal integrada. Descarga dependencias si es la primera vez,
   comprueba el ID del emulador y ejecuta Flutter:

   ```powershell
   cd C:\Proyectos\paqueteria\proyecto1\app_flutter
   flutter pub get
   flutter devices
   flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
   ```

   Si `flutter devices` muestra otro ID, reemplaza `emulator-5554`. La primera
   compilación Android puede tardar mientras instala el NDK.

Para un teléfono físico, reemplaza `10.0.2.2` con la IP local de la computadora
donde corre Django. El teléfono y la computadora deben estar en la misma red.

La pantalla permite ver el catálogo, personalizar una taza, consultar una
recomendación y su folio, y revisar pedidos realizados.

## Análisis de patrones web y móvil

| Patrón/decisión | Dónde aparece | Problema que evita |
|---|---|---|
| Front Controller | `backend/cafeteria_project/urls.py` y las vistas de `backend/cafeteria/` | Mantiene los puntos de entrada HTTP y su despacho en un lugar reconocible, en vez de dispersar rutas por la lógica de negocio. |
| Repository | `backend/cafeteria/repositories.py` (`ProductoRepository`, `PedidoRepository`) | Evita que las vistas JSON repitan consultas y escrituras ORM o queden acopladas a cómo se persiste cada entidad. |
| Servicio de dominio | `backend/cafeteria/recomendador.py` | Mantiene carga del `.joblib`, ranking y reglas fuera de las vistas; el comportamiento del recomendador puede probarse sin simular una petición HTTP. |
| Composición y separación de responsabilidades en Flutter | `app_flutter/lib/main.dart`, `app_flutter/lib/api_client.dart`, `app_flutter/lib/models.dart` | Separa pantallas, transporte HTTP y representación de datos; evita mezclar widgets con URLs, JSON y lógica de acceso a red. Es una separación inspirada en MVC, no una implementación estricta del MVC clásico. |

El recomendador actual usa un clasificador por salida y reglas de disponibilidad;
no se presenta como Strategy porque todavía no hay algoritmos intercambiables bajo
una misma interfaz. Las reglas son políticas del dominio y corrigen sugerencias
que el catálogo no puede ofrecer.

## Qué recomienda frente al ejemplo de clase

En lugar de elegir un medio de transporte para un paquete, el sistema recomienda
un método de preparación y un tamaño de bebida a partir del café elegido y las
preferencias del comprador. Las reglas verifican que la sugerencia corresponda a
lo que ese producto ofrece, y el backend registra la decisión con un folio.

Caso de corrección: para **El Mirador** (métodos disponibles: AeroPress, cold brew,
prensa francesa y V60), si el modelo sugiere espresso, las reglas lo descartan y
seleccionan el método disponible con mayor probabilidad restante. La respuesta
conserva la sugerencia y confianza originales, indica el método final y marca la
alternativa espresso como no disponible.
