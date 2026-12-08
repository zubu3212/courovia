-- Schema-only export. Row data and password hashes are intentionally excluded.
-- Curovia Healthcare System Database Dump
-- MySQL via XAMPP
CREATE DATABASE IF NOT EXISTS curovia_db;
USE curovia_db;

-- MariaDB dump 10.19  Distrib 10.11.16-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: curovia_db
-- ------------------------------------------------------
-- Server version	10.11.16-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `curovia_db`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `curovia_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `curovia_db`;

--
-- Table structure for table `care_plans`
--

DROP TABLE IF EXISTS `care_plans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `care_plans` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `patient_id` bigint(20) NOT NULL,
  `prescription_id` bigint(20) DEFAULT NULL,
  `title` varchar(150) NOT NULL,
  `status` enum('DRAFT','ACTIVE','COMPLETED','CANCELLED','RE_PLANNED') NOT NULL DEFAULT 'ACTIVE',
  `total_estimated_cost` decimal(10,2) NOT NULL DEFAULT 0.00,
  `estimated_travel_time_mins` int(11) DEFAULT 0,
  `ranking_score` decimal(5,2) DEFAULT 0.00,
  `plan_category` enum('BUDGET_OPTIMIZED','TRAVEL_OPTIMIZED','BALANCED') DEFAULT 'BALANCED',
  `recommendation_reason` text DEFAULT NULL,
  `data_sources_summary` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `prescription_id` (`prescription_id`),
  KEY `idx_plan_patient` (`patient_id`),
  KEY `idx_plan_status` (`status`),
  CONSTRAINT `care_plans_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `care_plans_ibfk_2` FOREIGN KEY (`prescription_id`) REFERENCES `prescription_documents` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `care_tasks`
--

DROP TABLE IF EXISTS `care_tasks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `care_tasks` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `plan_id` bigint(20) NOT NULL,
  `service_id` bigint(20) DEFAULT NULL,
  `provider_id` bigint(20) DEFAULT NULL,
  `task_name` varchar(150) NOT NULL,
  `sequence_order` int(11) NOT NULL DEFAULT 1,
  `scheduled_date` date DEFAULT NULL,
  `scheduled_time` varchar(50) DEFAULT NULL,
  `estimated_cost` decimal(10,2) NOT NULL DEFAULT 0.00,
  `status` enum('PENDING','IN_PROGRESS','COMPLETED','BLOCKED','NEEDS_CONFIRMATION') NOT NULL DEFAULT 'PENDING',
  `requires_fasting` tinyint(1) DEFAULT 0,
  `notes` text DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `service_id` (`service_id`),
  KEY `provider_id` (`provider_id`),
  KEY `idx_task_plan` (`plan_id`),
  KEY `idx_task_status` (`status`),
  CONSTRAINT `care_tasks_ibfk_1` FOREIGN KEY (`plan_id`) REFERENCES `care_plans` (`id`) ON DELETE CASCADE,
  CONSTRAINT `care_tasks_ibfk_2` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`) ON DELETE SET NULL,
  CONSTRAINT `care_tasks_ibfk_3` FOREIGN KEY (`provider_id`) REFERENCES `providers` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=40 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `consent_records`
--

DROP TABLE IF EXISTS `consent_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `consent_records` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `patient_id` bigint(20) NOT NULL,
  `consent_type` varchar(100) NOT NULL,
  `purpose` text NOT NULL,
  `is_granted` tinyint(1) NOT NULL DEFAULT 1,
  `granted_at` timestamp NULL DEFAULT current_timestamp(),
  `revoked_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_consent_patient` (`patient_id`),
  CONSTRAINT `consent_records_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `extracted_instructions`
--

DROP TABLE IF EXISTS `extracted_instructions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `extracted_instructions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `document_id` bigint(20) NOT NULL,
  `raw_text` text DEFAULT NULL,
  `item_type` enum('DIAGNOSTIC_TEST','FOLLOW_UP','DIETARY_FASTING','MEDICATION','MEDICATION_NOTICE') NOT NULL,
  `item_name` varchar(200) NOT NULL,
  `instruction_text` text DEFAULT NULL,
  `timing_text` varchar(100) DEFAULT NULL,
  `confidence_score` decimal(4,2) NOT NULL DEFAULT 0.00,
  `is_uncertain` tinyint(1) NOT NULL DEFAULT 0,
  `conflict_note` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_extracted_doc` (`document_id`),
  KEY `idx_extracted_uncertain` (`is_uncertain`),
  CONSTRAINT `extracted_instructions_ibfk_1` FOREIGN KEY (`document_id`) REFERENCES `prescription_documents` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=95 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `family_permissions`
