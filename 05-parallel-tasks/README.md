# Guía 5 · Varias tareas a la vez

Esta guía construye un grafo que recomienda a qué ciudad viajar el fin de semana. Consulta **en paralelo** el pronóstico del
clima de varias ciudades, reúne los resultados y permite que el modelo elija según la preferencia indicada. El código
verifica que la ciudad elegida pertenezca a la lista.

Presenta la ejecución de tareas en paralelo con `Send`, la combinación de sus resultados mediante un **reductor** y el manejo
de una tarea que falla sin afectar a las demás.

## Ejecución

Con Docker y Ollama en ejecución y el modelo descargado (`ollama pull gpt-oss:20b`), desde esta carpeta:

```sh
docker compose up
```

El notebook queda disponible en <http://localhost:8805>. Las celdas se ejecutan en orden con <kbd>Shift</kbd> +
<kbd>Enter</kbd>, y la guía se detiene con <kbd>Ctrl</kbd> + <kbd>C</kbd> en la terminal.

El modelo es libre y se ejecuta en el propio equipo. El README principal detalla los [requisitos de
hardware](../README.md#requisitos-de-hardware) y las
[alternativas](../README.md#alternativas-si-el-equipo-no-cumple-los-requisitos) para los equipos que no los cumplen.

## Estructura del grafo

```mermaid
flowchart TD
    inicio([inicio]) -. "una tarea por ciudad" .-> check_city
    check_city --> recommend
    recommend --> fin([fin])
```

El grafo tiene un solo nodo `check_city`: las tareas se crean durante la ejecución, una por ciudad. `recommend` espera a que
todas terminen.

## Aspectos por observar

- Secciones 1 y 2: el error que se produce cuando dos tareas escriben en la misma clave y la forma en que el reductor lo
  resuelve.
- Sección 3: seis tareas de un segundo tardan seis segundos en secuencia y uno solo en paralelo.
- Sección 4: una tarea que falla, con manejo del error y sin él.
- Las ciudades (`CITIES`) y la preferencia (`PREFERENCE`) pueden modificarse.

## Solución de problemas

- **No hay conexión con el modelo:** verificar que Ollama esté en ejecución y que el modelo aparezca en `ollama list`. Las
  guías se verificaron solo en macOS; en Linux es necesario permitir que Ollama atienda a los contenedores, como explica su
  [documentación](https://docs.ollama.com/faq).
- **La primera respuesta tarda:** Ollama carga el modelo en memoria la primera vez. Las respuestas siguientes son más
  rápidas.
- **Todas las ciudades aparecen «sin datos»:** verificar la conexión a internet y ejecutar la celda de nuevo.
