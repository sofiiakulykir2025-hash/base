DROP DATABASE IF EXISTS weather_db;

CREATE DATABASE weather_db
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE weather_db;


CREATE TABLE countries (
    country_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    code VARCHAR(3) NOT NULL UNIQUE
);


CREATE TABLE cities (
    city_id INT AUTO_INCREMENT PRIMARY KEY,
    country_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    latitude DECIMAL(9,6) NOT NULL,
    longitude DECIMAL(9,6) NOT NULL,
    has_water_body BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (country_id) REFERENCES countries(country_id) ON DELETE CASCADE
);


CREATE TABLE weather_tags (
    tag_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    icon_code VARCHAR(50) NOT NULL,
    description VARCHAR(255)
);


CREATE TABLE hourly_weather (
    hourly_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    city_id INT NOT NULL,
    tag_id INT NOT NULL,
    recorded_at DATETIME NOT NULL,
    temperature DECIMAL(4,1) NOT NULL,
    feels_like DECIMAL(4,1),
    humidity TINYINT CHECK (humidity BETWEEN 0 AND 100),
    wind_speed DECIMAL(4,1),
    pressure INT,
    FOREIGN KEY (city_id) REFERENCES cities(city_id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES weather_tags(tag_id)
);

CREATE TABLE water_temperatures (
    water_temp_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    city_id INT NOT NULL,
    recorded_at DATETIME NOT NULL,
    water_temperature DECIMAL(4,1) NOT NULL,
    FOREIGN KEY (city_id) REFERENCES cities(city_id) ON DELETE CASCADE
);


CREATE TABLE daily_forecasts (
    daily_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    city_id INT NOT NULL,
    forecast_date DATE NOT NULL,
    temp_min DECIMAL(4,1) NOT NULL,
    temp_max DECIMAL(4,1) NOT NULL,
    pop TINYINT CHECK (pop BETWEEN 0 AND 100),
    main_tag_id INT NOT NULL,
    FOREIGN KEY (city_id) REFERENCES cities(city_id) ON DELETE CASCADE,
    FOREIGN KEY (main_tag_id) REFERENCES weather_tags(tag_id)
);


CREATE TABLE forecast_periods (
    period_id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    description VARCHAR(100) NOT NULL
);


CREATE TABLE aggregated_forecasts (
    agg_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    city_id INT NOT NULL,
    period_id INT NOT NULL,
    generated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    summary_text TEXT NOT NULL,
    avg_temp_max DECIMAL(4,1),
    avg_temp_min DECIMAL(4,1),
    FOREIGN KEY (city_id) REFERENCES cities(city_id) ON DELETE CASCADE,
    FOREIGN KEY (period_id) REFERENCES forecast_periods(period_id) ON DELETE CASCADE
);


CREATE TABLE disaster_types (
    disaster_type_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    severity_level ENUM('Yellow', 'Orange', 'Red') NOT NULL
);


CREATE TABLE weather_alerts (
    alert_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    city_id INT NOT NULL,
    disaster_type_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    start_time DATETIME NOT NULL,
    end_time DATETIME NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (city_id) REFERENCES cities(city_id) ON DELETE CASCADE,
    FOREIGN KEY (disaster_type_id) REFERENCES disaster_types(disaster_type_id)
);


CREATE INDEX idx_hourly_city_time ON hourly_weather(city_id, recorded_at);
CREATE INDEX idx_daily_city_date ON daily_forecasts(city_id, forecast_date);
CREATE INDEX idx_alerts_active ON weather_alerts(city_id, is_active);



INSERT INTO countries (country_id, name, code) VALUES
(1, 'Україна', 'UKR'),
(2, 'Польща', 'POL'),
(3, 'Італія', 'ITA'),
(4, 'США', 'USA'),
(5, 'Єгипет', 'EGY');

INSERT INTO cities (city_id, country_id, name, latitude, longitude, has_water_body) VALUES
(1, 1, 'Одеса', 46.482526, 30.723303, TRUE),
(2, 1, 'Київ', 50.450100, 30.523400, TRUE),
(3, 1, 'Львів', 49.839683, 24.029717, FALSE),
(4, 3, 'Рим', 41.902782, 12.496366, TRUE),
(5, 5, 'Шарм-еш-Шейх', 27.915817, 34.329950, TRUE);

INSERT INTO weather_tags (tag_id, name, icon_code, description) VALUES
(1, 'Сонячно / Спека', 'sun_bright', 'Ясне небо, дуже спекотно'),
(2, 'Мінлива хмарність', 'cloud_sun', 'Невелика хмарність'),
(3, 'Сильна злива', 'rain_heavy', 'Інтенсивний дощ'),
(4, 'Гроза', 'thunderstorm', 'Злива з грозою та блискавкою'),
(5, 'Снігопад', 'snow_heavy', 'Сильний сніг');


INSERT INTO hourly_weather (city_id, tag_id, recorded_at, temperature, feels_like, humidity, wind_speed, pressure) VALUES
(5, 1, CURRENT_TIMESTAMP, 33.5, 35.0, 40, 5.0, 758),
(5, 1, CURRENT_TIMESTAMP - INTERVAL 2 HOUR, 31.0, 32.5, 42, 4.5, 759),
(5, 1, CURRENT_TIMESTAMP - INTERVAL 5 HOUR, 28.0, 29.0, 50, 3.8, 760),
(1, 1, CURRENT_TIMESTAMP, 24.5, 25.0, 60, 4.2, 760),
(2, 2, CURRENT_TIMESTAMP, 21.0, 21.0, 65, 3.5, 755),
(3, 3, CURRENT_TIMESTAMP, 15.5, 14.0, 88, 6.1, 748),
(4, 1, CURRENT_TIMESTAMP, 29.0, 30.0, 50, 2.1, 762);


INSERT INTO water_temperatures (city_id, recorded_at, water_temperature) VALUES
(5, CURRENT_TIMESTAMP - INTERVAL 1 DAY, 27.5),
(5, CURRENT_TIMESTAMP - INTERVAL 2 DAY, 26.8),
(5, CURRENT_TIMESTAMP - INTERVAL 3 DAY, 26.0),
(1, CURRENT_TIMESTAMP - INTERVAL 1 DAY, 22.0),
(1, CURRENT_TIMESTAMP - INTERVAL 2 DAY, 21.5),
(4, CURRENT_TIMESTAMP - INTERVAL 1 DAY, 24.0);


INSERT INTO daily_forecasts (city_id, forecast_date, temp_min, temp_max, pop, main_tag_id) VALUES
(1, CURRENT_DATE, 18.0, 25.0, 10, 1),
(1, CURRENT_DATE + INTERVAL 1 DAY, 17.0, 24.0, 20, 2),
(2, CURRENT_DATE, 14.0, 22.0, 30, 2),
(3, CURRENT_DATE, 11.0, 16.0, 80, 3),
(4, CURRENT_DATE, 20.0, 29.0, 0, 1),
(5, CURRENT_DATE, 26.0, 36.0, 0, 1);

INSERT INTO forecast_periods (period_id, code, description) VALUES
(1, '1_day', 'Прогноз на 1 день'),
(2, '7_days', 'Прогноз на тиждень (7 днів)');

INSERT INTO aggregated_forecasts (city_id, period_id, summary_text, avg_temp_max, avg_temp_min) VALUES
(1, 2, 'Сонячно та комфортно', 24.5, 17.5),
(5, 2, 'Аномальна спека', 36.0, 26.0);

INSERT INTO disaster_types (disaster_type_id, name, severity_level) VALUES
(1, 'Шквалистий вітер', 'Yellow'),
(2, 'Сильна злива та підтоплення', 'Orange'),
(3, 'Аномальна спека', 'Red');

INSERT INTO weather_alerts (city_id, disaster_type_id, title, description, start_time, end_time, is_active) VALUES
(3, 2, 'Сильні зливи', 'Очікуються зливи у Львові.', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL 1 DAY, TRUE),
(5, 3, 'Червоний рівень спеки', 'Температура перевищує +35°C у затінку.', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL 2 DAY, TRUE);
