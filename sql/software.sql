-- MySQL dump 10.13  Distrib 8.0.27, for Win64 (x86_64)
--
-- Host: localhost    Database: software
-- ------------------------------------------------------
-- Server version	8.0.27

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `homework`
--

DROP TABLE IF EXISTS `homework`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `homework` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(255) NOT NULL,
  `teacher_id` bigint NOT NULL,
  `start_time` datetime NOT NULL,
  `end_time` datetime NOT NULL,
  `total_score` int DEFAULT '0',
  `status` tinyint DEFAULT '1',
  `created_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `remark` varchar(255) DEFAULT '无',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `homework`
--

LOCK TABLES `homework` WRITE;
/*!40000 ALTER TABLE `homework` DISABLE KEYS */;
INSERT INTO `homework` VALUES (19,'python嵌入式开发',3,'2025-07-16 00:00:00','2025-07-23 00:00:00',10,1,'2025-07-21 10:10:44','2025-07-21 10:10:44','无');
/*!40000 ALTER TABLE `homework` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `homework_questions`
--

DROP TABLE IF EXISTS `homework_questions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `homework_questions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `homework_id` bigint NOT NULL,
  `question_id` bigint NOT NULL,
  `question_order` int DEFAULT '1',
  `created_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_homework_question` (`homework_id`,`question_id`),
  KEY `question_id` (`question_id`),
  CONSTRAINT `homework_questions_ibfk_1` FOREIGN KEY (`homework_id`) REFERENCES `homework` (`id`) ON DELETE CASCADE,
  CONSTRAINT `homework_questions_ibfk_2` FOREIGN KEY (`question_id`) REFERENCES `questions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `homework_questions`
--

