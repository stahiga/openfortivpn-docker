FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y \
    openfortivpn \
    socat \
    python3 \
    python3-pexpect \
	ppp \
    && rm -rf /var/lib/apt/lists/*

COPY entry.py /entry.py

CMD ["python3", "/entry.py"]
