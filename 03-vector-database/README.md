# Guía 3 · Base vectorial

Un asistente que responde preguntas sobre un café inventado y dice de qué texto sacó cada dato. Guarda 20 textos cortos en
Weaviate, una base vectorial, y los busca por su significado y no por las palabras exactas.

Aprenderás qué es el **vector** de un texto, qué es **RAG** (buscar primero y responder después) y cómo un grafo revisa lo que
encontró y corrige su propia búsqueda.

## Cómo ejecutarla

Con Docker y Ollama abiertos, y los dos modelos descargados (`ollama pull gpt-oss:20b` y `ollama pull embeddinggemma`), desde esta carpeta:

```sh
docker compose up
```

Abre <http://localhost:8803> y ejecuta las celdas en orden con <kbd>Shift</kbd> + <kbd>Enter</kbd>. Para terminar,
presiona <kbd>Ctrl</kbd> + <kbd>C</kbd> en la terminal.

Usamos un modelo libre que corre en tu propio computador. Si tu computador no puede con él, mira
[qué otras opciones hay](../README.md#los-modelos).

## El grafo

```mermaid
flowchart TD
    inicio([inicio]) --> search
    search --> review
    review -. "responden la pregunta" .-> answer
    review -. "no la responden" .-> rephrase
    review -. "la segunda vez tampoco" .-> not_found
    rephrase --> search
    answer --> fin([fin])
    not_found --> fin
```

`search` trae siempre los tres textos más cercanos, respondan o no. Por eso `review` los lee y decide.

## Qué mirar

- La sección 3: dos frases que hablan de lo mismo quedan cerca aunque usen palabras distintas.
- La sección 5: busca algo que no esté en los textos; la base vectorial devuelve tres de todas formas.
- La sección 7: tres preguntas que toman tres caminos.
- La sección 8: escribe tu pregunta en `MY_QUESTION` y ejecuta la celda otra vez.

## Si algo falla

- **No conecta con el modelo:** abre Ollama y comprueba con `ollama list` que el modelo está descargado. Solo lo probamos en
  Mac; en Linux hay que permitir que Ollama atienda a los contenedores (lo explica su
  [documentación](https://docs.ollama.com/faq)).
- **La primera respuesta tarda:** Ollama está cargando el modelo en memoria. Las siguientes son rápidas.
- **Dice que no encuentra `embeddinggemma`:** descárgalo con `ollama pull embeddinggemma`.
