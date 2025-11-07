CREATE DATABASE IF NOT EXISTS incidentsdb;
USE incidentsdb;
CREATE TABLE IF NOT EXISTS incidents (
 id INT AUTO_INCREMENT PRIMARY KEY,
 service VARCHAR(128),
 severity VARCHAR(32),
 message TEXT,
 timestamp DATETIME
);
