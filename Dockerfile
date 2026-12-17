
FROM ubuntu:24.04

RUN apt-get update && apt-get install -y \
    fortune-mod \
    cowsay \
    netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY wisecow.sh .

RUN chmod +x wisecow.sh

ENV PATH="/usr/games:/usr/bin:${PATH}"

EXPOSE 4499

CMD ["./wisecow.sh"]
