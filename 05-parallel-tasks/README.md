# Guía 5 · Varias tareas a la vez

¿A qué ciudad viajo este fin de semana? El grafo consulta el clima de varias ciudades **al mismo tiempo**, junta los resultados y
deja que el modelo elija según lo que prefieras. El código comprueba que la ciudad elegida esté en la lista.

Aprenderás a lanzar tareas en paralelo con `Send`, a juntar lo que devuelven con un **reductor** y a que una tarea que falla no
tumbe a las demás.

## Cómo ejecutarla

Con Docker y Ollama abiertos, y el modelo descargado (`ollama pull gpt-oss:20b`), desde esta carpeta:

```sh
docker compose up
```

Abre <http://localhost:8805> y ejecuta las celdas en orden con <kbd>Shift</kbd> + <kbd>Enter</kbd>. Para terminar,
presiona <kbd>Ctrl</kbd> + <kbd>C</kbd> en la terminal.

Usamos un modelo libre que corre en tu propio computador. Si tu computador no puede con él, mira
[qué otras opciones hay](../README.md#los-modelos).

## El grafo

```mermaid
flowchart TD
    inicio([inicio]) -. "una tarea por ciudad" .-> check_city
    check_city --> recommend
    recommend --> fin([fin])
```

Hay un solo nodo `check_city`: las tareas se crean al ejecutar, una por ciudad. `recommend` espera a que terminen todas.

## Qué mirar

- La sección 1: el error que sale cuando dos tareas escriben en la misma clave, y cómo lo arregla el reductor en la 2.
- La sección 3: seis tareas de un segundo tardan seis segundos una por una y uno solo en paralelo.
- La sección 4: una tarea que falla, con protección y sin ella.
- Cambia las ciudades (`CITIES`) y la preferencia (`PREFERENCE`).

## Si algo falla

- **No conecta con el modelo:** abre Ollama y comprueba con `ollama list` que el modelo está descargado. Solo lo probamos en
  Mac; en Linux hay que permitir que Ollama atienda a los contenedores (lo explica su
  [documentación](https://docs.ollama.com/faq)).
- **La primera respuesta tarda:** Ollama está cargando el modelo en memoria. Las siguientes son rápidas.
- **Todas las ciudades salen «sin datos»:** revisa tu conexión a internet y ejecuta la celda otra vez.
