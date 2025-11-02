# Makefile for Voice-to-Text Application
# Provides convenient commands for development, building, and deployment

.PHONY: help install run clean build-container run-container stop-container push-quay push-openshift deploy-openshift logs

# Default target
.DEFAULT_GOAL := help

# Variables
IMAGE_NAME := voice-to-text
IMAGE_TAG := latest
CONTAINER_NAME := voice-to-text
PORT := 7860

help: ## Show this help message
	@echo "Voice-to-Text Application - Available Commands"
	@echo "=============================================="
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

install: ## Install Python dependencies in virtual environment
	@echo "Installing dependencies..."
	python3 -m venv venv || true
	. venv/bin/activate && pip install --upgrade pip
	. venv/bin/activate && pip install -r requirements.txt
	@echo "✅ Dependencies installed"

run: ## Run the application locally
	@echo "Starting application..."
	@if [ ! -f .env ]; then \
		echo "⚠️  .env file not found. Creating from .env.example..."; \
		cp .env.example .env; \
		echo "Please edit .env with your configuration"; \
	fi
	. venv/bin/activate && python app.py

clean: ## Clean up temporary files and caches
	@echo "Cleaning up..."
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete 2>/dev/null || true
	find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
	rm -rf temp/ gradio_cached_examples/ flagged/ 2>/dev/null || true
	@echo "✅ Cleaned up temporary files"

build-container: ## Build container image with Podman
	@echo "Building container image..."
	podman build -t $(IMAGE_NAME):$(IMAGE_TAG) -f Containerfile .
	@echo "✅ Container image built: $(IMAGE_NAME):$(IMAGE_TAG)"

run-container: ## Run the application in a container
	@echo "Running container..."
	podman run -d \
		--name $(CONTAINER_NAME) \
		-p $(PORT):7860 \
		-e MODEL_URL=$${MODEL_URL:-http://host.containers.internal:8000/v1} \
		-e MODEL_NAME=$${MODEL_NAME:-RedHatAI/whisper-large-v3-turbo-quantized.w4a16} \
		-e API_KEY=$${API_KEY:-EMPTY} \
		$(IMAGE_NAME):$(IMAGE_TAG)
	@echo "✅ Container started. Access at http://localhost:$(PORT)"
	@echo "   View logs: make logs"

stop-container: ## Stop and remove the container
	@echo "Stopping container..."
	podman stop $(CONTAINER_NAME) 2>/dev/null || true
	podman rm $(CONTAINER_NAME) 2>/dev/null || true
	@echo "✅ Container stopped and removed"

logs: ## Show container logs
	podman logs -f $(CONTAINER_NAME)

push-quay: ## Build and push image to Quay.io registry
	@echo "Building and pushing to Quay.io..."
	@if [ -z "$$QUAY_USERNAME" ]; then \
		read -p "Enter your Quay.io username: " QUAY_USERNAME; \
		export QUAY_USERNAME; \
	fi; \
	podman build -t $(IMAGE_NAME):$(IMAGE_TAG) -f Containerfile . && \
	podman tag $(IMAGE_NAME):$(IMAGE_TAG) quay.io/$$QUAY_USERNAME/$(IMAGE_NAME):$(IMAGE_TAG) && \
	echo "Logging in to Quay.io..." && \
	podman login quay.io && \
	podman push quay.io/$$QUAY_USERNAME/$(IMAGE_NAME):$(IMAGE_TAG) && \
	echo "✅ Image pushed to quay.io/$$QUAY_USERNAME/$(IMAGE_NAME):$(IMAGE_TAG)" && \
	echo "   View at: https://quay.io/repository/$$QUAY_USERNAME/$(IMAGE_NAME)"

push-openshift: ## Build and push image to OpenShift registry
	@echo "Building and pushing to OpenShift registry..."
	@read -p "Enter your OpenShift project name: " PROJECT_NAME; \
	read -p "Enter OpenShift registry route (e.g., default-route-openshift-image-registry.apps.example.com): " REGISTRY; \
	podman build -t $(IMAGE_NAME):$(IMAGE_TAG) -f Containerfile . && \
	podman tag $(IMAGE_NAME):$(IMAGE_TAG) $${REGISTRY}/$${PROJECT_NAME}/$(IMAGE_NAME):$(IMAGE_TAG) && \
	podman login -u $(shell oc whoami) -p $(shell oc whoami -t) $${REGISTRY} && \
	podman push $${REGISTRY}/$${PROJECT_NAME}/$(IMAGE_NAME):$(IMAGE_TAG)
	@echo "✅ Image pushed to OpenShift registry"

deploy-openshift: ## Deploy to OpenShift
	@echo "Deploying to OpenShift..."
	@read -p "Have you updated openshift-deployment.yaml with your configuration? (y/n) " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		oc apply -f openshift-deployment.yaml && \
		echo "✅ Deployed to OpenShift" && \
		echo "   Get route: oc get route voice-to-text"; \
	else \
		echo "Please update openshift-deployment.yaml first"; \
	fi

test: ## Run tests (placeholder)
	@echo "Running tests..."
	@echo "⚠️  No tests defined yet"

lint: ## Run code linting
	@echo "Running linter..."
	. venv/bin/activate && python -m pip install black pylint --quiet
	. venv/bin/activate && black --check app.py
	@echo "✅ Linting complete"

format: ## Format code with black
	@echo "Formatting code..."
	. venv/bin/activate && python -m pip install black --quiet
	. venv/bin/activate && black app.py
	@echo "✅ Code formatted"

dev: install run ## Quick start for development (install + run)

docker-build: build-container ## Alias for build-container (Docker compatible)

docker-run: run-container ## Alias for run-container (Docker compatible)

docker-stop: stop-container ## Alias for stop-container (Docker compatible)
