create or replace view AGS_GAME_AUDIENCE.RAW.LOGS(
	RAW_LOG,
	IP_ADDRESS,
	USER_EVENT,
	DATETIME_ISO8601,
	USER_LOGIN
) as
SELECT 
    raw_log,
    raw_log:ip_address::text AS ip_address,
    raw_log:user_event::text AS user_event,
    raw_log:datetime_iso8601::timestamp_ntz as datetime_iso8601,
    raw_log:user_login::text AS user_login
FROM game_logs
WHERE raw_log:ip_address IS NOT NULL;


create or replace view AGS_GAME_AUDIENCE.RAW.PL_LOGS(
	RAW_LOG,
	IP_ADDRESS,
	USER_EVENT,
	DATETIME_ISO8601,
	USER_LOGIN
) as
SELECT 
    raw_log,
    raw_log:ip_address::text AS ip_address,
    raw_log:user_event::text AS user_event,
    raw_log:datetime_iso8601::timestamp_ntz as datetime_iso8601,
    raw_log:user_login::text AS user_login
FROM PL_GAME_LOGS 
WHERE raw_log:ip_address IS NOT NULL;