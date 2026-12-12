# CLAUDE.md — langgraph-guia: five small LangGraph guides as Jupyter notebooks

Context for Claude Code. Read this before changing anything.

## What this is

Five small, practical guides on how to use LangGraph, requested by the professor of the Networking course at
Universidad Nacional de Colombia. Readers: the professor, and students who know basic Python and have never used
LangGraph. The topics are everyday ones on purpose: the subject is the library, not networking or security.

Owner: Dan, a data engineer. Reply to him in Spanish and explain new concepts briefly.

**Decided by Dan (2026-12-12)**
- Five guides, one folder each. Each folder holds its use case and its own small Docker image.
- Each guide is an interactive Jupyter notebook: the reader runs it cell by cell, changes a value and runs it again.
- Everything runs in Docker except the model, which is the Ollama already installed on the computer.
- The repository is local for now. Never create a remote, push or publish unless Dan asks.

**Defaults chosen while planning (Dan may change them)**
- Text in Spanish. Names in the code (nodes, state keys, functions, variables) and comments also in Spanish, without
  accents or ñ in identifiers, so that the drawing of the graph reads like the text. Commits and this file in English.
- Default model `gpt-oss:20b`; another one is a single variable away (`MODELO=qwen3:8b docker compose up`).
- Notebooks are saved with their outputs, so they can be read on GitHub without running them.

## Layout

```
langgraph-guia/
├── README.md               requirements, table of guides, how to run, how to change the model, common problems
├── CLAUDE.md
├── compose.yaml            `include:` of the five, to build or start any of them from the root
├── probar.sh               runs the notebooks end to end in their containers and reports pass or fail
├── 01-nodos-y-aristas/     Dockerfile · compose.yaml · guia.ipynb · README.md
├── 02-llamar-apis/         same four files
├── 03-base-vectorial/      same four files + cafe.json (the texts) + Weaviate as a service
├── 04-memoria-y-permiso/   same four files + Mailpit as a service
└── 05-varias-tareas/       same four files
```

A folder must work on its own: someone who copies only that folder can run it.

## Rules for every guide

**Notebook (`guia.ipynb`)**
- First cell: title, what the reader will learn (2–3 bullets) and what gets built (one sentence).
- Second cell: setup, all visible. Imports, the model, and a two-line `dibujar(grafo)`. No hidden helper modules.

  ```python
  MODELO = os.environ.get("MODELO", "gpt-oss:20b")
  llm = ChatOllama(
      model=MODELO,
      base_url=os.environ.get("OLLAMA_URL", "http://localhost:11434"),
      reasoning="low" if MODELO.startswith("gpt-oss") else False,
      temperature=0, num_ctx=8192, num_predict=2048,
  )

  def dibujar(grafo):
      display({"text/vnd.mermaid": grafo.get_graph().draw_mermaid(), "text/plain": "(el dibujo se ve en JupyterLab)"}, raw=True)
  ```
- Then a first short call to the model, saying that it takes a while the first time because Ollama loads it.
- Each section: a short markdown cell (up to about 5 lines), one code cell (up to about 25 lines), its output.
- Build up: start from the smallest graph that runs and add one piece at a time. Draw every graph after compiling it.
- Values meant to be changed go at the top of their cell, with `# Cambia este valor y vuelve a ejecutar la celda`.
- Never `input()`: the notebook must run top to bottom with Run All, also without a browser.
- When the point is an error (no reducer, endless loop, failing call), provoke it, catch it and print it.
- Last section, "Para practicar": one or two exercises. The solution goes in a collapsed `<details>` block in the next
  markdown cell, and its code must have been run.

**Text**
- Spanish, addressing the reader as "tú", with accents and opening signs (¿ ¡). Short sentences, plain words.
- Explain each LangGraph term in one sentence the first time it appears, then use its API name in code font.
- Say what happens and why. No hype, no emojis, no filler, no closing summary that repeats the guide.
- Describe outputs in words that stay true when the model answers differently the next time.

**Docker**
- `python:3.12-slim`, a non-root user `alumno`, no compilers, `pip install --no-cache-dir`, pinned versions.
- The first `RUN pip install` is literally the same line in the five Dockerfiles, so Docker downloads and stores that
  layer once. What only one guide needs goes in a second `RUN`. `COPY` names the files it copies.
