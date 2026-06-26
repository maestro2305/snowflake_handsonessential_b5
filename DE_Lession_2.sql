select $1
from @uni_kishore/kickoff
(file_format => FF_JSON_LOGS);

list @uni_kishore/kickoff;

create or replace file format FF_JSON_LOGS
type = 'JSON' 
compression = 'AUTO' 
enable_octal = TRUE
allow_duplicate = TRUE 
strip_outer_array = TRUE
strip_null_values = TRUE 
ignore_utf8_errors = TRUE;

copy into ags_game_audience.raw.game_logs
from @uni_kishore/kickoff
file_format = (format_name=FF_JSON_LOGS);


create or replace view LOGS  as 
SELECT 
    $1:agent::string            AS agent,
    $1:datetime_iso8601::timestamp_ntz AS datetime_iso8601,
    $1:user_event::string       AS user_event,
    $1:user_login::string       AS user_login
FROM @uni_kishore/kickoff
(FILE_FORMAT => FF_JSON_LOGS);

select * from logs;


create or replace view LOGS  as 
select raw_log, raw_log:agent::text as agent, raw_log:ip_address::text as ip_address,  raw_log:datetime_iso8601::timestamp_ntz as datetime_iso8601,
raw_log:user_event::text as user_event, raw_log:user_login::text as user_login
from game_logs;

{
  "agent": "Mozilla/5.0 (Windows NT 5.1) AppleWebKit/535.1 (KHTML, like Gecko) Chrome/14.0.810.0 Safari/535.1",
  "datetime_iso8601": "2022-10-10T10:43:42Z",
  "user_event": "login",
  "user_login": "smulderrig1"
}

list @UNI_KISHORE/updated_feed;

list @uni_kishore/updated_feed;

copy into ags_game_audience.raw.game_logs
from @uni_kishore/updated_feed
file_format = (format_name=FF_JSON_LOGS);

select * from logs where agent is null;

--looking for empty AGENT column
select * 
from ags_game_audience.raw.LOGS
where agent is null;

--looking for non-empty IP_ADDRESS column
select 
RAW_LOG:ip_address::text as IP_ADDRESS
,*
from ags_game_audience.raw.LOGS
where RAW_LOG:ip_address::text is not null;

create or replace view LOGS  as 
select raw_log,
raw_log:agent::text as agent,
raw_log:ip_address::text as ip_address,
raw_log:user_event::text as user_event, raw_log:user_login::text as user_login
from game_logs;

CREATE OR REPLACE VIEW LOGS AS
SELECT 
    raw_log,
    raw_log:ip_address::text AS ip_address,
    raw_log:user_event::text AS user_event,
    raw_log:datetime_iso8601::timestamp_ntz as datetime_iso8601,
    raw_log:user_login::text AS user_login
FROM game_logs
WHERE raw_log:agent IS NULL;

select * from logs where  user_login like '%prajina%';

select parse_ip('100.41.16.160','inet');