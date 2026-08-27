--**---- --------------------------------------
--**---- Program: altjtf_v15_1.sql
--**----
--**---- Last modified: 26-AUG-2025
--**----
--**---- Version: 15.01 abridged - this is not the full script.
--**----
--**---- Programmer: mcardillo
--**----
--**---- Description: 
--**----
--**---- This version of the JTF has been designed to suck less than the diagnostic script provided with DLP. 
--**----
--**---- Instructions:
--**---- 
--**---- This script is designed to replace the export_gather_stats.sql script, typically located
--**---- in /opt/Symantec/DataLossPrevention/EnforceServer/25.1.00000/Protect/scripts.  It is recommended
--**---- that export_gather_stats.sql is renamed to something like old_export_gather_stats.sql, just in case.
--**---- 
--**---- There is a single parameter to be passes in for the directory and output filename.  Since this is
--**---- called by the Enforce interface, DLP ought to handle the file naming and output directory.
--**----
--**---- This script can also be run from sqlplus as the schema owner.  
--**---- from the commandline, navigate to the directory containing the script. log into sqlplus as the schema owner, 
--**---- and at the SQL> prompt, type @export_gather_stats.sql [the output directory with the filename + html exttension]
--**---- For example: SQL>@export_gather_stats.sql /opt/Symantec/DataLossPrevention/EnforceServer/25.1.00000/Protect/scripts/out01.HTML
--**----          or  SQL>@export_gather_stats.sql ./out01.html   -- something like that.
--**---- 
--**---- Since the output will be in HTML, bust out your favorite browser and check out the data.
--**----  
--**----  Results are dependant on permission and schema.  This script has no way of anticipating DLP schema changes (version 
--**----  to version), but sqlplus will "fail open" insofar as, if a query fails, Oracle will continue to the next in the script.
--**----  Some information is better than none.
--**----
--**----  This script is provided for education/diagnostic purposes only!  It is provided AS IS. 
--**----  The provider is not responsible for it's content.  The User assumes all risks and responsibilities.
--**----  please put litter in it's place.
--**---- --------------------------------------
--**----   Modification History
--**---- --------------------------------------
--**----  Note: the orginal JTF was created prior to 2007. Prior to Vontu.
--**----  
--**----  26-AUG-2025 - rewrite of db_profile_jtf_v15__1_abridged.sql.  Elimintation of dba reliant queries and parameter calls.
--**----                Adoption of export_gather_stats.sql content structure.
--**----
--**---- --------------------------------------
--**----**--
DEFINE SCRIPT_VERSION="Alt v15_0 DLP DB Abridged Profile - JTF"
SET LINESIZE 175 ;
SET PAGESIZE 10000 ;
--**--
Prompt 
Prompt 
Prompt JTF DLP Database (abridged) Profile Generator
Prompt ======================================= 
Prompt 
Prompt This script is provided for education/diagnostic purposes only!  
Prompt It is provided AS IS.
Prompt User assumes all risks and responsibilities.
Prompt This script does NOT insert, update, or delete data, 
prompt nor does it create, remove, or modify database objects.
Prompt It has been created to be used on any version combination of Oracle and DLP
Prompt 
Prompt Instructions:
Prompt This script requires the ability to select from any object.  
prompt SYS user is recommended.
Prompt 
Prompt Please provide the DLP Schema owner.  This would be the Oracle 
prompt user account used to create and access Oracle from DLP.  
prompt
--**--
ACCEPT TABLE_OWNER   PROMPT 'Enter Table/Schema Owner Name: '
--**--
prompt
prompt Please enter a Customer Name.  This will be displayed at the top of the report
prompt
--**--
ACCEPT CUSTOMER_NAME PROMPT 'Enter Customer Name: '
--**--
Prompt 
Prompt Please enter a directory path and file name.  
Prompt This will be where the report is created and what it is named.
Prompt for example, c:\OraTemp\output123456789.html  
Prompt             or /home/oracle/output123456789.html 
Prompt The report output is in HTML.  Please use the .html extension.
Prompt
--**--
SPOOL &OUTPUT_FILE
--**--
SET HEADING  OFF
SET FEEDBACK OFF
SET VERIFY   OFF
--**--
PROMPT <!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01 Frameset//EN" "http://www.w3.org/TR/html4/frameset.dtd"> 
PROMPT <!DOCTYPE HTML> 
--**--
PROMPT <HTML>
PROMPT <HEAD>
PROMPT <TITLE>
--**--
SELECT 'JTF Oracle Abridged Profile Script Report (Version &&SCRIPT_VERSION) for ' || '&&CUSTOMER_NAME'  ||  ' run on '  ||  TO_CHAR(SYSDATE, 'MON-DD-YYYY HH24:MM:SS PM') FROM DUAL ;
--**--
PROMPT </TITLE>
PROMPT <STYLE type="text/css">
--**--
PROMPT  H1    {align: left; color: Black; font-family: Arial; font-size: 16pt; background-color: lightBlue} 
PROMPT  H2    {align: left; color: Blue;   font-family: Arial;   font-size: 12pt; font-weight: bold; text-decoration: underline;} 
PROMPT  H3    {align: left; color: Red;    font-family: Arial;  font-size: 10pt; font-weight: extra-bold}
PROMPT  EM1   {color: Red; font-weight: bold} 
PROMPT  EM2   {color: Blue; font-weight: bold} 
PROMPT  BODY  {font-family: Arial; font-size: 8pt} 
prompt  table, th, td {padding: 10px; border: 1px solid black; border-collapse: collapse;}
--**--
PROMPT </STYLE>
PROMPT </HEAD>
PROMPT <BODY>
--**--
PROMPT <H1 id="TopOfPage">
PROMPT JTF Oracle Database Abridged Profile Report </H1>
--**--
SELECT 'JTF Oracle Abridged Profile Script Report (Version &&SCRIPT_VERSION) for <B><I><U>  ' || '&&CUSTOMER_NAME'  ||  '</U></I></B> run on '  || TO_CHAR(SYSDATE, 'MON-DD-YYYY HH24:MM:SS PM') FROM DUAL ;
--**--
SET MARKUP HTML ON Table on ENTMAP OFF ;
--**--
-- SET VERIFY   ON
SET HEADING  ON
SET FEEDBACK OFF
--**--
PROMPT <H1 id="Section1">Basic Ownership Information</H1>
--**-- JTF_001
Prompt <p>Checking DLP Schema ownership: 
--**--
Prompt <p><i>For the best results, this program needs to be run using SYS as SYSDBA</i> 
--**--
Select decode(username, 'SYS', 'SYS', '<em1>Not logged in as SYS! Logged in as '||username||' <B>Output results will be incomplete.</B></em1>') "Running as",
       case when (select count(*) 
                    from all_objects 
                   where object_name = 'INCIDENT'
                     and owner = upper('&table_owner')) <> 1 then '<em1>&table_owner is not the DLP schema owner. The DLP section of this report will contain errors'
            when (select count(*) from all_objects where owner = upper('&table_owner')) <= 1000 then '<em1>&table_owner (schema object count <= 1000!)</em1>'
            else '&table_owner'||' - verified'
       end "DLP Schema OWNER"
  from user_users;
--**-- JTF_002
Prompt <p>FROM session info:
SELECT SYS_CONTEXT('USERENV','TERMINAL') "terminal",
       SYS_CONTEXT('USERENV','HOST') "host",
       SYS_CONTEXT('USERENV','IP_ADDRESS') "IP",
       SYS_CONTEXT('USERENV','SERVER_HOST') "server host"
  FROM dual;
--**-- JTF_003
Prompt <p>TO DB server info:
select case when (select count(*) from user_users where username like 'SYS')=1 then utl_inaddr.get_host_name
            else '<i>not available</i>'
            end "host",
 case when (select count(*) from user_users where username like 'SYS')=1 then utl_inaddr.get_host_address
            else '<i>not available</i>'
            end  "address"
