# Building and deploying from within a container

The project is a deployment pipeline test that uses [pull-and-push-script](https://github.com/VilleJuhan1/shell-script-for-pulling-building-and-pushing-container-image) as a base but takes it a step further by containerizing the whole process.

# How to build

```bash
docker build -t pull-and-push .
```

## How to run

Using a separate .env file with DOCKER_USER and DOCKER_PWD variables set:

```bash
docker run --env-file .env -v /var/run/docker.sock:/var/run/docker.sock pull-and-push owner/repo dockerhub-user/repo
```

Using environmental variables:

```bash
docker run -e DOCKER_USER=myuser -e DOCKER_PWD=mytoken -v /var/run/docker.sock:/var/run/docker.sock pull-and-push owner/repo dockerhub-user/repo
```
