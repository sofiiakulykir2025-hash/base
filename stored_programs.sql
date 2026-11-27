USE weather_db;

DROP TRIGGER IF EXISTS trg_ws_before_insert_fk;
DROP TRIGGER IF EXISTS trg_ws_before_update_fk;
DROP TRIGGER IF EXISTS trg_cities_before_delete_fk;
DROP TRIGGER IF EXISTS trg_cities_before_update_fk;
DROP TRIGGER IF EXISTS trg_daily_weather_no_double_zero;
DROP TRIGGER IF EXISTS trg_alerts_after_delete_log;
DROP TRIGGER IF EXISTS trg_ws_validate_code_format;

DROP PROCEDURE IF EXISTS sp_insert_city;
DROP PROCEDURE IF EXISTS sp_link_city_disaster_alert;
DROP PROCEDURE IF EXISTS sp_insert_noname_icons;
DROP FUNCTION IF EXISTS fn_calc_hourly_temp_stat;
DROP PROCEDURE IF EXISTS sp_get_hourly_temp_stat;
DROP PROCEDURE IF EXISTS sp_split_cities_randomly_cursor;

DELIMITER //

CREATE TRIGGER trg_ws_before_insert_fk
BEFORE INSERT ON weather_stations
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM cities WHERE id = NEW.city_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Помилка цілісності: вказане місто (city_id) не існує в таблиці cities';
    END IF;
END//

CREATE TRIGGER trg_ws_before_update_fk
BEFORE UPDATE ON weather_stations
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM cities WHERE id = NEW.city_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Помилка цілісності: нове city_id не існує в таблиці cities';
    END IF;
    IF NEW.station_code NOT REGEXP '^[A-LN-QS-Za-ln-qs-z]{2}-[0-9]{3}-[0-9]{2}$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Невірний формат station_code при оновленні!';
    END IF;
END//

CREATE TRIGGER trg_cities_before_delete_fk
BEFORE DELETE ON cities
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM weather_stations WHERE city_id = OLD.id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Помилка цілісності: неможливо видалити місто, оскільки існують прив''язані метеостанції';
    END IF;
END//

