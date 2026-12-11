/*M!999999\- enable the sandbox mode */ 
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;
DROP TABLE IF EXISTS `activity_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `activity_logs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned DEFAULT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `action_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `ip_address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `device_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `location` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `metadata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `action_success` tinyint(1) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `user_activity_logs_user_id_action_type_index` (`user_id`,`action_type`),
  KEY `user_activity_logs_action_type_created_at_index` (`action_type`,`created_at`),
  KEY `user_activity_logs_created_at_index` (`created_at`),
  KEY `user_activity_logs_action_type_index` (`action_type`),
  KEY `user_activity_logs_device_type_index` (`device_type`),
  KEY `activity_logs_park_id_foreign` (`park_id`),
  CONSTRAINT `activity_logs_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE SET NULL,
  CONSTRAINT `user_activity_logs_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `billing_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `billing_logs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `billing_period_id` bigint unsigned DEFAULT NULL,
  `event_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `old_values` json DEFAULT NULL,
  `new_values` json DEFAULT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `billing_logs_park_id_foreign` (`park_id`),
  KEY `billing_logs_billing_period_id_foreign` (`billing_period_id`),
  CONSTRAINT `billing_logs_billing_period_id_foreign` FOREIGN KEY (`billing_period_id`) REFERENCES `billing_periods` (`id`) ON DELETE SET NULL,
  CONSTRAINT `billing_logs_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `billing_periods`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `billing_periods` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `subscription_plan_id` bigint unsigned NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `status` enum('active','finalized','paid') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `base_fee` decimal(10,2) NOT NULL COMMENT 'Абонплата на момент створення періоду',
  `per_car_fee` decimal(10,2) NOT NULL COMMENT 'Ціна за авто на момент створення періоду',
  `active_cars_count` int NOT NULL DEFAULT '0' COMMENT 'Максимальна кількість авто за період',
  `total_amount` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT 'Загальна сума нарахування',
  `details` json DEFAULT NULL COMMENT 'Деталі розрахунку, ID активних авто тощо',
  `finalized_at` timestamp NULL DEFAULT NULL COMMENT 'Дата фіналізації періоду',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `billing_periods_park_id_foreign` (`park_id`),
  KEY `billing_periods_subscription_plan_id_foreign` (`subscription_plan_id`),
  CONSTRAINT `billing_periods_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `billing_periods_subscription_plan_id_foreign` FOREIGN KEY (`subscription_plan_id`) REFERENCES `subscription_plans` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `billing_vehicle_days`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `billing_vehicle_days` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `billing_period_id` bigint unsigned NOT NULL,
  `vehicle_id` bigint unsigned NOT NULL,
  `work_date` date NOT NULL COMMENT 'Дата роботи авто',
  `sources` json DEFAULT NULL COMMENT 'Джерела даних: ["uklon", "manual"]',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_period_vehicle_date` (`billing_period_id`,`vehicle_id`,`work_date`),
  KEY `billing_vehicle_days_vehicle_id_foreign` (`vehicle_id`),
  KEY `idx_period_vehicle` (`billing_period_id`,`vehicle_id`),
  KEY `billing_vehicle_days_work_date_index` (`work_date`),
  CONSTRAINT `billing_vehicle_days_billing_period_id_foreign` FOREIGN KEY (`billing_period_id`) REFERENCES `billing_periods` (`id`) ON DELETE CASCADE,
  CONSTRAINT `billing_vehicle_days_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `blog_post_tag`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `blog_post_tag` (
  `blog_post_id` bigint unsigned NOT NULL,
  `blog_tag_id` bigint unsigned NOT NULL,
  UNIQUE KEY `blog_post_tag_blog_post_id_blog_tag_id_unique` (`blog_post_id`,`blog_tag_id`),
  KEY `blog_post_tag_blog_tag_id_foreign` (`blog_tag_id`),
  CONSTRAINT `blog_post_tag_blog_post_id_foreign` FOREIGN KEY (`blog_post_id`) REFERENCES `blog_posts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `blog_post_tag_blog_tag_id_foreign` FOREIGN KEY (`blog_tag_id`) REFERENCES `blog_tags` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `blog_posts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `blog_posts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `excerpt` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `cover_image` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('draft','published') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'draft',
  `published_at` datetime DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `blog_posts_slug_unique` (`slug`),
  KEY `blog_posts_created_by_foreign` (`created_by`),
  KEY `blog_posts_status_published_at_index` (`status`,`published_at`),
  CONSTRAINT `blog_posts_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `blog_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `blog_tags` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `blog_tags_slug_unique` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `bonuses_penalties`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `bonuses_penalties` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `target_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `target_id` bigint unsigned NOT NULL,
  `vehicle_id` bigint unsigned DEFAULT NULL,
  `type` enum('bonus','penalty') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Тип: премія або штраф',
  `amount` decimal(10,2) NOT NULL COMMENT 'Сума',
  `date` datetime NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci COMMENT 'Опис/Причина',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `bonuses_penalties_target_type_target_id_index` (`target_type`,`target_id`),
  KEY `bonuses_penalties_vehicle_id_foreign` (`vehicle_id`),
  KEY `bonuses_penalties_created_by_foreign` (`created_by`),
  KEY `bonuses_penalties_park_id_date_index` (`park_id`,`date`),
  CONSTRAINT `bonuses_penalties_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `bonuses_penalties_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `bonuses_penalties_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `comments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `comments` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL COMMENT 'ID парку',
  `user_id` bigint unsigned NOT NULL COMMENT 'ID користувача автора',
  `commentable_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Тип сутності (Driver, Vehicle, тощо)',
  `commentable_id` bigint unsigned NOT NULL COMMENT 'ID сутності',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Текст коментаря',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `comments_park_commentable_unique` (`park_id`,`commentable_type`,`commentable_id`),
  KEY `comments_park_id_foreign` (`park_id`),
  KEY `comments_user_id_foreign` (`user_id`),
  KEY `comments_commentable_index` (`commentable_type`,`commentable_id`),
  KEY `comments_created_at_index` (`created_at`),
  CONSTRAINT `comments_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `comments_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Коментарі користувачів до різних сутностей';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `debt_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `debt_payments` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `driver_debt_plan_id` bigint unsigned NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `date` date NOT NULL,
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `debt_payments_driver_debt_plan_id_foreign` (`driver_debt_plan_id`),
  KEY `debt_payments_created_by_foreign` (`created_by`),
  CONSTRAINT `debt_payments_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `debt_payments_driver_debt_plan_id_foreign` FOREIGN KEY (`driver_debt_plan_id`) REFERENCES `driver_debt_plans` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `documents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `documents` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `documentable_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `documentable_id` bigint unsigned NOT NULL,
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `issuer` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `issue_date` date DEFAULT NULL,
  `expiry_date` date DEFAULT NULL,
  `cost` decimal(10,2) DEFAULT NULL,
  `status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `notes` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `meta_data` json DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `documents_park_id_foreign` (`park_id`),
  KEY `documents_documentable_type_documentable_id_index` (`documentable_type`,`documentable_id`),
  KEY `documents_created_by_foreign` (`created_by`),
  CONSTRAINT `documents_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `documents_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `driver_copies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `driver_copies` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `source_driver_id` bigint unsigned NOT NULL,
  `new_driver_id` bigint unsigned NOT NULL,
  `from_park_id` bigint unsigned NOT NULL,
  `to_park_id` bigint unsigned NOT NULL,
  `copied_by` bigint unsigned NOT NULL,
  `copied_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `options` json DEFAULT NULL COMMENT 'Налаштування копіювання (phone, telegram, uklon тощо)',
  `skipped_fields` json DEFAULT NULL COMMENT 'Поля, пропущені через конфлікти при force-копіюванні',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `driver_copies_copied_by_foreign` (`copied_by`),
  KEY `driver_copies_source_driver_id_index` (`source_driver_id`),
  KEY `driver_copies_new_driver_id_index` (`new_driver_id`),
  KEY `driver_copies_from_park_id_copied_at_index` (`from_park_id`,`copied_at`),
  KEY `driver_copies_to_park_id_copied_at_index` (`to_park_id`,`copied_at`),
  CONSTRAINT `driver_copies_copied_by_foreign` FOREIGN KEY (`copied_by`) REFERENCES `users` (`id`),
  CONSTRAINT `driver_copies_from_park_id_foreign` FOREIGN KEY (`from_park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `driver_copies_new_driver_id_foreign` FOREIGN KEY (`new_driver_id`) REFERENCES `drivers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `driver_copies_source_driver_id_foreign` FOREIGN KEY (`source_driver_id`) REFERENCES `drivers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `driver_copies_to_park_id_foreign` FOREIGN KEY (`to_park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `driver_debt_plans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `driver_debt_plans` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `driver_id` bigint unsigned NOT NULL,
  `vehicle_id` bigint unsigned DEFAULT NULL,
  `total_amount` decimal(10,2) NOT NULL COMMENT 'Загальна сума боргу',
  `paid_amount` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT 'Скільки вже погашено',
  `installment_amount` decimal(10,2) NOT NULL COMMENT 'Сума регулярного платежу',
  `frequency` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'weekly' COMMENT 'Частота списання: daily, weekly, monthly, manual',
  `status` enum('active','paused','completed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `next_payment_date` date DEFAULT NULL COMMENT 'Дата наступного списання',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci COMMENT 'Причина виникнення боргу',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `driver_debt_plans_park_id_foreign` (`park_id`),
  KEY `driver_debt_plans_driver_id_foreign` (`driver_id`),
  KEY `driver_debt_plans_vehicle_id_foreign` (`vehicle_id`),
  KEY `driver_debt_plans_created_by_foreign` (`created_by`),
  CONSTRAINT `driver_debt_plans_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `driver_debt_plans_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `driver_debt_plans_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `driver_debt_plans_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `driver_deposits`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `driver_deposits` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `driver_id` bigint unsigned NOT NULL,
  `type` enum('deposit','refund') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'deposit — внесено водієм, refund — повернено водію',
  `amount` decimal(10,2) NOT NULL COMMENT 'Завжди додатна, напрям визначає type',
  `date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Дата та час факту',
  `comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `driver_deposits_driver_id_foreign` (`driver_id`),
  KEY `driver_deposits_created_by_foreign` (`created_by`),
  KEY `driver_deposits_park_id_driver_id_date_index` (`park_id`,`driver_id`,`date`),
  CONSTRAINT `driver_deposits_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `driver_deposits_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `driver_deposits_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `driver_expenses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `driver_expenses` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `vehicle_id` bigint unsigned DEFAULT NULL,
  `driver_id` bigint unsigned DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL COMMENT 'Сума витрати',
  `date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Дата та час витрати',
  `notes` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci COMMENT 'Опис витрати (наприклад, лампочка, антифриз)',
  `created_by` bigint unsigned DEFAULT NULL,
  `approved_at` timestamp NULL DEFAULT NULL,
  `approved_by` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `driver_expenses_created_by_foreign` (`created_by`),
  KEY `driver_expenses_park_id_date_index` (`park_id`,`date`),
  KEY `driver_expenses_vehicle_id_date_index` (`vehicle_id`,`date`),
  KEY `driver_expenses_driver_id_date_index` (`driver_id`,`date`),
  KEY `driver_expenses_approved_by_foreign` (`approved_by`),
  CONSTRAINT `driver_expenses_approved_by_foreign` FOREIGN KEY (`approved_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `driver_expenses_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `driver_expenses_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `driver_expenses_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `driver_expenses_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `driver_financial_schemes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `driver_financial_schemes` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `weekly_plan_amount` decimal(10,2) NOT NULL DEFAULT '0.00',
  `driver_base_percent` decimal(5,2) NOT NULL DEFAULT '50.00',
  `driver_bonus_percent` decimal(5,2) NOT NULL DEFAULT '50.00',
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `driver_financial_schemes_park_id_foreign` (`park_id`),
  CONSTRAINT `driver_financial_schemes_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `driver_identities`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `driver_identities` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `first_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `middle_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `license_number` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `license_category` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `license_issued_at` date DEFAULT NULL,
  `license_expires_at` date DEFAULT NULL,
  `experience_years` int DEFAULT NULL,
  `tin_number` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `telegram_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `relatives_contacts` json DEFAULT NULL,
  `registration_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `residential_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `avatar_path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Шлях до файлу аватара в storage',
  `avatar_url` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Повне URL посилання на аватар',
  `avatar_uploaded_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `driver_identities_phone_unique` (`phone`),
  UNIQUE KEY `driver_identities_license_number_unique` (`license_number`),
  UNIQUE KEY `driver_identities_telegram_id_unique` (`telegram_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Ідентичність водія як людини, незалежна від парку (див. docs/driver-identity-split-migration.md)';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `driver_payout_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `driver_payout_records` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned DEFAULT NULL,
  `driver_id` bigint unsigned NOT NULL,
  `transaction_id` bigint unsigned DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL COMMENT 'Знакова: + видано водію, − отримано від водія',
  `paid_at` datetime NOT NULL COMMENT 'Момент фактичної передачі коштів',
  `comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `calculation_snapshot` json DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL COMMENT 'Хто зафіксував запис',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `driver_payout_records_driver_id_foreign` (`driver_id`),
  KEY `driver_payout_records_created_by_foreign` (`created_by`),
  KEY `driver_payout_records_park_driver_paid_at_index` (`park_id`,`driver_id`,`paid_at`),
  KEY `driver_payout_records_transaction_id_foreign` (`transaction_id`),
  CONSTRAINT `driver_payout_records_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `driver_payout_records_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `driver_payout_records_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `driver_payout_records_transaction_id_foreign` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `driver_profiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `driver_profiles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `license_number` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `license_category` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `license_issued_at` date DEFAULT NULL,
  `license_expires_at` date DEFAULT NULL,
  `experience_years` int DEFAULT NULL,
  `relatives_contacts` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `driver_profiles_user_id_unique` (`user_id`),
  UNIQUE KEY `driver_profiles_license_number_unique` (`license_number`),
  CONSTRAINT `driver_profiles_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `driver_push_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `driver_push_tokens` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `driver_id` bigint unsigned DEFAULT NULL,
  `token` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `platform` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'android | ios',
  `geo_permission` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `camera_permission` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `push_permission` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `failure_count` tinyint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `driver_push_tokens_token_unique` (`token`),
  KEY `driver_push_tokens_driver_id_foreign` (`driver_id`),
  KEY `driver_push_tokens_park_id_driver_id_index` (`park_id`,`driver_id`),
  KEY `driver_push_tokens_updated_at_index` (`updated_at`),
  KEY `driver_push_tokens_user_id_foreign` (`user_id`),
  KEY `driver_push_tokens_park_id_user_id_index` (`park_id`,`user_id`),
  CONSTRAINT `driver_push_tokens_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `driver_push_tokens_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `driver_push_tokens_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `driver_schedule_slots`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `driver_schedule_slots` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL COMMENT 'ID парку',
  `vehicle_id` bigint unsigned NOT NULL COMMENT 'ID автомобіля',
  `driver_id` bigint unsigned DEFAULT NULL,
  `date` date NOT NULL COMMENT 'Дата слоту',
  `shift` int NOT NULL,
  `notes` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci COMMENT 'Примітки до слоту',
  `created_by_user_id` bigint unsigned NOT NULL COMMENT 'Хто створив слот',
  `updated_by_user_id` bigint unsigned DEFAULT NULL COMMENT 'Хто останній оновив слот',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'shift',
  PRIMARY KEY (`id`),
  UNIQUE KEY `driver_schedule_slots_unique_slot` (`park_id`,`vehicle_id`,`date`,`shift`),
  UNIQUE KEY `unique_driver_schedule_slot` (`park_id`,`driver_id`,`date`,`shift`),
  KEY `driver_schedule_slots_created_by_user_id_foreign` (`created_by_user_id`),
  KEY `driver_schedule_slots_updated_by_user_id_foreign` (`updated_by_user_id`),
  KEY `idx_park_date` (`park_id`,`date`),
  KEY `idx_vehicle_date` (`vehicle_id`,`date`),
  KEY `idx_driver_date` (`driver_id`,`date`),
  KEY `idx_date` (`date`),
  KEY `idx_shift` (`shift`),
  CONSTRAINT `driver_schedule_slots_created_by_user_id_foreign` FOREIGN KEY (`created_by_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `driver_schedule_slots_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `driver_schedule_slots_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `driver_schedule_slots_updated_by_user_id_foreign` FOREIGN KEY (`updated_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `driver_schedule_slots_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC COMMENT='Графік роботи водіїв (планування змін)';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `drivers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `drivers` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned DEFAULT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `driver_identity_id` bigint unsigned DEFAULT NULL,
  `driver_financial_scheme_id` bigint unsigned DEFAULT NULL,
  `uklon_id` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `uklon_raw_data` json DEFAULT NULL COMMENT 'Дані водія з Uklon API на момент прив''язки',
  `first_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `last_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `middle_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('active','inactive','new','candidate') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'active',
  `license_number` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `license_category` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin,
  `license_issued_at` date DEFAULT NULL,
  `license_expires_at` date DEFAULT NULL,
  `experience_years` int DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `rating` decimal(3,1) NOT NULL DEFAULT '0.0',
  `total_trips` int NOT NULL DEFAULT '0',
  `total_distance` bigint NOT NULL DEFAULT '0',
  `hire_date` timestamp NULL DEFAULT NULL,
  `employed_from` timestamp NULL DEFAULT NULL,
  `signal_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `telegram_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `telegram_connection_token` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `telegram_token_expires_at` timestamp NULL DEFAULT NULL,
  `telegram_connected_at` timestamp NULL DEFAULT NULL,
  `tin_number` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `karma_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin,
  `completed_orders` int NOT NULL DEFAULT '0',
  `rejected_orders` int NOT NULL DEFAULT '0',
  `canceled_orders` int NOT NULL DEFAULT '0',
  `restrictions` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin,
  `access_settings` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin,
  `current_vehicle_id` bigint unsigned DEFAULT NULL,
  `notes` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `color` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `relatives_contacts` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `registration_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `residential_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `avatar_path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Шлях до файлу аватара в storage',
  `avatar_url` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Повне URL посилання на аватар',
  `avatar_uploaded_at` timestamp NULL DEFAULT NULL COMMENT 'Дата завантаження аватара',
  PRIMARY KEY (`id`),
  UNIQUE KEY `drivers_park_id_phone_unique` (`park_id`,`phone`),
  UNIQUE KEY `drivers_park_id_license_number_unique` (`park_id`,`license_number`),
  UNIQUE KEY `drivers_park_id_telegram_id_unique` (`park_id`,`telegram_id`),
  UNIQUE KEY `drivers_park_id_telegram_connection_token_unique` (`park_id`,`telegram_connection_token`),
  UNIQUE KEY `drivers_park_id_uklon_id_unique` (`park_id`,`uklon_id`),
  KEY `drivers_status_is_active_index` (`status`),
  KEY `drivers_phone_index` (`phone`),
  KEY `drivers_license_number_index` (`license_number`),
  KEY `drivers_rating_index` (`rating`),
  KEY `drivers_hire_date_index` (`hire_date`),
  KEY `drivers_telegram_id_index` (`telegram_id`),
  KEY `idx_drivers_avatar_path` (`avatar_path`),
  KEY `idx_drivers_avatar_uploaded_at` (`avatar_uploaded_at`),
  KEY `drivers_driver_financial_scheme_id_foreign` (`driver_financial_scheme_id`),
  KEY `drivers_driver_identity_id_index` (`driver_identity_id`),
  KEY `drivers_user_id_index` (`user_id`),
  CONSTRAINT `drivers_driver_financial_scheme_id_foreign` FOREIGN KEY (`driver_financial_scheme_id`) REFERENCES `driver_financial_schemes` (`id`) ON DELETE SET NULL,
  CONSTRAINT `drivers_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Таблиця водіїв з підтримкою аватарів';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `failed_jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `failed_jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `files`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `files` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `original_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Оригінальна назва файлу',
  `stored_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Назва файлу в сховищі',
  `path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Повний шлях до файлу',
  `size` bigint unsigned NOT NULL COMMENT 'Розмір файлу в байтах',
  `mime_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'MIME тип файлу',
  `file_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `access_token` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Токен для доступу до файлу',
  `fileable_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Тип сутності (User, Driver, Vehicle)',
  `fileable_id` bigint unsigned DEFAULT NULL COMMENT 'ID сутності',
  `uploaded_by` bigint unsigned NOT NULL COMMENT 'ID користувача який завантажив',
  `park_id` bigint unsigned DEFAULT NULL COMMENT 'ID парку',
  `xata_copied_at` timestamp NULL DEFAULT NULL,
  `xata_copy_error` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `access_token` (`access_token`),
  KEY `files_fileable_type_fileable_id_index` (`fileable_type`,`fileable_id`),
  KEY `files_access_token_index` (`access_token`),
  KEY `files_uploaded_by_foreign` (`uploaded_by`),
  KEY `files_park_id_foreign` (`park_id`),
  KEY `files_file_type_index` (`file_type`),
  KEY `files_xata_copied_at_index` (`xata_copied_at`),
  CONSTRAINT `files_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `files_uploaded_by_foreign` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `fuel_refuelings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `fuel_refuelings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `vehicle_id` bigint unsigned NOT NULL,
  `driver_id` bigint unsigned DEFAULT NULL,
  `fuel_type` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'App\\Enums\\FuelType — вид палива цієї заправки',
  `volume_liters` decimal(8,2) NOT NULL COMMENT 'Обсяг заправки, л',
  `cost` decimal(10,2) DEFAULT NULL,
  `mileage` int unsigned DEFAULT NULL COMMENT 'Пробіг на момент заправки (якщо відомий)',
  `date` timestamp NOT NULL COMMENT 'Дата та час заправки',
  `source` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'app',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fuel_refuelings_created_by_foreign` (`created_by`),
  KEY `fuel_refuelings_park_id_date_index` (`park_id`,`date`),
  KEY `fuel_refuelings_vehicle_id_date_index` (`vehicle_id`,`date`),
  KEY `fuel_refuelings_driver_id_date_index` (`driver_id`,`date`),
  CONSTRAINT `fuel_refuelings_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fuel_refuelings_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fuel_refuelings_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fuel_refuelings_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `import_batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `import_batches` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('pending','processing','completed','failed','partial') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `total_rows` int NOT NULL DEFAULT '0',
  `imported_count` int NOT NULL DEFAULT '0',
  `failed_count` int NOT NULL DEFAULT '0',
  `errors` json DEFAULT NULL,
  `details` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `import_batches_park_id_foreign` (`park_id`),
  KEY `import_batches_user_id_foreign` (`user_id`),
  CONSTRAINT `import_batches_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `import_batches_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `info_sections`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `info_sections` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned DEFAULT NULL,
  `key` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `icon` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'informationCircleOutline',
  `color` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'primary',
  `content_type` enum('steps','list','emergency_contacts') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `content` json NOT NULL,
  `sort_order` smallint unsigned NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `info_sections_park_id_key_unique` (`park_id`,`key`),
  CONSTRAINT `info_sections_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `insurance_policies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `insurance_policies` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `vehicle_id` bigint unsigned NOT NULL,
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Назва страхової компанії',
  `policy_number` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Номер полісу',
  `type` enum('osago','kasko') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'osago' COMMENT 'Тип страхування',
  `start_date` date NOT NULL COMMENT 'Дата початку дії',
  `end_date` date NOT NULL COMMENT 'Дата закінчення дії',
  `cost` decimal(10,2) DEFAULT NULL COMMENT 'Вартість',
  `notes` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `status` enum('active','expired','pending') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `insurance_policies_park_id_foreign` (`park_id`),
  KEY `insurance_policies_vehicle_id_foreign` (`vehicle_id`),
  KEY `insurance_policies_end_date_index` (`end_date`),
  CONSTRAINT `insurance_policies_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `insurance_policies_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `issue_reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `issue_reports` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `vehicle_id` bigint unsigned NOT NULL,
  `reported_by_driver_id` bigint unsigned DEFAULT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `park_id` bigint unsigned NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('new','needs_info','created_task','rejected','resolvedImmediately','resolvedViaTask') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'new',
  `reported_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `resolved_at` timestamp NULL DEFAULT NULL,
  `resolved_by_user_id` bigint unsigned DEFAULT NULL,
  `status_comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `maintenance_record_id` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `task_id` bigint unsigned DEFAULT NULL,
  `telegram_message_id` bigint DEFAULT NULL COMMENT 'ID повідомлення водія',
  `telegram_chat_id` bigint DEFAULT NULL COMMENT 'ID чату водія',
  `bot_response_message_id` bigint DEFAULT NULL COMMENT 'ID відповіді бота',
  PRIMARY KEY (`id`),
  KEY `vehicle_problems_user_id_foreign` (`user_id`),
  KEY `vehicle_problems_vehicle_id_reported_at_index` (`vehicle_id`,`reported_at`),
  KEY `vehicle_problems_reported_by_driver_id_reported_at_index` (`reported_by_driver_id`,`reported_at`),
  KEY `vehicle_problems_park_id_reported_at_index` (`park_id`,`reported_at`),
  KEY `vehicle_problems_resolved_by_user_id_foreign` (`resolved_by_user_id`),
  KEY `vehicle_problems_maintenance_record_id_foreign` (`maintenance_record_id`),
  KEY `vehicle_problems_status_priority_index` (`status`),
  KEY `vehicle_problems_vehicle_id_status_index` (`vehicle_id`,`status`),
  KEY `vehicle_problems_resolved_at_index` (`resolved_at`),
  KEY `issue_reports_task_id_foreign` (`task_id`),
  KEY `ir_tg_msg_chat_idx` (`telegram_message_id`,`telegram_chat_id`),
  CONSTRAINT `issue_reports_task_id_foreign` FOREIGN KEY (`task_id`) REFERENCES `tasks` (`id`) ON DELETE SET NULL,
  CONSTRAINT `vehicle_problems_maintenance_record_id_foreign` FOREIGN KEY (`maintenance_record_id`) REFERENCES `vehicle_maintenance_records` (`id`) ON DELETE SET NULL,
  CONSTRAINT `vehicle_problems_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_problems_reported_by_driver_id_foreign` FOREIGN KEY (`reported_by_driver_id`) REFERENCES `drivers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_problems_resolved_by_user_id_foreign` FOREIGN KEY (`resolved_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `vehicle_problems_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_problems_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `leads`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `leads` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `message` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'general',
  `status` enum('new','processed','spam') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'new',
  `ip` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `leads_email_index` (`email`),
  KEY `leads_type_index` (`type`),
  KEY `leads_status_index` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `maintenance_schedules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `maintenance_schedules` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `parent_id` bigint unsigned DEFAULT NULL COMMENT 'ID батьківського (системного) регламенту',
  `park_id` bigint unsigned DEFAULT NULL,
  `work_type` enum('maintenance','repair') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'maintenance' COMMENT 'Тип роботи: регламентна або ремонтна',
  `maintenance_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Тип регламентної роботи',
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Назва регламентної роботи',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci COMMENT 'Опис роботи',
  `interval_km` int unsigned DEFAULT NULL,
  `remind_before_km` int DEFAULT NULL,
  `vehicle_type` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `interval_year` tinyint unsigned DEFAULT NULL,
  `remind_before_days` int DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1' COMMENT 'Чи активний регламент',
  `priority` tinyint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `maintenance_schedules_park_id_maintenance_type_unique` (`park_id`,`maintenance_type`),
  KEY `maintenance_schedules_is_active_priority_index` (`is_active`,`priority`),
  KEY `maintenance_schedules_maintenance_type_index` (`maintenance_type`),
  KEY `maintenance_schedules_work_type_active_index` (`work_type`,`is_active`),
  KEY `maintenance_schedules_parent_id_foreign` (`parent_id`),
  CONSTRAINT `maintenance_schedules_parent_id_foreign` FOREIGN KEY (`parent_id`) REFERENCES `maintenance_schedules` (`id`) ON DELETE SET NULL,
  CONSTRAINT `maintenance_schedules_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `manual_trips`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `manual_trips` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `vehicle_id` bigint unsigned NOT NULL,
  `driver_id` bigint unsigned DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL COMMENT 'Сума поїздки',
  `distance` decimal(8,2) DEFAULT NULL COMMENT 'Пробіг у км',
  `date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Дата та час поїздки',
  `notes` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci COMMENT 'Коментар',
  `source` enum('app','bot','web') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'web' COMMENT 'Джерело запису: app — мобільний додаток, bot — Telegram-бот, web — веб-адмінка',
  `telegram_message_id` bigint DEFAULT NULL COMMENT 'ID повідомлення водія',
  `telegram_chat_id` bigint DEFAULT NULL COMMENT 'ID чату водія',
  `bot_response_message_id` bigint DEFAULT NULL COMMENT 'ID відповіді бота',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `manual_trips_created_by_foreign` (`created_by`),
  KEY `manual_trips_park_id_date_index` (`park_id`,`date`),
  KEY `manual_trips_vehicle_id_date_index` (`vehicle_id`,`date`),
  KEY `manual_trips_driver_id_date_index` (`driver_id`,`date`),
  KEY `manual_trips_telegram_message_id_telegram_chat_id_index` (`telegram_message_id`,`telegram_chat_id`),
  CONSTRAINT `manual_trips_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `manual_trips_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `manual_trips_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `manual_trips_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `model_has_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `model_has_permissions` (
  `permission_id` bigint unsigned NOT NULL,
  `model_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint unsigned NOT NULL,
  `park_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`park_id`,`permission_id`,`model_id`,`model_type`),
  KEY `model_has_permissions_model_id_model_type_index` (`model_id`,`model_type`),
  KEY `model_has_permissions_permission_id_foreign` (`permission_id`),
  KEY `model_has_permissions_team_foreign_key_index` (`park_id`),
  CONSTRAINT `model_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `model_has_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `model_has_roles` (
  `role_id` bigint unsigned NOT NULL,
  `model_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint unsigned NOT NULL,
  `park_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`park_id`,`role_id`,`model_id`,`model_type`),
  KEY `model_has_roles_model_id_model_type_index` (`model_id`,`model_type`),
  KEY `model_has_roles_role_id_foreign` (`role_id`),
  KEY `model_has_roles_team_foreign_key_index` (`park_id`),
  CONSTRAINT `model_has_roles_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `id` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `notifiable_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `notifiable_id` bigint unsigned NOT NULL,
  `data` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `notifications_notifiable_type_notifiable_id_index` (`notifiable_type`,`notifiable_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `park_contacts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `park_contacts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `label` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `telegram` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sort_order` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `park_contacts_park_id_foreign` (`park_id`),
  CONSTRAINT `park_contacts_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `park_financial_histories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `park_financial_histories` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `valid_from` date NOT NULL,
  `uklon_commission_percent` decimal(5,2) NOT NULL DEFAULT '18.00',
  `driver_base_profit_percent` decimal(5,2) NOT NULL DEFAULT '65.00',
  `min_park_daily_income` decimal(10,2) NOT NULL DEFAULT '1200.00',
  `vehicle_monthly_trip_norm` int NOT NULL DEFAULT '700',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `park_financial_histories_park_id_valid_from_valid_to_index` (`park_id`,`valid_from`),
  CONSTRAINT `park_financial_histories_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `park_news`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `park_news` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `published_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `park_news_park_id_slug_unique` (`park_id`,`slug`),
  KEY `park_news_park_id_is_active_index` (`park_id`,`is_active`),
  CONSTRAINT `park_news_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `parks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `parks` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Назва автопарку клієнта',
  `slug` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Унікальний URL-ідентифікатор для публічної сторінки',
  `status` enum('active','inactive','suspended') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `subscription_plan_id` bigint unsigned DEFAULT NULL,
  `subscription_expires_at` timestamp NULL DEFAULT NULL,
  `is_system` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Прапор системного парку (Super Admin)',
  `registration_token` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `driver_join_code` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `uklon_settings` json DEFAULT NULL COMMENT 'Налаштування інтеграції з Uklon (client_id, secret, park_id)',
  `telegram_settings` json DEFAULT NULL COMMENT 'Налаштування інтеграції з Telegram',
  `finance_settings` json DEFAULT NULL,
  `landing_settings` json DEFAULT NULL COMMENT 'Налаштування публічної сторінки (тексти, кольори, контакти)',
  PRIMARY KEY (`id`),
  UNIQUE KEY `registration_token` (`registration_token`),
  UNIQUE KEY `parks_slug_unique` (`slug`),
  UNIQUE KEY `parks_driver_join_code_unique` (`driver_join_code`),
  KEY `parks_subscription_plan_id_foreign` (`subscription_plan_id`),
  CONSTRAINT `parks_subscription_plan_id_foreign` FOREIGN KEY (`subscription_plan_id`) REFERENCES `subscription_plans` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `password_reset_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `performance_normatives`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_normatives` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `daily_revenue_target` decimal(10,2) DEFAULT NULL,
  `weekly_revenue_target` decimal(10,2) DEFAULT NULL,
  `monthly_revenue_target` decimal(10,2) DEFAULT NULL,
  `daily_trips_target` int DEFAULT NULL,
  `weekly_trips_target` int DEFAULT NULL,
  `monthly_trips_target` int DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `performance_normatives_park_id_foreign` (`park_id`),
  CONSTRAINT `performance_normatives_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `permissions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `guard_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `permissions_name_guard_name_unique` (`name`,`guard_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `personal_access_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal_access_tokens` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint unsigned NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `push_notification_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `push_notification_logs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `driver_id` bigint unsigned DEFAULT NULL,
  `token` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `platform` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `body` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `data` json DEFAULT NULL,
  `status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'success',
  `error_message` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `sent_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `push_notification_logs_driver_id_foreign` (`driver_id`),
  KEY `push_notification_logs_park_id_type_sent_at_index` (`park_id`,`type`,`sent_at`),
  KEY `push_notification_logs_type_index` (`type`),
  CONSTRAINT `push_notification_logs_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `push_notification_logs_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `role_has_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_has_permissions` (
  `permission_id` bigint unsigned NOT NULL,
  `role_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`permission_id`,`role_id`),
  KEY `role_has_permissions_role_id_foreign` (`role_id`),
  CONSTRAINT `role_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `role_has_permissions_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned DEFAULT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `guard_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `roles_park_id_name_guard_name_unique` (`park_id`,`name`,`guard_name`),
  KEY `roles_team_foreign_key_index` (`park_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `sos_alerts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sos_alerts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `driver_id` bigint unsigned NOT NULL,
  `vehicle_id` bigint unsigned DEFAULT NULL,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `accuracy` double(8,2) DEFAULT NULL COMMENT 'Точність геолокації в метрах',
  `status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active' COMMENT 'active | resolved',
  `resolved_at` timestamp NULL DEFAULT NULL,
  `push_log` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `sos_alerts_vehicle_id_foreign` (`vehicle_id`),
  KEY `sos_alerts_park_id_status_index` (`park_id`,`status`),
  KEY `sos_alerts_driver_id_status_index` (`driver_id`,`status`),
  CONSTRAINT `sos_alerts_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `sos_alerts_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `sos_alerts_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `subscription_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `subscription_logs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `subscription_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `channel` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `destination` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'success',
  `error_message` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `sent_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `subscription_logs_user_id_foreign` (`user_id`),
  KEY `subscription_logs_park_id_subscription_type_sent_at_index` (`park_id`,`subscription_type`,`sent_at`),
  KEY `subscription_logs_subscription_type_index` (`subscription_type`),
  KEY `subscription_logs_channel_index` (`channel`),
  CONSTRAINT `subscription_logs_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `subscription_logs_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `subscription_plans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `subscription_plans` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `price_monthly` decimal(10,2) DEFAULT NULL,
  `price_yearly` decimal(10,2) DEFAULT NULL,
  `price_per_car` decimal(10,2) NOT NULL DEFAULT '0.00',
  `currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'UAH',
  `status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `subscription_plans_slug_unique` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `sync_deletions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sync_deletions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `entity` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `entity_id` bigint unsigned NOT NULL,
  `park_id` bigint unsigned DEFAULT NULL,
  `driver_id` bigint unsigned DEFAULT NULL,
  `vehicle_id` bigint unsigned DEFAULT NULL,
  `deleted_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sync_deletions_lookup` (`entity`,`park_id`,`driver_id`,`deleted_at`),
  KEY `sync_deletions_deleted_at_index` (`deleted_at`),
  KEY `sync_deletions_vehicle_lookup` (`entity`,`park_id`,`vehicle_id`,`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `taggables`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `taggables` (
  `tag_id` bigint unsigned NOT NULL,
  `taggable_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `taggable_id` bigint unsigned NOT NULL,
  UNIQUE KEY `taggables_tag_id_taggable_id_taggable_type_unique` (`tag_id`,`taggable_id`,`taggable_type`),
  KEY `taggables_taggable_type_taggable_id_index` (`taggable_type`,`taggable_id`),
  CONSTRAINT `taggables_tag_id_foreign` FOREIGN KEY (`tag_id`) REFERENCES `tags` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tags` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `color` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '#3B82F6',
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `park_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `tags_park_id_type_name_unique` (`park_id`,`type`,`name`),
  KEY `tags_type_index` (`type`),
  CONSTRAINT `tags_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `tasks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tasks` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `vehicle_id` bigint unsigned DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `description` text,
  `status` enum('open','in_progress','completed','cancelled') DEFAULT 'open',
  `priority` enum('low','medium','high','critical') DEFAULT 'medium',
  `assigned_to_user_id` bigint unsigned DEFAULT NULL,
  `created_by_user_id` bigint unsigned NOT NULL,
  `completed_by_user_id` bigint unsigned DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `park_id` (`park_id`),
  KEY `vehicle_id` (`vehicle_id`),
  KEY `assigned_to_user_id` (`assigned_to_user_id`),
  KEY `created_by_user_id` (`created_by_user_id`),
  KEY `completed_by_user_id` (`completed_by_user_id`),
  CONSTRAINT `tasks_ibfk_1` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `tasks_ibfk_2` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `tasks_ibfk_3` FOREIGN KEY (`assigned_to_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `tasks_ibfk_4` FOREIGN KEY (`created_by_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `tasks_ibfk_5` FOREIGN KEY (`completed_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `telegram_message_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `telegram_message_logs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `update_id` bigint unsigned NOT NULL COMMENT 'Telegram Update ID',
  `message_id` bigint DEFAULT NULL COMMENT 'Telegram Message ID',
  `chat_id` bigint DEFAULT NULL COMMENT 'Telegram Chat ID',
  `from_id` bigint DEFAULT NULL COMMENT 'Telegram User ID (sender)',
  `username` varchar(255) DEFAULT NULL,
  `first_name` varchar(255) DEFAULT NULL,
  `last_name` varchar(255) DEFAULT NULL,
  `text` text,
  `message_date` timestamp NULL DEFAULT NULL,
  `processed` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Чи було повідомлення повністю оброблено',
  `processed_type` varchar(255) DEFAULT NULL COMMENT 'Тип розпізнаної дії (e.g., assignment, unassignment)',
  `processed_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT 'Деталі розпізнавання та обробки',
  `result_message` text COMMENT 'Повідомлення про результат обробки (успіх/помилка)',
  `is_critical_error` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Чи була помилка критичною (на рівні коду)',
  `error_details` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT 'Деталі критичної помилки (наприклад, стектрейс)',
  `response_to_chat_id` bigint DEFAULT NULL COMMENT 'ID чату, куди була надіслана відповідь/реакція',
  `response_message_id` bigint DEFAULT NULL COMMENT 'ID повідомлення відповіді/реакції',
  `response_text` text COMMENT 'Текст прямого повідомлення, надісланого користувачу',
  `response_emoji` varchar(255) DEFAULT NULL COMMENT 'Емодзі, використаний для реакції',
  `response_details` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT 'Деталі відповіді (наприклад, повна відповідь API)',
  `vehicle_id` bigint unsigned DEFAULT NULL,
  `driver_id` bigint unsigned DEFAULT NULL,
  `park_id` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `telegram_message_logs_update_id_unique` (`update_id`),
  KEY `telegram_message_logs_driver_id_foreign` (`driver_id`),
  KEY `telegram_message_logs_park_id_foreign` (`park_id`),
  KEY `telegram_message_logs_vehicle_id_foreign` (`vehicle_id`),
  CONSTRAINT `telegram_message_logs_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `telegram_message_logs_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE SET NULL,
  CONSTRAINT `telegram_message_logs_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `transactions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `amount` decimal(12,2) NOT NULL COMMENT 'Сума транзакції (від’ємна для витрат)',
  `type` enum('income','expense') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'expense',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `payable_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `payable_id` bigint unsigned DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL COMMENT 'Хто створив запис',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `transactions_park_id_foreign` (`park_id`),
  KEY `transactions_payable_index` (`payable_type`,`payable_id`),
  CONSTRAINT `transactions_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `uklon_branding_bonuses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `uklon_branding_bonuses` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `calculation_item_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `calculation_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `vehicle_id` bigint unsigned DEFAULT NULL,
  `uklon_vehicle_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `driver_id` bigint unsigned DEFAULT NULL,
  `uklon_driver_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL,
  `currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'UAH',
  `total_trips` int NOT NULL DEFAULT '0',
  `rating` decimal(3,2) DEFAULT NULL,
  `cancellation_rate` decimal(5,2) DEFAULT NULL,
  `period_from` timestamp NULL DEFAULT NULL,
  `period_to` timestamp NULL DEFAULT NULL,
  `raw_data` json DEFAULT NULL,
  `data_hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uklon_branding_bonuses_calculation_item_id_unique` (`calculation_item_id`),
  KEY `uklon_branding_bonuses_park_id_foreign` (`park_id`),
  KEY `uklon_branding_bonuses_vehicle_id_foreign` (`vehicle_id`),
  KEY `uklon_branding_bonuses_driver_id_foreign` (`driver_id`),
  KEY `uklon_branding_bonuses_calculation_id_index` (`calculation_id`),
  KEY `uklon_branding_bonuses_uklon_vehicle_id_index` (`uklon_vehicle_id`),
  KEY `uklon_branding_bonuses_uklon_driver_id_index` (`uklon_driver_id`),
  KEY `uklon_branding_bonuses_data_hash_index` (`data_hash`),
  CONSTRAINT `uklon_branding_bonuses_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `uklon_branding_bonuses_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `uklon_branding_bonuses_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `uklon_drivers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `uklon_drivers` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned DEFAULT NULL COMMENT 'ID парку в нашій системі',
  `uklon_id` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Uklon Driver UUID',
  `driver_id` bigint unsigned DEFAULT NULL COMMENT 'ID водія в нашій системі',
  `first_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `last_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `signal` int DEFAULT NULL COMMENT 'Позивний',
  `rating` double(8,2) DEFAULT NULL,
  `balance` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT 'cash_limit.used_amount',
  `limit` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT 'cash_limit.limit',
  `currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'UAH',
  `current_uklon_vehicle_id` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'ID поточного авто в Uklon',
  `current_license_plate` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `raw_data` json DEFAULT NULL COMMENT 'Повний JSON об''єкт водія',
  `data_hash` char(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'MD5 хеш від raw_data для оптимізації оновлень',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uklon_drivers_uklon_id_unique` (`uklon_id`),
  KEY `uklon_drivers_park_id_foreign` (`park_id`),
  KEY `uklon_drivers_driver_id_foreign` (`driver_id`),
  KEY `uklon_drivers_phone_index` (`phone`),
  KEY `uklon_drivers_status_index` (`status`),
  KEY `uklon_drivers_data_hash_index` (`data_hash`),
  CONSTRAINT `uklon_drivers_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `uklon_drivers_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `uklon_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `uklon_orders` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned DEFAULT NULL COMMENT 'ID парку в нашій системі',
  `order_id` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Uklon Order UUID',
  `fleet_id` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Uklon Fleet UUID',
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'completed, canceled, etc.',
  `pickup_time` timestamp NULL DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `accepted_at` timestamp NULL DEFAULT NULL,
  `cost` decimal(10,2) DEFAULT '0.00' COMMENT 'Вартість замовлення',
  `currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'UAH',
  `distance` decimal(8,2) DEFAULT '0.00' COMMENT 'Відстань у км',
  `payment_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'cash, card, apple, google',
  `fee_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'cash, cashless',
  `uklon_driver_id` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Uklon Driver UUID',
  `driver_id` bigint unsigned DEFAULT NULL,
  `uklon_vehicle_id` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Uklon Vehicle UUID',
  `vehicle_id` bigint unsigned DEFAULT NULL,
  `is_corporate_order` tinyint(1) DEFAULT '0',
  `raw_data` json DEFAULT NULL COMMENT 'Повний JSON об''єкт замовлення',
  `data_hash` char(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'MD5 хеш від raw_data для оптимізації оновлень',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `grouped_splits_fee_amount` int NOT NULL DEFAULT '0' COMMENT 'grouped_splits.fee.amount (копійки)',
  `grouped_splits_total_amount` int NOT NULL DEFAULT '0' COMMENT 'grouped_splits.total.amount (копійки)',
  `additional_income_tips_amount` int NOT NULL DEFAULT '0' COMMENT 'additionalIncome.tips.amount (копійки)',
  `additional_income_promo_amount` int NOT NULL DEFAULT '0' COMMENT 'additionalIncome.promo.amount (копійки)',
  `additional_income_compensation_amount` int NOT NULL DEFAULT '0' COMMENT 'additionalIncome.compensation.amount (копійки)',
  `additional_income_idle_amount` int NOT NULL DEFAULT '0' COMMENT 'additionalIncome.idle.amount (копійки)',
  `trip_duration` int DEFAULT NULL COMMENT 'completedAt - pickupTime (seconds)',
  `cancellation_initiator` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Driver, Rider, System',
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_id` (`order_id`),
  UNIQUE KEY `uklon_orders_order_id_unique` (`order_id`),
  KEY `idx_uklon_orders_park_id` (`park_id`),
  KEY `idx_uklon_orders_status` (`status`),
  KEY `idx_uklon_orders_pickup_time` (`pickup_time`),
  KEY `idx_uklon_orders_data_hash` (`data_hash`),
  KEY `fk_uklon_orders_driver_id` (`driver_id`),
  KEY `fk_uklon_orders_vehicle_id` (`vehicle_id`),
  KEY `idx_uklon_orders_uklon_driver_id` (`uklon_driver_id`),
  KEY `idx_uklon_orders_uklon_vehicle_id` (`uklon_vehicle_id`),
  KEY `uklon_orders_cancellation_initiator_index` (`cancellation_initiator`),
  CONSTRAINT `fk_uklon_orders_driver_id` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_uklon_orders_park_id` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_uklon_orders_vehicle_id` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `uklon_vehicles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `uklon_vehicles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned DEFAULT NULL COMMENT 'ID парку в нашій системі',
  `uklon_id` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Uklon Vehicle UUID',
  `vehicle_id` bigint unsigned DEFAULT NULL COMMENT 'ID авто в нашій системі',
  `uklon_driver_id` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Uklon Driver UUID (поточний водій)',
  `driver_id` bigint unsigned DEFAULT NULL COMMENT 'ID водія в нашій системі',
  `license_plate` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `brand` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `model` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `year` smallint DEFAULT NULL,
  `color` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `comfort_level` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `has_branding` tinyint(1) NOT NULL DEFAULT '0',
  `has_priority` tinyint(1) NOT NULL DEFAULT '0',
  `raw_data` json DEFAULT NULL COMMENT 'Повний JSON об''єкт автомобіля',
  `data_hash` char(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'MD5 хеш від raw_data для оптимізації оновлень',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uklon_vehicles_uklon_id_unique` (`uklon_id`),
  KEY `uklon_vehicles_park_id_foreign` (`park_id`),
  KEY `uklon_vehicles_vehicle_id_foreign` (`vehicle_id`),
  KEY `uklon_vehicles_driver_id_foreign` (`driver_id`),
  KEY `uklon_vehicles_uklon_driver_id_index` (`uklon_driver_id`),
  KEY `uklon_vehicles_license_plate_index` (`license_plate`),
  KEY `uklon_vehicles_status_index` (`status`),
  KEY `uklon_vehicles_data_hash_index` (`data_hash`),
  CONSTRAINT `uklon_vehicles_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `uklon_vehicles_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `uklon_vehicles_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned DEFAULT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `first_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `last_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `middle_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `referral_code` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `referred_by_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `referred_by_user_id` bigint unsigned DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `tin_number` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `registration_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `residential_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `avatar_path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `avatar_url` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `avatar_uploaded_at` timestamp NULL DEFAULT NULL,
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_system` tinyint(1) NOT NULL DEFAULT '0',
  `is_protected` tinyint(1) NOT NULL DEFAULT '0',
  `remember_token` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `telegram_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `telegram_connection_token` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `telegram_token_expires_at` timestamp NULL DEFAULT NULL,
  `can_switch_parks` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Чи може користувач перемикатися між парками',
  `settings` json DEFAULT NULL,
  `locale` varchar(5) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deletion_requested_at` timestamp NULL DEFAULT NULL,
  `purge_scheduled_at` timestamp NULL DEFAULT NULL,
  `purged_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_phone_unique` (`phone`),
  UNIQUE KEY `users_email_unique` (`email`),
  UNIQUE KEY `users_referral_code_unique` (`referral_code`),
  KEY `users_telegram_id_index` (`telegram_id`),
  KEY `users_telegram_connection_token_index` (`telegram_connection_token`),
  KEY `users_created_by_foreign` (`created_by`),
  KEY `users_is_system_index` (`is_system`),
  KEY `users_park_id_index` (`park_id`),
  KEY `users_referred_by_user_id_foreign` (`referred_by_user_id`),
  CONSTRAINT `users_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `users_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `users_referred_by_user_id_foreign` FOREIGN KEY (`referred_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicle_assignments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_assignments` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned DEFAULT NULL,
  `driver_id` bigint unsigned NOT NULL,
  `vehicle_id` bigint unsigned NOT NULL,
  `assigned_by_user_id` bigint unsigned NOT NULL,
  `unassigned_by_user_id` bigint unsigned DEFAULT NULL,
  `assigned_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `unassigned_at` timestamp NULL DEFAULT NULL COMMENT 'Коли відв''язано',
  `assignment_reason` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci COMMENT 'Причина призначення',
  `unassignment_reason` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci COMMENT 'Причина відв''язування',
  `assignment_metadata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT 'Додаткові дані (пробіг на момент призначення тощо)',
  `duration_minutes` int DEFAULT NULL COMMENT 'Тривалість роботи в хвилинах',
  `starting_mileage` int DEFAULT NULL COMMENT 'Пробіг на початок',
  `ending_mileage` int DEFAULT NULL COMMENT 'Пробіг на кінець',
  `distance_driven` int DEFAULT NULL COMMENT 'Проїхано кілометрів',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `telegram_message_id` bigint DEFAULT NULL COMMENT 'ID повідомлення водія',
  `telegram_chat_id` bigint DEFAULT NULL COMMENT 'ID чату водія',
  `bot_response_message_id` bigint DEFAULT NULL COMMENT 'ID відповіді бота',
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_active_assignment` (`driver_id`,`vehicle_id`,`assigned_at`),
  KEY `vehicle_assignments_assigned_by_user_id_foreign` (`assigned_by_user_id`),
  KEY `vehicle_assignments_unassigned_by_user_id_foreign` (`unassigned_by_user_id`),
  KEY `vehicle_assignments_driver_id_assigned_at_index` (`driver_id`,`assigned_at`),
  KEY `vehicle_assignments_vehicle_id_assigned_at_index` (`vehicle_id`,`assigned_at`),
  KEY `vehicle_assignments_assigned_at_unassigned_at_index` (`assigned_at`,`unassigned_at`),
  KEY `vehicle_assignments_unassigned_at_index` (`unassigned_at`),
  KEY `vehicle_assignments_park_id_foreign` (`park_id`),
  KEY `va_tg_msg_chat_idx` (`telegram_message_id`,`telegram_chat_id`),
  CONSTRAINT `vehicle_assignments_assigned_by_user_id_foreign` FOREIGN KEY (`assigned_by_user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `vehicle_assignments_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_assignments_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_assignments_unassigned_by_user_id_foreign` FOREIGN KEY (`unassigned_by_user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `vehicle_assignments_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicle_condition_reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_condition_reports` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `vehicle_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `type` enum('general') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'general',
  `status` enum('submitted','reviewed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'submitted',
  `comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `source` enum('web','app') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'web' COMMENT 'Джерело запису: app — мобільний додаток, web — веб-адмінка',
  `reviewed_at` timestamp NULL DEFAULT NULL,
  `reviewed_by_user_id` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `vehicle_condition_reports_vehicle_id_foreign` (`vehicle_id`),
  KEY `vehicle_condition_reports_user_id_foreign` (`user_id`),
  KEY `vehicle_condition_reports_reviewed_by_user_id_foreign` (`reviewed_by_user_id`),
  KEY `vehicle_condition_reports_park_id_vehicle_id_index` (`park_id`,`vehicle_id`),
  KEY `vehicle_condition_reports_park_id_user_id_index` (`park_id`,`user_id`),
  KEY `vehicle_condition_reports_park_id_status_index` (`park_id`,`status`),
  CONSTRAINT `vehicle_condition_reports_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_condition_reports_reviewed_by_user_id_foreign` FOREIGN KEY (`reviewed_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `vehicle_condition_reports_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_condition_reports_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicle_maintenance_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_maintenance_groups` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned DEFAULT NULL,
  `vehicle_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `mileage` int unsigned NOT NULL,
  `performed_at` date DEFAULT NULL,
  `total_cost` decimal(10,2) NOT NULL DEFAULT '0.00',
  `is_manual_cost` tinyint(1) NOT NULL DEFAULT '0',
  `comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `batch_uuid` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('draft','complete') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'complete',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `vehicle_maintenance_groups_park_id_foreign` (`park_id`),
  KEY `vehicle_maintenance_groups_vehicle_id_foreign` (`vehicle_id`),
  KEY `vehicle_maintenance_groups_user_id_foreign` (`user_id`),
  CONSTRAINT `vehicle_maintenance_groups_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_maintenance_groups_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_maintenance_groups_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicle_maintenance_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_maintenance_records` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `maintenance_group_id` bigint unsigned DEFAULT NULL,
  `batch_uuid` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'UUID для групування записів, створених в одній операції',
  `park_id` bigint unsigned DEFAULT NULL,
  `vehicle_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `maintenance_schedule_id` bigint unsigned NOT NULL,
  `mileage` int unsigned NOT NULL,
  `performed_at` date DEFAULT NULL,
  `cost` decimal(10,2) DEFAULT NULL,
  `comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `deleted_by` bigint unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `vehicle_maintenance_records_user_id_foreign` (`user_id`),
  KEY `vehicle_maintenance_records_vehicle_id_maintenance_type_index` (`vehicle_id`),
  KEY `vehicle_maintenance_records_performed_at_index` (`performed_at`),
  KEY `vehicle_maintenance_records_vehicle_id_performed_at_index` (`vehicle_id`,`performed_at`),
  KEY `idx_maintenance_schedule_id` (`maintenance_schedule_id`),
  KEY `vehicle_maintenance_records_park_id_foreign` (`park_id`),
  KEY `vehicle_maintenance_records_batch_uuid_index` (`batch_uuid`),
  KEY `vehicle_maintenance_records_deleted_by_foreign` (`deleted_by`),
  KEY `vehicle_maintenance_records_maintenance_group_id_foreign` (`maintenance_group_id`),
  CONSTRAINT `fk_vehicle_maintenance_records_maintenance_schedule_id` FOREIGN KEY (`maintenance_schedule_id`) REFERENCES `maintenance_schedules` (`id`),
  CONSTRAINT `vehicle_maintenance_records_deleted_by_foreign` FOREIGN KEY (`deleted_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `vehicle_maintenance_records_maintenance_group_id_foreign` FOREIGN KEY (`maintenance_group_id`) REFERENCES `vehicle_maintenance_groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_maintenance_records_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_maintenance_records_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_maintenance_records_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicle_makes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_makes` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `external_id` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `vehicle_makes_name_unique` (`name`),
  UNIQUE KEY `vehicle_makes_slug_unique` (`slug`),
  UNIQUE KEY `vehicle_makes_external_id_unique` (`external_id`),
  KEY `vehicle_makes_name_index` (`name`),
  KEY `vehicle_makes_slug_index` (`slug`),
  KEY `vehicle_makes_is_active_index` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicle_mileage_updates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_mileage_updates` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned DEFAULT NULL,
  `vehicle_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `mileage` int unsigned NOT NULL COMMENT 'Нове значення пробігу',
  `comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci COMMENT 'Коментар до оновлення',
  `reported_by_driver_id` bigint unsigned DEFAULT NULL,
  `reported_at` timestamp NULL DEFAULT NULL COMMENT 'Час коли водій передав показники пробігу',
  `source` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Канал: app (мобільний), bot (Telegram), web (адмінка)',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `telegram_message_id` bigint DEFAULT NULL COMMENT 'ID повідомлення водія',
  `telegram_chat_id` bigint DEFAULT NULL COMMENT 'ID чату водія',
  `bot_response_message_id` bigint DEFAULT NULL COMMENT 'ID відповіді бота',
  PRIMARY KEY (`id`),
  KEY `vehicle_mileage_updates_vehicle_id_created_at_index` (`vehicle_id`,`created_at`),
  KEY `vehicle_mileage_updates_user_id_created_at_index` (`user_id`,`created_at`),
  KEY `vehicle_mileage_updates_reported_by_driver_id_created_at_index` (`reported_by_driver_id`,`created_at`),
  KEY `vehicle_mileage_reported_at_idx` (`vehicle_id`,`reported_at`),
  KEY `vehicle_mileage_updates_park_id_foreign` (`park_id`),
  KEY `vmu_tg_msg_chat_idx` (`telegram_message_id`,`telegram_chat_id`),
  CONSTRAINT `vehicle_mileage_updates_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_mileage_updates_reported_by_driver_id_foreign` FOREIGN KEY (`reported_by_driver_id`) REFERENCES `drivers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `vehicle_mileage_updates_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_mileage_updates_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicle_models`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_models` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `external_id` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `make_id` bigint unsigned NOT NULL,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `vehicle_models_make_id_name_unique` (`make_id`,`name`),
  UNIQUE KEY `vehicle_models_make_id_slug_unique` (`make_id`,`slug`),
  UNIQUE KEY `vehicle_models_external_id_unique` (`external_id`),
  KEY `vehicle_models_name_index` (`name`),
  KEY `vehicle_models_slug_index` (`slug`),
  KEY `vehicle_models_is_active_index` (`is_active`),
  CONSTRAINT `vehicle_models_make_id_foreign` FOREIGN KEY (`make_id`) REFERENCES `vehicle_makes` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicle_options`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_options` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` enum('feature','fuel') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `vehicle_options_name_unique` (`name`),
  UNIQUE KEY `vehicle_options_slug_unique` (`slug`),
  KEY `vehicle_options_type_is_active_index` (`type`,`is_active`),
  KEY `vehicle_options_name_index` (`name`),
  KEY `vehicle_options_slug_index` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicle_qr_scans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_qr_scans` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `vehicle_id` bigint unsigned NOT NULL,
  `park_id` bigint unsigned NOT NULL,
  `ip_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `scanned_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `vehicle_qr_scans_vehicle_id_foreign` (`vehicle_id`),
  KEY `vehicle_qr_scans_park_id_foreign` (`park_id`),
  CONSTRAINT `vehicle_qr_scans_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_qr_scans_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicle_transfers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_transfers` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `vehicle_id` bigint unsigned NOT NULL,
  `target_vehicle_id` bigint unsigned DEFAULT NULL,
  `from_park_id` bigint unsigned NOT NULL,
  `to_park_id` bigint unsigned NOT NULL,
  `transferred_by` bigint unsigned NOT NULL,
  `transferred_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `options` json DEFAULT NULL COMMENT 'Налаштування копіювання (документи, водій тощо)',
  `notes` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `vehicle_transfers_vehicle_id_foreign` (`vehicle_id`),
  KEY `vehicle_transfers_target_vehicle_id_foreign` (`target_vehicle_id`),
  KEY `vehicle_transfers_transferred_by_foreign` (`transferred_by`),
  KEY `vehicle_transfers_from_park_id_transferred_at_index` (`from_park_id`,`transferred_at`),
  KEY `vehicle_transfers_to_park_id_transferred_at_index` (`to_park_id`,`transferred_at`),
  CONSTRAINT `vehicle_transfers_from_park_id_foreign` FOREIGN KEY (`from_park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_transfers_target_vehicle_id_foreign` FOREIGN KEY (`target_vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE SET NULL,
  CONSTRAINT `vehicle_transfers_to_park_id_foreign` FOREIGN KEY (`to_park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_transfers_transferred_by_foreign` FOREIGN KEY (`transferred_by`) REFERENCES `users` (`id`),
  CONSTRAINT `vehicle_transfers_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicle_unavailabilities`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_unavailabilities` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `park_id` bigint unsigned NOT NULL,
  `vehicle_id` bigint unsigned NOT NULL,
  `type` enum('repair','inspection','confiscated') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `reason` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `started_at` datetime NOT NULL,
  `ended_at` datetime DEFAULT NULL,
  `started_by_user_id` bigint unsigned NOT NULL,
  `ended_by_user_id` bigint unsigned DEFAULT NULL,
  `end_notes` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `vehicle_unavailabilities_started_by_user_id_foreign` (`started_by_user_id`),
  KEY `vehicle_unavailabilities_ended_by_user_id_foreign` (`ended_by_user_id`),
  KEY `vehicle_unavailabilities_vehicle_id_index` (`vehicle_id`),
  KEY `vehicle_unavailabilities_vehicle_id_ended_at_index` (`vehicle_id`,`ended_at`),
  KEY `vehicle_unavailabilities_park_id_index` (`park_id`),
  CONSTRAINT `vehicle_unavailabilities_ended_by_user_id_foreign` FOREIGN KEY (`ended_by_user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `vehicle_unavailabilities_started_by_user_id_foreign` FOREIGN KEY (`started_by_user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `vehicle_unavailabilities_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicle_vehicle_option`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_vehicle_option` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `vehicle_id` bigint unsigned NOT NULL,
  `vehicle_option_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `vehicle_vehicle_option_vehicle_id_vehicle_option_id_unique` (`vehicle_id`,`vehicle_option_id`),
  KEY `vehicle_vehicle_option_vehicle_id_index` (`vehicle_id`),
  KEY `vehicle_vehicle_option_vehicle_option_id_index` (`vehicle_option_id`),
  CONSTRAINT `vehicle_vehicle_option_vehicle_id_foreign` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicle_vehicle_option_vehicle_option_id_foreign` FOREIGN KEY (`vehicle_option_id`) REFERENCES `vehicle_options` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `public_access_token` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `park_id` bigint unsigned DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `uklon_id` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `uklon_raw_data` json DEFAULT NULL COMMENT 'Дані авто з Uklon API на момент прив''язки',
  `vin_code` varchar(17) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `body_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `color` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `comfort_level` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `passenger_seats_count` tinyint unsigned NOT NULL DEFAULT '4',
  `year` year NOT NULL,
  `license_plate` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('active','maintenance','inactive','repair','confiscated') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'active',
  `transferred_out_at` timestamp NULL DEFAULT NULL COMMENT 'Якщо не NULL - авто передано в інший парк',
  `is_priority` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Чи є автомобіль пріоритетним (особливим)',
  `fuel_types` json NOT NULL,
  `mileage` int unsigned NOT NULL DEFAULT '0',
  `added_to_fleet` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `make_id` bigint unsigned DEFAULT NULL,
  `model_id` bigint unsigned DEFAULT NULL,
  `driver_id` bigint unsigned DEFAULT NULL,
  `performance_normative_id` bigint unsigned DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `disposal_reason` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `disposal_note` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `active_license_plate` varchar(20) COLLATE utf8mb4_unicode_ci GENERATED ALWAYS AS ((case when (`deleted_at` is null) then `license_plate` end)) VIRTUAL,
  `active_vin_code` varchar(17) COLLATE utf8mb4_unicode_ci GENERATED ALWAYS AS ((case when (`deleted_at` is null) then `vin_code` end)) VIRTUAL,
  `active_uklon_id` varchar(36) COLLATE utf8mb4_unicode_ci GENERATED ALWAYS AS ((case when (`deleted_at` is null) then `uklon_id` end)) VIRTUAL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `vehicles_public_access_token_unique` (`public_access_token`),
  UNIQUE KEY `vehicles_active_license_plate_unique` (`active_license_plate`),
  UNIQUE KEY `vehicles_active_vin_code_unique` (`active_vin_code`),
  UNIQUE KEY `vehicles_active_uklon_id_unique` (`active_uklon_id`),
  KEY `vehicles_status_index` (`status`),
  KEY `vehicles_make_id_foreign` (`make_id`),
  KEY `vehicles_model_id_foreign` (`model_id`),
  KEY `vehicles_driver_id_foreign` (`driver_id`),
  KEY `vehicles_body_type_index` (`body_type`),
  KEY `vehicles_color_index` (`color`),
  KEY `vehicles_comfort_level_index` (`comfort_level`),
  KEY `vehicles_added_to_fleet_index` (`added_to_fleet`),
  KEY `vehicles_performance_normative_id_foreign` (`performance_normative_id`),
  KEY `vehicles_created_by_foreign` (`created_by`),
  KEY `vehicles_transferred_out_at_index` (`transferred_out_at`),
  KEY `vehicles_park_id_index` (`park_id`),
  KEY `vehicles_license_plate_index` (`license_plate`),
  KEY `vehicles_vin_code_index` (`vin_code`),
  KEY `vehicles_uklon_id_index` (`uklon_id`),
  CONSTRAINT `vehicles_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `vehicles_driver_id_foreign` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `vehicles_make_id_foreign` FOREIGN KEY (`make_id`) REFERENCES `vehicle_makes` (`id`) ON DELETE SET NULL,
  CONSTRAINT `vehicles_model_id_foreign` FOREIGN KEY (`model_id`) REFERENCES `vehicle_models` (`id`) ON DELETE SET NULL,
  CONSTRAINT `vehicles_park_id_foreign` FOREIGN KEY (`park_id`) REFERENCES `parks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `vehicles_performance_normative_id_foreign` FOREIGN KEY (`performance_normative_id`) REFERENCES `performance_normatives` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

/*M!999999\- enable the sandbox mode */ 
SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (1,'2024_01_02_205647_create_activity_logs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (2,'2024_01_02_205647_create_comments_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (3,'2024_01_02_205647_create_driver_schedule_slots_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (4,'2024_01_02_205647_create_drivers_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (5,'2024_01_02_205647_create_failed_jobs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (6,'2024_01_02_205647_create_files_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (7,'2024_01_02_205647_create_insurance_policies_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (8,'2024_01_02_205647_create_issue_reports_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (9,'2024_01_02_205647_create_maintenance_schedules_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (10,'2024_01_02_205647_create_parks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (11,'2024_01_02_205647_create_password_reset_tokens_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (12,'2024_01_02_205647_create_personal_access_tokens_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (13,'2024_01_02_205647_create_tasks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (14,'2024_01_02_205647_create_telegram_message_logs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (15,'2024_01_02_205647_create_transactions_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (16,'2024_01_02_205647_create_uklon_api_logs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (17,'2024_01_02_205647_create_uklon_orders_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (18,'2024_01_02_205647_create_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (19,'2024_01_02_205647_create_vehicle_assignments_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (20,'2024_01_02_205647_create_vehicle_maintenance_records_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (21,'2024_01_02_205647_create_vehicle_makes_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (22,'2024_01_02_205647_create_vehicle_mileage_updates_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (23,'2024_01_02_205647_create_vehicle_models_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (24,'2024_01_02_205647_create_vehicle_options_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (25,'2024_01_02_205647_create_vehicle_vehicle_option_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (26,'2024_01_02_205647_create_vehicles_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (27,'2024_01_02_205650_add_foreign_keys_to_activity_logs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (28,'2024_01_02_205650_add_foreign_keys_to_comments_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (29,'2024_01_02_205650_add_foreign_keys_to_driver_schedule_slots_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (30,'2024_01_02_205650_add_foreign_keys_to_drivers_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (31,'2024_01_02_205650_add_foreign_keys_to_files_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (32,'2024_01_02_205650_add_foreign_keys_to_insurance_policies_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (33,'2024_01_02_205650_add_foreign_keys_to_issue_reports_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (34,'2024_01_02_205650_add_foreign_keys_to_maintenance_schedules_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (35,'2024_01_02_205650_add_foreign_keys_to_tasks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (36,'2024_01_02_205650_add_foreign_keys_to_telegram_message_logs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (37,'2024_01_02_205650_add_foreign_keys_to_transactions_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (38,'2024_01_02_205650_add_foreign_keys_to_uklon_orders_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (39,'2024_01_02_205650_add_foreign_keys_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (40,'2024_01_02_205650_add_foreign_keys_to_vehicle_assignments_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (41,'2024_01_02_205650_add_foreign_keys_to_vehicle_maintenance_records_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (42,'2024_01_02_205650_add_foreign_keys_to_vehicle_mileage_updates_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (43,'2024_01_02_205650_add_foreign_keys_to_vehicle_models_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (44,'2024_01_02_205650_add_foreign_keys_to_vehicle_vehicle_option_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (45,'2024_01_02_205650_add_foreign_keys_to_vehicles_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (46,'2025_01_02_000001_add_role_to_users_table',2);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (47,'2025_01_02_000002_create_transactions_for_existing_maintenance_records',3);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (48,'2026_01_03_145858_create_permission_tables',4);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (49,'2026_01_03_160000_seed_roles_and_permissions',4);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (50,'2026_01_03_163000_drop_role_column_from_users_table',4);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (51,'2026_01_03_170000_add_is_system_to_parks_table',5);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (52,'2026_01_03_173000_add_system_park_and_super_admin',5);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (53,'2026_01_03_174000_create_subscription_plans_tables',6);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (54,'2026_01_03_175000_add_subscription_fields_to_parks_table',7);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (55,'2026_01_03_176000_add_sort_order_to_subscription_features',8);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (56,'2026_01_03_177000_add_group_to_subscription_features',9);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (57,'2024_05_23_120000_create_uklon_vehicles_table',10);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (58,'2024_05_23_130000_create_uklon_drivers_table',10);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (59,'2026_01_04_000000_update_vehicles_table_add_fuel_types_remove_legacy',11);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (60,'2026_01_05_180000_create_documents_table',12);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (61,'2026_01_05_190000_add_public_access_token_to_vehicles_table',13);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (62,'2026_01_06_100000_add_landing_settings_to_parks_table',14);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (63,'2026_01_07_191500_change_file_type_column_in_files_table',14);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (64,'2025_01_12_000000_create_driver_financial_schemes_table',15);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (65,'2025_01_12_000001_seed_driver_financial_schemes',15);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (66,'2025_01_13_000000_add_finance_settings_to_parks_table',16);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (67,'2026_01_08_000000_create_manual_trips_table',17);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (68,'2026_01_12_000000_add_telegram_fields_to_manual_trips_table',18);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (69,'2026_01_13_000000_add_telegram_fields_to_other_tables',19);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (70,'2026_01_15_000000_create_import_batches_table',20);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (71,'2026_01_15_000001_add_details_to_import_batches_table',20);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (72,'2026_01_20_000000_create_performance_normatives_table',21);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (73,'2026_01_21_000000_add_performance_normative_id_to_vehicles_table',21);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (74,'2026_01_22_000000_add_is_priority_to_vehicles_table',22);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (75,'2025_01_28_000000_create_bonuses_penalties_table',23);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (76,'2026_01_26_000001_assign_owner_role_to_first_users',24);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (77,'2026_01_26_000002_remove_driver_role_and_migrate_users',24);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (78,'2026_01_26_000003_add_new_roles_to_existing_parks',24);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (79,'2026_01_26_000004_add_garage_and_support_roles',24);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (80,'2026_01_26_000005_refactor_subscription_plans',24);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (81,'2026_01_26_000006_update_subscription_plans_status',24);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (82,'2026_01_26_000007_seed_initial_subscription_plans',24);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (83,'2026_01_27_000001_create_leads_table',25);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (84,'2026_01_29_000000_copy_maintenance_schedules_to_system_park',26);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (85,'2026_01_29_000001_add_parent_id_to_maintenance_schedules',26);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (86,'2026_01_30_000000_retry_copy_maintenance_schedules_to_system_park',27);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (87,'2026_01_30_000001_create_vehicle_maintenance_groups_table',28);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (88,'2026_01_31_153000_create_uklon_branding_bonuses_table',29);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (89,'2026_01_31_160000_add_data_hash_to_uklon_branding_bonuses_table',30);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (90,'2026_02_01_000000_create_park_financial_histories_table',31);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (91,'2026_02_01_200000_drop_valid_to_from_financial_histories',31);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (92,'2026_02_04_000000_add_details_to_uklon_orders',32);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (93,'2026_02_03_000000_add_cancellation_fees_to_financial_history',33);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (94,'2026_02_04_000001_add_cancellation_initiator_to_uklon_orders',33);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (95,'2026_02_04_000002_optimize_uklon_orders_table',34);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (96,'2026_02_04_000003_remove_address_and_flag_columns',34);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (97,'2026_02_05_000000_remove_cancellation_fees_from_financial_history',35);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (98,'2026_02_05_120000_add_can_switch_parks_to_users_table',36);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (99,'2026_02_05_201500_make_vehicle_id_nullable_in_tasks_table',37);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (100,'2026_02_05_300000_create_driver_expenses_table',38);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (101,'2026_02_06_000000_add_vehicle_monthly_trip_norm_to_financial_histories',39);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (102,'2026_02_10_000000_add_telegram_fields_to_users_table',40);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (103,'2026_02_10_000001_add_settings_to_users_table',40);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (104,'2026_02_10_000002_create_subscription_logs_table',41);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (105,'2026_02_10_000003_add_destination_to_subscription_logs_table',42);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (106,'2026_02_10_000004_add_created_by_to_users_table',43);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (107,'2026_02_11_000000_fix_manual_trips_date_column',44);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (108,'2026_02_12_000000_create_tags_tables',45);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (109,'2026_02_12_100000_add_created_by_to_vehicles_table',45);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (110,'2026_02_15_000000_create_notifications_table',46);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (111,'2026_02_15_000001_create_billing_periods_table',47);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (112,'2026_02_15_000002_create_billing_logs_table',48);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (113,'2026_02_23_000001_add_vehicle_transfers_support',49);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (114,'2026_02_24_000000_remove_unique_constraint_from_public_access_token',50);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (115,'2026_03_02_210000_fix_bonuses_penalties_date_column',51);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (116,'2026_03_03_000000_create_driver_debt_plans_table',52);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (117,'2026_03_03_100000_create_debt_payments_table',53);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (118,'2026_03_03_200000_add_driver_debt_permissions',53);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (119,'2026_03_03_210000_create_billing_vehicle_days_table',54);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (120,'2026_03_10_100000_add_reminder_fields_to_maintenance_schedules_table',55);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (121,'2026_03_10_120000_create_vehicle_qr_scans_table',56);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (122,'2026_03_13_120000_make_user_id_nullable_in_activity_logs',57);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (123,'2026_03_15_100000_create_vehicle_unavailabilities_table',58);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (124,'2026_03_15_100001_add_repair_confiscated_to_vehicles_status',58);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (125,'2026_04_13_000000_add_telegram_token_expires_at_to_drivers_table',59);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (126,'2026_04_13_100000_create_driver_copies_table',60);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (127,'2026_04_13_000000_create_park_news_table',61);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (128,'2026_04_13_000001_add_slug_to_park_news_table',61);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (129,'2026_04_14_000000_fix_park_news_slug_unique_index',62);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (130,'2026_04_14_000001_seed_park_news_for_park_1',62);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (131,'2026_04_14_215500_change_drivers_status_to_string',63);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (132,'2026_04_14_221000_make_license_number_nullable_in_drivers_table',64);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (133,'2026_04_16_000001_consolidate_global_owner_bot_roles',65);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (134,'2026_04_16_000002_add_driver_schedule_permissions',65);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (135,'2026_04_16_000003_add_description_to_permissions',65);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (136,'2026_04_17_000001_add_billing_view_permission',65);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (137,'2026_04_17_000002_add_indexes_to_uklon_tables',65);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (138,'2026_04_17_000003_add_section_view_permissions',66);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (139,'2026_04_17_000004_add_finance_integrations_view_permissions',66);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (140,'2026_04_17_000005_add_finance_subsections_view_permissions',66);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (141,'2026_04_17_000006_rename_finance_subsections_permissions',66);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (142,'2026_04_17_000007_add_profile_tabs_permissions',66);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (143,'2026_04_17_000008_add_notifications_bell_permission',66);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (144,'2026_04_17_000009_revoke_profile_access_from_admins',66);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (145,'2026_04_17_000010_add_vehicles_section_permissions',66);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (146,'2026_05_14_223943_make_user_id_nullable_in_issue_reports',67);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (147,'2026_05_25_000000_fix_null_vehicle_qr_tokens',68);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (148,'2026_06_13_000000_create_sos_alerts_table',69);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (149,'2026_06_14_000000_create_driver_push_tokens_table',69);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (150,'2026_06_15_000000_create_push_notification_logs_table',70);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (151,'2026_06_16_000000_add_source_to_manual_trips_table',71);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (152,'2026_06_18_000000_add_updated_at_index_to_driver_push_tokens_table',72);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (153,'2026_06_24_100000_create_driver_identities_table',73);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (154,'2026_06_24_100100_add_driver_identity_id_to_drivers_table',73);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (155,'2026_06_24_100200_backfill_driver_identities_from_drivers',73);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (156,'2026_06_25_161937_add_permission_snapshot_to_driver_push_tokens_table',74);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (157,'2026_06_25_162200_make_legacy_identity_columns_nullable_on_drivers_table',75);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (158,'2026_06_26_200000_add_failure_count_to_driver_push_tokens_table',76);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (159,'2026_06_28_100000_create_park_contacts_table',77);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (160,'2026_06_28_110000_create_info_sections_table',78);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (161,'2026_06_29_000000_add_finance_staff_payments_permission',79);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (162,'2026_06_29_000001_add_finance_park_economics_permission',79);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (163,'2026_06_29_000002_seed_salary_transactions_user_6',80);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (164,'2026_06_29_000003_seed_salary_transactions_user_40',80);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (165,'2026_06_29_000004_seed_salary_transactions_user_1',81);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (166,'2026_06_29_000004_seed_gps_tracker_transactions',82);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (167,'2026_06_29_000001_add_push_log_to_sos_alerts_table',83);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (168,'2026_06_30_100000_add_identity_fields_to_users_table',84);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (169,'2026_06_30_100050_add_is_system_to_users_and_unique_bot_emails',84);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (170,'2026_06_30_100100_change_users_email_to_global_unique',84);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (171,'2026_06_30_100200_create_driver_profiles_table',84);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (172,'2026_06_30_100300_add_user_id_to_drivers_table',84);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (173,'2026_06_30_100400_backfill_users_from_driver_identities',84);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (174,'2026_07_01_100000_reintroduce_driver_role',84);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (175,'2026_07_01_200000_add_source_to_vehicle_mileage_updates',85);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (176,'2026_07_02_000001_marker_switch_to_utc_datetime_strategy',86);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (177,'2026_07_02_100000_fix_bogdashkin_user_link',87);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (178,'2026_07_08_000001_add_status_to_vehicle_maintenance_groups_table',88);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (179,'2026_07_08_100000_create_vehicle_condition_reports_table',88);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (180,'2026_07_08_200000_add_condition_reports_permission',88);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (181,'2026_07_09_100000_add_source_to_vehicle_condition_reports_table',89);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (182,'2026_07_11_169000_merge_duplicate_vehicles',90);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (183,'2026_07_11_169500_deduplicate_vehicle_qr_tokens',90);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (184,'2026_07_11_170000_add_global_unique_to_vehicles_table',90);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (185,'2026_07_13_100000_move_uklon_api_logs_to_archive_db',91);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (186,'2026_07_21_100001_move_uklon_vehicles_to_archive_db',92);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (187,'2026_07_21_100003_move_uklon_drivers_to_archive_db',92);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (188,'2026_07_21_100004_move_uklon_branding_bonuses_to_archive_db',92);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (189,'2026_07_21_100005_move_uklon_orders_to_archive_db',92);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (190,'2026_07_23_120000_create_uklon_online_snapshots_table',93);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (191,'2026_07_24_100000_migrate_driver_avatars_to_users',94);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (192,'2026_08_06_120000_seed_demo_data_for_kyiv_park',95);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (193,'2026_08_09_120000_remove_robbery_info_section',96);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (194,'2026_08_11_120000_create_driver_payout_records_table',97);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (195,'2026_08_11_000000_add_finance_driver_payouts_permission',98);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (196,'2026_08_11_130000_create_blog_posts_table',99);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (197,'2026_08_11_140000_create_blog_tags_table',100);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (198,'2026_08_11_150000_add_deletion_protection_to_users_table',101);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (199,'2026_08_11_160000_seed_app_review_demo_accounts',101);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (200,'2026_08_11_170000_seed_blog_backlog_articles',101);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (201,'2026_08_11_180000_retry_seed_blog_backlog_articles',102);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (202,'2026_08_12_090000_add_transaction_id_to_driver_payout_records_table',103);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (203,'2026_08_12_100000_add_calculation_snapshot_to_driver_payout_records_table',103);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (204,'2026_08_12_110000_create_driver_deposits_table',104);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (205,'2026_08_12_120000_add_finance_driver_deposits_permission',104);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (206,'2026_08_13_100000_add_vehicles_mileage_permission',105);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (207,'2026_08_29_205528_make_vehicle_id_nullable_on_driver_expenses_table',106);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (208,'2026_09_01_194500_add_soft_deletes_to_users_table',107);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (209,'2026_09_04_120000_add_driver_join_code_to_parks_table',108);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (210,'2026_09_09_120000_add_referral_code_to_users_table',109);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (211,'2026_09_09_121500_add_referred_by_to_users_table',109);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (212,'2026_09_09_191300_add_maintenance_change_vehicle_permission',110);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (213,'2026_09_10_120000_seed_blog_september_batch_articles',111);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (214,'2026_09_11_100000_add_locale_to_users_table',112);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (216,'2026_09_24_120000_add_disposal_soft_deletes_to_vehicles_table',113);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (217,'2026_10_01_100000_create_fuel_refuelings_table',114);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (218,'2026_10_01_120000_sync_user_name_with_structured_name',114);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (219,'2026_10_01_130000_fix_driver_role_without_membership',115);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (220,'2026_10_01_140000_make_fuel_refueling_cost_nullable',116);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (221,'2026_10_02_120000_make_maintenance_schedule_vehicle_type_string',117);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (222,'2026_10_05_120000_add_approval_to_driver_expenses',118);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (223,'2026_10_05_130000_add_user_id_to_driver_push_tokens',119);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (224,'2026_10_06_120000_add_xata_replication_to_files_table',120);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (225,'2026_10_11_100000_create_sync_deletions_table',121);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (226,'2026_10_11_110000_add_vehicle_id_to_sync_deletions_table',122);
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
