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
- Code in English.
- The repository is local for now. Never create a remote, push or publish unless Dan asks.

**Defaults chosen while planning (Dan may change them)**
- What the reader reads is in Spanish: the markdown cells, the READMEs, the prompts, the example messages and the labels
  that the cells print. Everything else is in English: file and folder names, nodes, state keys, functions, variables,
  comments, docstrings, commits and this file.
- Default model `gpt-oss:20b`; another one is a single variable away (`MODEL=qwen3:8b docker compose up`).
- Notebooks are saved with their outputs, so they can be read on GitHub without running them.

## Layout

```
langgraph-guia/
├── README.md                  requirements, table of guides, how to run, how to change the model, common problems
├── CLAUDE.md
├── compose.yaml               `include:` of the five, to start any of them from the root
├── check.sh                   runs the notebooks end to end in their containers and reports ok or FAILED
├── 01-nodes-and-edges/        Dockerfile · compose.yaml · guide.ipynb · README.md
├── 02-calling-apis/           same four files
├── 03-vector-database/        same four files + cafe.json (the texts) + Weaviate as a service
├── 04-memory-and-approval/    same four files + Mailpit as a service
└── 05-parallel-tasks/         same four files
```

A folder must work on its own: someone who copies only that folder can run it.

## Rules for every guide

**Notebook (`guide.ipynb`)**
- First cell: title, what the reader will learn (2–3 bullets) and what gets built (one sentence).
- Second cell: setup, all visible, the same in the five guides. No hidden helper modules. The markdown around it says in
  one or two sentences what the model settings do.

  ```python
  import os
  from IPython.display import display
  from langchain_ollama import ChatOllama

  MODEL = os.environ.get("MODEL", "gpt-oss:20b")
  llm = ChatOllama(
      model=MODEL,
      base_url=os.environ.get("OLLAMA_URL", "http://localhost:11434"),
      reasoning="low" if MODEL.startswith("gpt-oss") else False,
      temperature=0, num_ctx=8192, num_predict=2048,
  )


  def draw(graph):
      display({"text/vnd.mermaid": graph.get_graph().draw_mermaid(),
               "text/plain": "(el dibujo se ve en JupyterLab)"}, raw=True)
  ```
- Then a first short call to the model, saying that it takes a while the first time because Ollama loads it.
- Each section: a short markdown cell (up to about 5 lines), one code cell (up to about 25 lines), its output.
- Build up: start from the smallest graph that runs and add one piece at a time. Draw every graph after compiling it.
- Values meant to be changed go at the top of their cell, with `# Change this value and run the cell again`.
- Never `input()`: the notebook must run top to bottom with Run All, also without a browser.
- When the point is an error (no reducer, endless loop, failing call), provoke it, catch it and print it.
- Last section, "Para practicar": one or two exercises. The solution goes in a collapsed `<details>` block in the next
  markdown cell, and its code must have been run.

**Text**
- Spanish, addressing the reader as "tú", with accents and opening signs (¿ ¡). Short sentences, plain words.
- Explain each LangGraph term in one sentence the first time it appears, then use its API name in code font. In Spanish:
  estado, nodo, arista, arista condicional, herramienta, hilo, punto de guardado.
- Say what happens and why. No hype, no emojis, no filler, no closing summary that repeats the guide.
- Describe outputs in words that stay true when the model answers differently the next time.
- Every prompt asks for the answer in Spanish: without that, gpt-oss once answered "Di chao" in Chinese.

**Docker** (the files exist and were tested; change them only if a guide needs it)
- `python:3.12-slim`, a non-root user, pinned versions. The common `RUN` lines are literally the same in the five
  Dockerfiles, so Docker stores that layer once. What only one guide needs goes in its own `RUN`.
- Jupyter opens the notebook at `http://localhost:880N` (N = guide number), without a token: the port is published on
  `127.0.0.1` only and `--ServerApp.allow_remote_access=False` rejects any other Host header.
- The folder is mounted on `/guide`, so what the reader changes stays on their computer.
- Every published port is on `127.0.0.1`. Weaviate publishes none.

