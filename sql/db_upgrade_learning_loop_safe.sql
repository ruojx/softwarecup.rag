-- Safe upgrade for learning loop tables only.
-- This file intentionally contains no DROP/DELETE/TRUNCATE statements.

CREATE TABLE IF NOT EXISTS student_wrong_book (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    student_id BIGINT NOT NULL,
    question_id BIGINT NOT NULL,
    homework_id BIGINT NOT NULL,
    knowledge_tag VARCHAR(128) DEFAULT NULL COMMENT '题目知识点标签',
    question_excerpt VARCHAR(600) DEFAULT NULL COMMENT '题干摘要',
    full_score INT NOT NULL DEFAULT 0,
    got_score INT NOT NULL DEFAULT 0,
    source_type VARCHAR(24) NOT NULL DEFAULT 'homework' COMMENT 'homework/interact/ai/manual',
    source_ref_id BIGINT DEFAULT NULL COMMENT '来源记录ID（AI/互动/手动等）',
    pending_judge TINYINT NOT NULL DEFAULT 0 COMMENT '1=提交即刻收录，待批改/待判定',
    review_stage INT NOT NULL DEFAULT 0 COMMENT '复习阶段(0起)',
    next_review_time DATETIME DEFAULT NULL COMMENT '下次复习时间',
    last_review_time DATETIME DEFAULT NULL COMMENT '上次复习时间',
    wrong_count INT NOT NULL DEFAULT 1 COMMENT '复习/答题错误次数',
    right_count INT NOT NULL DEFAULT 0 COMMENT '复习/答题正确次数',
    last_result TINYINT DEFAULT NULL COMMENT '上次复习结果：1对0错',
    confidence INT DEFAULT NULL COMMENT '自评信心(1-5)',
    manual_content TEXT DEFAULT NULL COMMENT '手动/AI题干',
    manual_answer TEXT DEFAULT NULL COMMENT '手动/AI参考答案',
    manual_explain TEXT DEFAULT NULL COMMENT '手动/AI解析',
    manual_type VARCHAR(24) DEFAULT NULL COMMENT '手动/AI题型',
    manual_knowledge VARCHAR(255) DEFAULT NULL COMMENT '手动/AI知识点',
    mastered TINYINT NOT NULL DEFAULT 0 COMMENT '1=已掌握归档',
    created_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_wrong (student_id, question_id, homework_id),
    KEY idx_student_mastered (student_id, mastered),
    KEY idx_knowledge (knowledge_tag),
    KEY idx_student_next_review (student_id, mastered, next_review_time),
    KEY idx_source_type (source_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS remedial_task (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    teacher_id BIGINT NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    homework_id BIGINT DEFAULT NULL COMMENT '关联已有作业，可空',
    knowledge_hint VARCHAR(255) DEFAULT NULL,
    due_time DATETIME DEFAULT NULL,
    created_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_teacher (teacher_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS remedial_task_student (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    task_id BIGINT NOT NULL,
    student_id BIGINT NOT NULL,
    status TINYINT NOT NULL DEFAULT 0 COMMENT '0待完成1已完成',
    updated_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_task_student (task_id, student_id),
    KEY idx_student (student_id),
    CONSTRAINT fk_rt_s_task FOREIGN KEY (task_id) REFERENCES remedial_task (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
