#!/bin/bash
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# check version of command and save result to file
check_version() {
    if command_exists "$1"; then
        VERSION=$("$1" --version 2>&1 | head -n 1)
        echo "$VERSION" > "$2"
    else
        echo "Command $1 not found." > "$2"
    fi
}

sudo yum update -y

# Docker
if command_exists docker; then
    echo "Docker is already installed."
else
    echo "Docker not found. Installing Docker..."
    # Встановлення Docker (для Amazon Linux)
    sudo yum install -y docker
    sudo systemctl start docker
    sudo systemctl enable docker
    sudo usermod -aG docker $USER
    echo "Docker installed."
fi

# Docker Compose
if command_exists docker-compose; then
    echo "Docker Compose is already installed."
else
    echo "Docker Compose not found. Installing Docker Compose..."
    # Встановлення Docker Compose (для Amazon Linux)
    DOCKER_COMPOSE_VERSION=$(curl -s https://api.github.com/repos/docker/compose/releases/latest | grep '"tag_name"' | sed -E 's/.*"([^"]+)".*/\1/')
    sudo curl -L "https://github.com/docker/compose/releases/download/${DOCKER_COMPOSE_VERSION}/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
    echo "Docker Compose installed."
fi

# Python
if command_exists python3; then
    PYTHON_VERSION=$(python3 --version | awk '{print $2}')
    PYTHON_MAJOR_MINOR=$(echo "$PYTHON_VERSION" | awk -F. '{print $1"."$2}')
    if (( $(echo "$PYTHON_MAJOR_MINOR < 3.9" | bc -l) )); then
        echo "Python is installed but version is less than 3.9. Installing Python 3.9..."
        sudo yum install -y python3.9
        sudo update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.9 1
        sudo update-alternatives --set python3 /usr/bin/python3.9
        echo "Python 3.9 installed."
    else
        echo "Python is already installed and version is $PYTHON_VERSION."
    fi
else
    echo "Python not found. Installing Python 3.9..."
    sudo yum install -y python3.9
    sudo update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.9 1
    sudo update-alternatives --set python3 /usr/bin/python3.9
    echo "Python 3.9 installed."
fi

# pip
if command_exists pip3; then
    echo "pip is already installed."
else
    echo "pip not found. Installing pip..."
    sudo yum install -y python3-pip
    echo "pip installed."
fi

# torch, torchvision, pillow
echo "Installing libraries: torch, torchvision, pillow..."
pip3 install torch torchvision pillow
echo "Libraries installed."

check_version "docker", "install.log";
check_version "docker-compose", "install.log"
check_version "python3", "install.log"
check_version "pip3", "install.log"
