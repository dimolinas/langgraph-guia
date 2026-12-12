# Guía 4 · Memoria y permiso

Un asistente que escribe un correo y **pregunta antes de enviarlo**. El correo llega a Mailpit, una bandeja de pruebas que guarda
los mensajes y no los entrega a nadie: nada sale de tu computador.

Aprenderás a darle memoria a un grafo (`checkpointer` e **hilos**), a pausarlo hasta que una persona responda (`interrupt`) y a
continuar después (`Command(resume=...)`).

## Cómo ejecutarla

Con Docker y Ollama abiertos, y el modelo descargado (`ollama pull gpt-oss:20b`), desde esta carpeta:

```sh
docker compose up
```

Abre <http://localhost:8804> y ejecuta las celdas en orden con <kbd>Shift</kbd> + <kbd>Enter</kbd>. La bandeja de
correo está en <http://localhost:8814>. Para terminar,
presiona <kbd>Ctrl</kbd> + <kbd>C</kbd> en la terminal.

Usamos un modelo libre que corre en tu propio computador. Si tu computador no puede con él, mira
[qué otras opciones hay](../README.md#los-modelos).

## El grafo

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

`ask_permission` solo pregunta. El envío vive en otro nodo, `send`, al que solo se llega con un «sí».

## Qué mirar

- La sección 3: el mismo correo sale dos veces cuando el nodo lo envía antes de preguntar.
- La sección 4: con «no», la bandeja queda vacía.
- La sección 5: un grafo nuevo, que no ha ejecutado nada, encuentra el correo esperando donde quedó.
- Las respuestas («sí», «no» o un cambio) son variables: cámbialas y ejecuta la celda otra vez.

## Si algo falla

- **No conecta con el modelo:** abre Ollama y comprueba con `ollama list` que el modelo está descargado. Solo lo probamos en
  Mac; en Linux hay que permitir que Ollama atienda a los contenedores (lo explica su
  [documentación](https://docs.ollama.com/faq)).
- **La primera respuesta tarda:** Ollama está cargando el modelo en memoria. Las siguientes son rápidas.
- **El puerto 8814 está ocupado:** usa otro con `MAIL_PORT=8815 docker compose up`. La dirección de la bandeja cambia con él.
- **Quieres empezar de cero:** borra la carpeta `data/`, donde se guarda la memoria.