from dual
/
--**-- JTF_004
PROMPT <P>Oracle / DLP version certification 
--**--
--**--per http://wiki.vontu.corp/display/dev/DLP-Oracle+Versions+Support+Matrix -- last checked 10-MAR-2014
--**-- 01-AUG-2023 - need an updated source, else derived from docs.
--**--
select case when substr(db.version,1,8)='11.2.0.3' and substr(ev.version,1,4) in ('12.0','12.1','12.5') and bitl <> '32-bit' then db.version||' '||bitl||' with DLP '||ev.version||' is a certified configuration'
            when substr(db.version,1,8)='11.2.0.4' and substr(ev.version,1,4) in ('12.5') and bitl <> '32-bit' then db.version||' '||bitl||' with DLP '||ev.version||' is a certified configuration'
            when substr(db.version,1,8)='19.0.0.0' and substr(ev.version,1,4) in ('15.8') and bitl <> '32-bit' then db.version||' '||bitl||' with DLP '||ev.version||' is a certified configuration'
            when substr(db.version,1,8)='19.0.0.0' and substr(ev.version,1,4) in ('16.0') and bitl <> '32-bit' then db.version||' '||bitl||' with DLP '||ev.version||' is a certified configuration'
            else '<em1>'||db.version||' '||bitl||' with DLP '||ev.version||' may <b>NOT</b> a known configuration. Manually confirm</em1>'
        end "Certification Check"
  from v$instance db,
      &table_owner..enforceversion ev,
       (SELECT DECODE(LENGTH(address), 8, '32-bit', '64-bit') BITL FROM v$sql WHERE rownum < 2) 
where ev.iscurrentversion='Y';
--**-- JTF-1089
prompt <b>DSH Precheck Summary</b>
--**--
select * from &table_owner..DSH_precheck_summary;
--**-- JTF_071
PROMPT <P>Machine and Instance Startup Information
--**--
COLUMN "Host Name"           FORMAT A10
COLUMN "Instance Start Time" FORMAT A20
--**--
SELECT HOST_NAME "Host Name", 
       VERSION,
       INSTANCE_NAME "Instance Name",
       TO_CHAR(STARTUP_TIME, 'MON-DD-YYYY HH24:MM') "Instance Start Time", 
       STATUS "Status",
       LOGINS "Logins",
       DATABASE_STATUS "Database Status"
FROM   V$INSTANCE ;
--**-- JTF_005
PROMPT <P><B>Database Creation Timestamp and Logging </B>
--**--
COLUMN "DB CREATE TIMESTAMP" FORMAT A30
COLUMN "CHECKPOINT_CHANGE#" FORMAT 99999999999999
--**--
SELECT BANNER "Oracle Software version"       
FROM   V$VERSION;
--**--
SELECT DBID DATABASE_ID, 
       NAME "DATABASE NAME", 
       TO_CHAR(CREATED, 'MON-DD-YYYY HH24:MM') "DB CREATE TIMESTAMP", 
       CHECKPOINT_CHANGE#,
       decode(LOG_MODE, 'NOARCHIVELOG', log_mode, '<em1>'||LOG_MODE||'</em1>') "LOG MODE"
FROM   V$DATABASE ;
--**-- JTF_006
--PROMPT <P>Oracle Standard and Enterprise editions are supported, although Enterprise Edition contains many features not leveraged by DLP.
--**--
--SELECT BANNER "ORACLE SOFTWARE VERSION",
--       decode((select 1 from  v$version where banner like '%Enterprise%'), 1, 
--              '<em1>Not Oracle Standard Edition</em1>', Null) Note
--FROM   V$VERSION;
--**-- JTF_007
PROMPT <P>Oracle Patch History
--**--
column at_order noprint
column action_time format a18
column action format a10
column namespace format a10
column version format a10
column id format 99999999
column bundle_series format a10
--**--
select action_time at_order,
       to_char(ACTION_TIME, 'DD-MON-YY HH24:MI:SS') action_time,
       ACTION,
       NAMESPACE,
       VERSION,
       ID,
       COMMENTS
--       BUNDLE_SERIES -- this appears in v19c 
  from dba_registry_history
 order by 1 desc
/
--**-- JTF_010
PROMPT <P><B>Database Components, Status, and Versions </B>
--**--
COLUMN "COMPONENT NAME" FORMAT A30 ;
COLUMN "STATUS"         FORMAT A15 ;
COLUMN "VERSION"        FORMAT A15 ;
--**--
select substr(comp_name,1,30) "COMPONENT NAME", 
       substr(comp_id,1,10) "Comp ID",
       decode(substr(version,1,12),
       	     (select substr(version,1,12) from v$instance),
       	             substr(version,1,12), 
       	             '<em1>'||substr(version,1,12)||'</em1>') "VERSION",
       decode(status,'INVALID','<EM1><B>INVALID</B></EM1>', status)  "STATUS"
from dba_registry
order by 1;
--**-- JTF_011
PROMPT <P><B>Database Options</B>
--**--
select decode(parameter,'Real Application Clusters','<EM1><b>REAL APPLICATION CLUSTERS(RAC)</b></EM1>', parameter) as parameter, 
       'INSTALLED' as status
from   sys.v_$option
where  value = 'TRUE'
order by 2, 1;
--**-- JTF_013
PROMPT <P><B>Oracle SGA (memory) Component Sizes</B>
--**--
COLUMN "SGA COMPONENT NAME"   FORMAT A20
COLUMN "SIZE (MB)"            FORMAT 999,999,999.99
--**--
SELECT NAME "SGA COMPONENT NAME",
       VALUE/(1024*1024) "SIZE (MB)" 
FROM   V$SGA 
UNION
SELECT 'WHOLE_SGA_SIZE',
       SUM(VALUE)/(1024*1024)
FROM   V$SGA ;
--**--
CLEAR COLUMNS ;
--**-- JTF_014
PROMPT <P><B>DBMS Jobs</B>
--**--
PROMPT <P>Look into jobs associated with refreshcbostats, specifically multiples of the same job.  There should be only one (SEE KB 54994).
--**--
select job, 
       log_user, 
       last_date, 
       broken, 
       failures, 
       next_date, 
       what 
  from dba_jobs
union all
select Null,
       decode(count(1),0,'<em>no entries at this time</em>',' '),
       Null,
       Null,
       Null,
       Null,
       Null     
  from dba_jobs
/
--**-- JTF_015
PROMPT <P>Enforce Installation History
--**--
column hide noprint
--**--
select case when (select count(*) 
                    from &table_owner..enforceversion b 
                   where b.version=a.version)>1 
            then '<em1>'||version||'</em1>' 
            else version
        end version,
        dateinstalled hide,
        to_char(dateinstalled, 'DD-MON-YYYY HH24:MI:SS') "DATE INSTALLED",
        iscurrentversion "CURRENT?"
   from &table_owner..enforceversion a
order by 4 desc, 2 desc
/
--**-- JTF_016
PROMPT <P><B>RefreshCBOStats Log</b>  (note: RefreshCBOStats will only fire for every 5000 new incidents)
--**--
column list_order noprint
column job_start_time noprint
--**--
Select * 
from (select *
from (select *
from (
select '1' list_order,
       'last 10 runs' period, 
       collection_log_id log_id,
	   job_start_time,
       to_char(job_start_time, 'DD-MON-YYYY HH24:MI:SS') job_start,
       to_char(job_end_time, 'DD-MON-YYYY HH24:MI:SS') job_end,
       incident_rowcount,
       exception
  from &table_owner..vontu_stats_collection_log
order by job_start_time desc
) order by job_start_time desc)
where rownum<=10
union
select '2' list_order,
       'Week ago' period, 
       collection_log_id log_id,
	   job_start_time,
       to_char(job_start_time, 'DD-MON-YYYY HH24:MI:SS') job_start,
       to_char(job_end_time, 'DD-MON-YYYY HH24:MI:SS') job_end,
       incident_rowcount,
       exception
  from &table_owner..vontu_stats_collection_log
 where job_start_time between sysdate-8 and sysdate-7
   and rownum=1
union
select '3' list_order,
       '2 weeks ago' period, 
       collection_log_id log_id,
	   job_start_time,
       to_char(job_start_time, 'DD-MON-YYYY HH24:MI:SS') job_start,
       to_char(job_end_time, 'DD-MON-YYYY HH24:MI:SS') job_end,
       incident_rowcount,
       exception
  from &table_owner..vontu_stats_collection_log
 where job_start_time between sysdate-15 and sysdate-14
   and rownum=1
union
select '4' list_order,
       '3 weeks ago' period,
       collection_log_id log_id,
	   job_start_time,
       to_char(job_start_time, 'DD-MON-YYYY HH24:MI:SS') job_start,
       to_char(job_end_time, 'DD-MON-YYYY HH24:MI:SS') job_end,
       incident_rowcount,
       exception
  from &table_owner..vontu_stats_collection_log
 where job_start_time between sysdate-22 and sysdate-21
   and rownum=1
union
select '5' list_order,
       '1 month ago' period,
       collection_log_id log_id,
	   job_start_time,
       to_char(job_start_time, 'DD-MON-YYYY HH24:MI:SS') job_start,
       to_char(job_end_time, 'DD-MON-YYYY HH24:MI:SS') job_end,
       incident_rowcount,
       exception
  from &table_owner..vontu_stats_collection_log
 where job_start_time between sysdate-31 and sysdate-30
  and rownum=1
)
order by list_order, 4 desc
/
--**-- JTF_017
PROMPT <P><B>Last 3 Incident Deletion Errors for the Past Year</B>
--**--
select j.jobid jobid, 
       j.status status, 
       to_char(j.starttime, 'DD-MON-YYYY HH24:MI:SS') starttime, 
       to_char(j.endtime, 'DD-MON-YYYY HH24:MI:SS') endtime,
       j.deletemethod method, 
       e.problemstatement prob, 
       e.error err
  from &table_owner..id_jobstats j,
       &table_owner..id_errorlog e
