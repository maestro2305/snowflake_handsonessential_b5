create or replace task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED
	SCHEDULE = '5 Minutes' 
    USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE='XSMALL'
	-- after AGS_GAME_AUDIENCE.RAW.GET_NEW_FILES
	as MERGE INTO ags_game_audience.ENHANCED.LOGS_ENHANCED e
USING (
    SELECT
        logs.ip_address,
        logs.user_login AS GAMER_NAME,
        logs.user_event AS GAME_EVENT_NAME,
        logs.datetime_iso8601 AS GAME_EVENT_UTC,
        city,
        region,
        country,
        timezone AS GAMER_LTZ_NAME,
        CONVERT_TIMEZONE('UTC', timezone, logs.datetime_iso8601) AS GAME_EVENT_LTZ,
        DAYNAME(GAME_EVENT_LTZ) AS DOW_NAME,
        TOD_NAME
    FROM ags_game_audience.raw.PL_LOGS logs
    JOIN ipinfo_geoloc.demo.location loc
      ON ipinfo_geoloc.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
     AND ipinfo_geoloc.public.TO_INT(logs.ip_address)
         BETWEEN start_ip_int AND end_ip_int
    JOIN ags_game_audience.raw.TIME_OF_DAY_LU tod
      ON HOUR(GAME_EVENT_LTZ) = tod.hour
) r
ON r.GAMER_NAME = e.GAMER_NAME
   AND r.GAME_EVENT_UTC = e.GAME_EVENT_UTC
   AND r.GAME_EVENT_NAME = e.GAME_EVENT_NAME
WHEN NOT MATCHED THEN
    INSERT (
        ip_address,
        GAMER_NAME,
        GAME_EVENT_NAME,
        GAME_EVENT_UTC,
        city,
        region,
        country,
        GAMER_LTZ_NAME,
        GAME_EVENT_LTZ,
        DOW_NAME,
        TOD_NAME
    )
    VALUES (
        r.ip_address,
        r.GAMER_NAME,
        r.GAME_EVENT_NAME,
        r.GAME_EVENT_UTC,
        r.city,
        r.region,
        r.country,
        r.GAMER_LTZ_NAME,
        r.GAME_EVENT_LTZ,
        r.DOW_NAME,
        r.TOD_NAME
    );