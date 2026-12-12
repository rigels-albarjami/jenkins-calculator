# Same pinned Python version as the CI agent
FROM python:3.12.16-slim

WORKDIR /app

# Dependencies first: this layer is cached until requirements.txt changes
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app/ app/

# Don't run the app as root
RUN useradd --create-home appuser
USER appuser

# Version shown by the app, set by Jenkins at build time
ARG APP_VERSION=dev
ENV APP_VERSION=$APP_VERSION

EXPOSE 5000
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "app.web:app"]
