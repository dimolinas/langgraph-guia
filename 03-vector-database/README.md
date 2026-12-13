# Guía 3 · Base vectorial

Esta guía construye un asistente que responde preguntas sobre un café ficticio e indica de qué texto proviene cada dato.
Almacena 20 textos breves en Weaviate, una base de datos vectorial, y los busca por su significado y no por las palabras
exactas.

Presenta el concepto de **vector** de un texto, la técnica **RAG** (primero se buscan los textos pertinentes y después se
responde con ellos) y la forma en que un grafo revisa los resultados y corrige su propia búsqueda.

## Ejecución

Con Docker y Ollama en ejecución y los dos modelos descargados (`ollama pull gpt-oss:20b` y `ollama pull embeddinggemma`),
desde esta carpeta:

```sh
docker compose up
```

El notebook queda disponible en <http://localhost:8803>. Las celdas se ejecutan en orden con <kbd>Shift</kbd> +
<kbd>Enter</kbd>, y la guía se detiene con <kbd>Ctrl</kbd> + <kbd>C</kbd> en la terminal.

Ambos modelos se ejecutan en el propio equipo. El README principal detalla sus
[licencias](../README.md#licencias-de-los-modelos), los [requisitos de hardware](../README.md#requisitos-de-hardware) y las
[alternativas](../README.md#alternativas-si-el-equipo-no-cumple-los-requisitos) para los equipos que no los cumplen.

## Estructura del grafo

```mermaid
flowchart TD
    inicio([inicio]) --> search
    search --> review
    review -. "responden la pregunta" .-> answer
    review -. "no la responden" .-> rephrase
    review -. "tampoco en el segundo intento" .-> not_found
    rephrase --> search
    answer --> fin([fin])
    not_found --> fin
```

`search` devuelve siempre los tres textos más cercanos, aunque no contengan la respuesta. Por esa razón, `review` los lee y
decide.

## Aspectos por observar

- Sección 3: dos frases sobre el mismo asunto quedan próximas aunque utilicen palabras distintas.
- Sección 5: una búsqueda sobre un tema ausente de los textos también devuelve tres resultados.
- Sección 7: tres preguntas que siguen tres recorridos diferentes.
- Sección 8: la variable `MY_QUESTION` permite formular otras preguntas.

## Solución de problemas

- **No hay conexión con el modelo:** verificar que Ollama esté en ejecución y que el modelo aparezca en `ollama list`. Las
  guías se verificaron solo en macOS; en Linux es necesario permitir que Ollama atienda a los contenedores, como explica su
  [documentación](https://docs.ollama.com/faq).
- **La primera respuesta tarda:** Ollama carga el modelo en memoria la primera vez. Las respuestas siguientes son más
  rápidas.
- **No se encuentra `embeddinggemma`:** el modelo se descarga con `ollama pull embeddinggemma`.
