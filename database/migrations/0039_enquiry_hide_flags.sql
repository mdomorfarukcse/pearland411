-- ---------------------------------------------------------------------------
-- 0039_enquiry_hide_flags.sql
-- ---------------------------------------------------------------------------
-- Corrections checklist item 11 (Enquiry Management: Admin and Business Owner).
-- The admin's Delete and the business owner's Delete both removed the same
-- `enquiries` row, so deleting from one view silently removed the enquiry
-- from the other, and the history was lost for good.
--
-- Each side now has its own "hidden" timestamp:
--   owner_hidden_at — set when the business owner deletes it from My Enquiries
--   admin_hidden_at — set when an admin deletes it from /admin/enquiries
-- Each list only filters on its own column, so the two views are independent
-- and the row (the history, and the admin's support copy) is kept.
--
-- The code checks for each column before using it: on an install that has not
-- run this, Delete still behaves as before (removes the row).
--
-- Idempotent — INFORMATION_SCHEMA guards. Safe to re-run.
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS pearland411_enquiry_hide_flags;
DELIMITER //
CREATE PROCEDURE pearland411_enquiry_hide_flags()
BEGIN
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'enquiries') THEN

        IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
                        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'enquiries'
                          AND COLUMN_NAME = 'owner_hidden_at') THEN
            ALTER TABLE `enquiries`
                ADD COLUMN `owner_hidden_at` DATETIME NULL DEFAULT NULL
                    COMMENT 'Set when the business owner deletes it from My Enquiries';
        END IF;

        IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
                        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'enquiries'
                          AND COLUMN_NAME = 'admin_hidden_at') THEN
            ALTER TABLE `enquiries`
                ADD COLUMN `admin_hidden_at` DATETIME NULL DEFAULT NULL
                    COMMENT 'Set when an admin deletes it from /admin/enquiries';
        END IF;
    END IF;
END//
DELIMITER ;

CALL pearland411_enquiry_hide_flags();
DROP PROCEDURE IF EXISTS pearland411_enquiry_hide_flags;
