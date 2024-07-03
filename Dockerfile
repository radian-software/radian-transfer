FROM ubuntu:24.04

RUN apt-get update && apt-get install -y python3 python3-pip python3-venv pipx libpq-dev && rm -rf /var/lib/apt/lists/*
ENV PATH=/root/.local/bin:${PATH}
RUN pipx install "poetry>=1.8,<1.9"
RUN pipx inject poetry "poetry-plugin-export>=1.8,<1.9"

WORKDIR /src
COPY pyproject.toml poetry.lock /src/
RUN poetry export > requirements.txt

RUN python3 -m venv /venv
ENV VIRTUAL_ENV=/venv
ENV PATH=/venv/bin:${PATH}
RUN pip3 install -r requirements.txt
