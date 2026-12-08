# Local Development Environment Setup Automation

## Overview

This project automates the setup and validation of a local Python development environment using Bash, Docker, Docker Compose, and GitHub Actions.

The setup script checks required system tools, loads environment configuration safely, configures an isolated Python virtual environment, installs dependencies, clones an example Git repository, and initializes a SQLite test database. The project includes an optimized multi-layer Dockerfile with persistent Docker Compose storage and an automated CI pipeline that lints, builds, and smoke-tests the setup on every push.

## Features

- **Prerequisite Checks:** Verifies that Python 3 and Git are installed before executing setup steps.
- **Flexible Configuration:** Loads variables from a local `.env` file when present or accepts runtime environment variables injected via Docker or CI.
- **Fail-Fast Validation:** Uses Bash parameter expansion (`:?`) and strict exit codes (`exit 1`) to catch missing configuration or command failures immediately.
- **Idempotent Execution:** Detects existing directories, virtual environments, repositories, and databases so repeated runs safely skip completed steps.
- **Optimized Containerization:** Pre-builds a Python virtual environment (`/opt/venv`) and caches `requirements.txt` layers at image build time for fast container startup.
- **Persistent Storage:** Uses Docker Compose named volumes (`source_date`) so cloned repositories and SQLite databases persist across container restarts.
- **Automated CI Pipeline:** Runs `shellcheck` static analysis, Docker image builds, and container smoke tests on every push and pull request via GitHub Actions.

## Technologies

- **Scripting & Linting:** Bash, ShellCheck
- **Language & Database:** Python 3, pip, `venv`, SQLite 3
- **Containers & Orchestration:** Docker, Docker Compose
- **CI/CD & Version Control:** Git, GitHub Actions

## Prerequisites

To run the script directly on your host machine:

- macOS or a Debian-based Linux distribution (e.g., Ubuntu / WSL 2)
- Bash
- Python 3 with `venv` support (`python3-venv` on Ubuntu)
- Git
- Internet access to install dependencies and clone the example repository

To run with containers:

- Docker Engine or Docker Desktop (with Docker Compose V2)

## Configuration

Create a local `.env` file in the project root (excluded from Git and Docker images):

```bash
APP_ENV=development
DATABASE_NAME=dev_test_db
```

| Variable | Purpose |
| :--- | :--- |
| `APP_ENV` | Name of the target environment (e.g., `development`, `testing`) |
| `DATABASE_NAME` | Name of the SQLite database file (without the `.sqlite3` extension) |

## Usage

### Option 1: Run Locally with Bash

```bash
bash setup.sh
```

On the first run, the script creates `source_code/`, sets up `source_code/.venv`, installs dependencies from `requirements.txt`, clones the example repository, and creates `<DATABASE_NAME>.sqlite3`. Running it again skips existing resources.

### Option 2: Run with Docker Compose (Recommended for Containers)

1. Start the container and build the image:
   ```bash
   docker compose up --build
   ```
2. Run a second time to verify persistence across runs:
   ```bash
   docker compose up
   ```
3. Reset containers and wipe persistent volume data when testing from scratch:
   ```bash
   docker compose down -v
   ```

### Option 3: Run Directly with Docker CLI

```bash
docker build -t dev-env .
docker run --rm --env-file .env dev-env
```

Or inject environment variables directly without a `.env` file (used in CI):

```bash
docker run --rm -e APP_ENV=testing -e DATABASE_NAME=ci_test_db dev-env
```

## Architecture & Design Decisions

- **Build-Time vs. Run-Time Separation:** Static Python dependencies from `requirements.txt` are installed into `/opt/venv` during `docker build` (`RUN`) and exposed via `ENV PATH="/opt/venv/bin:$PATH"`. Dynamic, environment-specific tasks (validating variables and initializing `<DATABASE_NAME>.sqlite3`) execute at container startup (`CMD`).
- **Secrets Hygiene:** `.env` is excluded via both `.gitignore` and `.dockerignore` so credentials never enter version control or immutable Docker image layers. Configuration is injected strictly at runtime via `--env-file` or `-e` flags.
- **Cross-Environment Compatibility:** `setup.sh` detects `/opt/venv` when running inside Docker and falls back to creating a local `source_code/.venv` when executed directly on a developer's host machine.

## CI Pipeline

Every push and pull request to `main` triggers `.github/workflows/ci.yml`, which executes:

1. **Checkout:** Clones the repository on `ubuntu-latest`.
2. **Static Analysis:** Runs `shellcheck setup.sh` to catch Bash syntax, quoting, and portability issues.
3. **Container Build:** Builds the Ubuntu 24.04 Docker image (`docker build -t dev-env .`).
4. **Smoke Test:** Runs the container with injected test environment variables (`APP_ENV=testing`, `DATABASE_NAME=ci_test_db`) to verify end-to-end execution.