--

DROP TABLE IF EXISTS `family_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `family_permissions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `patient_id` bigint(20) NOT NULL,
  `family_user_id` bigint(20) NOT NULL,
  `relationship` varchar(50) NOT NULL,
  `permission_level` enum('READ_ONLY','CAN_UPDATE_TASKS','FULL_ACCESS') NOT NULL DEFAULT 'READ_ONLY',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `granted_at` timestamp NULL DEFAULT current_timestamp(),
  `expires_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_patient_family` (`patient_id`,`family_user_id`),
  UNIQUE KEY `UK6ji5xof6hcl094jag9xdo5c4w` (`patient_id`,`family_user_id`),
  KEY `family_user_id` (`family_user_id`),
  KEY `idx_family_patient` (`patient_id`),
  CONSTRAINT `family_permissions_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `family_permissions_ibfk_2` FOREIGN KEY (`family_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `instruction_confirmations`
--

DROP TABLE IF EXISTS `instruction_confirmations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `instruction_confirmations` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `instruction_id` bigint(20) NOT NULL,
  `patient_id` bigint(20) NOT NULL,
  `confirmation_status` enum('PENDING','CONFIRMED','EDITED','REJECTED') NOT NULL DEFAULT 'PENDING',
  `user_edited_name` varchar(200) DEFAULT NULL,
  `user_edited_instruction` text DEFAULT NULL,
  `user_notes` text DEFAULT NULL,
  `confirmed_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `instruction_id` (`instruction_id`),
  KEY `patient_id` (`patient_id`),
  KEY `idx_confirm_status` (`confirmation_status`),
  CONSTRAINT `instruction_confirmations_ibfk_1` FOREIGN KEY (`instruction_id`) REFERENCES `extracted_instructions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `instruction_confirmations_ibfk_2` FOREIGN KEY (`patient_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=95 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `patient_medications`
--

