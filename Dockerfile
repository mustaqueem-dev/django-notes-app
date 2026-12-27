# ==========================================
# Stage 1: Builder (Compiles mysqlclient & dependencies)
# ==========================================
FROM python:3.9-slim AS builder

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app/backend

# Install build tools and MySQL development headers needed only for compilation
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    default-libmysqlclient-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Create an isolated virtual environment so we can cleanly copy it to Stage 2
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Install mysqlclient and project requirements into the virtual environment
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir mysqlclient \
    && pip install --no-cache-dir -r requirements.txt


# ==========================================
# Stage 2: Final Lightweight Runtime Image
# ==========================================
FROM python:3.9-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH"

WORKDIR /app/backend

# Install ONLY the shared runtime library required by mysqlclient (no gcc or headers)
RUN apt-get update && apt-get install -y --no-install-recommends \
    libmariadb3 \
    && rm -rf /var/lib/apt/lists/*

# Copy the pre-built virtual environment from the builder stage
COPY --from=builder /opt/venv /opt/venv

# Copy your Django backend code
COPY . /app/backend

EXPOSE 8000

# Kept identical to your original startup command
CMD ["python3", "manage.py", "runserver", "0.0.0.0:8000"]

#RUN python manage.py migrate
#RUN python manage.py makemigrations
