from flask import Flask, jsonify
import os

app = Flask(__name__)

APP_NAME = os.getenv('APP_NAME', 'MyDevOpsApp')
APP_PORT = int(os.getenv('APP_PORT', 5000))

@app.route('/')
def home():
    return f"<h1>Welcome to {APP_NAME}</h1><p>Deployed via DevOps pipeline</p>"

@app.route('/health')
def health():
    return jsonify({"status": "healthy", "app": APP_NAME}), 200

if __name__ == '__main__':
    app.run(host='127.0.0.1', port=APP_PORT)
