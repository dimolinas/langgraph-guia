# Guía 4 · Memoria y permiso

Esta guía construye un asistente que redacta un correo y **solicita autorización antes de enviarlo**. El mensaje llega a
Mailpit, una bandeja de prueba que almacena los correos sin entregarlos a ningún destinatario, de modo que nada sale del
equipo.

Presenta la memoria de un grafo (`checkpointer` e **hilos**), la pausa hasta que una persona responda (`interrupt`) y la
reanudación posterior (`Command(resume=...)`).

## Ejecución

Con Docker y Ollama en ejecución y el modelo descargado (`ollama pull gpt-oss:20b`), desde esta carpeta:

```sh
docker compose up
```

El notebook queda disponible en <http://localhost:8804> y la bandeja de correo, en <http://localhost:8814>. Las celdas se
ejecutan en orden con <kbd>Shift</kbd> + <kbd>Enter</kbd>, y la guía se detiene con <kbd>Ctrl</kbd> + <kbd>C</kbd> en la
terminal.

El modelo es libre y se ejecuta en el propio equipo. El README principal detalla los [requisitos de
hardware](../README.md#requisitos-de-hardware) y las
[alternativas](../README.md#alternativas-si-el-equipo-no-cumple-los-requisitos) para los equipos que no los cumplen.

## Estructura del grafo

```mermaid
flowchart TD
    inicio([inicio]) --> draft
    draft --> ask_permission
    ask_permission -. "sí" .-> send
    ask_permission -. "no" .-> cancel
    ask_permission -. "un cambio" .-> draft
    send --> fin([fin])
    cancel --> fin
```

`ask_permission` se limita a preguntar. El envío corresponde a otro nodo, `send`, al que solo se llega con una respuesta
afirmativa.

## Aspectos por observar

- Sección 3: el mismo correo se envía dos veces cuando el nodo lo envía antes de preguntar.
- Sección 4: con la respuesta «no», la bandeja permanece vacía.
- Sección 5: un grafo nuevo, que no ha ejecutado ningún paso, encuentra el correo en el punto en que quedó pendiente.
- Las respuestas («sí», «no» o un cambio) son variables que pueden modificarse para repetir la ejecución.

## Solución de problemas

- **No hay conexión con el modelo:** verificar que Ollama esté en ejecución y que el modelo aparezca en `ollama list`. Las
  guías se verificaron solo en macOS; en Linux es necesario permitir que Ollama atienda a los contenedores, como explica su
  [documentación](https://docs.ollama.com/faq).
- **La primera respuesta tarda:** Ollama carga el modelo en memoria la primera vez. Las respuestas siguientes son más
  rápidas.
- **El puerto 8814 está ocupado:** puede utilizarse otro con `MAIL_PORT=8815 docker compose up`. La dirección de la bandeja
  cambia en consecuencia.
- **Reinicio de la memoria:** para comenzar de nuevo se elimina la carpeta `data/`, donde se guarda.