where j.jobid=e.jobid
  and j.starttime>sysdate-365
  and rownum=3
union all
select Null,
       decode(count(1),0,'<em>no entries at this time</em>',null),
       Null,
       Null,
       Null,
       Null,
       Null 
  from &table_owner..id_jobstats j,
       &table_owner..id_errorlog ev
 where j.jobid=ev.jobid
   and j.starttime>sysdate-365
   and rownum=3
/ 
--**-- JTF_018
PROMPT <P><B>Incident Deletion Activity (last run entries)</B>
--**--
column starttime format a20
column endtime format a20 
--**--
select id_ts.jobid, 
       id_ts.tablename, 
       id_ts.recordsdeleted, 
       to_char(id_js.starttime,'DD-MON-YYYY HH24:MI:SS') starttime, 
       to_char(id_js.endtime,'DD-MON-YYYY HH24:MI:SS') endtime
  from &table_owner..id_tablestats id_ts,
       &table_owner..id_jobstats id_js
 where id_js.jobid=id_ts.jobid(+)
   and id_ts.jobid=(select distinct jobid
               from &table_owner..id_jobstats
              where starttime =(select max(starttime)
                                  from &table_owner..id_jobstats))
order by endtime 
/
--**-- JTF_019
PROMPT <P><B>Oracle Autotasks</B>
--**--
Prompt <P><i>This table exists in Oracle 11g and later.  Earlier versions will show an error.</i>
--**--
select client_name, 
       status
  from dba_autotask_client
/
--**-- JTF_020
PROMPT <P><B>Control File Locations</B>
--**--
SELECT NAME "CONTROL FILE/PATH" 
FROM   V$CONTROLFILE ;
--**-- JTF_021
PROMPT <B>Tablespace Storage Configuration</b>
--**--
COLUMN "INIT (KB)"                     FORMAT 999,999,999
COLUMN "NEXT (KB)"                     FORMAT 999,999,999
COLUMN ALLOCATION_TYPE                 FORMAT A15
COLUMN "EXTENT ALLOCATION MANAGEMENT"  FORMAT A18
COLUMN "EXTENT SIZE MANAGEMENT"        FORMAT A25
COLUMN "ASSM"                          FORMAT A6
COLUMN "CONTENT TYPE"                  FORMAT A15
SELECT TABLESPACE_NAME "TABLESPACE", 
       INITIAL_EXTENT/1024 "INIT (KB)" , 
       NVL(NEXT_EXTENT, INITIAL_EXTENT)/1024 "NEXT (KB)" , 
       NVL(PCT_INCREASE, 0) "% INCREASE", 
       MIN_EXTENTS "MIN EXTENTS", 
       CASE WHEN MAX_EXTENTS > 2000000000 THEN 'UNLIMITED' 
            ELSE TO_CHAR(MAX_EXTENTS,'999,999,999,999') END "MAX EXTENTS",
       CONTENTS "CONTENT_TYPE", 
       ALLOCATION_TYPE "EXTENT SIZE MANAGEMENT",
       LOGGING,
       EXTENT_MANAGEMENT "EXTENT MANAGEMENT" ,
       segment_space_management "ASSM",
       decode(bigfile, 'NO', 'N', '<em1>YES</em1>') bigfile,
       decode(encrypted, 'NO','N','<em1>YES</em1>') encrypted
FROM   DBA_TABLESPACES 
ORDER  BY TABLESPACE_NAME ;
CLEAR COLUMNS ;
--**-- JTF_022
PROMPT <P><B>Tablespace Space Allocation and Utilization</B>
--**--
PROMPT <i> Ensure that all tablespaces have atleast 20 percent of free space. TEMP tablespace will always appear 100 percent used. </i>
--**--
COLUMN "% FREE"          FORMAT 999.99
COLUMN "% USED"          FORMAT 999.99
COLUMN "TOTAL SPACE(MB)" FORMAT 999,999,999.99
COLUMN "FREE SPACE(MB)"  FORMAT 999,999,999.99
COLUMN "USED SPACE(MB)"	 FORMAT 999,999,999.99
--**--
SELECT TABLESPACE_NAME, 
       SUM("TOTAL SIZE (MB)")     "TOTAL SPACE(MB)",
       SUM ("TOTAL SIZE (MB)"   - "TOTAL AVAILABLE (MB)") "USED SPACE(MB)",
       (1 - SUM("TOTAL AVAILABLE (MB)") / SUM("TOTAL SIZE (MB)"))*100 "% USED",
       SUM("TOTAL AVAILABLE (MB)") "FREE SPACE(MB)",
       SUM("TOTAL AVAILABLE (MB)")/SUM("TOTAL SIZE (MB)")*100 "% FREE"
FROM
	 (
         SELECT TABLESPACE_NAME,         
                SUM(BYTES)/(1024*1024)  "TOTAL SIZE (MB)",
                0                       "TOTAL AVAILABLE (MB)"
          FROM   DBA_DATA_FILES
          GROUP  BY TABLESPACE_NAME
          UNION 
          SELECT TABLESPACE_NAME,
                 0                       "TOTAL SIZE (MB)",
          SUM(BYTES)/(1024*1024)  "TOTAL AVAILABLE (MB)"
          FROM   DBA_FREE_SPACE
          GROUP  BY TABLESPACE_NAME
          UNION
          SELECT TABLESPACE_NAME,
          SUM(BYTES)/(1024*1024)  "TOTAL SIZE (MB)",
                 0                       "TOTAL AVAILABLE (MB)"
          FROM   DBA_temp_files
          GROUP  BY TABLESPACE_NAME
	)
GROUP BY TABLESPACE_NAME
ORDER BY TABLESPACE_NAME; 
--**-- JTF_023
PROMPT <P><B>Tablespace Datafile Sizes and Configuration</b>
--**--
SELECT TABLESPACE_NAME "TABLESPACE", 
       FILE_NAME       "FILE NAME", 
       FILE_ID         "FILE ID", 
       BYTES/(1024*1024) "SIZE (MB)",
       BLOCKS,
       STATUS,
      AUTOEXTENSIBLE "AUTOEXTEND"
FROM   DBA_DATA_FILES
union
SELECT TABLESPACE_NAME "TABLESPACE", 
       FILE_NAME       "FILE NAME", 
       FILE_ID         "FILE ID", 
       BYTES/(1024*1024) "SIZE (MB)",
       BLOCKS,
       STATUS,
       AUTOEXTENSIBLE "AUTOEXTEND"
FROM   DBA_TEMP_FILES
ORDER  BY 1, 3;
CLEAR COLUMNS ;
--**-- 
PROMPT <H1 id="Section5">Schema, Table and Index Information</H1>
--**-- JTF_027
PROMPT <P><B>Object Count for DLP Schema</B>
prompt reasonable expectations dictate the number ought to be <i>at least </i> the counts below
--**--
select object_type, count(*)
  from dba_objects
 where owner=upper('&table_owner')
 group by object_type;
--**-- JTF_028
PROMPT <P><B>Table and Index Count details for DLP Schema</b>
--**--
COLUMN NO_OF_TABLES FORMAT 999,999
--**--
select owner, 
       'INDEX' object_type,
       tablespace_name,
       count(*) object_count
from dba_indexes
where owner=upper('&table_owner')
group by owner, tablespace_name
union
select owner,
       'TABLE' object_type,
       nvl(tablespace_name, 'columns in multiple tablespaces') tablespace_name,
       count(*) object_count
from dba_tables
where owner=upper('&table_owner')
group by owner, tablespace_name
/
--**-- JTF_030
PROMPT <P><B>Invalid objects</B>
--**--
column disp_order noprint
--**--
Select '1' disp_order,
       owner,
       object_name,
       object_type, 
       count(*) invalids
from   dba_objects
where  status <>'VALID'
and    owner=upper('&table_owner')
group by owner, object_name, object_type
union
Select '2' disp_order,
       owner,
       '--' object_name,
       object_type, 
       count(*) invalids
