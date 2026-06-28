-- Safe upgrade for question ownership and publish status.
-- This file intentionally contains no DROP/DELETE/TRUNCATE statements.

ALTER TABLE questions
    ADD COLUMN teacher_id BIGINT NULL COMMENT '命题教师' AFTER knowledge;

ALTER TABLE questions
    ADD COLUMN publish_status TINYINT NOT NULL DEFAULT 1 COMMENT '0=草稿仅教师可见,1=已发布可进入作业' AFTER teacher_id;

UPDATE questions
SET publish_status = 1
WHERE publish_status IS NULL;
