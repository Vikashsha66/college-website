.PHONY: help build push run test clean

# Variables
IMAGE_NAME = college-website
TAG = latest
ECR_REPO = YOUR_ECR_REPOSITORY_URI
PORT = 8080

help:
	@echo "Available commands:"
	@echo "  make build        - Build Docker image"
	@echo "  make run          - Run container locally"
	@echo "  make stop         - Stop running container"
	@echo "  make push         - Push image to ECR"
	@echo "  make test         - Run tests"
	@echo "  make lint         - Run linters"
	@echo "  make clean        - Remove Docker images"
	@echo "  make deploy       - Full deployment pipeline"

build:
	docker build -t $(IMAGE_NAME):$(TAG) .

build-dev:
	docker build -t $(IMAGE_NAME)-dev:$(TAG) -f Dockerfile.dev .

run:
	docker run -d -p $(PORT):80 --name $(IMAGE_NAME) $(IMAGE_NAME):$(TAG)

run-dev:
	docker run -d -p 3000:3000 --name $(IMAGE_NAME)-dev -v $(PWD):/app $(IMAGE_NAME)-dev:$(TAG)

stop:
	docker stop $(IMAGE_NAME) || true
	docker rm $(IMAGE_NAME) || true
	docker stop $(IMAGE_NAME)-dev || true
	docker rm $(IMAGE_NAME)-dev || true

push:
	aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin $(ECR_REPO)
	docker tag $(IMAGE_NAME):$(TAG) $(ECR_REPO):$(TAG)
	docker push $(ECR_REPO):$(TAG)

test:
	npm test

lint:
	npm run lint

clean:
	docker system prune -f
	docker images | grep $(IMAGE_NAME) | awk '{print $$3}' | xargs docker rmi -f || true

deploy: build test push

# Docker Compose commands
compose-up:
	docker-compose up -d

compose-down:
	docker-compose down

compose-logs:
	docker-compose logs -f

# Development
dev:
	npm run start

install:
	npm ci

# Health check
health:
	curl -f http://localhost:$(PORT)/ || echo "Container is not healthy"