- Jupyter opens the notebook directly at `http://localhost:880N` (N = guide number), without a token but with the port
  published on `127.0.0.1` only and `--ServerApp.allow_remote_access=False`, which rejects any other Host header.
  Turn off the news pop-up and the update check.
- The folder is mounted on `/guia`, so what the reader changes stays on their computer.
- Services are named `guia1` … `guia5`, `weaviate` and `correo`. Every published port is on `127.0.0.1`.
- The model is reached at `OLLAMA_URL`, default `http://host.docker.internal:11434`, with
  `extra_hosts: ["host.docker.internal:host-gateway"]`.

**README of each guide**: what it does, the command to run it and the address to open, the graph as a ```mermaid block
(GitHub draws it), what to look at, and what to do if something fails. Short.

## The guides

### 1 · Nodos y aristas (`01-nodos-y-aristas`)
Messages that reach a small shop. Teaches state, nodes, edges and conditional edges.
1. Without a model: a `TypedDict` state, two nodes, one edge. A node receives the state and returns only what changes.
2. Without a model: a conditional edge decided by a plain Python function (is there a "?" in the message).
3. With the model: `clasificar` uses `with_structured_output(Clase, method="json_schema")`, where `Clase.tipo` is a
   `Literal["saludo", "pregunta", "queja"]`; a conditional edge sends the message to `responder_saludo` (fixed text),
   `responder_pregunta` or `responder_queja`. Point: the code draws the possible paths, the model only picks one.
4. Watch it run step by step with `grafo.stream(..., stream_mode="updates")`.
5. Exercise: add the type `pedido` with its node.

### 2 · Llamar APIs (`02-llamar-apis`)
"¿Necesito paraguas mañana en Bogotá?" Teaches tools, loops, the step limit and retries.
1. A tool is a Python function with a docstring: `buscar_ciudad` and `pronostico`, both on Open-Meteo.
2. `modelo` (with `bind_tools`) and `herramientas` (`ToolNode`), `tools_condition`, and the edge back: the loop.
3. Print the trace: what the model asked for, what the API answered, the final answer. The second call needs the result
   of the first one, which is why there is a loop. Also a question that needs no tool.
4. `recursion_limit`: a tiny graph that never ends, stopped by the limit.
5. `RetryPolicy`: a node that fails twice and works the third time (deterministic), then the same policy on
   `herramientas`. Tell the real story: while preparing this guide one connection hung and took the whole graph down.
6. Exercise: a third tool, Colombian holidays (Nager.Date) or dollars to pesos (ExchangeRate-API).

### 3 · Base vectorial (`03-base-vectorial`)
Questions about an invented café. Teaches RAG as a graph with a correction loop.
1. Why: ask the model about the café without the database; it cannot know.
2. `cafe.json`: about 20 short texts `{"id", "texto"}` in Spanish with facts nobody could guess (opening hours, the house
   drink and what is in it, the wifi rule, pets, bookings, a weekly book swap…). Say that the café does not exist.
3. Turn each text into a vector with an Ollama embedding model and store it in Weaviate, sending our own vectors.
   Search once by hand and show texts and distances.
4. The graph: `buscar` -> `revisar` (do these texts answer the question?) -> `responder`, or `reformular` -> `buscar` once,
   or `no_se`. Answers cite the ids of the texts, and the code checks that each cited id was retrieved.
5. Three questions: one direct, one worded very differently from the text, one whose answer is not in the texts.
6. Exercise: add two texts and ask about them.

Embedding model: compare `embeddinggemma` and `bge-m3` on the final texts with about 20 paraphrased questions (top-1 and
top-3), keep the smaller one unless the other is clearly better, write the numbers under "Verified facts" and
`ollama rm` the one that is not used.

### 4 · Memoria y permiso (`04-memoria-y-permiso`)
An assistant that writes an email and asks before sending it. Teaches checkpointers, threads and `interrupt`.
1. Memory: the same `thread_id` remembers the reader's name, another one does not. Checkpointer: SQLite in `datos/`.
2. `redactar` -> `pedir_permiso` (`interrupt`) -> `enviar`, `cancelar`, or back to `redactar` with the requested change.
   Resume with `Command(resume=...)`. The answers are variables in their own cells.
3. Why `pedir_permiso` only asks and `enviar` is another node: on resume, a node runs again from its first line.
4. `enviar` uses `smtplib` against Mailpit (`correo:1025`). Show the inbox from the notebook through Mailpit's API and
   give the address for the browser: `http://localhost:8814`. Nothing leaves the computer. Addresses on example.com.
