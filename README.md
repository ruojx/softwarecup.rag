## 本地轻量 RAG 服务（路线A）

### 功能
- 对教师上传资源（PDF/DOCX/PPTX）进行抽取、切分、向量化并写入本地向量库（Chroma 持久化目录）
- 提供检索接口：按 `resourceIds/teacherIds` 过滤，返回 TopK 片段与引用信息
- 提供生成接口：将检索片段（最小化）注入到 LLM Prompt，返回 **答案 + 引用**

### 启动（Windows PowerShell）
1. 进入目录：
```bash
cd rag_service
```
2. 创建并激活虚拟环境（可选）：
```bash
python -m venv .venv
.\.venv\Scripts\Activate.ps1
```
3. 安装依赖：
```bash
pip install -r requirements.txt
```
4. 设置环境变量（不要写进代码里）：
```bash
$env:BAILIAN_API_KEY="你的百炼APIKey"
$env:BAILIAN_BASE_URL="https://dashscope.aliyuncs.com"  # 如需可改
$env:CHROMA_DIR=".\chroma_store"
$env:RAG_PORT="5005"
```
5. 启动：
```bash
python app.py
```

### 接口
- `POST /rag/index`
  - 入参：`resourceId, resourceUrl, resourceType, resourceName, teacherId`
- `POST /rag/retrieve`
  - 入参：`question, topK, resourceIds(optional), teacherIds(optional)`
- `POST /rag/generate`
  - 入参：`question, topK, resourceIds(optional), teacherIds(optional), llmEnabled`

### 说明
- V1 默认不做 OCR（图片/扫描件 PDF 可后续加开关）
- 百炼 key 必须从环境变量注入，避免泄露

