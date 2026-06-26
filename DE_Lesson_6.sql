COPY INTO PL_GAME_LOGS
FROM @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE
FILE_FORMAT = (FORMAT_NAME = FF_JSON_LOGS);

select * from  AGS_GAME_AUDIENCE.RAW.pl_game_logs;
truncate  table pl_game_logs;
copy into ags_game_audience.raw.game_logs
from @uni_kishore/updated_feed
file_format = (format_name=FF_JSON_LOGS);

execute task AGS_GAME_AUDIENCE.RAW.GET_NEW_FILES ;

create or replace task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED
	warehouse=COMPUTE_WH
	schedule='5 minute'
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

    truncate table ENHANCED.LOGS_ENHANCED ;

    --Turning on a task is done with a RESUME command
alter task AGS_GAME_AUDIENCE.RAW.GET_NEW_FILES resume;
alter task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED resume;

--Turning OFF a task is done with a SUSPEND command
alter task AGS_GAME_AUDIENCE.RAW.GET_NEW_FILES suspend;
alter task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED suspend;

--Step 1 - how many files in the bucket?
list @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE;

--Step 2 - number of rows in raw table (should be file count x 10)
select count(*) from AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS;

--Step 3 - number of rows in raw view (should be file count x 10)
select count(*) from AGS_GAME_AUDIENCE.RAW.PL_LOGS;

--Step 4 - number of rows in enhanced table (should be file count x 10 but fewer rows is okay because not all IP addresses are available from the IPInfo share)
select count(*) from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;

