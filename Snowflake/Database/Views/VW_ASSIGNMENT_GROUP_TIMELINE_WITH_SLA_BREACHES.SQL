create or replace view UW_CONNECT_PROD.DBO.VW_ASSIGNMENT_GROUP_TIMELINE_WITH_SLA_BREACHES(
	RECORD_SYS_ID,
	STEP_NUMBER,
	ASSIGNMENT_GROUP_SYS_ID,
	ASSIGNMENT_GROUP_NAME,
	ENTERED_GROUP_AT,
	NEXT_REASSIGNMENT_AT,
	METRIC_END,
	GROUP_END_AT,
	MINUTES_IN_GROUP,
	TIME_IN_GROUP,
	FIRST_RESPONSE_BREACH_TIME,
	CALLER_UPDATE_BREACH_TIME,
	FIRST_RESPONSE_BREACHED_IN_GROUP,
	CALLER_UPDATE_BREACHED_IN_GROUP,
	DURATION,
	BUSINESS_DURATION,
	SYS_CREATED_ON,
	SYS_CREATED_BY
) as

WITH assignment_group_changes AS (
    SELECT
        ID_VALUE AS record_sys_id,
        COALESCE(
            TRY_PARSE_JSON(m.FIELD_VALUE):value::string,
            REGEXP_SUBSTR(m.FIELD_VALUE, '"value"\\s*:\\s*"([^"]+)"', 1, 1, 'e', 1),
            m.FIELD_VALUE
        ) AS assignment_group_sys_id,
        m."START" AS metric_start,
        m."END" AS metric_end,
        m.DURATION,
        m.BUSINESS_DURATION,
        m.SYS_CREATED_ON,
        m.SYS_CREATED_BY
    FROM UW_CONNECT_PROD.DBO.VW_METRIC_INSTANCE_DETAIL m
    WHERE LOWER(m.FIELD) = 'assignment_group'
      AND ID_VALUE =  '0c565ab693e866106b07fa6f3bba1012'
),

timeline AS (
    SELECT
        record_sys_id,
        ROW_NUMBER() OVER (
            PARTITION BY record_sys_id
            ORDER BY metric_start
        ) AS step_number,
        assignment_group_sys_id,
        metric_start,
        LEAD(metric_start) OVER (
            PARTITION BY record_sys_id
            ORDER BY metric_start
        ) AS next_metric_start,
        metric_end,
        COALESCE(
            LEAD(metric_start) OVER (
                PARTITION BY record_sys_id
                ORDER BY metric_start
            ),
            metric_end
        ) AS group_end_at,
        DURATION,
        BUSINESS_DURATION,
        SYS_CREATED_ON,
        SYS_CREATED_BY
    FROM assignment_group_changes
),

sla_breaches AS (
    SELECT
        s.TASK_VALUE AS record_sys_id,
        s.SLA_NAME,
        COALESCE(s.ORIGINAL_BREACH_TIME, s.PLANNED_END_TIME) AS breach_time
    FROM UW_CONNECT_PROD.DBO.VW_TASK_SLA_DETAIL s
    WHERE s.TASK_VALUE = '0c565ab693e866106b07fa6f3bba1012'
      AND UPPER(s.HAS_BREACHED) = 'TRUE'
      AND s.SLA_NAME IN (
          'Request P5: First Response (1 Bus. Day)',
          'UW-IT Caller Updated (2 Bus. Days)'
      )
),

timeline_with_breaches AS (
    SELECT
        tl.record_sys_id,
        tl.step_number,
        tl.assignment_group_sys_id,
        tl.metric_start,
        tl.next_metric_start,
        tl.metric_end,
        tl.group_end_at,
        tl.DURATION,
        tl.BUSINESS_DURATION,
        tl.SYS_CREATED_ON,
        tl.SYS_CREATED_BY,

        MAX(CASE
            WHEN sb.SLA_NAME = 'Request P5: First Response (1 Bus. Day)'
             AND sb.breach_time >= tl.metric_start
             AND (sb.breach_time < tl.group_end_at OR tl.group_end_at IS NULL)
            THEN sb.breach_time
        END) AS first_response_breach_time,

        MAX(CASE
            WHEN sb.SLA_NAME = 'UW-IT Caller Updated (2 Bus. Days)'
             AND sb.breach_time >= tl.metric_start
             AND (sb.breach_time < tl.group_end_at OR tl.group_end_at IS NULL)
            THEN sb.breach_time
        END) AS caller_update_breach_time

    FROM timeline tl
    LEFT JOIN sla_breaches sb
        ON tl.record_sys_id = sb.record_sys_id
    GROUP BY
        tl.record_sys_id,
        tl.step_number,
        tl.assignment_group_sys_id,
        tl.metric_start,
        tl.next_metric_start,
        tl.metric_end,
        tl.group_end_at,
        tl.DURATION,
        tl.BUSINESS_DURATION,
        tl.SYS_CREATED_ON,
        tl.SYS_CREATED_BY
)

SELECT
    twb.record_sys_id,
    twb.step_number,
    twb.assignment_group_sys_id,
    sug.NAME AS assignment_group_name,
    twb.metric_start AS entered_group_at,
    twb.next_metric_start AS next_reassignment_at,
    twb.metric_end,
    twb.group_end_at,
    DATEDIFF('minute', twb.metric_start, twb.group_end_at) AS minutes_in_group,
    CASE
        WHEN DATEDIFF('minute', twb.metric_start, twb.group_end_at) IS NULL THEN NULL
        ELSE FLOOR(DATEDIFF('minute', twb.metric_start, twb.group_end_at) / 1440) || 'd ' ||
             FLOOR(MOD(DATEDIFF('minute', twb.metric_start, twb.group_end_at), 1440) / 60) || 'h ' ||
             MOD(DATEDIFF('minute', twb.metric_start, twb.group_end_at), 60) || 'm'
    END AS time_in_group,

    twb.first_response_breach_time,
    twb.caller_update_breach_time,

    CASE WHEN twb.first_response_breach_time IS NOT NULL THEN 'Y' ELSE 'N' END AS first_response_breached_in_group,
    CASE WHEN twb.caller_update_breach_time IS NOT NULL THEN 'Y' ELSE 'N' END AS caller_update_breached_in_group,

    twb.DURATION,
    twb.BUSINESS_DURATION,
    twb.SYS_CREATED_ON,
    twb.SYS_CREATED_BY
FROM timeline_with_breaches twb
LEFT JOIN UW_CONNECT_PROD.DBO.SYS_USER_GROUP__VIEW sug
    ON twb.assignment_group_sys_id = sug.SYS_ID
ORDER BY twb.step_number;