**README of each guide**: in Spanish and short. What it does, the command to run it and the address to open, the graph as
a ```mermaid block (GitHub draws it), what to look at, and what to do if something fails.

## The guides

### 1 · Nodos y aristas (`01-nodes-and-edges`)
Messages that reach a small shop. Teaches state, nodes, edges and conditional edges.
1. Without a model: a `TypedDict` state, two nodes, one edge. A node receives the state and returns only what changes.
2. Without a model: a conditional edge decided by a plain Python function (is there a "?" in the message).
3. With the model: `classify` uses `with_structured_output(MessageType, method="json_schema")`, where the field is a
   `Literal["greeting", "question", "complaint"]`; a conditional edge sends the message to `answer_greeting` (fixed
   text), `answer_question` or `answer_complaint`. Point: the code draws the possible paths, the model only picks one.
4. Watch it run step by step with `graph.stream(..., stream_mode="updates")`.
5. Exercise: add the type `order` with its node.

### 2 · Llamar APIs (`02-calling-apis`)
"¿Necesito paraguas mañana en Bogotá?" Teaches tools, loops, the step limit and retries.
1. A tool is a Python function with a docstring: `find_city` and `get_forecast`, both on Open-Meteo.
2. `model` (with `bind_tools`) and `tools` (`ToolNode`), `tools_condition`, and the edge back: the loop.
3. Print the trace: what the model asked for, what the API answered, the final answer. The second call needs the result
   of the first one, which is why there is a loop. Also a question that needs no tool.
4. `recursion_limit`: a tiny graph that never ends, stopped by the limit.
5. `RetryPolicy`: a node that fails twice and works the third time (deterministic), then the same policy on `tools`.
   Tell the real story: while preparing this guide one connection hung and took the whole graph down.
6. Exercise: a third tool, Colombian holidays (Nager.Date) or dollars to pesos (ExchangeRate-API).

### 3 · Base vectorial (`03-vector-database`)
Questions about an invented café. Teaches RAG as a graph with a correction loop.
1. Why: ask the model about the café without the database; it cannot know.
2. `cafe.json`: about 20 short texts `{"id", "text"}` in Spanish with facts nobody could guess (opening hours, the house
   drink and what is in it, the wifi rule, pets, bookings, a weekly book swap…). Say that the café does not exist.
3. Turn each text into a vector with an Ollama embedding model (`EMBEDDING_MODEL`) and store it in Weaviate, sending our
   own vectors (`Configure.Vectors.self_provided()`). Search once by hand and show texts and distances.
4. The graph: `search` -> `review` (do these texts answer the question?) -> `answer`, or `rephrase` -> `search` once, or
   `not_found`. Answers cite the ids of the texts, and the code checks that each cited id was retrieved.
5. Three questions: one direct, one worded very differently from the text, one whose answer is not in the texts.
6. Exercise: add two texts and ask about them.

Embedding model: compare `embeddinggemma` and `bge-m3` on the final texts with about 20 paraphrased questions (top-1 and
top-3), keep the smaller one unless the other is clearly better, and `ollama rm` the one that is not used.

### 4 · Memoria y permiso (`04-memory-and-approval`)
An assistant that writes an email and asks before sending it. Teaches checkpointers, threads and `interrupt`.
1. Memory: the same `thread_id` remembers the reader's name, another one does not. Checkpointer: SQLite in `data/`.
2. `draft` -> `ask_permission` (`interrupt`) -> `send`, `cancel`, or back to `draft` with the requested change.
   Resume with `Command(resume=...)`. The answers are variables in their own cells.
3. Why `ask_permission` only asks and `send` is another node: on resume, a node runs again from its first line.
4. `send` uses `smtplib` against Mailpit (`mail:1025`). Show the inbox from the notebook through Mailpit's API
   (`http://mail:8025/api/v1/messages`) and give the address for the browser: `http://localhost:8814`. Nothing leaves the
   computer. Addresses on example.com.
