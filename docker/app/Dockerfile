FROM python:3.11-slim
WORKDIR /app
COPY app.py /app/app.py
RUN pip install --no-cache-dir flask
ENV PYTHONUNBUFFERED=1
EXPOSE 8080
CMD ["python3", "app.py"]

