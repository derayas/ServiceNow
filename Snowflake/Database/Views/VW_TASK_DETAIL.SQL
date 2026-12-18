create or replace view UW_CONNECT_PROD.DBO.VW_TASK_DETAIL(
	SYS_ID,
	NUMBER,
	ACTIVE,
	ACTIVITY_DUE,
	ADDITIONAL_ASSIGNEE_LIST,
	APPROVAL_SET,
	APPROVAL,
	ASSIGNED_TO_NAME,
	ASSIGNMENT_GROUP_NAME,
	BUSINESS_DURATION_SECONDS,
	BUSINESS_SERVICE_NAME,
	CALENDAR_DURATION_SECONDS,
	CLOSE_NOTES,
	CLOSED_AT,
	CMDB_CI_NAME,
	COMPANY,
	CONTACT_TYPE,
	CORRELATION_DISPLAY,
	CORRELATION_ID,
	DESCRIPTION,
	DUE_DATE,
	EXPECTED_START,
	FOLLOW_UP,
	IMPACT,
	KNOWLEDGE,
	LOCATION,
	OPENED_AT,
	PRIORITY,
	REASSIGNMENT_COUNT,
	SERVICE_OFFERING_NAME,
	SHORT_DESCRIPTION,
	STATE,
	SYS_CLASS_NAME,
	SYS_CREATED_BY,
	SYS_CREATED_ON,
	SYS_MOD_COUNT,
	SYS_UPDATED_BY,
	SYS_UPDATED_ON,
	TASK_EFFECTIVE_NUMBER,
	U_ACTIVE_CHILD_TASKS,
	U_BUSINESS_DURATION_BH_SECONDS,
	U_CALLER_UPDATE_DUE,
	U_CALLER_NAME,
	U_CHILD_TASK_COUNT,
	U_CONTRIBUTED_LABOR,
	U_DISABLE_NOTIFICATIONS,
	U_FIRST_RESPONSE_DURATION_BH_SECONDS,
	U_FIRST_RESPONSE_DURATION_SECONDS,
	U_FIRST_RESPONSE,
	U_IMS_RECORD,
	U_KB_APPLIED,
	U_LINKED_HR_P_CASE,
	U_ORIGINAL_GROUP_NAME,
	U_ORIGINAL_ORGANIZATION_NAME,
	U_PROJECT_DURATION,
	U_RECORD_PRODUCER_VERSION,
	U_REFERER,
	U_REOPEN_COUNT,
	U_REOPEN_DATE,
	U_REOPENED,
	U_RESOLVED_BY_NAME,
	U_RESOLVED_PREVIOUSLY,
	U_RESOLVED,
	U_RESTRICT_AG,
	U_SDLC_ISSUE,
	U_SEARCHABLE_NETIDS,
	U_SECTOR,
	U_SENSITIVE_DATA_DETECTED,
	U_SOURCE_ORIGIN,
	U_SOURCE,
	U_TEMPLATE_NAME,
	U_TRANSFERRED_FROM,
	U_TRANSFERRED_TO,
	U_WAITING_ON,
	URGENCY,
	WATCH_LIST,
	WATCH_LIST_NAME,
	WORK_END,
	WORK_NOTES_LIST,
	WORK_NOTES_LIST_NAME,
	WORK_START,
	OPENED_BY_NAME,
	CLOSED_BY_NAME,
	U_RESOLVED_BY_PREVIOUSLY_NAME,
	PARENT_NUMBER,
	U_CONVERTED_FROM_NUMBER,
	U_CONVERTED_TO_NUMBER,
	UNIVERSAL_REQUEST_SYS_ID,
	U_CMDB_CI_CLASS_CATEGORY_SYS_ID,
	U_ORGS_NAME,
	U_SERVICE_CATEGORY_SYS_ID,
	U_RECORD_PRODUCER_SYS_ID,
	TASK_TYPE
) as
WITH task_classes AS (      -- every task table in your task_type map, plus task itself
    SELECT value AS class_name
    FROM UW_CONNECT_PROD.DBO.CHOICE_MAP
    WHERE table_name = 'task' AND field_name = 'task_type'
    UNION
    SELECT 'task'
),
own_fields AS (            -- which table/field pairs have their own choice list
    SELECT DISTINCT table_name, field_name
    FROM UW_CONNECT_PROD.DBO.CHOICE_MAP
),
choice_resolved AS (       -- one choice list per task table + field:
    -- the table's own list where it has one...
    SELECT c.class_name, m.field_name, m.value, m.label
    FROM task_classes c
    JOIN UW_CONNECT_PROD.DBO.CHOICE_MAP m
      ON m.table_name = c.class_name
    UNION ALL
    -- ...otherwise inherit the task-level list
    SELECT c.class_name, m.field_name, m.value, m.label
    FROM task_classes c
    JOIN UW_CONNECT_PROD.DBO.CHOICE_MAP m
      ON m.table_name = 'task'
    LEFT JOIN own_fields o
      ON o.table_name = c.class_name AND o.field_name = m.field_name
    WHERE o.table_name IS NULL
),
task_numbers AS (        -- task number for any task sys_id (parent, converted from/to)
    SELECT SYS_ID, NUMBER
    FROM UW_CONNECT_PROD.DBO.TASK__VIEW
),
list_items AS (          -- one row per person on the watch list or work notes list
    SELECT A.SYS_ID, 'watch' AS list_name, f.INDEX AS pos, TRIM(f.VALUE) AS item
    FROM UW_CONNECT_PROD.DBO.TASK__VIEW A,
         LATERAL SPLIT_TO_TABLE(A.WATCH_LIST, ',') f
    WHERE NULLIF(TRIM(A.WATCH_LIST), '') IS NOT NULL
    UNION ALL
    SELECT A.SYS_ID, 'work_notes', f.INDEX, TRIM(f.VALUE)
    FROM UW_CONNECT_PROD.DBO.TASK__VIEW A,
         LATERAL SPLIT_TO_TABLE(A.WORK_NOTES_LIST, ',') f
    WHERE NULLIF(TRIM(A.WORK_NOTES_LIST), '') IS NOT NULL
),
list_names AS (          -- names joined back into one value per task; unmatched entries (e.g. email addresses) kept as-is
    SELECT
        li.SYS_ID,
        LISTAGG(CASE WHEN li.list_name = 'watch'      THEN COALESCE(u.NAME, li.item) END, ', ')
            WITHIN GROUP (ORDER BY li.pos) AS watch_list_names,
        LISTAGG(CASE WHEN li.list_name = 'work_notes' THEN COALESCE(u.NAME, li.item) END, ', ')
            WITHIN GROUP (ORDER BY li.pos) AS work_notes_list_names
    FROM list_items li
    LEFT JOIN UW_CONNECT_PROD.DBO.SYS_USER__VIEW u
      ON u.SYS_ID = li.item
    WHERE li.item <> ''
    GROUP BY li.SYS_ID
),
group_items AS (         -- one row per group sys_id in the original group / original organization fields
    SELECT A.SYS_ID, 'orig_group' AS list_name, f.INDEX AS pos, TRIM(f.VALUE) AS item
    FROM UW_CONNECT_PROD.DBO.TASK__VIEW A,
         LATERAL SPLIT_TO_TABLE(A.U_ORIGINAL_GROUP::string, ',') f
    WHERE NULLIF(TRIM(A.U_ORIGINAL_GROUP::string), '') IS NOT NULL
    UNION ALL
    SELECT A.SYS_ID, 'orig_org', f.INDEX, TRIM(f.VALUE)
    FROM UW_CONNECT_PROD.DBO.TASK__VIEW A,
         LATERAL SPLIT_TO_TABLE(A.U_ORIGINAL_ORGANIZATION::string, ',') f
    WHERE NULLIF(TRIM(A.U_ORIGINAL_ORGANIZATION::string), '') IS NOT NULL
),
group_names AS (         -- group names joined back into one value per task; unmatched entries kept as-is
    SELECT
        gi.SYS_ID,
        LISTAGG(CASE WHEN gi.list_name = 'orig_group' THEN COALESCE(g.NAME, gi.item) END, ', ')
            WITHIN GROUP (ORDER BY gi.pos) AS original_group_names,
        LISTAGG(CASE WHEN gi.list_name = 'orig_org'   THEN COALESCE(g.NAME, gi.item) END, ', ')
            WITHIN GROUP (ORDER BY gi.pos) AS original_org_names
    FROM group_items gi
    LEFT JOIN UW_CONNECT_PROD.DBO.SYS_USER_GROUP__VIEW g
      ON g.SYS_ID = gi.item
    WHERE gi.item <> ''
    GROUP BY gi.SYS_ID
)
SELECT
	A.SYS_ID AS SYS_ID,
	A.NUMBER AS NUMBER,
    A.ACTIVE AS ACTIVE,
    CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', A.ACTIVITY_DUE) AS ACTIVITY_DUE,
	ADDITIONAL_ASSIGNEE_LIST,
    CASE 
    WHEN APPROVAL_SET IS NULL THEN NULL
    ELSE CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', APPROVAL_SET)
    END AS APPROVAL_SET,
	A.APPROVAL AS APPROVAL,
    usa.NAME  as ASSIGNED_TO_NAME,
    usg.NAME as ASSIGNMENT_GROUP_NAME,
    DATEDIFF(second, '1970-01-01 00:00:00', A.BUSINESS_DURATION) AS BUSINESS_DURATION_SECONDS,
    cis.NAME AS BUSINESS_SERVICE_NAME,
    DATEDIFF(second, '1970-01-01 00:00:00', A.CALENDAR_DURATION) AS CALENDAR_DURATION_SECONDS,
	CLOSE_NOTES,
     CASE 
        WHEN CLOSED_AT IS NULL THEN NULL
        ELSE CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', CLOSED_AT)
    END AS CLOSED_AT,
    CI.NAME AS CMDB_CI_NAME,
    REPLACE(A.COMPANY,'"','') AS COMPANY,
	A.CONTACT_TYPE AS CONTACT_TYPE,
	CORRELATION_DISPLAY,
	A.CORRELATION_ID AS CORRELATION_ID,
	A.DESCRIPTION AS DESCRIPTION,
    CASE
    WHEN DUE_DATE IS NULL THEN NULL
    ELSE CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', DUE_DATE)
    END AS DUE_DATE,
    CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', A.EXPECTED_START) AS EXPECTED_START,
    CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', A.FOLLOW_UP) AS FOLLOW_UP,
    COALESCE(ch_impact.label, TO_VARCHAR(A.IMPACT)) AS IMPACT,
	KNOWLEDGE,
    REPLACE(A.LOCATION,'"','') AS LOCATION,
     CASE 
        WHEN OPENED_AT IS NULL THEN NULL
        ELSE CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', OPENED_AT)
    END AS OPENED_AT,
    COALESCE(ch_priority.label, TO_VARCHAR(A.PRIORITY)) AS PRIORITY,
	REASSIGNMENT_COUNT,
    SO.NAME AS SERVICE_OFFERING_NAME,
	A.SHORT_DESCRIPTION AS SHORT_DESCRIPTION,
    COALESCE(ch_state.label, TO_VARCHAR(A.STATE)) AS STATE,
	A.SYS_CLASS_NAME AS SYS_CLASS_NAME,
	A.SYS_CREATED_BY AS SYS_CREATED_BY,
    CASE 
    WHEN a.SYS_CREATED_ON IS NULL THEN NULL
    ELSE CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', A.SYS_CREATED_ON)
    END AS SYS_CREATED_ON,
	A.SYS_MOD_COUNT AS SYS_MOD_COUNT,
	A.SYS_UPDATED_BY AS SYS_UPDATED_BY,
    CASE 
    WHEN a.SYS_UPDATED_ON IS NULL THEN NULL
    ELSE CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', a.SYS_UPDATED_ON)
    END AS SYS_UPDATED_ON,
	TASK_EFFECTIVE_NUMBER,
	U_ACTIVE_CHILD_TASKS,
    DATEDIFF(second, '1970-01-01 00:00:00', A.U_BUSINESS_DURATION_BH) AS U_BUSINESS_DURATION_BH_SECONDS,
    CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', A.U_CALLER_UPDATE_DUE) AS U_CALLER_UPDATE_DUE,
    us.NAME  as U_CALLER_NAME,
	U_CHILD_TASK_COUNT,
	A.U_CONTRIBUTED_LABOR AS U_CONTRIBUTED_LABOR,
	U_DISABLE_NOTIFICATIONS,
    DATEDIFF(second, '1970-01-01 00:00:00', A.U_FIRST_RESPONSE_DURATION_BH) AS U_FIRST_RESPONSE_DURATION_BH_SECONDS,
    DATEDIFF(second, '1970-01-01 00:00:00', A.U_FIRST_RESPONSE_DURATION) AS U_FIRST_RESPONSE_DURATION_SECONDS,
    CASE
   WHEN a.U_FIRST_RESPONSE IS NULL THEN NULL
    ELSE CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', A.U_FIRST_RESPONSE)
    END AS U_FIRST_RESPONSE,
    REPLACE(U_IMS_RECORD,'"','') AS U_IMS_RECORD,
	U_KB_APPLIED,
    REPLACE(U_LINKED_HR_P_CASE,'"','') AS U_LINKED_HR_P_CASE,
    NULLIF(gn.original_group_names, '') AS U_ORIGINAL_GROUP_NAME,
    NULLIF(gn.original_org_names, '') AS U_ORIGINAL_ORGANIZATION_NAME,
	A.U_PROJECT_DURATION AS U_PROJECT_DURATION,
	U_RECORD_PRODUCER_VERSION,
	U_REFERER,
	U_REOPEN_COUNT,
    CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', A.U_REOPEN_DATE) AS U_REOPEN_DATE,
    CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', A.U_REOPENED) AS U_REOPENED,
	USS.NAME AS U_RESOLVED_BY_NAME,
    CASE
   WHEN a.U_RESOLVED_PREVIOUSLY IS NULL THEN NULL
    ELSE CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', A.U_RESOLVED_PREVIOUSLY)
    END AS U_RESOLVED_PREVIOUSLY,
   CASE
   WHEN a.U_RESOLVED IS NULL THEN NULL
    ELSE CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', A.U_RESOLVED)
    END AS U_RESOLVED,
	U_RESTRICT_AG,
    REPLACE(U_SDLC_ISSUE,'"','') AS U_SDLC_ISSUE,
	U_SEARCHABLE_NETIDS,
	A.U_SECTOR AS U_SECTOR,
	U_SENSITIVE_DATA_DETECTED,
	U_SOURCE_ORIGIN,
	A.U_SOURCE AS U_SOURCE,
    tpl.NAME AS U_TEMPLATE_NAME,
    REPLACE(a.U_TRANSFERRED_FROM,'"','') AS U_TRANSFERRED_FROM,
    REPLACE(a.U_TRANSFERRED_TO,'"','') AS U_TRANSFERRED_TO,
    COALESCE(ch_u_waiting_on.label, TO_VARCHAR(A.U_WAITING_ON)) AS U_WAITING_ON,
    COALESCE(ch_urgency.label, TO_VARCHAR(A.URGENCY)) AS URGENCY,
	WATCH_LIST,
    NULLIF(ln.watch_list_names, '') AS WATCH_LIST_NAME,
    CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', A.WORK_END) AS WORK_END,
	WORK_NOTES_LIST,
    NULLIF(ln.work_notes_list_names, '') AS WORK_NOTES_LIST_NAME,
    CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', A.WORK_START) AS WORK_START,
    -- related records and categories (added 9 Dec 2026)
    ob.NAME AS OPENED_BY_NAME,
    cb.NAME AS CLOSED_BY_NAME,
    urp.NAME AS U_RESOLVED_BY_PREVIOUSLY_NAME,
    par.NUMBER AS PARENT_NUMBER,
    cfrom.NUMBER AS U_CONVERTED_FROM_NUMBER,
    cto.NUMBER AS U_CONVERTED_TO_NUMBER,
    A.UNIVERSAL_REQUEST:value::string AS UNIVERSAL_REQUEST_SYS_ID,
    A.U_CMDB_CI_CLASS_CATEGORY:value::string AS U_CMDB_CI_CLASS_CATEGORY_SYS_ID,
    org.NAME AS U_ORGS_NAME,
    A.U_SERVICE_CATEGORY:value::string AS U_SERVICE_CATEGORY_SYS_ID,   -- U_CMDB_CI_CATEGORIES is empty in Snowflake
    A.U_RECORD_PRODUCER:value::string AS U_RECORD_PRODUCER_SYS_ID,   -- no record producer table in Snowflake yet
    COALESCE(tt.label, A.SYS_CLASS_NAME) AS TASK_TYPE
