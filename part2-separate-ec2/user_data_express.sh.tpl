#!/bin/bash
dnf update -y
dnf install -y nodejs

mkdir -p /home/ec2-user/express-app

cat <<'EOF' > /home/ec2-user/express-app/app.js
const express = require('express');
const axios = require('axios');
const app = express();

app.get('/', async (req, res) => {
  try {
    const response = await axios.get('http://FLASK_IP_PLACEHOLDER:5000/api/message');
    res.send(`<h1>$${response.data.message}</h1>`);
  } catch (err) {
    res.send('Error reaching backend: ' + err.message);
  }
});

app.listen(3000, () => console.log('Express running on port 3000'));
EOF

sed -i "s/FLASK_IP_PLACEHOLDER/${flask_ip}/" /home/ec2-user/express-app/app.js

cd /home/ec2-user/express-app
npm init -y
npm install express axios

nohup node /home/ec2-user/express-app/app.js > /home/ec2-user/express.log 2>&1 &
