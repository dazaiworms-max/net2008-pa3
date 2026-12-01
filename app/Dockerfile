# Fixed base image tag (not latest)
FROM python:3.12-slim-bookworm

# Non-root user, and an /out folder it can write to.
# A new named volume copies this folder's owner when it is first mounted.
RUN useradd --uid 1000 appuser \
 && mkdir -p /out \
 && chown appuser:appuser /out

WORKDIR /app
COPY logsum.py /app/logsum.py

USER appuser

# Exec form, so the arguments given by Terraform are appended to it
ENTRYPOINT ["python", "/app/logsum.py"]
