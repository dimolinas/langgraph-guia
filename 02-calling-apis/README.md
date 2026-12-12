# Guía 2 · Llamar APIs

Un asistente que responde «¿Necesito paraguas mañana en Bogotá?». El modelo no sabe qué clima hará, así que pide dos
herramientas: una busca las coordenadas de la ciudad y la otra consulta su pronóstico en Open-Meteo, un servicio gratuito y sin
clave.

Aprenderás qué es una **herramienta**, cómo se arma el **ciclo** de un agente, y cómo se le ponen un límite de pasos
(`recursion_limit`) y reintentos (`RetryPolicy`).

## Cómo ejecutarla

Con Docker y Ollama abiertos, y el modelo descargado (`ollama pull gpt-oss:20b`), desde esta carpeta:

```sh
docker compose up
```

Abre <http://localhost:8802> y ejecuta las celdas en orden con <kbd>Shift</kbd> + <kbd>Enter</kbd>. Para terminar,
presiona <kbd>Ctrl</kbd> + <kbd>C</kbd> en la terminal.

Usamos un modelo libre que corre en tu propio computador. Si tu computador no puede con él, mira
[qué otras opciones hay](../README.md#los-modelos).

## El grafo

```mermaid
flowchart TD
    inicio([inicio]) --> model
    model -. "pide una herramienta" .-> tools
    tools --> model
    model -. "ya tiene la respuesta" .-> fin([fin])
```

`model` llama al modelo. `tools` ejecuta lo que el modelo pidió y le devuelve el resultado.

## Qué mirar

- La sección 4: el modelo pide `find_city` primero y `get_forecast` después, porque necesita las coordenadas. Prueba con dos
  ciudades y verás más vueltas.
- La sección 5: un grafo que nunca termina, detenido por `recursion_limit`.
- La sección 6: un nodo que falla dos veces y funciona a la tercera.

## Si algo falla

- **No conecta con el modelo:** abre Ollama y comprueba con `ollama list` que el modelo está descargado. Solo lo probamos en
  Mac; en Linux hay que permitir que Ollama atienda a los contenedores (lo explica su
  [documentación](https://docs.ollama.com/faq)).
- **La primera respuesta tarda:** Ollama está cargando el modelo en memoria. Las siguientes son rápidas.
- **Un error de red al consultar el clima:** ejecuta la celda otra vez. Hace falta internet.
