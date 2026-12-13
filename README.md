# LangGraph en cinco guías

[LangGraph](https://docs.langchain.com/oss/python/langgraph/overview) es una librería de Python para construir aplicaciones con
modelos de lenguaje. Cada aplicación se define como un grafo: un conjunto de pasos (nodos) unidos por transiciones (aristas).
Este repositorio presenta la librería mediante cinco ejemplos breves. Cada uno es un notebook interactivo de Jupyter, en el que
se pueden modificar los valores de una celda y volver a ejecutarla.

Solo se requieren conocimientos básicos de Python. Las guías utilizan **modelos libres** que se ejecutan en el propio equipo,
sin costo, sin registro y sin claves de acceso.

| Guía | Caso de uso | Conceptos |
|---|---|---|
| [1 · Nodos y aristas](01-nodes-and-edges) | Clasificación de los mensajes que recibe una panadería | Estado, nodos, aristas y aristas condicionales |
| [2 · Llamar APIs](02-calling-apis) | Consulta del pronóstico del clima para responder una pregunta | Herramientas, ciclos y reintentos |
| [3 · Base vectorial](03-vector-database) | Preguntas sobre los documentos de un café ficticio | Búsqueda por significado, corrección de la búsqueda y citas |
| [4 · Memoria y permiso](04-memory-and-approval) | Envío de un correo sujeto a la aprobación de una persona | Persistencia del estado, pausa y reanudación |
| [5 · Varias tareas a la vez](05-parallel-tasks) | Comparación del clima de varias ciudades para elegir un destino | Ejecución en paralelo, combinación de resultados y manejo de fallos |

Se recomienda seguir el orden propuesto, aunque cada carpeta funciona de forma independiente.

## Requisitos de hardware

El modelo de lenguaje es el componente más exigente. Para responder con rapidez debe caber completo en la memoria de la tarjeta
gráfica (GPU). En los Mac con Apple Silicon, la GPU utiliza la misma memoria del sistema.

| Modelo | Función | Descarga | Memoria en uso | Equipo recomendado |
|---|---|---|---|---|
| `gpt-oss:20b` | Modelo principal de las cinco guías | 13 GB | 13 GB | Mac con Apple Silicon y 24 GB de memoria, o PC con una GPU de 16 GB |
| `qwen3:8b` | Alternativa de menor tamaño | 5,2 GB | 6 GB | Mac con Apple Silicon y 16 GB de memoria, o PC con una GPU de 8 GB |
| `embeddinggemma` | Búsqueda por significado, solo en la guía 3 | 0,6 GB | 0,7 GB | Cualquiera de los anteriores; no requiere GPU |

- **Espacio en disco:** unos 20 GB libres para los modelos, Ollama, Docker y las imágenes de las guías.
- **GPU compatibles:** Ollama publica la [lista de tarjetas](https://docs.ollama.com/gpu) de NVIDIA, AMD y Apple que admite.
- **Equipos sin una GPU suficiente:** Ollama ejecuta el modelo en el procesador y en la memoria RAM. Las guías funcionan, pero con
  mayor lentitud: en el equipo de prueba, cada una tarda entre 9 y 28 segundos con la GPU, y entre 36 y 102 sin ella. Para
  `gpt-oss:20b` se recomiendan en ese caso 32 GB de RAM.

La memoria y los tiempos se midieron en el equipo de prueba, un Mac con procesador M4 Pro y 24 GB de memoria. Los demás equipos
son una estimación a partir de esas mediciones y de los 16 GB que indica [OpenAI](https://huggingface.co/openai/gpt-oss-20b) para
`gpt-oss:20b`.

## Alternativas si el equipo no cumple los requisitos

**Un modelo más pequeño.** `qwen3:8b` también es libre y se ejecuta en el propio equipo. Las cinco guías funcionan con él, aunque
comete más errores, sobre todo en la guía 3, donde en ocasiones inventa la respuesta. Por ello, algunas salidas difieren de las
que describen los textos.

```sh
ollama pull qwen3:8b
MODEL=qwen3:8b docker compose up                   # macOS y Linux
$env:MODEL="qwen3:8b"; docker compose up           # Windows (PowerShell)
```

**Un proveedor externo.** Groq y Amazon Bedrock ofrecen el mismo modelo, `gpt-oss-20b`, en sus propios servidores, por lo que el
equipo solo debe ejecutar Docker. Para utilizarlos se agrega un paquete al `Dockerfile` de la guía, se entrega la clave al
contenedor como variable de entorno, se reemplaza la definición de `llm` en la primera celda de código y se reconstruye la
imagen con `docker compose up --build`:

| Proveedor | Paquete | Variable con la clave | Definición de `llm` |
|---|---|---|---|
| [Groq](https://console.groq.com/docs/model/openai/gpt-oss-20b) | `langchain-groq` | `GROQ_API_KEY` | `ChatGroq(model="openai/gpt-oss-20b", temperature=0)` |
| [Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/model-card-openai-gpt-oss-20b.html) | `langchain-aws` | `AWS_BEARER_TOKEN_BEDROCK` | `ChatBedrockConverse(model="openai.gpt-oss-20b-1:0", region_name="us-east-1", temperature=0)` |

Antes de optar por un proveedor externo conviene tener en cuenta lo siguiente:

- Ambos exigen una cuenta, y los textos enviados al modelo se procesan en sus servidores. Groq dispone de un plan gratuito con
  límites de uso; Amazon Bedrock cobra por consumo, y en una cuenta nueva la autorización puede tardar.
- Amazon Bedrock requiere dos ajustes adicionales en el código: leer las respuestas con `.text` en lugar de `.content` y retirar
  `max_length` de los esquemas de la guía 3.
- La guía 3 sigue necesitando Ollama para `embeddinggemma`.

Las guías se desarrollaron y verificaron con los modelos libres en ejecución local. Los proveedores externos se mencionan como
alternativa y no se han probado.

## Programas necesarios

- [Docker Desktop](https://docs.docker.com/get-started/get-docker/), en ejecución.
- [Ollama](https://ollama.com/download), en ejecución y con los modelos descargados:

  ```sh
  ollama pull gpt-oss:20b
  ollama pull embeddinggemma     # solo para la guía 3
  ```
- Conexión a internet para las guías 2 y 5, que consultan el pronóstico del clima.

## Ejecución

```sh
git clone https://github.com/dimolinas/langgraph-guia.git
cd langgraph-guia/01-nodes-and-edges
docker compose up
```

Sin Git, el repositorio puede descargarse desde su página con la opción **Code** → **Download ZIP**; una vez descomprimido, se
ejecuta `docker compose up` dentro de la carpeta `01-nodes-and-edges`.

El notebook queda disponible en <http://localhost:8801>. Cada celda se ejecuta con <kbd>Shift</kbd> + <kbd>Enter</kbd>, y la guía
se detiene con <kbd>Ctrl</kbd> + <kbd>C</kbd> en la terminal.

Las demás guías se ejecutan del mismo modo, cada una en su propio puerto: `8802`, `8803`, `8804` y `8805`. La primera ejecución
tarda unos minutos, mientras Docker descarga los componentes. Los cambios realizados en un notebook se guardan en su carpeta.

## Arquitectura

```mermaid
flowchart LR
  ollama["Ollama<br/>modelos de lenguaje"]
  browser["Navegador"]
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

Ollama se ejecuta fuera de Docker porque, en macOS, los contenedores no tienen acceso a la GPU. Todos los puertos se publican
únicamente en el propio equipo y no son accesibles desde la red.

## Licencias de los modelos

`gpt-oss:20b`, de OpenAI, y `qwen3:8b`, de Alibaba, se distribuyen con licencia Apache 2.0. `embeddinggemma`, de Google, es
gratuito y está sujeto a los [términos de uso de Gemma](https://ai.google.dev/gemma/terms), que establecen algunas condiciones.

## Solución de problemas

| Mensaje o síntoma | Solución |
|---|---|
| `Connection refused` al consultar el modelo | Iniciar Ollama |
| `model "gpt-oss:20b" not found` | Descargar el modelo con `ollama pull gpt-oss:20b` |
| `Cannot connect to the Docker daemon` | Iniciar Docker Desktop |
| `port is already allocated` | La guía ya está en ejecución en otra terminal; se detiene con `docker compose down` |
| La primera respuesta tarda | Es el comportamiento esperado: Ollama carga el modelo en memoria la primera vez |
| Todas las respuestas tardan | Consultar con `ollama ps` si el modelo se ejecuta en la GPU o en el procesador |

Las guías se verificaron en macOS y no se han probado en Linux ni en Windows. En Linux, Ollama atiende por defecto solo las
solicitudes del propio equipo y los contenedores no logran conectarse; su [documentación](https://docs.ollama.com/faq) explica
cómo modificar ese comportamiento.

## Verificación de las guías

```sh
./check.sh          # ejecuta los cinco notebooks de principio a fin
./check.sh 2        # ejecuta solo la guía 2
```
