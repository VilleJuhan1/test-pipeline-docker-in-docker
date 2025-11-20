FROM alpine:latest

WORKDIR /app

COPY ./entrypoint.sh .
COPY ./pull-and-push.sh .

RUN chmod +x ./entrypoint.sh ./pull-and-push.sh

RUN apk add --no-cache git docker-cli

ENTRYPOINT [ "./entrypoint.sh" ]