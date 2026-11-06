#! /usr/bin/env bash

#set -e
#set -x

# Let the DB start
#python app/backend_pre_start.py

# Run migrations
#alembic upgrade head

# Create initial data in DB
#python app/initial_data.py


#!/usr/bin/env bash

set -e
set -x

# Let the DB start
python backend/app/backend_pre_start.py

# Run database migrations
alembic -c backend/alembic.ini upgrade head

# Create initial data
python backend/app/initial_data.py
