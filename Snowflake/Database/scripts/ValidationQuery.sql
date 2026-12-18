// Get general information about all ingestions
SELECT * FROM UW_SNOWFLAKE_CONNECTOR_FOR_SERVICENOW.public.connector_stats;

// Search for information about particular table ingestions
SELECT * FROM uw_SNOWFLAKE_CONNECTOR_FOR_SERVICENOW.public.connector_stats WHERE table_name = 'asmt_assessment_instance_question';

// Check connector configuration
SELECT * FROM uw_SNOWFLAKE_CONNECTOR_FOR_SERVICENOW.public.connector_configuration;

// Calculate ingested data volume
SELECT
    table_name,
    sum(ingested_rows) AS row_count
FROM uw_SNOWFLAKE_CONNECTOR_FOR_SERVICENOW.public.connector_stats
GROUP BY table_name
ORDER BY table_name;

// General connector statistics
SELECT * FROM uw_SNOWFLAKE_CONNECTOR_FOR_SERVICENOW.public.connector_overview;