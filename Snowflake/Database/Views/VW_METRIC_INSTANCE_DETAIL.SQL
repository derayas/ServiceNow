create or replace view UW_CONNECT_PROD.DBO.VW_METRIC_INSTANCE_DETAIL(
	SYS_ID,
	TASK_SYS_ID,
	TASK_NUMBER,
	SOURCE_TABLE,
	METRIC_NAME,
	METRIC_DEFINITION,
	METRIC_VALUE,
	FIELD_VALUE,
	START_AT,
	END_AT,
	DURATION_SECONDS,
	BUSINESS_DURATION_SECONDS,
	CALCULATION_COMPLETE,
	SYS_CREATED_ON,
	SYS_CREATED_BY,
	SYS_UPDATED_ON,
	SYS_UPDATED_BY,
	SYS_MOD_COUNT
) as
SELECT
    M.SYS_ID AS SYS_ID,
    M.ID:value::string AS TASK_SYS_ID,                     -- record the metric is on; join key to VW_TASK_DETAIL.SYS_ID
    T.NUMBER AS TASK_NUMBER,                               -- that record's number, e.g. REQ1234567
    M."TABLE" AS SOURCE_TABLE,                             -- table of that record, e.g. u_simple_requests
    M.FIELD AS METRIC_NAME,                                -- field the metric tracks, e.g. assignment_group, state
    MD.NAME AS METRIC_DEFINITION,                          -- metric definition, looked up by the definition sys_id
    M.VALUE AS METRIC_VALUE,                               -- display value, e.g. the group name or "Open"
    M.FIELD_VALUE AS FIELD_VALUE,                          -- stored value, e.g. a group sys_id or state number
    CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', M."START") AS START_AT,
    CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', M."END") AS END_AT,
    DATEDIFF(second, '1970-01-01 00:00:00', M.DURATION) AS DURATION_SECONDS,
    DATEDIFF(second, '1970-01-01 00:00:00', M.BUSINESS_DURATION) AS BUSINESS_DURATION_SECONDS,
    M.CALCULATION_COMPLETE AS CALCULATION_COMPLETE,
    CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', M.SYS_CREATED_ON) AS SYS_CREATED_ON,
    M.SYS_CREATED_BY AS SYS_CREATED_BY,
    CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', M.SYS_UPDATED_ON) AS SYS_UPDATED_ON,
    M.SYS_UPDATED_BY AS SYS_UPDATED_BY,
    M.SYS_MOD_COUNT AS SYS_MOD_COUNT
FROM UW_CONNECT_PROD.DBO.METRIC_INSTANCE__VIEW M
LEFT JOIN UW_CONNECT_PROD.DBO.TASK__VIEW T
  ON T.SYS_ID = M.ID:value::string
-- TO CONFIRM: NAME column on METRIC_DEFINITION__VIEW
LEFT JOIN UW_CONNECT_PROD.DBO.METRIC_DEFINITION__VIEW MD
  ON MD.SYS_ID = M.DEFINITION:value::string;