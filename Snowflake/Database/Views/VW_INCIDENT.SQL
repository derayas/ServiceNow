create or replace view UW_CONNECT_PROD.DBO.VW_INCIDENT(
	NUMBER,
	SYS_CREATED_ON,
	SYS_CREATED_BY,
	U_CALLER,
	U_CALLER_NAME,
	SHORT_DESCRIPTION,
	STATE,
	PRIORITY,
	ASSIGNMENT_GROUP,
	ASSIGNMENT_GROUPNAME,
	ASSIGNMENTTO,
	U_RESOLVED,
	U_RESOLVED_BY_LINK,
	U_RESOLVED_BY_VALUE,
	RESOLVEDBY,
	WORK_NOTES,
	COMMENTS_AND_WORK_NOTES,
	U_BUSINESS_DURATION_BH,
	CONTACT_TYPE,
	U_CLOSE_CODE,
	U_CONVERTED_TO,
	U_CONVERTED_FROM,
	PARENT_INCIDENT
) as
select
A.raw:number::varchar as Number, 
A.raw:sys_created_on::varchar as sys_created_on,
A.raw:sys_created_by::varchar as sys_created_by,
A.raw:u_caller.value::varchar as u_Caller,
us.raw:name::varchar as u_Caller_Name,
A.raw:short_description::varchar as short_description,
A.raw:state::varchar as state,
A.raw:priority::varchar as priority,
A.raw:assignment_group.value::varchar as assignment_group,
usg.raw:name::varchar as assignment_groupname,
usa.raw:name::varchar as assignmentTo,
A.raw:u_resolved::varchar as u_resolved,
A.raw:u_resolved_by.link::varchar as u_resolved_by_link,
A.raw:u_resolved_by.value::varchar as u_resolved_by_value,
uss.raw:name::varchar as Resolvedby,
A.raw:work_notes::varchar as work_notes,
A.raw:comments_and_work_notes::varchar as comments_and_work_notes,
A.raw:u_business_duration_bh::varchar as u_business_duration_bh,
A.raw:contact_type::varchar as contact_type,
A.raw:u_close_code::varchar as u_close_code,
A.raw:u_converted_to::varchar as u_converted_to,
A.raw:u_converted_from::varchar as u_converted_from,
A.raw:parent_incident::varchar as parent_incident
from incident A
left join dbo.sys_user_group usg
on usg.RAW:sys_id::VARCHAR = a.raw:assignment_group.value::varchar
left join dbo.sys_user us
on us.RAW:sys_id::VARCHAR = a.raw:u_caller.value::varchar
left join dbo.sys_user uss
on uss.RAW:sys_id::VARCHAR = A.raw:u_resolved_by.value
left join dbo.sys_user usa
on usa.RAW:sys_id::VARCHAR = A.raw:assigned_to.value
where usg.raw:name::varchar 
in ('Email Support','eSignatures','Husky OnNet','MWS Tier 2','PPLAT User Support','Software Licensing','UW Web Hosting','CC Office Directory','CSCRM Service Operations and Support','CSCRM','CSCRM Enhanced Service Operations');