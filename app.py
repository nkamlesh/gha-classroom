from flask import Flask, jsonify
app = Flask(__name__)

@app.get("/")
def index():
    return "<h1>GitHub Actions Classroom</h1><p>Version 1</p>"

@app.get("/health")
def health():
    return jsonify(status="ok")
