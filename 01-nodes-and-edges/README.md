# Guía 1 · Nodos y aristas

Un contestador de mensajes para una panadería inventada. Empieza con un grafo de dos nodos y termina con un modelo que
clasifica cada mensaje (saludo, pregunta o queja) y lo manda por el camino que le corresponde.

Aprenderás qué es el **estado**, un **nodo**, una **arista** y una **arista condicional**, y por qué el código dibuja los
caminos posibles mientras el modelo solo escoge uno.

## Cómo ejecutarla

Con Docker y Ollama abiertos, y el modelo descargado (`ollama pull gpt-oss:20b`), desde esta carpeta:

```sh
docker compose up
```

Abre <http://localhost:8801> y ejecuta las celdas en orden con <kbd>Shift</kbd> + <kbd>Enter</kbd>. Para terminar,
presiona <kbd>Ctrl</kbd> + <kbd>C</kbd> en la terminal.

Usamos un modelo libre que corre en tu propio computador. Si tu computador no puede con él, mira
[qué otras opciones hay](../README.md#los-modelos).

## El grafo

```mermaid
flowchart TD
    inicio([inicio]) --> classify
    classify -.-> answer_greeting
    classify -.-> answer_question
    classify -.-> answer_complaint
    answer_greeting --> fin([fin])
    answer_question --> fin
    answer_complaint --> fin
```

Las flechas punteadas son la arista condicional: en cada mensaje se toma una.

## Qué mirar

- Lo que devuelve cada nodo: solo las claves que cambió, no el estado completo.
- La sección 2: una arista condicional sin modelo, solo con un `if`.
- La sección 4: `stream` muestra qué devolvió cada nodo y en qué orden.
- Cambia los mensajes de prueba y ejecuta la celda otra vez.

## Si algo falla

- **No conecta con el modelo:** abre Ollama y comprueba con `ollama list` que el modelo está descargado. Solo lo probamos en
  Mac; en Linux hay que permitir que Ollama atienda a los contenedores (lo explica su
  [documentación](https://docs.ollama.com/faq)).
- **La primera respuesta tarda:** Ollama está cargando el modelo en memoria. Las siguientes son rápidas.
- **Los dibujos no aparecen:** se ven en JupyterLab. GitHub no muestra los que están guardados en el notebook.
