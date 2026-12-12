import os
from flask import Flask, jsonify, request
from app.calculator import add, divide, multiply, subtract
app = Flask(__name__)
VERSION = os.environ.get("APP_VERSION", "dev")
OPERATIONS = {"add": add, "subtract": subtract, "multiply": multiply, "divide": divide}

@app.get("/")
def index():
    return jsonify(app="jenkins-calculator", version=VERSION, message="Deployed by Jenkins")

@app.get("/health")
def health():
    return jsonify(status="ok")


@app.get("/<operation>")
def calculate(operation):
    if operation not in OPERATIONS:
        return jsonify(error=f"unknown operation: {operation}"), 404
    try:
        a = float(request.args["a"])
        b = float(request.args["b"])
        return jsonify(result=OPERATIONS[operation](a, b))
    except (KeyError, ValueError) as exc:
        return jsonify(error=str(exc)), 400
