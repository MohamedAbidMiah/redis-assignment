FROM python:3.11-slim AS builder

WORKDIR /app

COPY requirements.txt requirements-dev.txt ./

RUN pip install --no-cache-dir \
    -r requirements.txt \
    -r requirements-dev.txt

COPY app.py test_api.py ./

RUN python -m pytest -v

RUN pip install --no-cache-dir \
    --ignore-installed \
    --prefix=/install \
    -r requirements.txt


FROM python:3.11-slim AS runner

WORKDIR /app

COPY --from=builder /install /usr/local

RUN python -m pip uninstall -y setuptools wheel

COPY app.py .

RUN useradd --uid 10000 --create-home appuser

USER appuser

EXPOSE 8000

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]