FROM alpine:3.20
RUN apk add --no-cache bash coreutils procps
WORKDIR /app
COPY collect.sh .
RUN chmod +x collect.sh
CMD ["./collect.sh"]
