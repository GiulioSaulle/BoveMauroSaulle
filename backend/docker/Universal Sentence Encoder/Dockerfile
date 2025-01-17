# Usa un'immagine base Python
FROM python:3.9-slim

# Imposta la directory di lavoro
WORKDIR /app

# Copia i file necessari
COPY requirements.txt requirements.txt
COPY app.py app.py

# Installa le dipendenze
RUN pip install --no-cache-dir -r requirements.txt

# Esponi la porta 8080
EXPOSE 8080

# Comando per avviare l'app
CMD ["gunicorn", "-b", "0.0.0.0:8080", "app:app"]
