# Guía 1 · Nodos y aristas

Esta guía construye un sistema que responde los mensajes de una panadería ficticia. Parte de un grafo de dos nodos y llega a
uno en el que un modelo de lenguaje clasifica cada mensaje (saludo, pregunta o queja) y el grafo lo dirige al nodo
correspondiente.

Presenta los conceptos de **estado**, **nodo**, **arista** y **arista condicional**, y muestra por qué el código define los
caminos posibles mientras el modelo solo elige uno de ellos.

## Ejecución

Con Docker y Ollama en ejecución y el modelo descargado (`ollama pull gpt-oss:20b`), desde esta carpeta:

```sh
docker compose up
```

El notebook queda disponible en <http://localhost:8801>. Las celdas se ejecutan en orden con <kbd>Shift</kbd> +
<kbd>Enter</kbd>, y la guía se detiene con <kbd>Ctrl</kbd> + <kbd>C</kbd> en la terminal.

El modelo es libre y se ejecuta en el propio equipo. El README principal detalla los [requisitos de
hardware](../README.md#requisitos-de-hardware) y las
[alternativas](../README.md#alternativas-si-el-equipo-no-cumple-los-requisitos) para los equipos que no los cumplen.

## Estructura del grafo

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

Las flechas punteadas representan la arista condicional: con cada mensaje se sigue una sola.

## Aspectos por observar

- El valor que devuelve cada nodo: solo las claves que modificó, no el estado completo.
- Sección 2: una arista condicional sin modelo, basada únicamente en un `if`.
- Sección 4: `stream` muestra qué devolvió cada nodo y en qué orden.
- Los mensajes de prueba pueden modificarse para observar cómo cambia el recorrido.

## Solución de problemas

- **No hay conexión con el modelo:** verificar que Ollama esté en ejecución y que el modelo aparezca en `ollama list`. Las
  guías se verificaron solo en macOS; en Linux es necesario permitir que Ollama atienda a los contenedores, como explica su
  [documentación](https://docs.ollama.com/faq).
- **La primera respuesta tarda:** Ollama carga el modelo en memoria la primera vez. Las respuestas siguientes son más
  rápidas.
- **Los diagramas no aparecen:** se muestran en JupyterLab. GitHub no representa los que están guardados en el notebook.
