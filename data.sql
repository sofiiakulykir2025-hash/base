
CREATE DATABASE IF NOT EXISTS weather_db;
USE weather_db;


CREATE TABLE IF NOT EXISTS countries (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(5) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE IF NOT EXISTS cities (
    id INT AUTO_INCREMENT PRIMARY KEY,
    country_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    FOREIGN KEY (country_id) REFERENCES countries(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


INSERT INTO countries (code, name) VALUES ('UA', 'Ukraine'), ('US', 'USA');
INSERT INTO cities (country_id, name) VALUES (1, 'Kyiv'), (1, 'Lviv'), (2, 'New York');