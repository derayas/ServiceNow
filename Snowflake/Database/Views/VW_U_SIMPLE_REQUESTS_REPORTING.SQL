create or replace view UW_CONNECT_PROD.DBO.VW_U_SIMPLE_REQUESTS_REPORTING(
	REQUESTS,
	REFERENCE,
	ASSIGNMENTGROUP,
	UWIT_DIVISION,
	ASSIGNEDTO,
	ACTIVE,
	ACTIVECHILDTASKS,
	ADDITIONALCOMMENTS,
	APPROVAL,
	APPROVALSET,
	BUSINESSDURATIONBUSINESSHRS,
	BUSINESSDURATION,
	BUSINESS_SERVICE,
	CISEARCHFILTER,
	CALLER,
	CALLERUPDATEDUE,
	CALLERUPDATEDBY,
	CALLERUPDATEDON,
	CATEGORY,
	CHILDTASKCOUNT,
	CLOSECODE,
	CLOSENOTE,
	CLOSED,
	CLOSEDBY,
	COMMENTSANDWORKNOTES,
	COMPANY,
	CONFIGURATIONITEM,
	CONTACTNUMBER,
	CONTACTTYPE,
	CREATED,
	CREATEDBY,
	CUSTOMERWATCHLIST,
	DELETEATTACHMENTS,
	DESCRIPTION,
	DISABLENOTIFICATIONS,
	DUEDATE,
	DURATION,
	EFFECTIVENUMBER,
	ESCALATION,
	EXPECTEDSTART,
	FIRSTRESPONSE,
	FIRSTRESPONSEDURATION,
	FIRSTRESPONSEDURATIONBUSINESSHOURS,
	FISCALYEAR,
	IMSRECORD,
	IMPACT,
	INTAKEFORM,
	INTAKEFORMVERSION,
	KNOWLEDGE,
	KNOWLEDGEARTICLEAPPLIED,
	LASTMODIFIED,
	LASTMODIFIEDBY,
	LINKEDHR_PCASE,
	LOCATION,
	MADESLA,
	MERGEDTO,
	NEWFTE,
	NEWSERVICEOFFERING,
	OPENED,
	OPENEDBY,
	O_RDER,
	O_RGANIZATION,
	ORIGINALGROUP,
	ORIGINALORGANIZATION,
	PREVIOUSCLOSENOTES,
	PREVIOUSORGS,
	PREVIOUSLYRESOLVED,
	PREVIOUSLYRESOLVEDBY,
	PROJECTDURATION,
	REROUTED,
	REASSIGNMENTGROUPCOUNT,
	REASSIGNMENT_COUNT,
	REFERER,
	RELATEDFINANCECASE,
	REOPENON,
	REOPENCOUNT,
	REOPENED,
	REQUESTTASKCOUNT,
	REQUESTWORKNOTES,
	RESOLVED,
	RESOLVEDBYDUEDATE,
	RESOLVEDBY,
	RESTRICTTOASSIGNMENTGROUP,
	ROUTEREASON,
	ROUTINGASSISTED,
	SDLCISSUE,
	SLADUE,
	SEARCHABLENETIDS,
	SECTOR,
	SENSITIVEDATADETECTED,
	SERVICECATEGORY,
	SERVICEOFFERING,
	SILENTRESOLVE,
	T_AGS,
	T_EMPLATE,
	URGENCY,
	PRIORITY,
	STATE,
	SHORTDESCRIPTION,
	NUMBER,
	WORKNOTES
) as
(
SELECT 
NUMBER                           AS REQUESTS,
task_effective_number            AS REFERENCE,
usg.raw:name::varchar as ASSIGNMENTGROUP,
usg.raw:u_uwit_division::varchar as UWIT_Division,
usa.raw:name::varchar as ASSIGNEDTO,
ACTIVE                AS ACTIVE,
U_ACTIVE_CHILD_TASKS             AS ActiveChildTasks,
COMMENTS                         AS AdditionalComments,
APPROVAL,
APPROVAL_SET                     AS Approvalset,
FLOOR(DATEDIFF(second, '1970-01-01 00:00:00', U_BUSINESS_DURATION_BH) / 3600) || ' Hours ' ||
  FLOOR(MOD(DATEDIFF(second, '1970-01-01 00:00:00', U_BUSINESS_DURATION_BH), 3600) / 60) || ' Minutes ' ||
  MOD(DATEDIFF(second, '1970-01-01 00:00:00', U_BUSINESS_DURATION_BH), 60) || ' Seconds' AS BusinessDurationBusinessHrs,
FLOOR(DATEDIFF(second, '1970-01-01 00:00:00', BUSINESS_DURATION) / 3600) || ' Hours ' ||
  FLOOR(MOD(DATEDIFF(second, '1970-01-01 00:00:00', BUSINESS_DURATION), 3600) / 60) || ' Minutes ' ||
  MOD(DATEDIFF(second, '1970-01-01 00:00:00', BUSINESS_DURATION), 60) || ' Seconds' AS BUSINESSDURATION,
cs.raw:name::varchar as BUSINESS_SERVICE,
U_SEARCH_CIS_ACROSS_ORGS         AS CISearchFilter, --need check
U_CALLER_UPDATED_BY              AS CALLER,
U_CALLER_UPDATE_DUE              AS CallerUpdateDue,
U_CALLER_UPDATED_BY              AS CallerUpdatedBy,
U_CALLER_UPDATED_ON              AS CallerUpdatedOn,
U_CATEGORY                       AS Category,  
U_CHILD_TASK_COUNT               AS ChildTaskCount,
U_CLOSE_CODE                     AS Closecode,
CLOSE_NOTES                      AS CloseNote,
CLOSED_AT                        AS Closed,
CLOSED_BY                        AS Closedby,
COMMENTS_AND_WORK_NOTES          AS CommentsandWorknotes,
COMPANY                          AS COMPANY,
ci.raw:name::varchar             as Configurationitem,
U_CONTACT_NUMBER                 AS ContactNumber,
CONTACT_TYPE                     AS ContactType,
SYS_CREATED_ON                   AS Created,
SYS_CREATED_BY                   AS Createdby,
WATCH_LIST                       AS CustomerWatchList,
U_DELETE_ATTACHMENTS             AS DeleteAttachments,
DESCRIPTION,
U_DISABLE_NOTIFICATIONS          AS Disablenotifications,
DUE_DATE                         AS DueDate,
FLOOR(DATEDIFF(second, '1970-01-01 00:00:00', U_FIRST_RESPONSE_DURATION) / 3600) || ' Hours ' ||
  FLOOR(MOD(DATEDIFF(second, '1970-01-01 00:00:00', U_FIRST_RESPONSE_DURATION), 3600) / 60) || ' Minutes ' ||
  MOD(DATEDIFF(second, '1970-01-01 00:00:00', U_FIRST_RESPONSE_DURATION), 60) || ' Seconds' AS Duration,
--CASE WHEN U_PROJECT_DURATION IS NULL THEN 0 ELSE DATEDIFF(second, '1970-01-01 00:00:00', TO_TIMESTAMP(NULLIF(U_PROJECT_DURATION,'')) END AS Duration2,
TASK_EFFECTIVE_NUMBER            AS EffectiveNumber, 
ESCALATION,
EXPECTED_START                   AS EXPECTEDSTART,
U_FIRST_RESPONSE                 AS FIRSTRESPONSE,
FLOOR(DATEDIFF(second, '1970-01-01 00:00:00', U_FIRST_RESPONSE_DURATION) / 3600) || ' Hours ' ||
  FLOOR(MOD(DATEDIFF(second, '1970-01-01 00:00:00', U_FIRST_RESPONSE_DURATION), 3600) / 60) || ' Minutes ' ||
  MOD(DATEDIFF(second, '1970-01-01 00:00:00', U_FIRST_RESPONSE_DURATION), 60) || ' Seconds' AS FIRSTRESPONSEDURATION,
  
FLOOR(DATEDIFF(second, '1970-01-01 00:00:00', U_FIRST_RESPONSE_DURATION_BH) / 3600) || ' Hours ' ||
  FLOOR(MOD(DATEDIFF(second, '1970-01-01 00:00:00', U_FIRST_RESPONSE_DURATION_BH), 3600) / 60) || ' Minutes ' ||
  MOD(DATEDIFF(second, '1970-01-01 00:00:00', U_FIRST_RESPONSE_DURATION_BH), 60) || ' Seconds' AS FirstResponseDurationBusinessHours,
U_FISCAL_PERIOD                  AS FiscalYear,
U_IMS_RECORD                     AS IMSRECORD,
IMPACT,
U_RECORD_PRODUCER                AS IntakeForm, --need check
U_RECORD_PRODUCER_VERSION        AS IntakeFormVersion,--need check
KNOWLEDGE,
U_KB_APPLIED                     AS Knowledgearticleapplied,
U_PRB_NOTES_LAST_UPDATED         AS LastModified,
U_PRB_NOTES_LAST_UPDATED_BY      AS LastModifiedby,
U_LINKED_HR_P_CASE               AS LinkedHR_PCase,
LOCATION,
MADE_SLA                         AS Madesla,
U_MERGED_TO                      AS MergedTo,
U_NEW_FTE                        AS NewFTE,
U_NEW_SERVICE                    AS NewServiceOffering,
OPENED_AT                        AS Opened,
ou.raw:name::varchar            as Openedby,
"ORDER"                          AS Orderby,
U_ORIGINAL_ORGANIZATION          AS O_rganization,
U_ORIGINAL_GROUP                 AS OriginalGroup,
U_ORIGINAL_ORGANIZATION          AS OriginalOrganization,
U_PREVIOUS_CLOSE_NOTES           AS PreviousCloseNotes,
U_PREVIOUS_CLOSE_CODE            AS PreviousOrgs,    --NEED CHECK   U_ORGS    
U_RESOLVED_PREVIOUSLY            AS PreviouslyResolved, 
U_RESOLVED_BY_PREVIOUSLY         AS PreviouslyResolvedby,
U_PROJECT_DURATION               AS ProjectDuration,
U_REROUTED                       AS REROUTED,
U_REASSIGNMENT_GROUP_COUNT       AS ReassignmentGroupCount,
REASSIGNMENT_COUNT,
--Record Notes,
U_REFERER                       AS Referer,
U_RELATED_FINANCE_CASE          AS RelatedFinanceCase,
--sur.raw:number::varchar         AS RELATEDREQUEST,
U_REOPEN_DATE                   AS ReopenOn,
U_REOPEN_COUNT                  AS Reopencount,
U_REOPENED                      AS Reopened,     
U_REQUEST_TASK_COUNT            AS Requesttaskcount,
U_REQUEST_WORK_NOTES            AS RequestWorknotes,
U_RESOLVED                      AS Resolved,	
U_RESOLVED_BY_DUE_DATE          AS ResolvedByDueDate,
ru.raw:name::varchar            as Resolvedby,
U_RESTRICT_AG                   AS RestricttoAssignmentGroup,
ROUTE_REASON                    AS ROUTEREASON,
U_ROUTING_ASSISTED              AS RoutingAssisted,
U_SDLC_ISSUE                    AS SDLCISSUE,
--SLAMET
SLA_DUE                         AS Sladue,
U_SEARCHABLE_NETIDS             AS SearchableNetIds,
U_SECTOR                        AS Sector,
U_SENSITIVE_DATA_DETECTED       AS SensitiveDataDetected,
ST.raw:name::varchar            as ServiceCategory,
SO.raw:name::varchar            as ServiceOffering,
U_SILENT_RESOLVE                AS Silentresolve,
SYS_TAGS                        AS T_ags,
--Tasktype,
ST.raw:name::varchar as T_emplate,
--Updates,
CASE WHEN CAST(URGENCY AS STRING) = 3 THEN CONCAT(CAST(URGENCY AS STRING),'-','Low') 
ELSE
CAST(URGENCY AS STRING)       
END                AS Urgency,
CASE WHEN CAST(Priority AS STRING) = 5 THEN CONCAT(CAST(PRIORITY AS STRING),'-','Standard')
     WHEN CAST(Priority AS STRING) = 4 THEN CONCAT(CAST(PRIORITY AS STRING),'-','Elevated')
     WHEN CAST(Priority AS STRING) = 3 THEN CONCAT(CAST(PRIORITY AS STRING),'-','Urgent')
ELSE CAST(Priority AS STRING)    
END
AS PRIORITY,
CONCAT(STATE,'-', SR.STATUSDESC)                       AS State,
SHORT_DESCRIPTION               AS Shortdescription,
NUMBER                          AS  Number,
WORK_NOTES                      AS Worknotes,
--testnote
FROM UW_CONNECT_PROD.DBO.U_SIMPLE_REQUESTS__VIEW a 
left join dbo.sys_user_group usg
on usg.RAW:sys_id::VARCHAR = ASSIGNMENT_GROUP:"value"
left join dbo.sys_user usa
on usa.RAW:sys_id::VARCHAR = a.assigned_to:"value"
left join dbo.cmdb_ci_service cs
on cs.RAW:sys_id::VARCHAR = a.business_service:"value"
left join dbo.cmdb_ci ci 
on ci.RAW:sys_id::VARCHAR = a.cmdb_ci:"value" 
left join srequestmetadata sr 
on sr.statusid = A.STATE
left join dbo.SYS_TEMPLATE ST 
on ST.RAW:sys_id::VARCHAR = a.u_template:"value" 
left join dbo.SERVICE_OFFERING SO
on SO.RAW:sys_id::VARCHAR = a.service_offering:"value" 
LEFT JOIN DBO.u_cmdb_ci_categories CT
on CT.RAW:sys_id::VARCHAR = a.u_service_category:"value" 
left join dbo.sys_user ru
on ru.RAW:sys_id::VARCHAR = a.U_RESOLVED_BY:"value"
left join dbo.sys_user ou
on ou.RAW:sys_id::VARCHAR = a.opened_by:"value"
--left join dbo.U_SIMPLE_REQUESTS SUR # related request is a self join to the simple request object. Performance concerns (n^2) commented.
--on ou.RAW:sys_id::VARCHAR = a.u_related_request:"value"
where usg.raw:name::varchar 
in ('Email Support','eSignatures','Husky OnNet','MWS Tier 2','PPLAT User Support','Software Licensing','UW Web Hosting','CC Office Directory','CSCRM Service Operations and Support','CSCRM','CSCRM Enhanced Service Operations')
);