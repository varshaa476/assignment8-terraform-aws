#!/bin/bash
# Update and install dependencies
dnf update -y
dnf install -y python3 python3-pip git

# Install Node.js 18
curl -fsSL https://rpm.nodesource.com/setup_18.x | bash -
dnf install -y nodejs

# Create app directories
mkdir -p /home/ec2-user/flask-app
mkdir -p /home/ec2-user/express-app

# --- Flask backend ---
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

# --- Express frontend ---
cat <<EOF > /home/ec2-user/express-app/app.js
const express = require('express');
const axios = require('axios');
const app = express();

app.get('/', async (req, res) => {
  try {
    const response = await axios.get('http://localhost:5000/api/message');
    res.send(\`<h1>\${response.data.message}</h1>\`);
  } catch (err) {
    res.send('Error reaching backend: ' + err.message);
  }
});

app.listen(3000, () => console.log('Express running on port 3000'));
EOF

cd /home/ec2-user/express-app
npm init -y
npm install express axios

# --- Start both apps ---
nohup python3 /home/ec2-user/flask-app/app.py > /home/ec2-user/flask.log 2>&1 &
nohup node /home/ec2-user/express-app/app.js > /home/ec2-user/express.log 2>&1 &
