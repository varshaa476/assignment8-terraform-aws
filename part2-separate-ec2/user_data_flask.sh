#!/bin/bash
dnf update -y
dnf install -y python3 python3-pip

mkdir -p /home/ec2-user/flask-app

cat <<EOF > /home/ec2-user/flask-app/app.py
from flask import Flask, jsonify

app = Flask(__name__)

@app.route('/api/message')
def message():
    return jsonify({"message": "Hello from Flask backend!"})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
EOF

pip3 install flask

nohup python3 /home/ec2-user/flask-app/app.py > /home/ec2-user/flask.log 2>&1 &
