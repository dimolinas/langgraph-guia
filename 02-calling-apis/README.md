# Guía 2 · Llamar APIs

Esta guía construye un asistente que responde preguntas como «¿Necesito paraguas mañana en Bogotá?». El modelo no conoce el
pronóstico del clima, por lo que solicita dos herramientas: una obtiene las coordenadas de la ciudad y la otra consulta su
pronóstico en Open-Meteo, un servicio gratuito que no requiere clave.

Presenta el concepto de **herramienta**, el **ciclo** de un agente y la forma de limitar sus pasos (`recursion_limit`) y de
reintentar las operaciones que fallan (`RetryPolicy`).

## Ejecución

Con Docker y Ollama en ejecución y el modelo descargado (`ollama pull gpt-oss:20b`), desde esta carpeta:

```sh
docker compose up
```

El notebook queda disponible en <http://localhost:8802>. Las celdas se ejecutan en orden con <kbd>Shift</kbd> +
<kbd>Enter</kbd>, y la guía se detiene con <kbd>Ctrl</kbd> + <kbd>C</kbd> en la terminal.

El modelo es libre y se ejecuta en el propio equipo. El README principal detalla los [requisitos de
hardware](../README.md#requisitos-de-hardware) y las
[alternativas](../README.md#alternativas-si-el-equipo-no-cumple-los-requisitos) para los equipos que no los cumplen.

## Estructura del grafo

```mermaid
flowchart TD
    inicio([inicio]) --> model
    model -. "solicita una herramienta" .-> tools
    tools --> model
    model -. "tiene la respuesta" .-> fin([fin])
```

`model` consulta al modelo de lenguaje. `tools` ejecuta las herramientas que este solicita y le devuelve el resultado.

## Aspectos por observar

- Sección 4: el modelo solicita primero `find_city` y después `get_forecast`, porque necesita las coordenadas. Si la pregunta
  incluye dos ciudades, el ciclo se repite más veces.
- Sección 5: un grafo que no termina por sí mismo, detenido por `recursion_limit`.
- Sección 6: un nodo que falla dos veces y se completa en el tercer intento.

## Solución de problemas

- **No hay conexión con el modelo:** verificar que Ollama esté en ejecución y que el modelo aparezca en `ollama list`. Las
  guías se verificaron solo en macOS; en Linux es necesario permitir que Ollama atienda a los contenedores, como explica su
  [documentación](https://docs.ollama.com/faq).
- **La primera respuesta tarda:** Ollama carga el modelo en memoria la primera vez. Las respuestas siguientes son más
  rápidas.
- **Error de red al consultar el clima:** la guía requiere conexión a internet. Basta con ejecutar la celda de nuevo.
