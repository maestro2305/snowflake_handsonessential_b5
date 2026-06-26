create or replace task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED
	warehouse=COMPUTE_WH
	schedule='5 minute'
	as
    INSERT INTO AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED 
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
      ON HOUR(GAME_EVENT_LTZ) = tod.hour;