LOCK TABLES `homework_questions` WRITE;
/*!40000 ALTER TABLE `homework_questions` DISABLE KEYS */;
INSERT INTO `homework_questions` VALUES (28,19,37,1,'2025-07-21 10:10:43');
/*!40000 ALTER TABLE `homework_questions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `questions`
--

DROP TABLE IF EXISTS `questions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `questions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `content` text NOT NULL COMMENT '题目内容',
  `answer` text NOT NULL COMMENT '参考答案',
  `explain` text COMMENT '解析说明',
  `type` varchar(10) NOT NULL COMMENT '题目类型',
  `score` tinyint unsigned NOT NULL DEFAULT '10' COMMENT '分值',
  `created_time` timestamp NULL DEFAULT NULL,
  `updated_time` timestamp NULL DEFAULT NULL,
  `knowledge` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=38 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `questions`
--

LOCK TABLES `questions` WRITE;
/*!40000 ALTER TABLE `questions` DISABLE KEYS */;
INSERT INTO `questions` VALUES (37,'请简述Python在嵌入式开发中的主要应用场景及其优势。（简述Python在嵌入式系统开发中的应用领域和优点）','物联网设备编程、传感器数据处理、实时数据分析、用户界面开发、系统监控等；易于学习和编写、跨平台性好、丰富的库支持、可移植性强。','Python由于其简洁易读的语法和强大的库支持，在嵌入式开发中被广泛应用于物联网设备编程、传感器数据处理、实时数据分析、用户界面开发、系统监控等领域。相比于其他语言，Python具有易于学习和编写、跨平台性好、丰富的库支持、可移植性强等优势。','short',10,'2025-07-21 02:10:25','2025-07-21 02:10:25','python嵌入式开发');
/*!40000 ALTER TABLE `questions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `resource`
--

DROP TABLE IF EXISTS `resource`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resource` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `teacher_id` bigint NOT NULL COMMENT '教师ID',
  `resource_name` varchar(255) NOT NULL COMMENT '资源名称',
  `resource_url` varchar(500) NOT NULL COMMENT '资源URL',
  `resource_type` varchar(50) NOT NULL COMMENT '资源类型(pdf,doc,ppt,video,image等)',
  `file_size` bigint DEFAULT NULL COMMENT '文件大小(字节)',
  `upload_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
  `description` text COMMENT '资源描述',
  `download_count` int DEFAULT '0' COMMENT '下载次数',
  `view_count` int DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_teacher_id` (`teacher_id`),
  KEY `idx_upload_time` (`upload_time`),
  KEY `idx_resource_type` (`resource_type`)
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `resource`
--

LOCK TABLES `resource` WRITE;
/*!40000 ALTER TABLE `resource` DISABLE KEYS */;
INSERT INTO `resource` VALUES (18,3,'cp08-样章示例-TensorFlow Lite.docx','https://softwarecup2025.oss-cn-beijing.aliyuncs.com/2025/07/0305ba00-fe36-4d0a-a2a9-f93b0345018b.docx','doc',1621363,'2025-07-20 23:05:51','cp08-样章示例-TensorFlow Lite.docx',0,6),(24,3,'AI教学计划2025-07-21T10:09:07.580335400.docx','https://softwarecup2025.oss-cn-beijing.aliyuncs.com/2025/07/7b4855ab-b001-43b5-b262-64973c4875c6.docx','docx',38042,'2025-07-21 10:09:08','由 AI 自动生成的教学计划',0,0);
/*!40000 ALTER TABLE `resource` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `resource_access_logs`
--

DROP TABLE IF EXISTS `resource_access_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resource_access_logs` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `resource_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `action_type` varchar(20) DEFAULT NULL,
  `access_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `ip_address` varchar(45) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `resource_id` (`resource_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `resource_access_logs_ibfk_1` FOREIGN KEY (`resource_id`) REFERENCES `resource` (`id`),
  CONSTRAINT `resource_access_logs_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `resource_access_logs`
--

LOCK TABLES `resource_access_logs` WRITE;
/*!40000 ALTER TABLE `resource_access_logs` DISABLE KEYS */;
/*!40000 ALTER TABLE `resource_access_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_ai_questions`
--

DROP TABLE IF EXISTS `student_ai_questions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_ai_questions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `student_id` bigint NOT NULL,
  `question_content` text NOT NULL,
  `answer` text,
  `created_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_student_id` (`student_id`),
  KEY `idx_created_time` (`created_time`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_ai_questions`
--

LOCK TABLES `student_ai_questions` WRITE;
/*!40000 ALTER TABLE `student_ai_questions` DISABLE KEYS */;
INSERT INTO `student_ai_questions` VALUES (18,1,'给我讲解一下这个文档的内容。','文档内容总结：\n\n1. **TensorFlow.js简介**：\n   - TensorFlow.js是TensorFlow的JavaScript版本，支持在浏览器和Node.js中训练和部署机器学习模型。\n   - 支持GPU加速，可以在浏览器和Node.js环境中使用。\n   - 提供了Layers API和Core API两种创建模型的方式。\n\n2. **项目目标**：\n   - 了解TensorFlow.js的优点和相关概念。\n   - 掌握TensorFlow.js环境配置。\n   - 能够使用Layers API和Core API创建模型。\n   - 能在浏览器和Node.js中使用TensorFlow.js。\n   - 能熟练使用Node.js。\n   - 能熟练部署TensorFlow.js模型，开发相应AI应用。\n\n3. **项目内容**：\n   - **任务1：预测汽车油耗效率**：\n     - 使用线性回归模型预测汽车油耗。\n     - 数据预处理、模型训练和测试。\n   - **任务2：手写数字识别**：\n     - 使用CNN模型识别手写数字。\n     - 数据加载、模型定义、训练和评估。\n\n4. **代码示例**：\n   - 数据加载和预处理。\n   - 模型定义和训练。\n   - 模型评估和预测。\n\n5. **实践项目**：\n   - 使用TensorFlow.js实现手势识别（剪刀、石头、布）。\n   - 数据集来源：[Laurence Moroney提供的手势图像数据集](http://www.laurencemoroney.com/rock-paper-scissors-dataset/)。\n\n公式：\n- 张量（Tensor）：一维或多维数组，定义形状为`shape`。\n- 变量（Variable）：张量的值可变。\n- 操作（Ops）：张量上的线性代数和机器学习运算，如`add`、`sub`、`mul`、`square`等。\n- 模型和层：使用`tf.sequential()`或`tf.model()`创建模型。\n- 归一化：输入输出数据归一化到0-1之间。\n- 优化器：使用`tf.train.adam()`。\n- 损失函数：使用`tf.losses.meanSquaredError`。\n- 评估指标：使用`accuracy`。\n- 混淆矩阵：使用`tfvis.metrics.confusionMatrix`。\n\n参考资料中的详细代码和步骤请参考原文档。','2025-07-21 10:04:44');
/*!40000 ALTER TABLE `student_ai_questions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_answers`
--

DROP TABLE IF EXISTS `student_answers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_answers` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `homework_id` bigint NOT NULL,
  `question_id` bigint NOT NULL,
  `student_id` bigint NOT NULL,
  `answer` text,
  `score` int DEFAULT '0',
  `created_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_homework_question_student` (`homework_id`,`question_id`,`student_id`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_answers`
--

LOCK TABLES `student_answers` WRITE;
/*!40000 ALTER TABLE `student_answers` DISABLE KEYS */;
INSERT INTO `student_answers` VALUES (27,19,37,1,'不太记得了',1,'2025-07-21 10:12:48','2025-07-21 10:19:03');
/*!40000 ALTER TABLE `student_answers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_homework`
--

DROP TABLE IF EXISTS `student_homework`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_homework` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `homework_id` bigint NOT NULL,
  `student_id` bigint NOT NULL,
  `status` tinyint DEFAULT '0',
  `total_score` int DEFAULT '0',
  `submit_time` datetime DEFAULT NULL,
  `created_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `feedback` text,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_homework_student` (`homework_id`,`student_id`)
) ENGINE=InnoDB AUTO_INCREMENT=35 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_homework`
--

LOCK TABLES `student_homework` WRITE;
/*!40000 ALTER TABLE `student_homework` DISABLE KEYS */;
INSERT INTO `student_homework` VALUES (33,19,1,2,1,'2025-07-21 10:17:56','2025-07-21 10:10:44','记得回去复习！'),(34,19,2,0,NULL,NULL,'2025-07-21 10:10:44',NULL);
/*!40000 ALTER TABLE `student_homework` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_questions`
--

DROP TABLE IF EXISTS `student_questions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_questions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `student_id` bigint NOT NULL,
  `teacher_id` bigint NOT NULL,
  `title` varchar(255) NOT NULL,
  `content` text NOT NULL,
  `status` tinyint DEFAULT '0',
  `answer` text,
  `answer_time` datetime DEFAULT NULL,
  `created_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `rating` int DEFAULT NULL,
  `updated_time` datetime DEFAULT NULL COMMENT '最后更新时间',
  `type` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `student_id` (`student_id`),
  KEY `teacher_id` (`teacher_id`),
  CONSTRAINT `student_questions_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `users` (`id`),
  CONSTRAINT `student_questions_ibfk_2` FOREIGN KEY (`teacher_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_questions`
--

LOCK TABLES `student_questions` WRITE;
/*!40000 ALTER TABLE `student_questions` DISABLE KEYS */;
INSERT INTO `student_questions` VALUES (16,1,3,'TensorFlow的Api','TensorFlow的CoreApi不太懂。',1,'TensorFlow的核心API是构建和训练机器学习模型的基础。它包括了创建张量、定义计算图、会话管理等基本操作。下面是一些核心概念的简要说明：\n\n1. **张量(Tensor)**：在TensorFlow中，数据以张量的形式存储。张量是一个n维数组，可以包含标量（0维）、向量（1维）、矩阵（2维）或更高维度的数据。\n\n2. **占位符(Placeholder)**：占位符是一种特殊的张量，用于在会话运行时传递数据。它们通常用于输入数据，例如图像或文本。\n\n3. **变量(Variable)**：变量是在训练过程中可以被修改的张量。它们通常用于模型参数，如权重和偏置。\n\n4. **计算图(Computational Graph)**：计算图是TensorFlow程序的基本结构。它由节点(Node)和边(Edge)组成，节点代表操作，边表示张量。通过定义计算图，可以明确指定数据如何流动和处理。\n\n5. **会话(Session)**：会话用于执行计算图中的操作。它是与TensorFlow交互的主要接口，负责执行操作并返回结果。\n\n6. **优化器(Optimizer)**：优化器用于最小化损失函数，从而改进模型性能。常见的优化器有梯度下降(Gradient Descent)、Adam等。\n\n7. **损失函数(Loss Function)**：损失函数衡量预测值与真实值之间的差异。优化器的目标是最小化这个差异。\n\n8. **训练(Training)**：训练过程涉及多次迭代，每次迭代都会更新模型参数以减少损失函数。\n\n9. **保存(Saving)**：保存模型参数以便后续使用或部署。\n\n了解这些基本概念后，你可以开始编写简单的TensorFlow代码。例如，创建一个简单的线性回归模型：\n\n```python\nimport tensorflow as tf\n\n# 定义占位符\nx = tf.placeholder(tf.float32, shape=[None, 1], name=\'x\')\ny = tf.placeholder(tf.float32, shape=[None, 1], name=\'y\')\n\n# 定义变量\nW = tf.Variable(tf.zeros([1, 1]), name=\'weight\')\nb = tf.Variable(tf.zeros([1]), name=\'bias\')\n\n# 定义计算图\ny_pred = tf.add(tf.matmul(x, W), b, name=\'y_pred\')\n\n# 定义损失函数\nloss = tf.reduce_mean(tf.square(y - y_pred), name=\'loss\')\n\n# 定义优化器\noptimizer = tf.train.GradientDescentOptimizer(learning_rate=0.01).minimize(loss)\n\n# 初始化所有变量\ninit = tf.global_variables_initializer()\n\n# 创建会话\nwith tf.Session() as sess:\n    sess.run(init)\n    \n    # 假设有一些训练数据\n    x_train = [[1.], [2.], [3.]]\n    y_train = [[2.], [4.], [6.]]\n    \n    # 训练模型\n    for epoch in range(100):\n        _, l = sess.run([optimizer, loss], feed_dict={x: x_train, y: y_train})\n        if epoch % 10 == 0:\n            print(f\'Epoch {epoch}, Loss: {l}\')\n```\n\n这段代码展示了如何使用TensorFlow的核心API来构建和训练一个简单的线性回归模型。希望这能帮助你更好地理解TensorFlow的核心概念！','2025-07-21 10:11:27','2025-07-21 10:06:19',5,'2025-07-21 10:18:14','TensorFlow');
/*!40000 ALTER TABLE `student_questions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_study_record`
--

DROP TABLE IF EXISTS `student_study_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_study_record` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `student_id` bigint NOT NULL,
  `resource_id` bigint NOT NULL,
  `study_status` tinyint DEFAULT '0' COMMENT '学习状态(0:未学习,1:已查看,2:已完成)',
  `first_view_time` datetime DEFAULT NULL COMMENT '首次查看时间',
  `last_view_time` datetime DEFAULT NULL COMMENT '最后查看时间',
  `view_count` int DEFAULT '0' COMMENT '查看次数',
  `study_duration` int DEFAULT '0' COMMENT '学习时长(秒)',
  `created_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `action` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_student_resource` (`student_id`,`resource_id`),
  KEY `idx_student_id` (`student_id`),
  KEY `idx_study_status` (`study_status`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_study_record`
--

LOCK TABLES `student_study_record` WRITE;
/*!40000 ALTER TABLE `student_study_record` DISABLE KEYS */;
/*!40000 ALTER TABLE `student_study_record` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_student`
--

DROP TABLE IF EXISTS `teacher_student`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_student` (
  `student_id` bigint NOT NULL,
  `teacher_id` bigint NOT NULL,
  PRIMARY KEY (`student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_student`
--

LOCK TABLES `teacher_student` WRITE;
/*!40000 ALTER TABLE `teacher_student` DISABLE KEYS */;
INSERT INTO `teacher_student` VALUES (1,3),(2,3);
/*!40000 ALTER TABLE `teacher_student` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_activity`
--

DROP TABLE IF EXISTS `user_activity`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_activity` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `login_date` date DEFAULT NULL,
  `session_duration` int DEFAULT NULL,
  `page_views` int DEFAULT NULL,
  `actions_count` int DEFAULT NULL,
  `created_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `user_activity_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3623 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_activity`
--

LOCK TABLES `user_activity` WRITE;
/*!40000 ALTER TABLE `user_activity` DISABLE KEYS */;
INSERT INTO `user_activity` VALUES (3516,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3517,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3518,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3519,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3520,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3521,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3522,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3523,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3524,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3525,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3526,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3527,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3528,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3529,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3530,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3531,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3532,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3533,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3534,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3535,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3536,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3537,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3538,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3539,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3540,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3541,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3542,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3543,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3544,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3545,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3546,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3547,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3548,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3549,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3550,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3551,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3552,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3553,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3554,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3555,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3556,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3557,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3558,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3559,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3560,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3561,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3562,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3563,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3564,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3565,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3566,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3567,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3568,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3569,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3570,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3571,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3572,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3573,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3574,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3575,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3576,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3577,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3578,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3579,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3580,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3581,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3582,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3583,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3584,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3585,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3586,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3587,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3588,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3589,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3590,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3591,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3592,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3593,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3594,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3595,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3596,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3597,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3598,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3599,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3600,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3601,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3602,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3603,3,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:53'),(3604,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3605,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3606,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3607,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3608,1,'2025-07-21',0,NULL,NULL,'2025-07-21 10:20:04'),(3609,4,'2025-07-21',0,NULL,NULL,'2025-07-21 10:21:34'),(3610,4,'2025-07-21',0,NULL,NULL,'2025-07-21 10:21:34'),(3611,4,'2025-07-21',0,NULL,NULL,'2025-07-21 10:21:34'),(3612,4,'2025-07-21',0,NULL,NULL,'2025-07-21 10:21:34'),(3613,4,'2025-07-21',0,NULL,NULL,'2025-07-21 10:21:34'),(3614,4,'2025-07-21',0,NULL,NULL,'2025-07-21 10:21:34'),(3615,4,'2025-07-21',0,NULL,NULL,'2025-07-21 10:21:34'),(3616,4,'2025-07-21',0,NULL,NULL,'2025-07-21 10:21:34'),(3617,4,'2025-07-21',0,NULL,NULL,'2025-07-21 10:21:34'),(3618,4,'2025-07-21',0,NULL,NULL,'2025-07-21 10:21:34'),(3619,4,'2025-07-21',0,NULL,NULL,'2025-07-21 10:21:34'),(3620,4,'2025-07-21',0,NULL,NULL,'2025-07-21 10:21:34'),(3621,4,'2025-07-21',0,NULL,NULL,'2025-07-21 10:21:34'),(3622,4,'2025-07-21',0,NULL,NULL,'2025-07-21 10:21:34');
/*!40000 ALTER TABLE `user_activity` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '用户唯一ID',
  `username` varchar(50) NOT NULL COMMENT '用户名',
  `password` varchar(50) NOT NULL DEFAULT '123456' COMMENT '密码',
  `name` varchar(50) NOT NULL COMMENT '姓名',
  `gender` tinyint NOT NULL COMMENT '性别',
  `role` tinyint NOT NULL,
  `identifier` varchar(10) NOT NULL COMMENT '学号 / 教师号 / 管理员号',
  `create_time` timestamp NULL DEFAULT NULL COMMENT '注册时间',
  `update_time` timestamp NULL DEFAULT NULL COMMENT '最后修改时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=60 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'s1','1','student_1',1,1,'11111111','2025-07-20 09:37:55','2025-07-21 01:41:33'),(2,'s2','1','student_2',2,1,'22222222','2025-07-20 09:39:03','2025-07-21 01:41:44'),(3,'t1','1','teacher_1',1,2,'33333335','2025-07-20 09:39:41','2025-07-21 02:21:17'),(4,'a1','1','admin_1',1,3,'444','2025-07-20 09:39:44','2025-07-20 09:39:44');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-07-21 22:49:12
