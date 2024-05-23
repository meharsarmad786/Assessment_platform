#!/bin/bash

readonly DB_NAME="gec_assessment_platform_development"
readonly DB_URL_VARIABLE="HEROKU_POSTGRESQL_AMBER_URL" # e.g. check `heroku config --app gec-assessment-staging | grep POSTGRESQL`
readonly HEROKU_APP_NAME="gec-assessment-staging"

# end early if there's a mistake somewhere or if any of the commands run fail
set -e

function check_command() {
  local cmd=$1
  command -v "$cmd" >/dev/null 2>&1 || { echo >&2 "${cmd} command not found. Aborting..."; exit 1; }
}

function prompt_yes_no() {
  local prompt=$1
  local default_ans=$2
  local ans

  while true; do
    read -p "$prompt" -n 1 -r
    echo
    if [[ -z "$REPLY" ]]; then
      ans=$default_ans
    else
      ans=$(echo "$REPLY" | tr '[:upper:]' '[:lower:]')
    fi
    case $ans in
      y|yes ) return 0;;
      n|no ) return 1;;
      * ) echo "Please answer yes or no.";;
    esac
  done
}

function sync_development_db() {
  # check if necessary commands are available
  check_command "pg_dump"
  check_command "dropdb"
  check_command "heroku"

  # get current timestamp for backup filename
  local timestamp=$(date +"%Y-%m-%d_%H-%M-%S")

  # create backup of local development database
  if prompt_yes_no "Do you want to create a backup of the local development database? [Y/n]: " "y"; then
    echo "Creating backup of local development database..."
    pg_dump $DB_NAME > "$DB_NAME-$timestamp.sql"
    echo "Backup created: $DB_NAME-$timestamp.sql"
  else
    echo "Skipping backup creation."
  fi

  # confirmation prompt to drop local development database
  if ! prompt_yes_no "Are you sure you want to drop the local development database? [y/N]: " "n"; then
    echo "Database restore aborted."
    exit 1
  fi

  # drop the local development database
  echo "Dropping local development database..."
  dropdb $DB_NAME

  # restore the staging database to the local development environment
  echo "Restoring staging database to local development environment..."
  heroku pg:pull $DB_URL_VARIABLE $DB_NAME --app $HEROKU_APP_NAME

  echo "Database restore complete."
}

# call the function
sync_development_db
