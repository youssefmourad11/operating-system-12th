FROM alpine:3.20

WORKDIR /app

COPY brain.sh /app/brain.sh
RUN chmod +x /app/brain.sh

VOLUME ["/data"]

CMD ["/app/brain.sh"]