DROP TABLE IF EXISTS `patient_medications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `patient_medications` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `patient_id` bigint(20) NOT NULL,
  `prescription_id` bigint(20) DEFAULT NULL,
  `medicine_name` varchar(150) NOT NULL,
  `generic_name` varchar(150) DEFAULT NULL,
  `dosage` varchar(50) DEFAULT NULL,
  `frequency` varchar(50) DEFAULT NULL,
  `meal_relation` varchar(50) DEFAULT 'AFTER_MEAL',
  `time_slot` varchar(50) NOT NULL,
  `sequence_order` int(11) NOT NULL DEFAULT 1,
  `instructions` varchar(255) DEFAULT NULL,
  `is_taken_today` tinyint(1) DEFAULT 0,
  `taken_at` timestamp NULL DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_med_patient` (`patient_id`),
  KEY `idx_med_sequence` (`sequence_order`),
  KEY `FKkhtuh885t3am4pc7iou55t03l` (`prescription_id`),
  CONSTRAINT `FKkhtuh885t3am4pc7iou55t03l` FOREIGN KEY (`prescription_id`) REFERENCES `prescription_documents` (`id`),
  CONSTRAINT `fk_med_patient` FOREIGN KEY (`patient_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `patient_profiles`
--

DROP TABLE IF EXISTS `patient_profiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `patient_profiles` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) NOT NULL,
  `date_of_birth` date DEFAULT NULL,
  `gender` enum('MALE','FEMALE','OTHER') DEFAULT NULL,
  `blood_group` varchar(5) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `city` varchar(50) DEFAULT 'Dhaka',
  `preferred_area` varchar(50) DEFAULT 'Dhanmondi',
  `emergency_contact_name` varchar(100) DEFAULT NULL,
  `emergency_contact_phone` varchar(20) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  CONSTRAINT `patient_profiles_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `plan_constraints`
--

DROP TABLE IF EXISTS `plan_constraints`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `plan_constraints` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `plan_id` bigint(20) NOT NULL,
  `max_budget` decimal(10,2) NOT NULL,
  `preferred_area` varchar(50) DEFAULT 'Dhanmondi',
  `transport_mode` enum('WALKING','RICKSHAW','BUS','CAR_RIDESHARE','AMBULANCE') DEFAULT 'CAR_RIDESHARE',
  `max_travel_time_mins` int(11) DEFAULT 60,
  `available_time_window` varchar(50) DEFAULT 'Morning (08:00 - 12:00)',
  `additional_preferences` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `plan_id` (`plan_id`),
  CONSTRAINT `plan_constraints_ibfk_1` FOREIGN KEY (`plan_id`) REFERENCES `care_plans` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `plan_versions`
--

DROP TABLE IF EXISTS `plan_versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `plan_versions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `plan_id` bigint(20) NOT NULL,
  `version_number` int(11) NOT NULL DEFAULT 1,
  `trigger_event` varchar(100) NOT NULL,
  `changes_summary` text DEFAULT NULL,
  `previous_cost` decimal(10,2) DEFAULT NULL,
  `new_cost` decimal(10,2) DEFAULT NULL,
  `diff_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`diff_json`)),
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_version_plan` (`plan_id`),
  CONSTRAINT `plan_versions_ibfk_1` FOREIGN KEY (`plan_id`) REFERENCES `care_plans` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `prescription_documents`
--

DROP TABLE IF EXISTS `prescription_documents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `prescription_documents` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `patient_id` bigint(20) NOT NULL,
  `doctor_name` varchar(100) DEFAULT NULL,
  `clinic_name` varchar(150) DEFAULT NULL,
  `prescription_date` date DEFAULT NULL,
  `file_name` varchar(255) NOT NULL,
  `file_path` varchar(500) DEFAULT NULL,
  `file_type` varchar(50) NOT NULL,
  `file_size` bigint(20) DEFAULT 0,
  `ocr_raw_text` longtext DEFAULT NULL,
  `upload_status` enum('UPLOADED','PROCESSING','EXTRACTED','CONFIRMED','FAILED') DEFAULT 'UPLOADED',
  `notes` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_presc_patient` (`patient_id`),
  KEY `idx_presc_status` (`upload_status`),
  CONSTRAINT `prescription_documents_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `providers`
--