CREATE TRIGGER trg_cities_before_update_fk
BEFORE UPDATE ON cities
FOR EACH ROW
BEGIN
    IF OLD.id <> NEW.id AND EXISTS (SELECT 1 FROM weather_stations WHERE city_id = OLD.id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Помилка цілісності: неможливо змінити id міста, яке має метеостанції';
    END IF;
END//

CREATE TRIGGER trg_daily_weather_no_double_zero
BEFORE INSERT ON daily_weather
FOR EACH ROW
BEGIN
    IF NEW.temp_max MOD 100 = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Значення temp_max не може закінчуватися двома нулями!';
    END IF;
END//

CREATE TRIGGER trg_alerts_after_delete_log
AFTER DELETE ON alerts
FOR EACH ROW
BEGIN
    INSERT INTO alerts_delete_log (deleted_alert_id, city_id, title)
    VALUES (OLD.id, OLD.city_id, OLD.title);
END//

CREATE TRIGGER trg_ws_validate_code_format
BEFORE INSERT ON weather_stations
FOR EACH ROW
BEGIN
    IF NEW.station_code NOT REGEXP '^[A-LN-QS-Za-ln-qs-z]{2}-[0-9]{3}-[0-9]{2}$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Невірний формат station_code! Очікується: 2 літери (крім M, R) + "-" + 3 цифри + "-" + 2 цифри';
    END IF;
END//

CREATE PROCEDURE sp_insert_city(IN p_country_id BIGINT, IN p_city_name VARCHAR(100))
BEGIN
    INSERT INTO cities (country_id, name) VALUES (p_country_id, p_city_name);
    SELECT LAST_INSERT_ID() AS inserted_city_id;
END//

CREATE PROCEDURE sp_link_city_disaster_alert(
    IN p_city_name VARCHAR(100),
    IN p_disaster_name VARCHAR(100),
    IN p_alert_title VARCHAR(150),
    IN p_start_time DATETIME
)
BEGIN
    DECLARE v_city_id BIGINT DEFAULT NULL;
    DECLARE v_disaster_id BIGINT DEFAULT NULL;

    SELECT id INTO v_city_id FROM cities WHERE name = p_city_name LIMIT 1;
    SELECT id INTO v_disaster_id FROM disaster_types WHERE name = p_disaster_name LIMIT 1;

    IF v_city_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Місто з такою назвою не знайдено';
    END IF;
    IF v_disaster_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Тип стихійного лиха не знайдено';
    END IF;

    INSERT INTO alerts (city_id, disaster_type_id, title, start_time)
    VALUES (v_city_id, v_disaster_id, p_alert_title, p_start_time);

    SELECT LAST_INSERT_ID() AS created_alert_id;
END//

CREATE PROCEDURE sp_insert_noname_icons()
BEGIN
    DECLARE v_counter INT DEFAULT 1;
    DECLARE v_start_num INT DEFAULT 1;

    SELECT COALESCE(MAX(id), 0) + 1 INTO v_start_num FROM icons;

    WHILE v_counter <= 10 DO
        INSERT INTO icons (file_name) VALUES (CONCAT('Noname', v_start_num));
        SET v_counter = v_counter + 1;
        SET v_start_num = v_start_num + 1;
    END WHILE;

    SELECT 'Успішно додано 10 записів Noname' AS status;
END//

CREATE FUNCTION fn_calc_hourly_temp_stat(p_agg_type VARCHAR(10))
RETURNS DECIMAL(10, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_result DECIMAL(10, 2);
    CASE UPPER(TRIM(p_agg_type))
        WHEN 'MAX' THEN SELECT MAX(temperature) INTO v_result FROM hourly_weather;
        WHEN 'MIN' THEN SELECT MIN(temperature) INTO v_result FROM hourly_weather;
        WHEN 'SUM' THEN SELECT SUM(temperature) INTO v_result FROM hourly_weather;
        WHEN 'AVG' THEN SELECT AVG(temperature) INTO v_result FROM hourly_weather;
        ELSE SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Використовуйте MAX, MIN, SUM або AVG';
    END CASE;
    RETURN v_result;
END//

CREATE PROCEDURE sp_get_hourly_temp_stat(IN p_agg_type VARCHAR(10))
BEGIN
    SELECT UPPER(p_agg_type) AS operation, fn_calc_hourly_temp_stat(p_agg_type) AS result_value;
END//

CREATE PROCEDURE sp_split_cities_randomly_cursor()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_id BIGINT;
    DECLARE v_country_id BIGINT;
    DECLARE v_name VARCHAR(100);
    DECLARE v_timestamp VARCHAR(20);
    DECLARE v_tbl1 VARCHAR(64);
    DECLARE v_tbl2 VARCHAR(64);

    DECLARE cur_cities CURSOR FOR SELECT id, country_id, name FROM cities;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    SET v_timestamp = DATE_FORMAT(NOW(), '%Y%m%d_%H%i%s');
    SET v_tbl1 = CONCAT('cities_part1_', v_timestamp);
    SET v_tbl2 = CONCAT('cities_part2_', v_timestamp);

    SET @sql_create1 = CONCAT('CREATE TABLE `', v_tbl1, '` LIKE cities');
    PREPARE stmt1 FROM @sql_create1;
    EXECUTE stmt1;
    DEALLOCATE PREPARE stmt1;

    SET @sql_create2 = CONCAT('CREATE TABLE `', v_tbl2, '` LIKE cities');
    PREPARE stmt2 FROM @sql_create2;
    EXECUTE stmt2;
    DEALLOCATE PREPARE stmt2;

    OPEN cur_cities;
    read_loop: LOOP
        FETCH cur_cities INTO v_id, v_country_id, v_name;
        IF done THEN LEAVE read_loop; END IF;

        SET @p_id = v_id;
        SET @p_cid = v_country_id;
        SET @p_name = v_name;

        IF RAND() < 0.5 THEN
            SET @sql_ins = CONCAT('INSERT INTO `', v_tbl1, '` (id, country_id, name) VALUES (?, ?, ?)');
        ELSE
            SET @sql_ins = CONCAT('INSERT INTO `', v_tbl2, '` (id, country_id, name) VALUES (?, ?, ?)');
        END IF;

        PREPARE stmt_ins FROM @sql_ins;
        EXECUTE stmt_ins USING @p_id, @p_cid, @p_name;
        DEALLOCATE PREPARE stmt_ins;
    END LOOP;
    CLOSE cur_cities;

    SELECT v_tbl1 AS created_table_1, v_tbl2 AS created_table_2;
END//

DELIMITER ;