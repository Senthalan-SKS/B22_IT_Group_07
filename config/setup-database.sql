CREATE DATABASE IF NOT EXISTS qa_training_app_auto;
CREATE USER IF NOT EXISTS 'qa_user'@'%' IDENTIFIED BY 'Qa@12345';
GRANT ALL PRIVILEGES ON qa_training_app_auto.* TO 'qa_user'@'%';
CREATE USER IF NOT EXISTS 'qa_user'@'localhost' IDENTIFIED BY 'Qa@12345';
GRANT ALL PRIVILEGES ON qa_training_app_auto.* TO 'qa_user'@'localhost';
FLUSH PRIVILEGES;