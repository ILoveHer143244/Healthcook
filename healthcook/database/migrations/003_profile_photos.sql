-- Run ONCE on a database created before profile photos were added (2026-12-02).
-- A new database made from the current schema.sql already has this table (IF NOT EXISTS makes a second run harmless).
-- MySQL Workbench: File > Open SQL Script > this file > lightning button.
USE healthcook;

-- Profile photo (Profile > Change photo). version goes up on every new photo.
CREATE TABLE IF NOT EXISTS user_photos (
  user_id INT PRIMARY KEY,
  content_type VARCHAR(40) NOT NULL,     -- image/jpeg | image/png | image/webp
  data MEDIUMBLOB NOT NULL,
  version INT NOT NULL DEFAULT 1,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
