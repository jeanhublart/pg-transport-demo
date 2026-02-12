#!/bin/bash

#################
### Initial setup
#################

set -e

### Required environment variables:
# - FRANKFURT_SOURCE_DB_PASSWORD
# - IRELAND_SOURCE_DB_PASSWORD
# - FRANKFURT_TARGET_DB_PASSWORD
set -a
source .env
set +a

### Local variables from environment
export TF_VAR_frankfurt_source_db_password="$FRANKFURT_SOURCE_DB_PASSWORD"
export TF_VAR_ireland_source_db_password="$IRELAND_SOURCE_DB_PASSWORD"
export TF_VAR_frankfurt_target_db_password="$FRANKFURT_TARGET_DB_PASSWORD"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$(dirname "$0")/.."

source "$SCRIPT_DIR/tools.sh"

# Initialize check files
FRANKFURT_SOURCE_CHECK_FILE="$SCRIPT_DIR/check_frankfurt_source_data.txt"
IRELAND_SOURCE_CHECK_FILE="$SCRIPT_DIR/check_ireland_source_data.txt"

> "$FRANKFURT_SOURCE_CHECK_FILE"
> "$IRELAND_SOURCE_CHECK_FILE"

#########################
### Deploy infrastructure
#########################

echo ""
print_blue "========================="
print_blue "Infrastructure Deployment"
print_blue "========================="

### Terraform init
if prompt_continue "Initialize Terraform?"; then
    print_cyan ">>> terraform init..."
    terraform init
fi

### Terraform validate
if prompt_continue "Validate configuration?"; then
    print_cyan ">>> terraform validate..."
    terraform validate
fi

### Terraform plan
if prompt_continue "Display Terraform plan?"; then
    print_cyan ">>> terraform plan..."
    terraform plan
fi

### Terraform apply
if prompt_continue "Apply this plan?" "Infrastructure deployment skipped."; then
    print_cyan ">>> terraform apply..."
    terraform apply -auto-approve
fi

### Terraform outputs
print_yellow "Retrieving connection parameters..."

DB_PORT=$(terraform output -raw db_port)
DB_USERNAME=$(terraform output -raw db_username)

FRANKFURT_SOURCE_DB_ENDPOINT=$(terraform output -raw frankfurt_source_db_endpoint)
IRELAND_SOURCE_DB_ENDPOINT=$(terraform output -raw ireland_source_db_endpoint)
FRANKFURT_TARGET_DB_ENDPOINT=$(terraform output -raw frankfurt_target_db_endpoint)

FRANKFURT_SOURCE_DB_NAME=$(terraform output -raw frankfurt_source_db_name)
IRELAND_SOURCE_DB_NAME=$(terraform output -raw ireland_source_db_name)
FRANKFURT_TARGET_DB_NAME=$(terraform output -raw frankfurt_target_db_name)

###############################
### Initialize source databases
###############################

echo ""
print_blue "=========================================="
print_blue "Initialize source databases with demo data"
print_blue "=========================================="

### Create demo schema on source databases
if prompt_continue "Create source databases schema?" "Schema creation skipped."; then
    # Execute both schema creations in parallel
    create_schema_on_source_db "Frankfurt" "sql_on_frankfurt_source"

    create_schema_on_source_db "Ireland" "sql_on_ireland_source"

    echo ""
    print_green "Schema creation completed for both databases."

    # Verify both schemas in parallel
    echo ""
    print_green "Schema verification on Frankfurt source DB."
    verify_schema_on_source_db "Frankfurt" "sql_on_frankfurt_source"

    echo ""
    print_green "Schema verification on Ireland source DB."
    verify_schema_on_source_db "Ireland" "sql_on_ireland_source"

    echo ""
    print_green "Schema verification completed for both databases."
fi

### Add demo data in source DBs
while prompt_continue "Add demo data in source databases?" "No data added, source databases are empty."; do
    # Execute both insertions in parallel

    read -p "Number of leads to insert in Frankfurt source DB: " frankfurt_sourcedb_num_leads
    read -p "Number of leads to insert in Ireland source DB: " ireland_sourcedb_num_leads

    add_demo_data_in_source_db "Frankfurt" "sql_on_frankfurt_source" "$frankfurt_sourcedb_num_leads" &
    PID_FRANKFURT=$!

    add_demo_data_in_source_db "Ireland" "sql_on_ireland_source" "$ireland_sourcedb_num_leads" &
    PID_IRELAND=$!

    # Wait for both processes to complete
    wait $PID_FRANKFURT
    wait $PID_IRELAND

    echo ""
    print_green "Demo data insertion completed for both databases."
