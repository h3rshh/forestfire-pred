# Use the official Python base image
# We recommend using a specific minor version for stability
FROM python:3.9-slim

# Set the working directory inside the container
WORKDIR /app

# Install system dependencies needed for libraries like numpy/scikit-learn
# We assume a clean base image, often necessary for compiling ML dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    libpq-dev \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# Copy the requirements file first to leverage Docker caching.
# If requirements.txt doesn't change, Docker uses the cached layers.
COPY requirements.txt /app/requirements.txt

# Install Python dependencies using pip
# gunicorn is included here as it's the standard production WSGI server
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of your application code
# This includes application.py, templates/, and the models/ directory
COPY . /app

# Set the environment variable to tell Flask how to run
ENV FLASK_APP=application.py

# Expose the port the application runs on (default for gunicorn/Flask)
EXPOSE 5000

# Command to run the application using gunicorn
# Syntax: gunicorn [module_name]:[flask_app_object_name]
# We use application:app based on your 'application.py' file where the Flask app object is 'app'
# --bind 0.0.0.0:8000 is often preferred in production, but 0.0.0.0:5000 is a safe start
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "application:app"]