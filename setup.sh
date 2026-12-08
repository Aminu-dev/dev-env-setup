#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "Project directory: $SCRIPT_DIR"

echo "Welcome to the development environment setup!"

if [ -f "$SCRIPT_DIR/.env" ]; then
	# shellcheck source=/dev/null
	source "$SCRIPT_DIR/.env"
fi 

: "${APP_ENV:?APP_ENV is required}"
: "${DATABASE_NAME:?DATABASE_NAME is required}"
export APP_ENV DATABASE_NAME
echo "Environment: $APP_ENV"
echo "Database: $DATABASE_NAME"



if command -v python3 >/dev/null 2>&1; then

	echo "Checking Python..."
	PYTHON_VERSION=$(python3 --version)
	echo "$PYTHON_VERSION detected."

else
	echo "ERROR: Python3 was not found"
	exit 1

fi

if command -v git >/dev/null 2>&1; then

	echo "Checking Git..."
	GIT_VERSION=$(git --version)
	echo "$GIT_VERSION detected."

else
	echo "ERROR: Git was not found"
	exit 1

fi

if [ -d "/opt/venv" ]; then

    echo "Using pre-built Docker virtual environment at /opt/venv."
    VENV_PYTHON="/opt/venv/bin/python"

else

    if [ -d "$SCRIPT_DIR/source_code/.venv" ]; then
        echo "Virtual environment already exists."
    else
        echo "Creating your Virtual environment"
        if python3 -m venv "$SCRIPT_DIR/source_code/.venv"; then
            echo "environment created successfully"
        else
            echo "ERROR: Could not create environment"
            exit 1
        fi
    fi

    VENV_PYTHON="$SCRIPT_DIR/source_code/.venv/bin/python"

    if [ -f "$SCRIPT_DIR/requirements.txt" ]; then
        echo "Checking if requirements are available"
        if "$VENV_PYTHON" -m pip install -r "$SCRIPT_DIR/requirements.txt"; then
            echo "Dependencies successfully installed"
        else
            echo "Something went wrong"
            exit 1
        fi
    else
        echo "WARNING: requirements.txt not found. Skipping dependency installation."
    fi

fi



if [ -d "$SCRIPT_DIR/source_code/Hello-World/.git" ]; then

    echo "Repository already exists."

else
    echo "Repository not found. Cloning..."

    if git clone "https://github.com/octocat/Hello-World.git" "$SCRIPT_DIR/source_code/Hello-World"; then
    	echo "Git Repo cloned successfully!"
    else
    	echo "Repo failed to clone"
    	exit 1
    fi
    
fi


DATABASE_PATH="$SCRIPT_DIR/source_code/${DATABASE_NAME}.sqlite3"

if [ -f "$DATABASE_PATH" ]; then

    echo "Database already exists."

else
    echo "Database does not exist. Creating..."

    if "$VENV_PYTHON" -c 'import sqlite3, sys; connection = sqlite3.connect(sys.argv[1]); connection.close()' "$DATABASE_PATH"; then

		echo "Database created"
	else
		echo "ERROR: Database creation has failed."
    	exit 1
	fi

fi







