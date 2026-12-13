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
- No exercises: the guides have no "Para practicar" section and no solutions. The interactive part is the cells that the
  reader changes and runs again.
- Open models on Ollama, and the texts say so. Cloud services (Groq, Amazon Bedrock) are only mentioned, as the way out for a
  computer that cannot run the model. The guides stay on the open models: the READMEs describe those services, and nothing of
  them is installed or tested here.
- The READMEs are formal, because the professor reads them, and the root one states the hardware that the models need.
- The repository is on GitHub as `dimolinas/langgraph-guia` since 2026-12-12. Never push again, or change who can see it,
  unless Dan asks.

**Defaults chosen while planning (Dan may change them)**
- What the reader reads is in Spanish: the markdown cells, the READMEs, the prompts, the example messages and the labels
  that the cells print. Everything else is in English: file and folder names, nodes, state keys, functions, variables,
  comments, docstrings, commits and this file.
- Default model `gpt-oss:20b`; another one is a single variable away (`MODEL=qwen3:8b docker compose up`).
- Notebooks are saved with their outputs, so they can be read on GitHub without running them.

## Layout

```
langgraph-guia/
├── README.md                  table of guides, hardware, alternatives to the default model, how to run, common problems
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
- Second cell: setup, all visible. No hidden helper modules. The code and the markdown before it ("Preparación": open model,
  cloud alternative, what the settings do) are literally the same in the five guides: change them in the five at once.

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
- Each section: a short markdown cell (up to about 5 lines), one code cell (most under 25 lines, none over 40), its output.
  Code lines up to 115 characters: JupyterLab cuts wider ones.
- Build up: start from the smallest graph that runs and add one piece at a time. Draw every graph after compiling it.
- Values meant to be changed go at the top of their cell, with `# Change this value and run the cell again`.
- Those cells must survive it: another sensible value, or running the cell twice, gives a sensible output and never a
  traceback. The same goes for any change the text suggests.
- Never `input()`: the notebook must run top to bottom with Run All, also without a browser.
- When the point is an error (no reducer, endless loop, failing call), provoke it, catch it and print it.
- The guide ends where its content ends: no exercises and no summary.

**Text**
- Spanish, with accents and opening signs (¿ ¡). Short sentences, plain words. The notebooks address the reader as "tú".
- Explain each LangGraph term in one sentence the first time it appears, then use its API name in code font. In Spanish:
  estado, nodo, arista, arista condicional, herramienta, hilo, punto de guardado.
- Say what happens and why. No hype, no emojis, no filler, no closing summary that repeats the guide.
- Describe outputs in words that stay true when the model answers differently the next time.
- Every prompt asks for the answer in Spanish: without that, gpt-oss once answered "Di chao" in Chinese.
- What each field of a structured output means goes in the prompt, by name. Ollama uses the schema only to force the shape and
  never shows it to the model, so `Field(description=...)` does nothing: do not write it.

**Docker** (the files exist and were tested; change them only if a guide needs it)
- `python:3.12-slim`, a non-root user, pinned versions. The common `RUN` lines are literally the same in the five
  Dockerfiles, so Docker stores that layer once. What only one guide needs goes in its own `RUN`.
- Jupyter opens the notebook at `http://localhost:880N` (N = guide number), without a token: the port is published on
  `127.0.0.1` only and `--ServerApp.allow_remote_access=False` rejects any other Host header.
- The folder is mounted on `/guide`, so what the reader changes stays on their computer.
- Every published port is on `127.0.0.1`. Weaviate publishes none.

