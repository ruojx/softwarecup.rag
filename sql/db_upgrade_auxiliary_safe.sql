-- Safe upgrade for auxiliary runtime tables only.
-- This file intentionally contains no DROP/DELETE/TRUNCATE statements.

CREATE TABLE IF NOT EXISTS user_notification (
  id BIGINT NOT NULL AUTO_INCREMENT,
  user_id BIGINT NOT NULL COMMENT '接收者用户ID',
  role TINYINT DEFAULT NULL COMMENT '接收者角色(1学生/2教师/3管理员)，可空',
  type VARCHAR(50) NOT NULL COMMENT '通知类型(homework_deadline/teacher_reply/resource_publish/...)',
  title VARCHAR(255) NOT NULL COMMENT '标题',
  content TEXT COMMENT '内容',
  link VARCHAR(500) DEFAULT NULL COMMENT '前端跳转路由或链接',
  is_read TINYINT NOT NULL DEFAULT 0 COMMENT '0未读1已读',
  todo_due_time DATETIME DEFAULT NULL COMMENT '待办截止时间(为空表示普通通知)',
  biz_type VARCHAR(50) DEFAULT NULL COMMENT '业务类型(homework/resource/student_question/...)',
  biz_id BIGINT DEFAULT NULL COMMENT '业务ID',
  biz_stage VARCHAR(50) DEFAULT NULL COMMENT '阶段(如 due_24h/due_2h/published/replied)',
  created_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_user_time (user_id, created_time),
  KEY idx_user_unread (user_id, is_read),
  KEY idx_biz (biz_type, biz_id, biz_stage)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS export_audit_log (
  id BIGINT NOT NULL AUTO_INCREMENT,
  user_id BIGINT NOT NULL COMMENT '操作者用户ID',
  actor VARCHAR(20) NOT NULL COMMENT '操作者类型(admin/teacher/unknown)',
  export_code VARCHAR(100) NOT NULL COMMENT '导出编码(如 admin_overall / teacher_analysis)',
  file_format VARCHAR(10) NOT NULL COMMENT '文件格式(excel/pdf)',
  params_json TEXT COMMENT '导出参数(JSON)',
  ip VARCHAR(45) DEFAULT NULL,
  user_agent VARCHAR(500) DEFAULT NULL,
  success TINYINT NOT NULL DEFAULT 1,
  error_msg VARCHAR(500) DEFAULT NULL,
  created_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_user_time (user_id, created_time),
  KEY idx_export_time (export_code, created_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS rag_audit_log (
  id BIGINT NOT NULL AUTO_INCREMENT,
  user_id BIGINT NOT NULL,
  role TINYINT DEFAULT NULL COMMENT '1学生/2教师/3管理员',
  question TEXT,
  resource_ids_json TEXT COMMENT '过滤的 resourceIds(JSON)',
  teacher_ids_json TEXT COMMENT '过滤的 teacherIds(JSON)',
  citations_json TEXT COMMENT '命中引用(JSON)',
  used_external_embedding TINYINT NOT NULL DEFAULT 1,
  used_external_llm TINYINT NOT NULL DEFAULT 1,
  created_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_user_time (user_id, created_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS rag_audit_log_v2 (
  id BIGINT NOT NULL AUTO_INCREMENT,
  action VARCHAR(20) NOT NULL COMMENT 'index/retrieve/generate',
  user_id BIGINT NOT NULL,
  role TINYINT DEFAULT NULL COMMENT '1学生/2教师/3管理员',
  actor VARCHAR(20) DEFAULT NULL COMMENT 'student/teacher/admin/system',
  question TEXT,
  resource_ids_json TEXT,
  teacher_ids_json TEXT,
  citations_json LONGTEXT,
  top_k INT DEFAULT NULL,
  hit_count INT DEFAULT NULL,
  used_external_embedding TINYINT NOT NULL DEFAULT 1,
  used_external_llm TINYINT NOT NULL DEFAULT 1,
  desensitize_enabled TINYINT NOT NULL DEFAULT 1,
  success TINYINT NOT NULL DEFAULT 1,
  error_msg VARCHAR(800) DEFAULT NULL,
  duration_ms INT DEFAULT NULL,
  answer_hash VARCHAR(64) DEFAULT NULL,
  ip VARCHAR(45) DEFAULT NULL,
  user_agent VARCHAR(500) DEFAULT NULL,
  biz_type VARCHAR(50) DEFAULT NULL COMMENT 'resource/ai_chat/...',
  biz_id BIGINT DEFAULT NULL COMMENT 'resourceId/aiRecordId/...',
  created_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_action_time (action, created_time),
  KEY idx_user_time (user_id, created_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