from   dba_objects
where  status <>'VALID'
and    owner in ('SYS','SYSTEM')
group by owner, object_name, object_type
order by disp_order
/
--**-- JTF_031
PROMPT <P><B>Extent Fragmentation for <b>&TABLE_OWNER</b> Tablespaces, 1000 extents or more</B>
--**--
COL segment_name FOR 	a25
COL segment_type FOR 	a12
COL tablespace_name FOR a15
--**--
SELECT segment_name,
       segment_type,
       tablespace_name,
       extents
FROM   dba_segments
WHERE  owner = UPPER('&TABLE_OWNER')
and    extents > 999
Union all
select '<i>... currently no tablespace with > 1000 extents ...</i>', 
       null, 
       null, 
       null 
  from dual 
 where not exists (SELECT segment_name,
                          segment_type,
                          tablespace_name,
                          extents
                     FROM dba_segments
                    WHERE owner = UPPER('&TABLE_OWNER')
                      and extents > 999)
order by extents desc;
--**--
PROMPT <H1 id="Section6">Basic Database Performance Information</H1>
--**-- JTF_032
PROMPT <P>the following three ratios ought to be >0.96.  They indicate the amount of efficient work being done in memory.
PROMPT <P><B>Library hit ratio</B>
--
COLUMN HIT_RATIO        FORMAT 999.99
COLUMN EXECUTIONS       FORMAT 999,999,999,999
COLUMN MISSES           FORMAT 999,999,999,999
--**--
SELECT 'Library hit ratio' metric,
       SUM(PINS)    EXECUTIONS,
       SUM(RELOADS) MISSES,
       (1 - (SUM(RELOADS)/SUM(PINS))) HIT_RATIO
FROM   V$LIBRARYCACHE 
union
SELECT 'Data Dictionary hit ratio' metric,
       SUM(GETS) EXECUTIONS,
       SUM(GETMISSES) MISSES,
       (1 - (SUM(GETMISSES)/SUM(GETS))) HIT_RATIO
FROM   V$ROWCACHE ;
--**-- JTF_033
PROMPT <P><B>Buffer Pool hit ratio </B>
--
COLUMN PHYSICAL_READS                FORMAT 999,999,999,999,999
COLUMN DB_BLOCK_GETS                 FORMAT 999,999,999,999,999
COLUMN CONSISTENT_GETS               FORMAT 999,999,999,999,999
--
SELECT 'Default buffer pool hit ratio' metric,
       PHYSICAL_READS, 
       DB_BLOCK_GETS, 
       CONSISTENT_GETS, 
       (1-(PHYSICAL_READS/(DB_BLOCK_GETS+CONSISTENT_GETS))) HIT_RATIO
FROM   V$BUFFER_POOL_STATISTICS 
WHERE  NAME = 'DEFAULT' AND DB_BLOCK_GETS+CONSISTENT_GETS != 0
union
SELECT 'Keep Buffer Pool hit ratio' metric,
       PHYSICAL_READS, 
       DB_BLOCK_GETS, 
       CONSISTENT_GETS, 
       (1-(PHYSICAL_READS/(DB_BLOCK_GETS+CONSISTENT_GETS))) HIT_RATIO
FROM   V$BUFFER_POOL_STATISTICS 
WHERE  NAME = 'KEEP' AND DB_BLOCK_GETS+CONSISTENT_GETS != 0
union
SELECT 'Recycle buffer pool hit ratio' metric,
       PHYSICAL_READS, 
       DB_BLOCK_GETS, 
       CONSISTENT_GETS, 
       (1-(PHYSICAL_READS/(DB_BLOCK_GETS+CONSISTENT_GETS))) HIT_RATIO
FROM   V$BUFFER_POOL_STATISTICS 
WHERE  NAME = 'RECYCLE' AND DB_BLOCK_GETS+CONSISTENT_GETS != 0 ;
--
--**--
PROMPT <H1 id="Section8">DLP Specific Information</H1>
--**-- JTF-1168
PROMPT <P><B>Audit Log Entry Counts (last 30 days)</b>
--**--
select distinct entity||':'||action description,
       count(*) entry_count
  from &table_owner..auditlog
 where time>sysdate-30
group by entity||':'||action
order by 2
/
--**-- JTF_042
PROMPT <P><B>DLP Audit Events (30 entries from the last 30 days)</b>
prompt <i>Excludes successful logins and incident views, truncation at 500 characters.</i>
--**--
set long 500
--**--
select * from (
select auditlogid ID,
       to_char(time,'DD-MON-YYYY HH24:MI:SS') time,
       ipaddress ip,
       username,
       entity,
       action,
       detail
  from (select auditlogid, 
               time, 
               ipaddress, 
               username, 
               entity, 
               action,
               detail
          from &table_owner..auditlog
         where time > sysdate-30
           and auditlogid not in (select auditlogid 
                                    from &table_owner..auditlog 
                                   where entity = 'Login'
                                     and action = 'Successful'
                                     and time > sysdate-30)
           and auditlogid not in (select auditlogid 
                                    from &table_owner..auditlog 
                                   where entity = 'Incident'
                                     and action = 'View'
                                     and time > sysdate-30)
         order by time desc))
 where rownum<=30
/
--**-- JTF_043
PROMPT <P><B>System Event Counts (histogram)</b>
--**--
column column_pos noprint
--**--
select '<B>Total System Events</B>' description, 
       count(*) event_count,
       5 column_pos 
  from &table_owner..systemevent
union
select 'past 24 hours' description, 
       count(*) event_count,
       1 column_pos  
  from &table_owner..systemevent
where eventdate > sysdate-1
union
select 'past 7 days' description, 
       count(*) event_count,
       2 column_pos  
  from &table_owner..systemevent
where eventdate > sysdate-7
union
select 'past 30 days' description, 
       count(*) event_count,
       3 column_pos  
  from &table_owner..systemevent
where eventdate > sysdate-30
union
select 'past 90 days' description, 
       count(*) event_count,
       4 column_pos  
  from &table_owner..systemevent
where eventdate > sysdate-90
order by column_pos
/
--**-- JTF-045
column status format a40
PROMPT <P><B>Incident Count</b>

select 'Total incidents' status, 
       count(*) incident_count 
  from &table_owner..incident
union
select 'marked for deletion' status, 
       count(*) incident_count 
  from &table_owner..incident
where isdeleted=1
union
select 'marked as blocked' status, 
       count(*) incident_count 
  from &table_owner..incident
where  blockedstatus=1
and    isdeleted=0
union
select 'blocked status superseded' status, 
       count(*) incident_count
  from &table_owner..incident
where  isblockedstatussuperseded=1
and    isdeleted=0
/
--**-- 
--**-- JTF-??
--**--
Break on status
compute sum of percentage on STATUS
SELECT status,
       type,
       count(*) as  incident_count ,
       100*(ratio_to_report(COUNT(*)) over ()) as percentage
  FROM (SELECT 'protocol:'||protocol.name type,
               decode(ins.name,'incident.status.New','New',ins.name) status
          FROM incident,
               protocol,
               incidentstatus ins
         WHERE incident.messagetype = protocol.TYPE
           AND incident.incidentstatusid=ins.incidentstatusid
         UNION ALL
        SELECT 'endpoint:'||decode(endpointdevicetype.messagetype,
                                   2, 'Email',
                                   3, 'HTTP',
                                   4, 'FTP',
                                   9, 'Windows File',
                                   10, 'HTTPS',
                                   13, 'USB',
                                   14, 'Local Drive',
                                   15, 'Endpoint File',
                                   24, 'CD/DVD',
                                   25, 'SQL Database',
                                   26, 'Endpoint Email',
                                   27, 'Endpoint HTTP',
                                   28, 'Endpoint HTTPS',
                                   29, 'Endpoint FTP',
                                   33, 'Copy to Network Share',
                                   34, 'Printer/Fax',
                                   35, 'Clipboard',
                                   36, 'Sharepoint',
                                   39, 'App File Access',
                                   44, 'Endpoint Cloud Storage',
                                   1001, 'Telnet',
                                   1012, 'TCP: Paging',
                                   endpointdevicetype.messagetype) type,
               decode(ins.name,'incident.status.New','New',ins.name) status
          FROM incident,
               endpointdevicetype,
               incidentstatus ins
         WHERE incident.messagetype = endpointdevicetype.messagetype
           AND incident.incidentstatusid=ins.incidentstatusid
         UNION ALL
        SELECT 'discovertype:'||decode(discovertargettype.messagetype,
                                   2, 'Email',
                                   3, 'HTTP',
                                   4, 'FTP',
                                   9, 'Windows File',
                                   10, 'HTTPS',
                                   13, 'USB',
                                   14, 'Local Drive',
                                   15, 'Endpoint File',
                                   24, 'CD/DVD',
                                   25, 'SQL Database',
                                   26, 'Endpoint Email',
                                   27, 'Endpoint HTTP',
                                   28, 'Endpoint HTTPS',
                                   29, 'Endpoint FTP',
                                   33, 'Copy to Network Share',
                                   34, 'Printer/Fax',
                                   35, 'Clipboard',
                                   36, 'Sharepoint',
                                   39, 'App File Access',
                                   44, 'Endpoint Cloud Storage',
                                   1001, 'Telnet',
                                   1012, 'TCP: Paging',
                                   discovertargettype.messagetype) type,
               decode(ins.name,'incident.status.New','New',ins.name) status
          FROM incident,
               discovertargettype,
               incidentstatus ins
         WHERE incident.messagetype = discovertargettype.messagetype
           AND incident.incidentstatusid=ins.incidentstatusid )
