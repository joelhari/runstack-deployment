FROM jenkins/jenkins:lts-jdk21

USER root

USER jenkins

# Install the Jenkins plugins declared in plugins.txt.
COPY --chown=jenkins:jenkins plugins.txt \
    /usr/share/jenkins/ref/plugins.txt

RUN jenkins-plugin-cli \
    --plugin-file /usr/share/jenkins/ref/plugins.txt