DROP TABLE IF EXISTS `providers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `providers` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  `provider_type` enum('HOSPITAL','DIAGNOSTIC_CENTER','CLINIC','LAB') NOT NULL DEFAULT 'DIAGNOSTIC_CENTER',
  `address` text NOT NULL,
  `area` varchar(50) NOT NULL,
  `city` varchar(50) NOT NULL DEFAULT 'Dhaka',
  `contact_phone` varchar(30) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `opening_hours` varchar(100) DEFAULT '07:00 AM - 10:00 PM',
  `rating` decimal(3,2) DEFAULT 4.50,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `verification_date` date NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_provider_area` (`area`),
  KEY `idx_provider_active` (`is_active`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `service_availability`
--

DROP TABLE IF EXISTS `service_availability`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `service_availability` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `provider_id` bigint(20) NOT NULL,
  `service_id` bigint(20) NOT NULL,
  `day_of_week` enum('SUNDAY','MONDAY','TUESDAY','WEDNESDAY','THURSDAY','FRIDAY','SATURDAY') NOT NULL,
  `start_time` time NOT NULL DEFAULT '08:00:00',
  `end_time` time NOT NULL DEFAULT '20:00:00',
  `slot_capacity` int(11) DEFAULT 20,
  `is_available` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `service_id` (`service_id`),
  KEY `idx_avail_provider` (`provider_id`,`service_id`),
  CONSTRAINT `service_availability_ibfk_1` FOREIGN KEY (`provider_id`) REFERENCES `providers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `service_availability_ibfk_2` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `service_prices`
--

DROP TABLE IF EXISTS `service_prices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `service_prices` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `provider_id` bigint(20) NOT NULL,
  `service_id` bigint(20) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `discount_price` decimal(10,2) DEFAULT NULL,
  `currency` varchar(10) DEFAULT 'BDT',
  `last_verified_date` date NOT NULL,
  `data_source` varchar(100) DEFAULT 'Provider Verified Catalog (Demo Data)',
  `is_available` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_provider_service` (`provider_id`,`service_id`),
  UNIQUE KEY `UKhgra3b5eiplwvkrmxgl687u5a` (`provider_id`,`service_id`),
  KEY `idx_price_lookup` (`service_id`,`price`),
  CONSTRAINT `service_prices_ibfk_1` FOREIGN KEY (`provider_id`) REFERENCES `providers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `service_prices_ibfk_2` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=67 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `services`
--

DROP TABLE IF EXISTS `services`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `services` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `service_code` varchar(50) NOT NULL,
  `service_name` varchar(150) NOT NULL,
  `category` enum('PATHOLOGY','RADIOLOGY','BIOCHEMISTRY','CARDIOLOGY','IMAGING','MICROBIOLOGY') NOT NULL,
  `description` text DEFAULT NULL,
  `preparation_notes` text DEFAULT NULL,
  `fasting_required` tinyint(1) DEFAULT 0,
  `turnaround_hours` int(11) DEFAULT 24,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `service_code` (`service_code`),
  KEY `idx_service_category` (`category`),
  KEY `idx_service_code` (`service_code`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `task_dependencies`
--

DROP TABLE IF EXISTS `task_dependencies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_dependencies` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `task_id` bigint(20) NOT NULL,
  `prerequisite_task_id` bigint(20) NOT NULL,
  `dependency_type` enum('MUST_FOLLOW','FASTING_REQUIRED','AFTER_TEST_COMPLETION','SAME_DAY_POSSIBLE') NOT NULL DEFAULT 'MUST_FOLLOW',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_dependency` (`task_id`,`prerequisite_task_id`),
  UNIQUE KEY `UKc3bwwdyd4w9sdio1k83vuije7` (`task_id`,`prerequisite_task_id`),
  KEY `prerequisite_task_id` (`prerequisite_task_id`),
  CONSTRAINT `task_dependencies_ibfk_1` FOREIGN KEY (`task_id`) REFERENCES `care_tasks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `task_dependencies_ibfk_2` FOREIGN KEY (`prerequisite_task_id`) REFERENCES `care_tasks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=35 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `task_events`
--

DROP TABLE IF EXISTS `task_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_events` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `task_id` bigint(20) NOT NULL,
  `actor_id` bigint(20) NOT NULL,
  `event_type` enum('CREATED','STATUS_CHANGE','BLOCKED_REASON','RESCHEDULED','REASSIGNED') NOT NULL,
  `previous_status` varchar(50) DEFAULT NULL,
  `new_status` varchar(50) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `actor_id` (`actor_id`),
  KEY `idx_events_task` (`task_id`),
  CONSTRAINT `task_events_ibfk_1` FOREIGN KEY (`task_id`) REFERENCES `care_tasks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `task_events_ibfk_2` FOREIGN KEY (`actor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `password_hash` varchar(255) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `role` enum('PATIENT','FAMILY_MEMBER','ADMIN') NOT NULL DEFAULT 'PATIENT',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `email` (`email`),
  KEY `idx_users_role` (`role`),
  KEY `idx_users_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-15 11:38:30
