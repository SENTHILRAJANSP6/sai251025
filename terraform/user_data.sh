#!/bin/bash
set -e

apt-get update -y
apt-get install -y apt-transport-https ca-certificates curl software-properties-common git openjdk-11-jdk unzip

# Install Docker
curl -fsSL https://get.docker.com | sh
usermod -aG docker ubuntu

# Install docker compose plugin
apt-get install -y docker-compose-plugin

# Install AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# Create working directory
mkdir -p /opt/ci
cd /opt/ci

cat <<EOF > docker-compose.ci.yml
version: "3.8"
services:
  jenkins:
    image: jenkins/jenkins:lts-jdk11
    user: root
    ports:
      - "8080:8080"
    volumes:
      - jenkins_home:/var/jenkins_home
      - /var/run/docker.sock:/var/run/docker.sock
  sonarqube:
    image: sonarqube:community
    ports:
      - "9000:9000"
  nexus:
    image: sonatype/nexus3
    ports:
      - "8081:8081"
volumes:
  jenkins_home:
EOF

docker compose up -d
