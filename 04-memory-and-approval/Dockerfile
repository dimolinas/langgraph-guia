FROM python:3.12-slim

# These two steps are the same in the five guides, so Docker downloads and stores them only once.
RUN pip install --no-cache-dir jupyterlab==4.6.7 langgraph==1.3.3 langchain-core==1.9.4 langchain-ollama==1.2.0 httpx==0.28.1
RUN useradd --create-home student && mkdir /guide && chown student /guide \
 && jupyter labextension disable "@jupyterlab/apputils-extension:announcements"

# Only this guide needs it.
RUN pip install --no-cache-dir langgraph-checkpoint-sqlite==3.2.0

USER student
WORKDIR /guide
COPY --chown=student guide.ipynb ./

# No token: compose.yaml publishes the port on this computer only, and Jupyter rejects any other host name.
CMD ["jupyter", "lab", "--ip=0.0.0.0", "--port=8888", "--no-browser", \
     "--IdentityProvider.token=", "--ServerApp.allow_remote_access=False", \
     "--LabApp.default_url=/lab/tree/guide.ipynb", \
     "--LabApp.check_for_updates_class=jupyterlab.NeverCheckForUpdate"]