5. The pause survives a restart: open the graph again from the same file, as after restarting the container, and resume.
   Run All twice in a row must work (delete the old thread first).
6. Exercise: look at the saved steps with `get_state_history`.

### 5 · Varias tareas a la vez (`05-parallel-tasks`)
Which city to travel to this weekend. Teaches `Send`, reducers and joining results.
1. One worker per city: a function returns a list of `Send`, `check_city` runs once per city (Open-Meteo).
2. Without a reducer two workers write the same key and LangGraph raises an error: provoke it and print it. Then
   `Annotated[list, operator.add]` fixes it.
3. Measure: the cities one by one against the graph. Print both times and say that they change with the network.
4. `recommend`: the model picks a city for a stated preference with structured output; the code checks that the city is on
   the list. A city that does not exist must not break the run: it is reported as "sin datos".
5. Exercise: change the preference, or add a second source per city.

## Versions (resolve together, checked 2026-12-12)

Common line: `jupyterlab==4.6.7 langgraph==1.3.3 langchain-core==1.9.4 langchain-ollama==1.2.0 httpx==0.28.1`
(`weaviate-client` does not accept httpx 0.29). Guide 3: `weaviate-client==4.25.1` and
`cr.weaviate.io/semitechnologies/weaviate:1.40.5` (arm64 and amd64). Guide 4: `langgraph-checkpoint-sqlite==3.2.0` and
`axllent/mailpit:v1.34.1`.

## Verified facts (don't re-discover)

Measured on Dan's Mac (M4 Pro, 24 GB, Docker VM with 8 GB) on 2026-12-12:
- A container reaches the host's Ollama at `host.docker.internal:11434`, with and without the `host-gateway` entry, even
  though Ollama listens only on 127.0.0.1. Not tested on Linux or Windows: say so in the README.
- Why Ollama is not a container: on a Mac, containers cannot use the Apple GPU, and gpt-oss:20b takes 12.8 GB loaded.
- Each guide's image takes about 456 MB on disk, of which about 320 MB are the shared layer (JupyterLab and LangGraph);
  a running guide uses about 72 MB of memory.
- JupyterLab draws `text/vnd.mermaid` outputs, also the ones saved in the notebook, without any external service. GitHub
  does not, which is why each README has its own mermaid block.
- Jupyter answers 200 to `localhost` and `127.0.0.1` and 403 to any other Host header.
- gpt-oss:20b: about 17 s to load; classified 6 of 6 messages with `json_schema`, about 2 s each; chained the two weather
  tools in Spanish in 8–9 s; the pause handled a requested change and then the approval.
- qwen3 thinks by default and is several times slower that way; `reasoning=False` turns it off.
- Keep `num_ctx=8192` everywhere: a different value makes Ollama load the model again.
- Open-Meteo needs no key. City: `https://geocoding-api.open-meteo.com/v1/search?name=Bogota&count=1&language=es`
  (`results[0]`: name, country, latitude, longitude; no `results` key when the city does not exist). Forecast:
  `https://api.open-meteo.com/v1/forecast` with latitude, longitude, `daily=temperature_2m_max,precipitation_probability_max`,
  `timezone=auto`, `forecast_days=2`.
- Its connections sometimes hang (one of them stayed stuck past 15 s): always set a timeout and a `RetryPolicy`.
- Six cities: 11.8 s one by one, 1.7 s with `Send`.
- Also without a key: `https://date.nager.at/api/v3/PublicHolidays/2027/CO` and `https://open.er-api.com/v6/latest/USD`
  (`rates.COP`). Avoid Frankfurter (it has no COP and drops it silently) and restcountries.com v3.1 (it redirects).
- `weaviate.connect_to_local(host="weaviate")` works from the notebook container. Users report that Weaviate's own Ollama
  module ignores the configured address: create the vectors from Python.

## How to check

`./check.sh` builds and runs every notebook in its container; `./check.sh 3` runs one; `--save` also writes the outputs
into the notebook. It needs Ollama and internet. A guide is done when:
1. its image builds;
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
