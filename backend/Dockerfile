FROM python:3.12-slim

WORKDIR /code

# Pehle requirements copy aur install (taake build tez ho)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Phir baqi code aur curriculum data
COPY ./app ./app
COPY ./data ./data

# App chalane ka command
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