GROUP  BY status, type
ORDER  BY status, percentage desc
/
clear columns

--**-- JTF_046
PROMPT <P><B>Incident Type Breakdown</b>

column type format a32
column status format a30
column percentage format 999.999

SELECT type,
       status,
       count(*) as  incident_count ,
       100*(ratio_to_report(COUNT(*)) over ()) as percentage
  FROM (SELECT 'protocol:'||protocol.name type,
               decode(ins.name,'incident.status.New','New',ins.name) status
          FROM &&table_owner..incident,
               &&table_owner..protocol,
               &&table_owner..incidentstatus ins
         WHERE incident.messagetype = protocol.TYPE
           AND incident.incidentstatusid=ins.incidentstatusid
         UNION ALL
        SELECT 'endpoint:'||decode(endpointdevicetype.messagetype,
                                   2, 'Email',
                                   3, 'HTTP',
                                   4, 'FTP',
                                   9, 'Windows File',
                                   10, 'HTTPS',
                                   13, 'USB',
                                   14, 'Local Drive',
                                   15, 'Endpoint File',
                                   24, 'CD/DVD',
                                   25, 'SQL Database',
                                   26, 'Endpoint Email',
                                   27, 'Endpoint HTTP',
                                   28, 'Endpoint HTTPS',
                                   29, 'Endpoint FTP',
                                   33, 'Copy to Network Share',
                                   34, 'Printer/Fax',
                                   35, 'Clipboard',
                                   36, 'Sharepoint',
                                   39, 'App File Access',
                                   44, 'Endpoint Cloud Storage',
                                   1001, 'Telnet',
                                   1012, 'TCP: Paging', 
                                   endpointdevicetype.messagetype) type,
               decode(ins.name,'incident.status.New','New',ins.name) status
          FROM &&table_owner..incident,
               &&table_owner..endpointdevicetype,
               &&table_owner..incidentstatus ins
         WHERE incident.messagetype = endpointdevicetype.messagetype
           AND incident.incidentstatusid=ins.incidentstatusid
         UNION ALL
        SELECT 'discovertype:'||decode(discovertargettype.messagetype,
                                   2, 'Email',
                                   3, 'HTTP',
                                   4, 'FTP',
                                   9, 'Windows File',
                                   10, 'HTTPS',
                                   13, 'USB',
                                   14, 'Local Drive',
                                   15, 'Endpoint File',
                                   24, 'CD/DVD',
                                   25, 'SQL Database',
                                   26, 'Endpoint Email',
                                   27, 'Endpoint HTTP',
                                   28, 'Endpoint HTTPS',
                                   29, 'Endpoint FTP',
                                   33, 'Copy to Network Share',
                                   34, 'Printer/Fax',
                                   35, 'Clipboard',
                                   36, 'Sharepoint',
                                   39, 'App File Access',
                                   44, 'Endpoint Cloud Storage',
                                   1001, 'Telnet',
                                   1012, 'TCP: Paging', 
                                   discovertargettype.messagetype) type,
               decode(ins.name,'incident.status.New','New',ins.name) status
          FROM &&table_owner..incident,
               &&table_owner..discovertargettype,
               &&table_owner..incidentstatus ins
         WHERE incident.messagetype = discovertargettype.messagetype
           AND incident.incidentstatusid=ins.incidentstatusid )