5. The pause survives a restart: open the graph again from the same file, as after restarting the container, and resume.
   Run All twice in a row must work (delete the old thread first).
6. Exercise: look at the saved steps with `get_state_history`.

### 5 · Varias tareas a la vez (`05-varias-tareas`)
Which city to travel to this weekend. Teaches `Send`, reducers and joining results.
1. One worker per city: `repartir` returns a list of `Send`, `consultar_ciudad` runs once per city (Open-Meteo).
2. Without a reducer two workers write the same key and LangGraph raises an error: provoke it and print it. Then
   `Annotated[list, operator.add]` fixes it.
3. Measure: the cities one by one against the graph. Print both times and say that they change with the network.
4. `recomendar`: the model picks a city for a stated preference with structured output; the code checks that the city is
   on the list. A city that does not exist must not break the run: it is reported as "sin datos".
5. Exercise: change the preference, or add a second source per city.

## Versions (resolve together, checked 2026-12-12)

Common line: `jupyterlab==4.6.7 langgraph==1.3.3 langchain-core==1.9.4 langchain-ollama==1.2.0 httpx==0.28.1`
(`weaviate-client` does not accept httpx 0.29). Guide 3: `weaviate-client==4.25.1` and
`cr.weaviate.io/semitechnologies/weaviate:1.40.5` (arm64 and amd64). Guide 4: `langgraph-checkpoint-sqlite==3.2.0` and
`axllent/mailpit:v1.34.1`.

## Verified facts (don't re-discover)

Measured on Dan's Mac (M4 Pro, 24 GB, Docker VM with 8 GB) on 2026-12-12, with langgraph 1.2.24:
- A container reaches the host's Ollama at `host.docker.internal:11434`, with and without the `host-gateway` entry, even
  though Ollama listens only on 127.0.0.1. Not tested on Linux or Windows: say so in the README.
- Why Ollama is not a container: on a Mac, containers cannot use the Apple GPU, and gpt-oss:20b takes 12.8 GB loaded.
- gpt-oss:20b: about 17 s to load; classified 6 of 6 messages with `json_schema`, about 2 s each; chained
  `buscar_ciudad` and `pronostico` in Spanish in 8–9 s; the pause handled a requested change and then the approval.
- qwen3 thinks by default and is several times slower that way; `reasoning=False` turns it off.
- Open-Meteo needs no key. City: `https://geocoding-api.open-meteo.com/v1/search?name=Bogota&count=1&language=es`
  (`results[0]`: name, country, latitude, longitude; no `results` key when the city does not exist). Forecast:
  `https://api.open-meteo.com/v1/forecast` with latitude, longitude, `daily=temperature_2m_max,precipitation_probability_max`,
  `timezone=auto`, `forecast_days=2`.
- Its connections sometimes hang (one of them stayed stuck past 15 s): always set a timeout and a `RetryPolicy`.
- Six cities: 11.8 s one by one, 1.7 s with `Send`.
- Also without a key: `https://date.nager.at/api/v3/PublicHolidays/2027/CO` and `https://open.er-api.com/v6/latest/USD`
  (`rates.COP`). Avoid Frankfurter (it has no COP and drops it silently) and restcountries.com v3.1 (it redirects).
- Users report that Weaviate's own Ollama module ignores the configured address: create the vectors from Python.

## How to check

`./probar.sh` builds and runs every notebook in its container; `./probar.sh 3` runs one; `--guardar` also writes the
outputs into the notebook. It needs Ollama and internet. A guide is done when:
1. its image builds, and its size is known;
2. the notebook runs top to bottom with gpt-oss:20b and no errors, and someone has read the outputs: they must show what
   the text says;
3. `http://localhost:880N` opens the notebook in JupyterLab and the graphs are drawn;
4. the solutions of the exercises have been run;
5. nothing private is in the files or the outputs: no personal names, emails, home paths or keys.

## Boundaries

- Work only inside this folder. `../agent` is another project: do not change it.
- Docker: touch only what this repository creates. Other images, containers and volumes on this computer belong to other
  projects. Never run a prune command.
- Ollama: pull only the two embedding models named above and never remove a model that was already there.
- The notebooks call only the three public APIs listed here, without keys and without personal data.
- Commits are made after the work has been checked. Pushing needs Dan's word.