done

### Verify inserted data in source DBs
echo ""
echo "====================================================="
echo "Source databases inserted data verification - $(date)"
echo "====================================================="

echo ""
print_yellow "Verifying inserted data (saved to $FRANKFURT_SOURCE_CHECK_FILE)..."
verify_data_on_db "Frankfurt" "sql_on_frankfurt_source" > "$FRANKFURT_SOURCE_CHECK_FILE" &
PID_FRANKFURT=$!

echo ""
print_yellow "Verifying inserted data (saved to $IRELAND_SOURCE_CHECK_FILE)..."
verify_data_on_db "Ireland" "sql_on_ireland_source" > "$IRELAND_SOURCE_CHECK_FILE" &
PID_IRELAND=$!

# Wait for both processes to complete
wait $PID_FRANKFURT
wait $PID_IRELAND

echo ""
print_green "Data verification completed for both databases."

#####################################
### Configure databases for Transport
#####################################

echo ""
print_blue "========================================"
print_blue "Configure source databases for Transport"
print_blue "========================================"

### Configure databases for PG Transport
if prompt_continue "Configure databases for PG Transport?" "Databases configuration for PG Transport skipped."; then

    ##################################################
    ### Frankfurt source DB PG Transport configuration
    ##################################################

    ### Show current DB parameters
    current_pg_transport_extension_parameters "Frankfurt source" "sql_on_frankfurt_source"

    echo ""
    print_green "Run these commands to modify parameters for Source DB (Frankfurt):"

    echo ""
    print_yellow "aws rds modify-db-parameter-group --region \"eu-central-1\" --db-parameter-group-name $(terraform output -raw 'frankfurt_source_db_parameter_group_name') --parameters \"ParameterName=max_worker_processes,ParameterValue=39,ApplyMethod=pending-reboot\""

    echo ""
    print_yellow "aws rds reboot-db-instance --region \"eu-central-1\" --db-instance-identifier $(terraform output -raw 'frankfurt_source_db_instance_identifier')"

    echo ""
    print_yellow "aws rds describe-db-parameters --region \"eu-central-1\" --db-parameter-group-name $(terraform output -raw 'frankfurt_source_db_parameter_group_name') --query \"Parameters[?ParameterName=='max_worker_processes']\" --output table"

    ################################################
    ### Ireland source DB PG Transport configuration
    ################################################

    current_pg_transport_extension_parameters "Ireland source" "sql_on_ireland_source"

    echo ""
    print_green "Run these commands to modify parameters for Source DB (Ireland):"

    echo ""
    print_yellow "aws rds modify-db-parameter-group --region \"eu-west-1\" --db-parameter-group-name $(terraform output -raw 'ireland_source_db_parameter_group_name') --parameters \"ParameterName=max_worker_processes,ParameterValue=39,ApplyMethod=pending-reboot\""

    echo ""
    print_yellow "aws rds reboot-db-instance --region \"eu-west-1\" --db-instance-identifier $(terraform output -raw 'ireland_source_db_instance_identifier')"

    echo ""
    print_yellow "aws rds describe-db-parameters --region \"eu-west-1\" --db-parameter-group-name $(terraform output -raw 'ireland_source_db_parameter_group_name') --query \"Parameters[?ParameterName=='max_worker_processes']\" --output table"


    ##################################################
    ### Frankfurt target DB PG Transport configuration
    ##################################################

    current_pg_transport_extension_parameters "Frankfurt target" "sql_on_target_frankfurt" "eu-central-1" "frankfurt_target_db_parameter_group_name" "frankfurt_target_instance_identifier"

    echo ""
    print_green "Run these commands to modify parameters for Target DB (Frankfurt):"

    echo ""
    print_yellow "aws rds modify-db-parameter-group --region \"eu-central-1\" --db-parameter-group-name $(terraform output -raw 'frankfurt_target_db_parameter_group_name') --parameters \"ParameterName=max_worker_processes,ParameterValue=39,ApplyMethod=pending-reboot\""

    echo ""
    print_yellow "aws rds reboot-db-instance --region \"eu-central-1\" --db-instance-identifier $(terraform output -raw 'frankfurt_target_db_instance_identifier')"

    echo ""
    print_yellow "aws rds describe-db-parameters --region \"eu-central-1\" --db-parameter-group-name $(terraform output -raw 'frankfurt_target_db_parameter_group_name') --query \"Parameters[?ParameterName=='max_worker_processes']\" --output table"

    ### Configuration completed for all databases
    echo ""
    print_green "Source databases configuration completed."
