#!/bin/bash

set -x

SSL_DIR="/etc/ssl/"
DATA_SSL="/opt/app/ts_data/ssl"

if [ ! -d "$SSL_DIR" ]; then
  mkdir $SSL_DIR
fi

rm -f $SSL_DIR/local_testsigmaos_com.key
rm -f $SSL_DIR/local_testsigmaos_com.pem

if [ -d "$DATA_SSL" ]; then
  cp $DATA_SSL/local_testsigmaos_com.key /etc/ssl/local_testsigmaos_com.key
  cp $DATA_SSL/local_testsigmaos_com.pem /etc/ssl/local_testsigmaos_com.pem
else
  wget -q -O $SSL_DIR/local_testsigmaos_com.key https://s3.amazonaws.com/public-assets.testsigma.com/os_certificates/local_testsigmaos_com.key
  wget -q -O $SSL_DIR/local_testsigmaos_com.pem https://s3.amazonaws.com/public-assets.testsigma.com/os_certificates/local_testsigmaos_com.pem
fi

echo "---------------------- Starting Backend ----------------------"

# Start backend in background
/opt/app/start.sh --TS_DATA_DIR=$TS_DATA_DIR &

# Wait for backend to be ready (check if port 9090 is listening)
echo "Waiting for backend to be ready..."
BACKEND_READY=0
for i in {1..60}; do
    # Check if port 9090 is listening or if backend responds
    if (nc -z localhost 9090 2>/dev/null) || (curl -s -f http://localhost:9090/ > /dev/null 2>&1) || (curl -s -f http://localhost:9090/actuator/health > /dev/null 2>&1); then
        BACKEND_READY=1
        echo "Backend is ready!"
        break
    fi
    if [ $((i % 5)) -eq 0 ]; then
        echo "Waiting for backend... ($i/60)"
    fi
    sleep 2
done

if [ $BACKEND_READY -eq 0 ]; then
    echo "WARNING: Backend did not become ready, but continuing anyway..."
fi

echo "---------------------- Starting Nginx ----------------------"

/usr/sbin/nginx

# Keep container running
wait