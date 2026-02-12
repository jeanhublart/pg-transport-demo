#!/bin/bash

### Logs

NC='\033[0m'

print_blue() {
    BLUE='\033[0;34m'
    echo -e "${BLUE}$1${NC}"
}

print_green() {
    GREEN='\033[0;32m'
    echo -e "${GREEN}$1${NC}"
}

print_yellow() {
    YELLOW='\033[1;33m'
    echo -e "${YELLOW}$1${NC}"
}

print_red() {
    RED='\033[0;31m'
    echo -e "${RED}$1${NC}"
}

print_cyan() {
    CYAN='\033[0;36m'
    echo -e "${CYAN}$1${NC}"
}

### Prompts

prompt_continue() {
    local message="$1"
    local skip_message="${2:-Step was ignored.}"
    local no_message="${3:-Execution was stopped.}"
    local confirm

    echo ""
    read -p "$message (yes/skip/no): " confirm

    if [ "$confirm" = "yes" ]; then
        echo ""
        return 0
    elif [ "$confirm" = "skip" ]; then
        echo ""
        print_yellow "$skip_message"
        return 1
    elif [ "$confirm" = "no" ]; then
        echo ""
        print_red "$no_message"
        exit 0
    else
        print_red "Invalid response. Please answer 'yes', 'skip' or 'no'."
        prompt_continue "$@"
    fi
}

### Connect and run psql command on source and target DBs

sql_on_frankfurt_source() {
    print_cyan "[SOURCE DB Frankfurt] Connecting to $FRANKFURT_SOURCE_DB_NAME with username $DB_USERNAME"
    PGPASSWORD=$FRANKFURT_SOURCE_DB_PASSWORD psql -h "$FRANKFURT_SOURCE_DB_ENDPOINT" -p "$DB_PORT" -U "$DB_USERNAME" -d "$FRANKFURT_SOURCE_DB_NAME" --pset=pager=off "$@"
}

sql_on_ireland_source() {
    print_cyan "[SOURCE DB Ireland] Connecting to $IRELAND_SOURCE_DB_NAME with username $DB_USERNAME"
    PGPASSWORD=$IRELAND_SOURCE_DB_PASSWORD psql -h "$IRELAND_SOURCE_DB_ENDPOINT" -p "$DB_PORT" -U "$DB_USERNAME" -d "$IRELAND_SOURCE_DB_NAME" --pset=pager=off "$@"
}

sql_on_target_frankfurt() {
    print_cyan "[TARGET DB Frankfurt] Connecting to $FRANKFURT_TARGET_DB_NAME with username $DB_USERNAME"
    PGPASSWORD=$FRANKFURT_TARGET_DB_PASSWORD psql -h "$FRANKFURT_TARGET_DB_ENDPOINT" -p "$DB_PORT" -U "$DB_USERNAME" -d "$FRANKFURT_TARGET_DB_NAME" --pset=pager=off "$@"
}

### Source DBs schema and data management

create_schema_on_source_db() {
    local db_name="$1"
    local sql_command="$2"

    echo ""
    print_green "Creating demo schema on $db_name DB..."
    $sql_command -f "$SCRIPT_DIR/sql/create_schema.sql"
}

verify_schema_on_source_db() {
    local db_name="$1"
    local sql_command="$2"

    echo ""
    print_yellow "Verifying created schema on $db_name DB..."
    $sql_command -c "\dt"
    echo ""
    print_yellow "--- leads table details ---"
    $sql_command -c "\d leads"
    echo ""
    print_yellow "--- interactions table details ---"
    $sql_command -c "\d interactions"
    echo ""
    print_yellow "--- purchases table details ---"
    $sql_command -c "\d purchases"
}

add_demo_data_in_source_db() {
    local db_name="$1"
    local sql_command="$2"
    local input_leads="$3"

    echo ""
    print_green "Inserting demo data on $db_name DB..."
    print_cyan "Number of leads: $input_leads"
    $sql_command -v num_leads="$input_leads" -f "$SCRIPT_DIR/sql/populate_data.sql"
}

verify_data_on_db() {
    local db_name="$1"
    local sql_command="$2"

    echo ""
    echo "--- First 10 rows of leads ---"
    $sql_command -c "SELECT * FROM leads LIMIT 10;"
    echo ""
    echo "--- First 10 rows of interactions ---"
    $sql_command -c "SELECT * FROM interactions LIMIT 10;"
    echo ""
    echo "--- First 10 rows of purchases ---"
    $sql_command -c "SELECT * FROM purchases LIMIT 10;"
    echo ""
    print_yellow "--- Statistics ---"
    $sql_command -c "SELECT 'leads' as table_name, COUNT(*) as count FROM leads UNION ALL SELECT 'interactions', COUNT(*) FROM interactions UNION ALL SELECT 'purchases', COUNT(*) FROM purchases;"
    echo ""
    print_yellow "--- Database size ---"
    $sql_command -c "SELECT pg_size_pretty(pg_database_size(current_database())) as database_size;"
}

### PG Transport Configuration helper

current_pg_transport_extension_parameters() {
    local db_name="$1"
    local sql_command="$2"

    print_green "Configuring $db_name database..."

    print_yellow "--- Currently configured postgres extensions ---"
    $sql_command -c "SELECT * FROM pg_extension;"

    print_yellow "Configuring pg_transport extension..."
    $sql_command -c "CREATE EXTENSION IF NOT EXISTS pg_transport;"

    print_yellow "--- Reading current parameters ---"
    $sql_command -c "SHOW pg_transport.num_workers;"
    $sql_command -c "SHOW pg_transport.timing;"
    $sql_command -c "SHOW pg_transport.work_mem;"
    $sql_command -c "SHOW pg_transport.max_worker_processes;" || true
}