**READMEs** (the root one and one per guide): formal, impersonal Spanish («se ejecuta», «es necesario»). No "tú", no "nosotros",
no colloquial expressions. The one of each guide is short: what it builds and which concepts it presents, Ejecución (command and
address), Estructura del grafo (a ```mermaid block, which GitHub draws), Aspectos por observar and Solución de problemas.

## The guides

### 1 · Nodos y aristas (`01-nodes-and-edges`)
Messages that reach a small shop. Teaches state, nodes, edges and conditional edges.
1. Without a model: a `TypedDict` state, two nodes, one edge. A node receives the state and returns only what changes.
2. Without a model: a conditional edge decided by a plain Python function (is there a "?" in the message).
3. With the model: `classify` uses `with_structured_output(MessageType, method="json_schema")`, where the field is a
   `Literal["greeting", "question", "complaint"]` and the `CLASSIFY` prompt says what each one means; a conditional edge sends
   the message to `answer_greeting` (fixed text), `answer_question` or `answer_complaint`. Point: the code draws the possible
   paths, the model only picks one.
4. Watch it run step by step with `graph.stream(..., stream_mode="updates")`.

### 2 · Llamar APIs (`02-calling-apis`)
"¿Necesito paraguas mañana en Bogotá?" Teaches tools, loops, the step limit and retries.
1. A tool is a Python function with a docstring: `find_city` and `get_forecast`, both on Open-Meteo.
2. `model` (with `bind_tools`) and `tools` (`ToolNode`), `tools_condition`, and the edge back: the loop.
3. `ask` streams the run and prints each node's message: what the model asked for, what the API answered, the final answer.
   The second call needs the result of the first one, which is why there is a loop. Also a question that needs no tool.
4. `recursion_limit`: a tiny graph that never ends, stopped by the limit. LangGraph's default is above 10,000 steps.
5. `RetryPolicy`: a node that fails twice and works the third time (deterministic), then the same policy on `tools`.
   Tell the real story: while preparing this guide, connections that hung took the whole graph down.

### 3 · Base vectorial (`03-vector-database`)
Questions about an invented café. Teaches RAG as a graph with a correction loop.
1. Why: ask the model about the café without the database; it cannot know.
2. `cafe.json`: about 20 short texts `{"id", "text"}` in Spanish with facts nobody could guess (opening hours, the house
   drink and what is in it, the wifi rule, pets, bookings, a weekly book swap…). Say that the café does not exist.
3. Turn each text into a vector with `embeddinggemma` (`EMBEDDING_MODEL`), compare distances by hand, and store the vectors in
   Weaviate ourselves (`Configure.Vectors.self_provided()`). Search once by hand: it always returns three texts, also when none
   of them answers, and the distance does not tell.
4. The graph: `search` -> `review` (can the question be answered with these texts, also when the answer is "no"?) -> `answer`,
   or `rephrase` -> `search` once, or `not_found`. `rephrase` names the topic of the question in formal words. The code checks
   that every cited text was retrieved, and an answer without a valid citation is not shown.
5. Three questions, three paths: a direct one, a colloquial one ("¿Cómo aparto para diez?") whose first search fails, and one
   whose answer is not in the texts.
6. The reader's own question. Say what the code does not check: that the model understood the text it cites ("¿En qué ciudad
   queda el café?" gets "Ocaña", where the beans come from).

The Weaviate client is never closed: closing it would break any cell that the reader runs again. The prompt of `rephrase` says
"un café"; whoever changes the texts changes that word too, and the guide says so.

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

### 5 · Varias tareas a la vez (`05-parallel-tasks`)
Which city to travel to this weekend. Teaches `Send`, reducers, failures in parallel tasks and joining results.
1. One task per city: a function returns a list of `Send`. The first worker only waits one second, without any API.
2. Without a reducer two tasks write the same key and LangGraph raises an error: provoke it and print it. Then
   `Annotated[list, operator.add]` fixes it.
3. Measure with that same worker, one by one against the graph: 6 s and 1 s, whatever the network does.
4. One task that fails takes the whole graph down: provoke it, then protect the node with `retry_policy` and
   `error_handler`, which leaves "sin datos" for that city.
5. The real worker on Open-Meteo, with the same protection and a city that does not exist.
6. `recommend`: the model picks a city for a stated preference with structured output; the code checks that the city is on
   the list. Say that nobody checks the reason it gives.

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
- `docker images` shows about 608 MB for each guide, but they share almost all of it: the five together take about 680 MB, and
  about 1 GB with Weaviate (276 MB) and Mailpit (61 MB). A running guide uses 150–215 MB of memory, and Weaviate 170 MB more.
- Memory of the models with the settings of the guides: gpt-oss:20b 12.7 GB, qwen3:8b 5.8 GB, embeddinggemma 0.69 GB. Without
  the GPU (`num_gpu=0`) gpt-oss:20b takes 14.0 GB and writes 12.7 tokens/s instead of 58.9, and the guides take 61, 51, 102, 36
  and 41 s instead of 20, 15, 28, 9 and 20. embeddinggemma needs no GPU: the 20 texts in 1.9 s. The other computers in the
  hardware table of the README are an estimate from these numbers and from the 16 GB that OpenAI states.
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
- Network calls: on an unstable network (the same minute 6 of 20 new connections to GitHub and 4 of 20 to Wikipedia failed)
  a plain `httpx.get(timeout=10)` to Open-Meteo failed 5 of 15 times; with
  `httpx.Client(timeout=httpx.Timeout(10, connect=3), transport=httpx.HTTPTransport(retries=3))`, 0 of 15. Use that client.
  Open-Meteo also has a server that sometimes accepts the connection and never answers (its issue #2329): `RetryPolicy`
  covers that.
- Six cities on the real API: 11.8 s one by one, 1.7 s with `Send`, when the network was fine. It changes too much to teach
  with it, so guide 5 measures with a worker that waits one second.
- LangGraph 1.3.3: the default `recursion_limit` is 10,007, not 25 as older material says.
- `ToolNode` turns into a message only the model's bad arguments; a network error leaves the node, so `retry_policy` works on
  it. The default policy retries connection errors, timeouts and 5xx, not `ValueError`, `KeyError`, `OSError` or 4xx.
- `add_node(..., error_handler=f)`: `f(entry, error: NodeError)` runs after the last attempt and its return value is written
  as if it came from the node. With `Send` it gets that task's own entry. The drawing shows an extra node
  `__error_handler__<node>` without arrows, and `stream` reports the update under that name.
- A node that returns a key that is not in the state: LangGraph ignores it without any warning.
- gpt-oss:20b picks a valid city in guide 5, but its reason may be false (it has said twice that 37 % was the lowest chance of
  rain in a list with 0 %).
- Structured output with Ollama (`json_schema`): the model does not see the schema. A field described as "write exactly the word
  MANGO" never got it, with either model. With the meaning of each class in the prompt, qwen3:8b went from 7 to 14 right of 14
  messages (gpt-oss:20b had 14 both ways). A text field that the prompt does not mention can make the model write until
  `num_predict`: gpt-oss repeated a symbol and broke the JSON, qwen3 took 48 s. `max_length` is enforced while it writes.
- `review` in guide 3, 42 labelled questions: "¿Alguno de los textos contiene la respuesta?" failed 8 with gpt-oss and 16 with
  qwen3, because it took "the answer is no" for "there is no answer"; "¿Se puede responder la pregunta con estos textos, aunque
  la respuesta sea «no»?" failed 3–4 and 8. Asking for the names of the useful texts was worse.
- `rephrase`: asked to "write another search", the model copied the question; asked for the topic in formal words, the second
  search finds the text for 6 of 8 hard questions.
- embeddinggemma (768 numbers, 621 MB) on the 20 texts, with 20 paraphrased questions: the right text came first for 19 and
  among the first three for 20. Questions without an answer can be as close (0.44) as questions with one (up to 0.68). Not
  compared with bge-m3: the download stalled.
- `import weaviate` runs `simplefilter("default")`, so Python starts to show every ResourceWarning in red when a cell runs
  again. Guide 3 turns that category off right after the import.
- The five guides run with `MODEL=qwen3:8b` (5.8 GB loaded, 7–18 s each). In guide 3 it invents answers now and then, and it
  answers "¿Cómo aparto para diez?" from texts that say nothing about it.
- Licences: gpt-oss and qwen3, Apache 2.0; embeddinggemma, Google's Gemma terms (free, with conditions). Do not call the last
  one "modelo libre" without saying so.
- Cloud alternative (root README), checked 2026-12-12: Groq `openai/gpt-oss-20b` with `langchain-groq` 1.2.1, Bedrock
  `openai.gpt-oss-20b-1:0` with `langchain-aws` 1.10.3. Both install next to the pinned versions and accept `bind_tools` and
  `with_structured_output(method="json_schema")`; built with fake keys, never called. On Bedrock, changing `llm` is not enough:
  its schemas reject `maxLength` with a 400 (guide 3), and `.content` is a list when the answer brings the reasoning (`.text`
  works with every provider). Groq has a free plan (30 requests and 8,000 tokens per minute for this model).
- `weaviate.connect_to_local(host="weaviate")` works from the notebook container. Users report that Weaviate's own Ollama
  module ignores the configured address: create the vectors from Python.

## How to check

`./check.sh` builds and runs every notebook in its container; `./check.sh 3` runs one; `--save` also writes the outputs
into the notebook. It needs Ollama and internet. A guide is done when:
1. its image builds;
2. the notebook runs top to bottom with gpt-oss:20b and no errors, and someone has read the outputs: they must show what
   the text says;
3. `http://localhost:880N` opens the notebook in JupyterLab and the graphs are drawn;
4. the cells meant to be changed have been run twice and with other values, and the whole notebook twice in the same kernel,
   without tracebacks or red notices;
5. nothing private is in the files or the outputs: no personal names, emails, home paths or keys.

## Boundaries

- Work only inside this folder. `../agent` is another project: do not change it.
- Docker: touch only what this repository creates. Other images, containers and volumes on this computer belong to other
  projects. Never run a prune command.
- Ollama: the only model this project adds is `embeddinggemma`. Never remove a model that was already there.
- The notebooks call only Open-Meteo, without keys and without personal data.
- Commits are made after the work has been checked. Pushing needs Dan's word.
