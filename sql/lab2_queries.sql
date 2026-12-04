USE weather_db;

SELECT
    hourly_id,
    city_id,
    recorded_at,
    temperature,
    humidity,
    wind_speed
FROM hourly_weather
WHERE city_id = 5
  AND DATE(recorded_at) = CURRENT_DATE
  AND temperature > 30.0;

SELECT
    AVG(wt.water_temperature) AS avg_water_temp_last_week,
    COUNT(DISTINCT CASE WHEN wt.water_temperature > 25.0
                        THEN DATE(wt.recorded_at) END) AS days_with_water_above_25c
FROM water_temperatures wt
JOIN cities c ON wt.city_id = c.city_id
WHERE c.has_water_body = TRUE
  AND wt.recorded_at >= CURRENT_TIMESTAMP - INTERVAL 7 DAY;

SELECT
    co.name AS country_name,
    AVG(hw.temperature) AS avg_monthly_temperature
FROM countries co
JOIN cities c ON co.country_id = c.country_id
JOIN hourly_weather hw ON c.city_id = hw.city_id
WHERE hw.recorded_at >= CURRENT_TIMESTAMP - INTERVAL 30 DAY
GROUP BY co.country_id, co.name
HAVING AVG(hw.temperature) > 20.0;

SELECT
    c.name AS city_name,
    df.forecast_date,
    df.temp_min,
    df.temp_max,
    wt.name AS weather_condition,
    wa.title AS alert_title,
    wa.description AS alert_description
FROM daily_forecasts df
JOIN cities c ON df.city_id = c.city_id
JOIN weather_tags wt ON df.main_tag_id = wt.tag_id
LEFT JOIN weather_alerts wa ON c.city_id = wa.city_id
     AND wa.is_active = TRUE
     AND df.forecast_date BETWEEN DATE(wa.start_time) AND DATE(wa.end_time)
WHERE df.forecast_date BETWEEN CURRENT_DATE AND CURRENT_DATE + INTERVAL 6 DAY
ORDER BY c.name, df.forecast_date;

SELECT
    c.name AS city_name,
    co.name AS country_name,
    df.forecast_date,
    df.temp_max AS highest_temp_today
FROM daily_forecasts df
JOIN cities c ON df.city_id = c.city_id
JOIN countries co ON c.country_id = co.country_id
WHERE df.forecast_date = CURRENT_DATE
  AND df.temp_max = (
      SELECT MAX(temp_max)
      FROM daily_forecasts
      WHERE forecast_date = CURRENT_DATE
  );
