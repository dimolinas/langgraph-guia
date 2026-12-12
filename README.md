# LangGraph en cinco guías

[LangGraph](https://docs.langchain.com/oss/python/langgraph/overview) es una librería de Python para armar programas con
modelos de lenguaje como un grafo: pasos (nodos) unidos por flechas (aristas). Estas guías enseñan a usarla con cinco
ejemplos pequeños. Cada una es un notebook interactivo: lees, ejecutas una celda, cambias un valor y la vuelves a ejecutar.

Solo necesitas saber lo básico de Python. Usamos **modelos libres** que corren en tu propio computador: no hay que pagar, ni
crear cuentas, ni pedir claves.

| Guía | Ejemplo | Qué aprendes |
|---|---|---|
| [1 · Nodos y aristas](01-nodes-and-edges) | Mensajes que llegan a una panadería | Estado, nodos, aristas y aristas condicionales |
| [2 · Llamar APIs](02-calling-apis) | ¿Necesito paraguas mañana en Bogotá? | Herramientas, ciclos y reintentos |
| [3 · Base vectorial](03-vector-database) | Preguntas sobre un café inventado | Buscar en documentos, corregir la búsqueda y citar |
| [4 · Memoria y permiso](04-memory-and-approval) | Un correo que no sale sin tu aprobación | Guardar el estado, pausar y continuar |
| [5 · Varias tareas a la vez](05-parallel-tasks) | ¿A qué ciudad viajo este fin de semana? | Trabajo en paralelo, resultados que se juntan y tareas que fallan |

Conviene seguir el orden, pero cada carpeta funciona por separado.

## Qué necesitas

- [Docker Desktop](https://docs.docker.com/get-started/get-docker/), abierto.
- [Ollama](https://ollama.com/download), abierto, con el modelo descargado:

  ```sh
  ollama pull gpt-oss:20b        # 13 GB; ocupa unos 13 GB de memoria mientras se usa
  ollama pull embeddinggemma     # solo para la guía 3
  ```
- Cerca de 1 GB de disco para las imágenes de Docker de las cinco guías, aparte de los modelos.
- Internet para las guías 2 y 5, que consultan el clima.

## Cómo empezar

Descarga las guías y arranca la primera:

```sh
git clone https://github.com/dimolinas/langgraph-guia.git
cd langgraph-guia/01-nodes-and-edges
docker compose up
```

Si no usas Git, elige **Code** → **Download ZIP** en la página del repositorio, descomprime el archivo y ejecuta
`docker compose up` dentro de la carpeta `01-nodes-and-edges`.

Abre <http://localhost:8801>. El notebook aparece listo: ejecuta cada celda con <kbd>Shift</kbd> + <kbd>Enter</kbd>.
Para terminar, presiona <kbd>Ctrl</kbd> + <kbd>C</kbd> en la terminal.

Las demás guías funcionan igual, cada una en su dirección: `8802`, `8803`, `8804` y `8805`. La primera vez tarda unos
minutos, porque Docker descarga lo que necesita. Lo que cambies en un notebook queda guardado en su carpeta.

## Los modelos

Las guías usan modelos libres, que cualquiera puede descargar: `gpt-oss:20b` para leer, decidir y escribir, y
`embeddinggemma` para buscar por significado en la guía 3. Los ejecuta Ollama en tu computador, así que lo que le escribes al
modelo no sale de ahí. `gpt-oss` tiene licencia Apache 2.0; `embeddinggemma`, la [licencia de
Gemma](https://ai.google.dev/gemma/terms) de Google, que también es gratuita pero pone algunas condiciones de uso.

**Si tu computador no puede con `gpt-oss:20b`**, prueba primero otro modelo libre más pequeño, también Apache 2.0:

```sh
ollama pull qwen3:8b
MODEL=qwen3:8b docker compose up                   # macOS y Linux
$env:MODEL="qwen3:8b"; docker compose up           # Windows (PowerShell)
```

Ocupa unos 6 GB de memoria y las cinco guías corren con él. Se equivoca más, sobre todo en la guía 3, donde a veces inventa la
respuesta, así que algunas salidas no serán como las que describen los textos.

**La otra salida es la nube.** Groq y Amazon Bedrock ofrecen el mismo `gpt-oss-20b`, y LangGraph funciona igual con ellos. Hay
que instalar un paquete más en el `Dockerfile` de la guía, pasarle tus claves al contenedor y cambiar la definición de `llm` en
la primera celda de código:

| Servicio | Paquete | Cómo queda `llm` |
|---|---|---|
| [Groq](https://console.groq.com/docs/model/openai/gpt-oss-20b) | `langchain-groq` | `ChatGroq(model="openai/gpt-oss-20b", temperature=0)` |
| [Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/model-card-openai-gpt-oss-20b.html) | `langchain-aws` | `ChatBedrockConverse(model="openai.gpt-oss-20b-1:0", region_name="us-east-1", temperature=0)` |

A cambio necesitas una cuenta, hay límites de uso o un costo, y tus textos viajan a sus servidores. En una cuenta nueva de AWS,
además, el permiso para usar los modelos puede tardar. Nosotros seguimos con los modelos libres en local: todo lo que ves en las
guías salió de ahí, y las opciones en la nube no las ejecutamos.

## Cómo está armado

```mermaid
flowchart LR
  ollama["Ollama<br/>los modelos"]
  browser["Tu navegador"]
  subgraph docker["Docker"]
    jupyter["JupyterLab<br/>una imagen por guía"]
    weaviate[("Weaviate<br/>guía 3")]
    mail["Correo de prueba<br/>guía 4"]
  end
  apis["API del clima<br/>guías 2 y 5"]
  browser --> jupyter
  ollama <--> jupyter
  jupyter --> weaviate
  jupyter --> mail
  jupyter --> apis
```

Ollama queda fuera de Docker porque, en un Mac, los contenedores no pueden usar la tarjeta gráfica. Todo se publica solo en
tu computador, nunca en la red.

## Si algo falla

| Qué ves | Qué hacer |
|---|---|
| `Connection refused` al llamar al modelo | Abre Ollama |
| `model "gpt-oss:20b" not found` | Descárgalo con `ollama pull gpt-oss:20b` |
| `Cannot connect to the Docker daemon` | Abre Docker Desktop |
| `port is already allocated` | Esa guía ya está abierta en otra terminal: ciérrala con `docker compose down` |
| La primera respuesta tarda | Es normal: Ollama está cargando el modelo en memoria |

Probado en un Mac con Apple Silicon y 24 GB de memoria. En Linux, Ollama solo atiende por defecto a tu propio computador y
los contenedores no lo alcanzan; su [documentación](https://docs.ollama.com/faq) explica cómo cambiarlo. No lo hemos probado
en Linux ni en Windows.

## Comprobar las guías

```sh
./check.sh          # ejecuta los cinco notebooks de principio a fin
./check.sh 2        # solo la guía 2
```
