DROP DATABASE IF EXISTS weather_db;
CREATE DATABASE IF NOT EXISTS weather_db CHARACTER SET utf8mb4;
USE weather_db;


SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS alerts;
DROP TABLE IF EXISTS disaster_types;
DROP TABLE IF EXISTS forecasts;
DROP TABLE IF EXISTS water_temperatures;
DROP TABLE IF EXISTS hourly_weather;
DROP TABLE IF EXISTS daily_weather;
DROP TABLE IF EXISTS conditions;
DROP TABLE IF EXISTS icons;
DROP TABLE IF EXISTS cities;
DROP TABLE IF EXISTS countries;
SET FOREIGN_KEY_CHECKS = 1;


CREATE TABLE countries (
    id   BIGINT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(2)   NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL
) ENGINE = INNODB;


CREATE TABLE cities (
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    country_id BIGINT       NOT NULL,
    name       VARCHAR(100) NOT NULL
) ENGINE = INNODB;


CREATE TABLE icons (
    id        BIGINT AUTO_INCREMENT PRIMARY KEY,
    file_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = INNODB;


CREATE TABLE conditions (
    id      BIGINT AUTO_INCREMENT PRIMARY KEY,
    icon_id BIGINT       NOT NULL,
    name    VARCHAR(100) NOT NULL
) ENGINE = INNODB;


CREATE TABLE daily_weather (
    id           BIGINT AUTO_INCREMENT PRIMARY KEY,
    city_id      BIGINT NOT NULL,
    condition_id BIGINT NOT NULL,
    day          DATE   NOT NULL,
    temp_min     INT    NOT NULL,
    temp_max     INT    NOT NULL
) ENGINE = INNODB;


CREATE TABLE hourly_weather (
    id           BIGINT AUTO_INCREMENT PRIMARY KEY,
    city_id      BIGINT   NOT NULL,
    condition_id BIGINT   NOT NULL,
    time         DATETIME NOT NULL,
    temperature  INT      NOT NULL
) ENGINE = INNODB;


CREATE TABLE water_temperatures (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    city_id     BIGINT NOT NULL,
    day         DATE   NOT NULL,
    temperature INT    NOT NULL
) ENGINE = INNODB;


CREATE TABLE forecasts (
    id           BIGINT AUTO_INCREMENT PRIMARY KEY,
    city_id      BIGINT NOT NULL,
    condition_id BIGINT NOT NULL,
    days         INT    NOT NULL,
    temp_min     INT    NOT NULL,
    temp_max     INT    NOT NULL
) ENGINE = INNODB;


CREATE TABLE disaster_types (
    id   BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = INNODB;


CREATE TABLE alerts (
    id               BIGINT AUTO_INCREMENT PRIMARY KEY,
    city_id          BIGINT       NOT NULL,
    disaster_type_id BIGINT       NOT NULL,
    title            VARCHAR(150) NOT NULL,
    start_time       DATETIME     NOT NULL
) ENGINE = INNODB;




ALTER TABLE cities
    ADD CONSTRAINT FK_cities_countries
    FOREIGN KEY (country_id) REFERENCES countries (id);

ALTER TABLE conditions
    ADD CONSTRAINT FK_conditions_icons
    FOREIGN KEY (icon_id) REFERENCES icons (id);

ALTER TABLE daily_weather
    ADD CONSTRAINT FK_daily_weather_cities
    FOREIGN KEY (city_id) REFERENCES cities (id),
    ADD CONSTRAINT FK_daily_weather_conditions
    FOREIGN KEY (condition_id) REFERENCES conditions (id);

ALTER TABLE hourly_weather
    ADD CONSTRAINT FK_hourly_weather_cities
    FOREIGN KEY (city_id) REFERENCES cities (id),
    ADD CONSTRAINT FK_hourly_weather_conditions
    FOREIGN KEY (condition_id) REFERENCES conditions (id);

ALTER TABLE water_temperatures
    ADD CONSTRAINT FK_water_temperatures_cities
    FOREIGN KEY (city_id) REFERENCES cities (id);

ALTER TABLE forecasts
    ADD CONSTRAINT FK_forecasts_cities
    FOREIGN KEY (city_id) REFERENCES cities (id),
    ADD CONSTRAINT FK_forecasts_conditions
    FOREIGN KEY (condition_id) REFERENCES conditions (id);

ALTER TABLE alerts
    ADD CONSTRAINT FK_alerts_cities
    FOREIGN KEY (city_id) REFERENCES cities (id),
    ADD CONSTRAINT FK_alerts_disaster_types
    FOREIGN KEY (disaster_type_id) REFERENCES disaster_types (id);

CREATE INDEX idx_cities_name ON cities (name);

CREATE INDEX idx_daily_weather_day ON daily_weather (day);

CREATE INDEX idx_hourly_weather_time ON hourly_weather (time);

CREATE INDEX idx_water_temperatures_day ON water_temperatures (day);

CREATE INDEX idx_alerts_start_time ON alerts (start_time);



INSERT INTO countries (id, code, name) VALUES
(1, 'UA', 'Україна'),
(2, 'PL', 'Польща'),
(3, 'DE', 'Німеччина'),
(4, 'US', 'США'),
(5, 'ES', 'Іспанія'),
(6, 'FR', 'Франція'),
(7, 'IT', 'Італія'),
(8, 'TR', 'Туреччина'),
(9, 'GB', 'Велика Британія'),
(10, 'CZ', 'Чехія');


INSERT INTO cities (id, country_id, name) VALUES
(1, 1, 'Київ'),
(2, 1, 'Львів'),
(3, 1, 'Одеса'),
(4, 2, 'Варшава'),
(5, 3, 'Берлін'),
(6, 4, 'Нью-Йорк'),
(7, 5, 'Барселона'),
(8, 6, 'Париж'),
(9, 7, 'Рим'),
(10, 8, 'Стамбул'),
(11, 9, 'Лондон'),
(12, 10, 'Прага');


INSERT INTO icons (id, file_name) VALUES
(1, 'sunny.png'),
(2, 'partly_cloudy.png'),
(3, 'cloudy.png'),
(4, 'rain.png'),
(5, 'snow.png'),
(6, 'thunderstorm.png'),
(7, 'fog.png'),
(8, 'windy.png'),
(9, 'hail.png'),
(10, 'clear_night.png');


INSERT INTO conditions (id, icon_id, name) VALUES
(1, 1, 'Ясно'),
(2, 2, 'Мінлива хмарність'),
(3, 3, 'Хмарно'),
(4, 4, 'Дощ'),
(5, 5, 'Сніг'),
(6, 6, 'Гроза'),
(7, 7, 'Туман'),
(8, 8, 'Вітряно'),
(9, 9, 'Град'),
(10, 10, 'Ясна ніч');


INSERT INTO daily_weather (id, city_id, condition_id, day, temp_min, temp_max) VALUES
(1, 2, 2, '2026-10-15', 6, 13),
(2, 2, 4, '2026-10-16', 7, 11),
(3, 2, 3, '2026-10-17', 5, 10),
(4, 2, 1, '2026-10-18', 3, 12),
(5, 2, 2, '2026-10-19', 4, 14),
(6, 2, 4, '2026-10-20', 8, 12),
(7, 5, 1, '2026-10-15', 18, 31),
(8, 7, 1, '2026-10-15', 20, 29),
(9, 6, 4, '2026-10-15', 12, 18),
(10, 1, 2, '2026-10-15', 7, 14),
(11, 5, 1, '2026-10-10', 19, 28),
(12, 7, 1, '2026-10-10', 21, 27),
(13, 7, 1, '2026-09-25', 22, 30),
(14, 6, 3, '2026-10-05', 10, 17),
(15, 3, 2, '2026-10-15', 13, 20);


INSERT INTO hourly_weather (id, city_id, condition_id, time, temperature) VALUES
(1, 2, 2, '2026-10-15 09:00:00', 8),
(2, 2, 2, '2026-10-15 10:00:00', 9),
(3, 2, 1, '2026-10-15 11:00:00', 11),
(4, 2, 1, '2026-10-15 12:00:00', 12),
(5, 2, 2, '2026-10-15 13:00:00', 13),
(6, 2, 3, '2026-10-15 14:00:00', 12),
(7, 5, 1, '2026-10-15 12:00:00', 28),
(8, 5, 1, '2026-10-15 13:00:00', 30),
(9, 5, 1, '2026-10-15 14:00:00', 31),
(10, 5, 1, '2026-10-15 15:00:00', 32),
(11, 5, 1, '2026-10-15 16:00:00', 30),
(12, 5, 2, '2026-10-15 17:00:00', 27);

-- 7. water_temperatures (15), тільки міста біля води: Одеса (3), Барселона (7), Нью-Йорк (6)
INSERT INTO water_temperatures (id, city_id, day, temperature) VALUES
(1, 3, '2026-10-09', 18),
(2, 3, '2026-10-10', 18),
(3, 3, '2026-10-11', 17),
(4, 3, '2026-10-12', 17),
(5, 3, '2026-10-13', 17),
(6, 3, '2026-10-14', 17),
(7, 3, '2026-10-15', 16),
(8, 7, '2026-10-09', 24),
(9, 7, '2026-10-10', 25),
(10, 7, '2026-10-11', 26),
(11, 7, '2026-10-12', 27),
(12, 7, '2026-10-13', 26),
(13, 7, '2026-10-14', 25),
(14, 7, '2026-10-15', 26),
(15, 6, '2026-10-15', 16);


INSERT INTO forecasts (id, city_id, condition_id, days, temp_min, temp_max) VALUES
(1, 2, 2, 1, 6, 13),
(2, 2, 4, 2, 6, 12),
(3, 2, 3, 7, 5, 12),
(4, 2, 3, 14, 3, 10),
(5, 3, 1, 1, 12, 19),
(6, 7, 1, 7, 16, 24),
(7, 1, 2, 7, 7, 14),
(8, 3, 1, 7, 12, 20),
(9, 4, 3, 7, 5, 11),
(10, 5, 1, 7, 18, 31),
(11, 6, 4, 7, 12, 18),
(12, 8, 3, 7, 9, 16),
(13, 9, 1, 7, 14, 25);


INSERT INTO disaster_types (id, name) VALUES
(1, 'Шторм'),
(2, 'Повінь'),
(3, 'Спека'),
(4, 'Хуртовина'),
(5, 'Ураган'),
(6, 'Сильна злива'),
(7, 'Град'),
(8, 'Заморозки'),
(9, 'Посуха'),
(10, 'Густий туман');


INSERT INTO alerts (id, city_id, disaster_type_id, title, start_time) VALUES
(1, 2, 2, 'Ризик повені', '2026-10-16 00:00:00'),
(2, 3, 1, 'Штормове попередження', '2026-10-16 06:00:00'),
(3, 6, 5, 'Ураганне попередження', '2026-10-17 00:00:00'),
(4, 7, 3, 'Спека', '2026-10-16 10:00:00'),
(5, 4, 4, 'Хуртовина', '2026-10-19 00:00:00'),
(6, 8, 6, 'Сильна злива', '2026-10-16 14:00:00'),
(7, 9, 3, 'Аномальна спека', '2026-10-17 11:00:00'),
(8, 10, 1, 'Шторм на Босфорі', '2026-10-18 03:00:00'),
(9, 11, 10, 'Густий туман', '2026-10-16 05:00:00'),
(10, 12, 7, 'Град', '2026-10-19 16:00:00');