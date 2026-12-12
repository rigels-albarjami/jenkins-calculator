# Same pinned Python version as the CI agent
FROM python:3.12.16-slim

WORKDIR /app

# Only what the app needs to run: no tests, no pytest
COPY app/ app/
COPY main.py .

# Don't run the app as root
RUN useradd --create-home appuser
USER appuser

CMD ["python", "main.py"]
