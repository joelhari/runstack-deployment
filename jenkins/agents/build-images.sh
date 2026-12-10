docker build \
    -t jenkins-docker-agent-node:1.0 \
    ./node

docker build \
    -t jenkins-docker-agent-gradle:1.0 \
    ./gradle

docker build \
    --build-arg DOCKER_GID=$(stat -c '%g' /var/run/docker.sock) \
    -t jenkins-docker-agent-docker:1.0 \
    ./docker