fi

### Execute transport
if prompt_continue "Get inside PG Transport?" "Transport skipped."; then

    ### Overview of the SQL function for data transport
    echo ""
    print_blue ">>> transport.import_from_server needs the following inputs:"
    print_blue "Source DB endpoint"
    print_blue "Source DB port"
    print_blue "Source DB username"
    print_blue "Source DB password"
    print_blue "Source DB name"
    print_blue "Target DB password"
    print_blue "Whether to execute a dry-run or not. If false, the transport is executed for real."

    echo ""
    print_yellow "Connect to the target DB:"
    print_yellow "PGPASSWORD=\"$FRANKFURT_TARGET_DB_PASSWORD\" psql -h \"$FRANKFURT_TARGET_DB_ENDPOINT\" -p \"$DB_PORT\" -U \"$DB_USERNAME\" -d \"$FRANKFURT_TARGET_DB_NAME\""

    echo ""
    print_yellow "Transport data from Ireland:"
    print_yellow "SELECT transport.import_from_server('$IRELAND_SOURCE_DB_ENDPOINT', $DB_PORT, '$DB_USERNAME', '$IRELAND_SOURCE_DB_PASSWORD', '$IRELAND_SOURCE_DB_NAME', '$FRANKFURT_TARGET_DB_PASSWORD', false);"

    echo ""
    print_yellow "Transport data from Frankfurt:"
    print_yellow "SELECT transport.import_from_server('$FRANKFURT_SOURCE_DB_ENDPOINT', $DB_PORT, '$DB_USERNAME', '$FRANKFURT_SOURCE_DB_PASSWORD', '$FRANKFURT_SOURCE_DB_NAME', '$FRANKFURT_TARGET_DB_PASSWORD', false);"

    echo ""
    print_blue "Check that source db is back to normal operation after transport:"
    print_blue "PGPASSWORD=\"$FRANKFURT_SOURCE_DB_PASSWORD\" psql -h \"$FRANKFURT_SOURCE_DB_ENDPOINT\" -p \"$DB_PORT\" -U \"$DB_USERNAME\" -d \"$FRANKFURT_SOURCE_DB_NAME\""
    print_blue "PGPASSWORD=\"$IRELAND_SOURCE_DB_PASSWORD\" psql -h \"$IRELAND_SOURCE_DB_ENDPOINT\" -p \"$DB_PORT\" -U \"$DB_USERNAME\" -d \"$IRELAND_SOURCE_DB_NAME\""
    print_blue "INSERT INTO leads (id, email, first_name, last_name, created_at) VALUES (1000001, 'test@example.com', 'Test', 'User', NOW());"
    print_blue "SELECT * FROM leads WHERE id = 1000001;"
fi

#####################################
### Verify inserted data on target DB
#####################################

echo ""
print_green "Now it's time to check the replicated data directly on the target RDS instance!"

if prompt_continue "Now it's time to check the replicated data directly on the target RDS instance! Ready?" "Verification skipped."; then

    echo ""
    print_yellow "If necessary, connect again to the target DB:"
    print_yellow "'PGPASSWORD=\"$FRANKFURT_TARGET_DB_PASSWORD\" psql -h \"$FRANKFURT_TARGET_DB_ENDPOINT\" -p \"$DB_PORT\" -U \"$DB_USERNAME\" -d \"$FRANKFURT_TARGET_DB_NAME\"'"

    print_blue "Use either '\c frankfurtsourcedb' or '\c irelandsourcedb' and check:"

    echo ""
    print_blue "--- List table with \dt"

    echo ""
    echo "--- First 20 rows of leads ---"
    print_blue "SELECT * FROM leads LIMIT 20;"

    echo ""
    echo "--- First 20 rows of leads ---"
    print_blue "SELECT * FROM leads LIMIT 20;"

    echo ""
    echo "--- First 20 rows of purchases ---"
    print_blue "SELECT * FROM purchases LIMIT 20;"

    echo ""
    echo "--- Statistics ---"
    print_blue "SELECT 'leads' as table_name, COUNT(*) as count FROM leads UNION ALL SELECT 'interactions', COUNT(*) FROM interactions UNION ALL SELECT 'purchases', COUNT(*) FROM purchases;"

    echo ""
    echo "--- Database size ---"
    print_blue "SELECT pg_size_pretty(pg_database_size(current_database())) as database_size;"

fi

echo ""
print_green "======================================="
print_green "Replication completed! Congratulations!"
print_green "======================================="