GROUP  BY type, status
ORDER  BY type, percentage desc
/
-- -----------------------------------------------------------------------------------
-- Policies
-- -----------------------------------------------------------------------------------
--**-- JTF-1164
--**--
PROMPT <P><B>Incident Counts by Policy for 7 and 30 days before sysdate</b>
PROMPT <p>Only policies that have incidents within the last 30 days are listed.
select p.name,
       count( CASE WHEN i.detectiondate between TO_TIMESTAMP(to_char(sysdate-7,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
             and to_timestamp(to_char(sysdate,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS') then 1 end) as "Last 7 Days",
       count( CASE WHEN i.detectiondate between TO_TIMESTAMP(to_char(sysdate-30,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
             and to_timestamp(to_char(sysdate,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS') then 1 end) as "Last 30 Days"
from &&table_owner..incident i,
     &&table_owner..policy p
where i.policyid = p.policyid
  and i.detectiondate between sysdate-31 and sysdate
  and p.isdeleted=0
group by p.name
Order by 1
/
--**-- JTF-1175
--**--
PROMPT <P><B>Incident Count by DomainUser and Policy</b>
select mo.domainusername username, p.name policyname, count(i.incidentid) cnt
  from message m,
       messageoriginator mo,
       incident i,
       policy p
where i.messageid = m.messageid
   and i.policyid = p.policyid
   and p.isdeleted = 0
   and m.messageoriginatorid= mo.messageoriginatorid
group by mo.domainusername, p.name
order by 1, 3
/


/*
--**-- JTF-1165
PROMPT <P><B>Incident count by response rule by policy for 7 and 30 days before sysdate</b>
select p.name,r.name,
       count( CASE WHEN i.detectiondate between TO_TIMESTAMP(to_char(sysdate-7,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
             and to_timestamp(to_char(sysdate,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS') then 1 end) as "Last 7 Days",
       count( CASE WHEN i.detectiondate between TO_TIMESTAMP(to_char(sysdate-30,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
             and to_timestamp(to_char(sysdate,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS') then 1 end) as "Last 30 Days"
from incident i,
     &&table_owner..policy p,
     &&table_owner..policyresponserule pr,
     &&table_owner..responserule r
where i.policyid=pr.policyid
  and pr.policyid = p.policyid
  and r.responseruleid = pr.responseruleid
  and p.isdeleted=0
group by p.name, r.name
order by 1, 2
/
*/
/*
--**-- JTF-1170
--**--
PROMPT <P><B>Policy Groups with Policy Counts </b>
PROMPT <i>Policygroups with 0 policies listed indicates that all groups have one and only one policy </i>
--**--
column hide noprint
SELECT pg.policygroupid, pg.name, pg.description, count(p.policyid) policy_count, 1 hide
  FROM &&table_owner..Policygroup pg,
       &&table_owner..Policy p
 WHERE pg.policygroupid = p.policygroupid
   AND pg.isdeleted = 0
   AND p.isdeleted = 0
group by pg.policygroupid, pg.name, pg.description
union
SELECT policygroupid, 'UNUSED ** '||name, 'UNUSED ** '||description, 0,  2 hide
  FROM &&table_owner..Policygroup
 WHERE policygroupid not in (select policygroupid 
                               from &&table_owner..policy 
                              where isdeleted = 0)
   AND isdeleted = 0
group by policygroupid, 'UNUSED ** '||name, 'UNUSED ** '||description
union
SELECT 0, '--', '<b>Policies without designated policygroup</b>', count(p.policyid) policy_count, 3 hide
  FROM &&table_owner..Policy p
 WHERE p.policygroupid not in (select policygroupid 
                               from &&table_owner..policygroup 
                              where isdeleted = 0)
   AND p.isdeleted = 0
group by 0, '--', '--'
ORDER BY 5 asc, 4 desc
/
*/
--**-- JFT-1158
--**--
/*PROMPT <P><B>Policy Groups - Used and Unused </b>
PROMPT <i>no policy groups listed indicates that all groups have at least one policy </i>
--**--
column hide noprint
SELECT policygroupid, name, description, 1 hide
  FROM &table_owner..Policygroup
 WHERE policygroupid in (select policygroupid from &table_owner..policy)
   AND isdeleted = 0
union
SELECT policygroupid, 'UNUSED ** '||name, 'UNUSED ** '||description, 2 hide
  FROM &table_owner..Policygroup
 WHERE policygroupid not in (select policygroupid from &table_owner..policy)
   AND isdeleted = 0
ORDER BY 4,1;
*/
--**--
--**-- JTF-1086
/*column type format a30
-- break on policyid noduplicates
PROMPT <B>Policies with exceptions</B>
select p.policyid policyid,
       p.name PolicyName,
       d.name ExceptionName,
       decode(c.type,'1','SenderCondition',
                     '2','RecipientCondition',
                     '3','DocumentMetaInforCondition',
                     '4','PatternCondition',
                     '5','DatabaseInfoCondition',
                     '7','DocumentSizeCondition',
                     '8','KeywordCondition',
                     '9','DocumentNameCondition',
                     '10','ProtocolCondition',
                     '11','DocumentProfileCondition',
                     '12','SenderProfileCondition',
                     '13','RecipientProfileCondition',
                     '14','DataIdentifierCondition',
                     '15','UniversalMetadataCondition',
                     '16','DirectoryGroupCondition',
                     '17','ConditionGroup',
                          'dk') Type
  from &table_owner..detectionrule d,
       &table_owner..policy p,
       &table_owner..conditionview c
 where p.policyid = d.policyid
   and d.toplevelconditionid=c.conditionid
   and p.isdeleted = 0
   and d.isexception=1
order by p.name;
clear breaks
*/
/*
--**-- JTF-1084
column hide noprint
-- incidentattributes
PROMPT <B> Incident counts by Severity and Active Policy (count > 2000)</b>
select p.policyid as PolicyID,
       p.name as PolicyName,
       d.name as Detectionrule,
       d.isexception as exception, 
	   i.incidentseverityid as hide,
       decode(i.incidentseverityid, 1,'High',2,'Medium',3,'Low',4,'Informational','DK') as severity, 
       count(*) as count 
  from &table_owner..incident i,
       &table_owner..policy p,
       &table_owner..detectionrule d
 where i.policyid = p.policyid
   and i.policyid = d.policyid
   and p.isdeleted=0
   and p.activestatus=1
group by p.policyid,p.name,d.name,d.isexception,i.incidentseverityid
having count(*)>2000
order by 5 ASC, 7 DESC, 1 DESC
/
*/
--**-- JTF_053
PROMPT <P><B>Policy Status Counts </B>
--**--
SELECT status, policy_count
FROM (
select 
	CASE WHEN activestatus = 2 THEN 'Disabled'
         ELSE 'Active'
         END status,
    count(policyid) policy_count
	from &table_owner..policy group by activestatus
);
/* ---- Displaced in favor of active policies version (JTF-1133, JTF-055)
--**-- JTF-1131
prompt <p> Descriptive Statistics of Incident counts per policy, Last 90 days
--**--
with
incident_count as
(select i.policyid||': '||p.name as policyid,
       p.activestatus as active,
       count(*)  as cnt
  from incident i,
       policy p
where i.detectiondate between TO_TIMESTAMP(to_char(sysdate-90,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
                           and to_timestamp(to_char(sysdate,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
  and i.policyid = p.policyid
group by i.policyid||': '||p.name, p.activestatus
),
actual_count as
(select (case when count(*)<=1 then 'sample too small'
             else to_char(count(*))
         end) samcount
from (select  count(*)  as cnt
from incident i,
     policy p
where i.detectiondate between TO_TIMESTAMP(to_char(sysdate-90,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
and to_timestamp(to_char(sysdate,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
and i.policyid = p.policyid
group by i.policyid||': '||p.name, p.activestatus))
select decode(samcount,'sample too small','--','Count') as Stat, samcount as Value
from actual_count
union
select 'Mean' as Stat, to_char(avg(cnt) over (),'FM999.999') as Value
from incident_count
union
select 'Median' as Stat, to_char(median(cnt) over ()) as Value
from incident_count
/
--**-- JTF_054
PROMPT <P><B>Top <i>Aggressive</i> Policies (z-scores less than -1 or greater than 1 are statistically significant)</b>
--**---- cool z-score calculation!
PROMPT
PROMPT <p>   All Policies with incident counts and z-scores (last 90 days)
--**--
with
incident_count as
(select i.policyid||': '||p.name as policyid,
       p.activestatus as active,
       count(*)  as cnt
  from &table_owner..incident i,
       &table_owner..policy p
where i.detectiondate between TO_TIMESTAMP(to_char(sysdate-90,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
                           and to_timestamp(to_char(sysdate,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
   and i.policyid = p.policyid
group by i.policyid||': '||p.name, p.activestatus
),
incident_avg as
(
    select policyid, active, cnt,
           avg(cnt) over () as inc_avg,
           stddev(cnt) over () as inc_std
    from incident_count
)
Select policyid, decode(active,1,'Enabled','Disabled') as Active, cnt as count,
       (case when (cnt-inc_avg)/inc_std >=1.0 then '<em1>'||round((cnt-inc_avg)/inc_std,4)||'</em1>'
             when (cnt-inc_avg)/inc_std <=-1.0 then '<em2>'||round((cnt-inc_avg)/inc_std,4)||'</em2>'
            else to_char(round((cnt-inc_avg)/inc_std,4))
        end) z_score
from incident_avg
order by 3 desc
/
*/
--**-- JTF-1133
prompt <p> Descriptive Statistics of Incident counts per policy, Last 90 days, active status only
--**--
with
incident_count as
(select i.policyid||': '||p.name as policyid,
       p.activestatus as active,
       count(*)  as cnt
  from &table_owner..incident i,
       &table_owner..policy p
where i.detectiondate between TO_TIMESTAMP(to_char(sysdate-90,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
                           and to_timestamp(to_char(sysdate,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
  and i.policyid = p.policyid
  and p.activestatus=1
group by i.policyid||': '||p.name, p.activestatus
),
actual_count as
(select (case when count(*)<=1 then 'sample too small'
             else to_char(count(*))
         end) samcount
from (select  count(*)  as cnt
from &table_owner..incident i,
     &table_owner..policy p
where i.detectiondate between TO_TIMESTAMP(to_char(sysdate-90,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
and to_timestamp(to_char(sysdate,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
and i.policyid = p.policyid
and p.activestatus=1
group by i.policyid||': '||p.name, p.activestatus))
select decode(samcount,'sample too small','--','Count') as Stat, samcount as Value
from actual_count
union
select 'Mean' as Stat, to_char(avg(cnt) over (),'FM999999.9999999') as Value
from incident_count
union
select 'Median' as Stat, to_char(median(cnt) over ()) as Value
from incident_count
/
--**-- JTF_055
PROMPT
PROMPT <p>   Active Policies with incident counts and z-scores (last 90 days)
--**--
with
incident_count as
(select i.policyid||': '||p.name as policyid,
       count(*)  as cnt
  from &table_owner..incident i,
       &table_owner..policy p
where i.detectiondate between TO_TIMESTAMP(to_char(sysdate-90,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
                           and to_timestamp(to_char(sysdate,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
   and i.policyid = p.policyid
   and p.activestatus=1
group by i.policyid||': '||p.name, p.activestatus
),
incident_avg as
(
    select policyid, cnt,
           avg(cnt) over () as inc_avg,
           stddev(cnt) over () as inc_std
    from incident_count
)
Select policyid, cnt as count,
       (case when (cnt-inc_avg)/inc_std >=1.0 then '<em1>'||round((cnt-inc_avg)/inc_std,4)||'</em1>'
             when (cnt-inc_avg)/inc_std <=-1.0 then '<em2>'||round((cnt-inc_avg)/inc_std,4)||'</em2>'
            else to_char(round((cnt-inc_avg)/inc_std,4))
        end) z_score
from incident_avg
order by 2 desc
/
--**-- JTF_??
--select i.policyid||': '|| p.name policy, 
--       count(*) as "Incident count"
--  from &table_owner..incident i,
--       &table_owner..policy p
-- where i.detectiondate between TO_TIMESTAMP(to_char(sysdate-90,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS') 
--                           and to_timestamp(to_char(sysdate,'DD-MON-YYYY HH24:MI:SS'),'DD-MON-YYYY HH24:MI:SS')
--   and i.policyid = p.policyid
--group by i.policyid||': '|| p.name
--order by 2 desc;
--**-- JTF_056
PROMPT <P><B>Policy Changes (last 20)</b>
--**--
column editdate noprint
--**--
Select policy, status, created, edited, editdate, last_modifier
  from (select p.policyid||':'||p.name policy,
               decode(p.activestatus,1,'Enabled','Disabled') status,
               to_char(p.createdate, 'DD-MON-YYYY HH24:MI:SS') created,
               to_char(p.editdate, 'DD-MON-YYYY HH24:MI:SS') edited,
               p.editdate editdate,
               p.edituserid||':'||pu.name last_modifier
          from &table_owner..policy p,
               &table_owner..protectuser pu
         where p.edituserid = pu.userid
        order by editdate desc,
                 p.activestatus)
 where rownum<=20
/
/*
--**-- JTF_057
PROMPT <P><B>Archived Policies (last 20)</B>
--**--
select pa.policyarchiveid, 
       pa.policyid||': '||p.name as "Policy", 
       pa.archiveddate, 
       pa.policyversion 
  from &table_owner..policyarchive pa, 
       &table_owner..policy p
 where p.policyid = pa.policyid 
   and rownum<=20
order by 3 Desc
/
*/
/*
--**-- JTF_060
PROMPT <P><b>Response Rules </b>

select responseruleid||':'||name, 
       ismanual, 
       isvisible, 
       responseruleorder 
  from &table_owner..responserule
 order by responseruleorder;
*/
--**--
--**---- -----------------------------------------------------------------------------------
--**---- Scheduled Scans
--**---- -----------------------------------------------------------------------------------
--**-- JTF_061
PROMPT <P><B>Scheduled Scans (last 365 days)</b>
--prompt (not available at this time due to schema change)

--Set HEADING OFF
--select '<i>(not available at this time due to schema change)</i>' from dual;
--Set HEADING on

select * from 
(select tr.sched_name sched_name,
       tr.job_name job_name,
       to_char(to_date('1970-01-01','YYYY-MM-DD') + numtodsinterval(round(tr.start_time/1000),'SECOND'),'DD-MON-YYYY HH24:MI:SS') start_time
  from &table_owner..ip_qrtz_triggers tr
union
select qt.sched_name sched_name,
       qt.job_name job_name,
       to_char(to_date('1970-01-01','YYYY-MM-DD') + numtodsinterval(round(qt.start_time/1000),'SECOND'),'DD-MON-YYYY HH24:MI:SS') start_time
  from &table_owner..mgr_qrtz_triggers qt)
where to_date(start_time, 'DD-MON-YYYY HH24:MI:SS') >= sysdate-365
/
-- note: the start time is in unix EPOCH time, hence the conversion
--**-- 
--**-- JTF_1118
--**--
PROMPT Directory Groups
--**-- 
--**-- per Jim Martin
--**--
column Object_Location format a45 wrap
column DC_BaseDN format a45 wrap
select dg.name as UserGroup,
    dge.distinguishedname as Object_Location,
    dc.name as DC_Name,
    dc.host as DC_Host,
    dc.basedn as "DC_BaseDN",
    dc.version,
    dg.directorygroupid,
    dc.username as "DC_UserName"
  from &table_owner..directorygroup dg,
       &table_owner..directorygroupentry dge,
       &table_owner..directoryconnection dc
where dg.directorygroupid = dge.directorygroupid
   and dge.directoryconnectionid = dc.directoryconnectionid
order by 1,2,3,4   
/
--**--
--**---- -----------------------------------------------------------------------------------
--**---- MessageOriginator (MessageSender)
--**---- -----------------------------------------------------------------------------------
--**-- JTF_062

PROMPT <P><P><B>MessageOriginator (MessageSender) </b>

SELECT 'MessageOriginator', COUNT(*)  
  FROM &table_owner..MessageOriginator
union
SELECT 'MessageOrig_ip_is_null', COUNT(*)
  FROM &table_owner..MessageOriginator 
 WHERE IPAddress IS NULL
union
SELECT 'MessOrig_netsendid_is_null', COUNT(*) 
  FROM &table_owner..MessageOriginator 
 WHERE NetworkSenderIdentifier IS NULL;

--PROMPT <A href="#TopOfPage">Back to the Top of Report</A>
--**--*/
--**---- ------------------------------------------------------
--**---- Non SMTP Incidents
--**---- ------------------------------------------------------
--**-- JTF_063
--**--PROMPT <P><P><b>SMTP v. Non-SMTP Incident Counts </b>
--**--
--**--SELECT 'Non-SMTP Incidents', COUNT(DISTINCT IPAddress)
--**--  FROM &table_owner..Message m, 
--**--       &table_owner..MessageOriginator mo, 
--**--       &table_owner..Incident i
--**-- WHERE m.MessageOriginatorID = mo.MessageOriginatorID 
--**--   AND m.MessageID = i.MessageID 
--**--   AND i.MessageType <> 2
--**--union
--**--SELECT 'SMTP Incidents', COUNT(DISTINCT IPAddress) 
--**--  FROM &table_owner..Message m, 
--**--       &table_owner..MessageOriginator mo, 
--**--       &table_owner..Incident i
--**-- WHERE m.MessageOriginatorID = mo.MessageOriginatorID 
--**--   AND m.MessageID = i.MessageID 
--**--   AND i.MessageType = 2;
--**--
--**--*/
--**--/*  JTF_1120
--**--PROMPT <P><P><H4>MessageOriginator Counts </H4>
--**--
--**--SELECT 'Distinct IP addresses', COUNT(DISTINCT IPAddress) 
--**--  FROM &table_owner..MessageOriginator
--**--union
--**--SELECT 'Distinct NetworkSenderIdentifiers', COUNT(DISTINCT NetworkSenderIdentifier) 
--**--  FROM &table_owner..MessageOriginator
--**--union
--**--SELECT 'Distinct IP address, NetworkSender Identifier combinations', COUNT(DISTINCT IPAddress || '|' || NetworkSenderIdentifier)
--**--  FROM &table_owner..MessageOriginator;
--**--
--**--PROMPT <A href="#TopOfPage">Back to the Top of Report</A>
--**--*/
--**--
--**---- -----------------------------------------------------------------------------------
--**---- Monitor
--**---- -----------------------------------------------------------------------------------
--**-- JTF_064
PROMPT <B>Monitor count by status</b>
select decode(isdeleted,1,'Deleted','Active') state,
          count(*) monitorcount
from &table_owner..informationmonitor
group by decode(isdeleted,1,'Deleted','Active') 
order by 1 asc;
--**-- JTF_065
--PROMPT <P><b>Monitor </b>

--column hide noprint

--SELECT informationmonitorid hide,
--       informationmonitorid||':'||monitorname as ID_Monitorname, 
--       uniquename 
--  FROM &table_owner..InformationMonitor 
-- WHERE IsDeleted = 0
-- order by 1;

--**-- JTF-1083
PROMPT <b>Monitors Active with Agent Counts</b>
 select informationmonitorid hide,
       informationmonitorid||':'||monitorname as id_monitorname,
       uniquename,
       decode((select count(*) agent_count
          from &table_owner..agent a
         where a.isdeleted=0
           and a.aggregatorid = im.informationmonitorid),0,'--',(select count(*) agent_count
               from &table_owner..agent a
              where a.isdeleted=0
                and a.aggregatorid = im.informationmonitorid)) agent_count
  from &table_owner..informationmonitor im
where isdeleted = 0;
/* 
--**-- JTF_??
PROMPT <P><P><B>Duplicate Monitors </b>

SELECT COUNT(*)
       informationmonitorid
  FROM &table_owner..packetcapturechannel 
HAVING COUNT(*) > 1 
GROUP BY informationmonitorid;
*/
--**--
--**---- ***********************************************************************************
--**---- ***********************************************************************************
--**---- Agents
--**---- ***********************************************************************************
--**---- ***********************************************************************************

--**-- JTF-1088
PROMPT <b>Agent counts by Agentgroups</b>
column hide noprint
select 1 hide, ag.name GroupName, count(*)
from &table_owner..agentgroup ag,
     &table_owner..agent a
where ag.id = a.lastagentgroupid
group by name
union
select 2 hide,'=>unused agentgroups=>', count(*)
from &table_owner..agentgroup ag
where ag.id not in (select a.lastagentgroupid from &table_owner..agent a where a.lastagentgroupid is not null)
and ag.isdeleted<>0
and ag.isenabled<>0
order by 1, 2, 3
/
--**-- JTF-1113
Prompt <P><B>Agentgroups and Agentconfigurationgroups</b>
column order_column noprint
select ac.name config_name,
       ag.id   agentgroup_id, 
       ag.name agentgroup_name,
       '1' order_column 
  from &table_owner..agentgroup ag,
       &table_owner..agentconfigurationversion acv,
       &table_owner..agentconfiguration ac
 where ag.agentconfigurationversionid is not null
   and ag.agentconfigurationversionid = acv.agentconfigurationversionid
   and ac.agentconfigurationid = acv.agentconfigurationid
union
select 'No Config',
       ag.id   agentgroup_id, 
       ag.name agentgroup_name,
       '2' order_column
  from &table_owner..agentgroup ag
 where ag.agentconfigurationversionid is null
order by 4,1
/
--**-- JTF_1167
PROMPT <P><B>Agent Count by Deletion Status</b>
PROMPT <P><B>(Active/Orphaned agents are agents associated with a deleted monitor)</b>
--**--
Select 'Active' as status, count(*) NUM_AGENTS
  from &table_owner..agent a,
       &table_owner..informationmonitor im
 where a.aggregatorid = im.informationmonitorid
   and a.isdeleted=0
   and im.isdeleted=0
union
Select 'Active/Orphaned' as status, count(*) NUM_AGENTS
  from &table_owner..agent a,
       &table_owner..informationmonitor im
 where a.aggregatorid = im.informationmonitorid
   and a.isdeleted=0
   and im.isdeleted=1
union
Select 'Deleted' as status, count(*) NUM_AGENTS
  from &table_owner..agent a,
       &table_owner..informationmonitor im
 where a.aggregatorid = im.informationmonitorid
   and a.isdeleted=1
group by a.isdeleted
/
--**--
--**-- JTF_067
PROMPT <P><B>Agent Count by Version and OS</b>
select nvl(version,'version not available...') version, 
       osname,
       count(*) agent_count
from &table_owner..agent
where isdeleted = 0
group by version, osname
order by 2,1 ASC
/
--**-- JTF=1172
--**--
PROMPT <P><B>Agent Count by InformationMonitor (Concise) </b>
select decode(im.isdeleted, 1, im.monitorname||' <=DELETED monitor', im.monitorname) MonitorName,
       count(*) agent_count
  from &table_owner..agent a,
       &table_owner..informationmonitor im
 where a.isdeleted = 0
   and a.aggregatorid = im.informationmonitorid
group by decode(im.isdeleted, 1, im.monitorname||' <=DELETED monitor', im.monitorname)
order by 1 ASC
/
--**-- JTF-1081
--**--
COLUMN default format a8
PROMPT <B>Agent Count by Configuration Version</B>
select ac.agentconfigurationid||':'||acv.version as "ConfigID:version", 
       ac.description as description,
       decode(ac.isdefault, 1, 'Y', 'N') as "default",
       count(*) as "Count"
  from &table_owner..agent a, 
       &table_owner..agentconfigurationversion acv, 
       &table_owner..agentconfiguration ac
 where a.agentconfigurationversionid = acv.agentconfigurationversionid
   and ac.agentconfigurationid = acv.agentconfigurationid
   and a.isdeleted=0
   and ac.isdeleted=0
   and acv.islatest=1
group by ac.agentconfigurationid, ac.isdefault, acv.version, ac.description
order by 4 desc
/
--**-- JTF_??
--PROMPT <P><P><H4>Agent Configuration Settings</H4>
--**-- 
--**----SELECT ac.agentconfigurationid AS CFGID, 
--**----       ac.name AS CFGNAME, 
--**------       ac.description AS CFGDESC, 
--**----       ac.isdefault, 
--**----       ac.isdeleted,
--**------       acv.agentconfigurationversionid AS VERID, 
--**----       acv.version, 
--**------       acv.protocolfilterid, 
--**----       acv.islatest,
--**----       acs.agentconfigurationsettingid AS SETTINGID, 
--**----       acs.name||':'||acs.setting AS SETTINGNAME, 
--**------       acs.type, 
--**----       acs.value 
--**------       acs.advanced
--**----  FROM &table_owner..agentconfiguration ac
--**----  INNER JOIN &table_owner..agentconfigurationversion acv ON ac.agentconfigurationid = acv.agentconfigurationid
--**----  INNER JOIN &table_owner..agentconfigurationsetting acs ON acv.agentconfigurationversionid = acs.agentconfigurationversionid
--**----WHERE ac.isdeleted = 0
--**----ORDER BY ac.name, acv.version, 8;
--**-- JTF_068
PROMPT <P><B>Active Agent Counts by LastConnection </b>
--**--
SELECT Last_connection, Agent_count
FROM (
SELECT last_connection, idx, COUNT(*) Agent_count
FROM  (
   SELECT CASE WHEN last_conn IS NULL THEN 'NULL'
               WHEN last_conn > sysdate THEN 'current'
               WHEN last_conn between sysdate-1 AND sysdate THEN 'Within the last day'
               WHEN last_conn BETWEEN sysdate-2 AND sysdate-1 THEN 'Between 1 and 2 days ago'
               WHEN last_conn BETWEEN sysdate-3 AND sysdate-2 THEN 'Between 2 and 3 days ago'
               WHEN last_conn BETWEEN sysdate-4 AND sysdate-3 THEN 'Between 3 and 4 days ago'
               WHEN last_conn BETWEEN sysdate-5 AND sysdate-4 THEN 'Between 4 and 5 days ago'
               WHEN last_conn BETWEEN sysdate-6 AND sysdate-5 THEN 'Between 5 and 6 days ago'
               WHEN last_conn BETWEEN sysdate-7 AND sysdate-6 THEN 'Between 6 and 7 days ago'
               WHEN last_conn BETWEEN sysdate-14 AND sysdate-7 THEN 'Between 7 and 14 days ago'
               WHEN last_conn BETWEEN sysdate-21 AND sysdate-14 THEN 'Between 14 and 21 days ago'
               WHEN last_conn BETWEEN sysdate-28 AND sysdate-21 THEN 'Between 21 and 28 days ago'
               WHEN last_conn BETWEEN sysdate-56 AND sysdate-28 THEN 'Between 28 and 56 days ago'
               WHEN last_conn BETWEEN sysdate-84 AND sysdate-56 THEN 'Between 56 and 84 days ago'
               WHEN last_conn BETWEEN sysdate-365 AND sysdate-84 THEN 'Between 84 and 365 days ago'
               ELSE 'more than 365 days ago'
          END  last_connection,
          CASE WHEN last_conn IS NULL THEN -1
               WHEN last_conn > sysdate THEN 0
               WHEN last_conn between sysdate-1 AND sysdate THEN 1
               WHEN last_conn BETWEEN sysdate-2 AND sysdate-1 THEN 2
               WHEN last_conn BETWEEN sysdate-3 AND sysdate-2 THEN 3
               WHEN last_conn BETWEEN sysdate-4 AND sysdate-3 THEN 4
               WHEN last_conn BETWEEN sysdate-5 AND sysdate-4 THEN 5
               WHEN last_conn BETWEEN sysdate-6 AND sysdate-5 THEN 6
               WHEN last_conn BETWEEN sysdate-7 AND sysdate-6 THEN 7
               WHEN last_conn BETWEEN sysdate-14 AND sysdate-7 THEN 8
               WHEN last_conn BETWEEN sysdate-21 AND sysdate-14 THEN 9
               WHEN last_conn BETWEEN sysdate-28 AND sysdate-21 THEN 10
               WHEN last_conn BETWEEN sysdate-56 AND sysdate-28 THEN 11
               WHEN last_conn BETWEEN sysdate-84 AND sysdate-56 THEN 12
               WHEN last_conn BETWEEN sysdate-365 AND sysdate-84 THEN 13
               ELSE 14
          END  idx
   FROM  (
      SELECT lastconnectiontime last_conn
      FROM   &table_owner..agent
      WHERE  isdeleted <>'1'
   )  )
GROUP  BY last_connection, idx
ORDER  BY idx
);
--**--
--**---- ***********************************************************************************
--**---- ***********************************************************************************
--**---- Data in Motion - Prevent Statistics
--**---- ***********************************************************************************
--**---- ***********************************************************************************
--**-- JTF_069
PROMPT <P><P><B>DIM - Top 10 URLs and Count of offending HTTP messages</b>
PROMPT <P><i># of offending HTTP messages for each of the Top 10 URLs (all incidents/detection servers), </i>
PROMPT <P>e.g. messages.yahoo.com 2500, webmail.aol.com 5000, etc.<P>
--**--
SELECT * 
  FROM (SELECT * 
  FROM (
        SELECT RecipientIdentifier, 
               count(distinct m.messageid) Num_Messages
          FROM &table_owner..MessageRecipient mr, 
               &table_owner..Message m, 
               &table_owner..Incident i
         WHERE mr.messageid = m.messageid
           AND i.messageid = m.messageid
           AND i.messageType = 3
         GROUP BY RecipientIdentifier
         ORDER BY Num_Messages DESC
        ))
 WHERE ROWNUM <=10;

PROMPT </BODY>
PROMPT </HTML>

PROMPT End of report ... for <i>now</i> <P>
--**--
SET MARKUP HTML OFF ;
SPOOL OFF
SET HEADING  ON
SET FEEDBACK ON
SET VERIFY   ON