FROM UW_CONNECT_PROD.DBO.TASK__VIEW A
left join UW_CONNECT_PROD.DBO.SYS_USER_GROUP__VIEW usg
on USG.SYS_ID = A.ASSIGNMENT_GROUP['value']
left join UW_CONNECT_PROD.dbo.SYS_USER__VIEW  usa
on usa.sys_id = A.ASSIGNED_TO['value']
left join UW_CONNECT_PROD.dbo.SYS_USER__VIEW us
on US.SYS_ID =A.U_CALLER['value']
left join UW_CONNECT_PROD.DBO.SYS_USER__VIEW USS
ON USS.SYS_ID = A.U_RESOLVED_BY['value']
left join list_names ln
on ln.SYS_ID = A.SYS_ID
left join group_names gn
on gn.SYS_ID = A.SYS_ID
left join UW_CONNECT_PROD.DBO.SERVICE_OFFERING__VIEW SO 
on SO.SYS_ID = SERVICE_OFFERING['value']
left join UW_CONNECT_PROD.DBO.cmdb_ci__view ci 
on ci.SYS_ID = CMDB_CI['value']
left join UW_CONNECT_PROD.DBO.cmdb_ci_service__view cis
on cis.SYS_ID = BUSINESS_SERVICE['value']
left join UW_CONNECT_PROD.DBO.SYS_USER__VIEW ob
on ob.SYS_ID = A.OPENED_BY:value::string
left join UW_CONNECT_PROD.DBO.SYS_USER__VIEW cb
on cb.SYS_ID = A.CLOSED_BY:value::string
left join UW_CONNECT_PROD.DBO.SYS_USER__VIEW urp
on urp.SYS_ID = A.U_RESOLVED_BY_PREVIOUSLY:value::string
left join task_numbers par
on par.SYS_ID = A.PARENT:value::string
left join task_numbers cfrom
on cfrom.SYS_ID = A.U_CONVERTED_FROM:value::string
left join task_numbers cto
on cto.SYS_ID = A.U_CONVERTED_TO:value::string
-- template lookup confirmed 11 Dec 2026
left join UW_CONNECT_PROD.DBO.SYS_TEMPLATE__VIEW tpl
on tpl.SYS_ID = A.U_TEMPLATE:value::string
left join UW_CONNECT_PROD.DBO.SYS_USER_GROUP__VIEW org
on org.SYS_ID = A.U_ORGS:value::string
-- task type label; also decides which table's choice list the joins below use
left join UW_CONNECT_PROD.DBO.CHOICE_MAP tt
on  tt.table_name = 'task'
and tt.field_name = 'task_type'
and tt.value      = A.SYS_CLASS_NAME
left join choice_resolved ch_priority
on  ch_priority.class_name = COALESCE(tt.value, 'task')
and ch_priority.field_name = 'priority'
and ch_priority.value      = TO_VARCHAR(A.PRIORITY)
left join choice_resolved ch_state
on  ch_state.class_name = COALESCE(tt.value, 'task')
and ch_state.field_name = 'state'
and ch_state.value      = TO_VARCHAR(A.STATE)
left join choice_resolved ch_u_waiting_on
on  ch_u_waiting_on.class_name = COALESCE(tt.value, 'task')
and ch_u_waiting_on.field_name = 'u_waiting_on'
and ch_u_waiting_on.value      = TO_VARCHAR(A.U_WAITING_ON)
left join choice_resolved ch_impact
on  ch_impact.class_name = COALESCE(tt.value, 'task')
and ch_impact.field_name = 'impact'
and ch_impact.value      = TO_VARCHAR(A.IMPACT)
left join choice_resolved ch_urgency
on  ch_urgency.class_name = COALESCE(tt.value, 'task')
and ch_urgency.field_name = 'urgency'
and ch_urgency.value      = TO_VARCHAR(A.URGENCY);