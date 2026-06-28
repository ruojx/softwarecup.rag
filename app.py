import os
import re
import time
import json
import math
import sqlite3
from typing import List, Dict, Any
from urllib.parse import unquote

import requests
from dotenv import load_dotenv
from flask import Flask, request, jsonify
from flask_cors import CORS

from pypdf import PdfReader
from docx import Document
from pptx import Presentation

load_dotenv()


def env_bool(name: str, default: bool) -> bool:
    v = os.getenv(name)
    if v is None:
        return default
    return v.strip().lower() in ("1", "true", "yes", "y", "on")


BAILIAN_API_KEY = os.getenv("BAILIAN_API_KEY", "").strip()
BAILIAN_BASE_URL = os.getenv("BAILIAN_BASE_URL", "https://dashscope.aliyuncs.com").strip().rstrip("/")
CHROMA_DIR = os.getenv("CHROMA_DIR", "./chroma_store")
RAG_PORT = int(os.getenv("RAG_PORT", "5005"))
RAG_DB = os.getenv("RAG_DB", os.path.join(CHROMA_DIR, "rag_store.sqlite3"))

DESENSITIZE_ENABLED = env_bool("RAG_DESENSITIZE", True)
LLM_ENABLED_DEFAULT = env_bool("RAG_LLM_ENABLED", True)

# 百炼 embedding / LLM 模型名（按需改）
BAILIAN_EMBEDDING_MODEL = os.getenv("BAILIAN_EMBEDDING_MODEL", "text-embedding-v2").strip()
BAILIAN_LLM_MODEL = os.getenv("BAILIAN_LLM_MODEL", "qwen-plus").strip()


app = Flask(__name__)
CORS(app)

@app.get("/health")
def health():
    try:
        conn = get_db()
        cur = conn.execute("SELECT COUNT(1) FROM rag_chunks")
        chunk_count = int(cur.fetchone()[0] or 0)
        conn.close()
    except Exception:
        chunk_count = None
    return jsonify({
        "status": "ok",
        "llmEnabledDefault": bool(LLM_ENABLED_DEFAULT),
        "desensitizeEnabled": bool(DESENSITIZE_ENABLED),
        "embeddingModel": BAILIAN_EMBEDDING_MODEL,
        "llmModel": BAILIAN_LLM_MODEL,
        "chromaDir": CHROMA_DIR,
        "db": RAG_DB,
        "chunkCount": chunk_count,
    })

@app.get("/rag/indexedResources")
def indexed_resources():
    """
    查询已入库资源（按 resource_id 聚合）
    可选参数：
      page=1, pageSize=20
      teacherId, resourceType, keyword(模糊匹配 resource_name), resourceId
    """
    try:
        page = int(request.args.get("page", "1") or 1)
        page_size = int(request.args.get("pageSize", "20") or 20)
    except Exception:
        page, page_size = 1, 20
    if page <= 0:
        page = 1
    if page_size <= 0:
        page_size = 20
    if page_size > 200:
        page_size = 200
    offset = (page - 1) * page_size

    teacher_id = request.args.get("teacherId")
    resource_type = (request.args.get("resourceType") or "").strip().lower()
    keyword = (request.args.get("keyword") or "").strip()
    resource_id = request.args.get("resourceId")

    # 兼容前端 url encode
    try:
        if keyword:
            keyword = unquote(keyword)
    except Exception:
        pass

    try:
        conn = get_db()

        where = " WHERE 1=1"
        params = []
        if resource_id:
            where += " AND resource_id = ?"
            params.append(int(resource_id))
        if teacher_id:
            where += " AND teacher_id = ?"
            params.append(int(teacher_id))
        if resource_type:
            where += " AND resource_type = ?"
            params.append(resource_type)
        if keyword:
            where += " AND (resource_name LIKE ?)"
            params.append(f"%{keyword}%")

        total_sql = "SELECT COUNT(1) FROM (SELECT resource_id FROM rag_chunks" + where + " GROUP BY resource_id) t"
        total = int(conn.execute(total_sql, params).fetchone()[0] or 0)

        list_sql = (
            "SELECT resource_id, teacher_id, resource_name, resource_type, "
            "COUNT(1) AS chunkCount, MAX(chunk_index) AS maxChunkIndex "
            "FROM rag_chunks" + where +
            " GROUP BY resource_id, teacher_id, resource_name, resource_type "
            "ORDER BY chunkCount DESC, resource_id DESC "
            "LIMIT ? OFFSET ?"
        )
        rows = conn.execute(list_sql, params + [page_size, offset]).fetchall()
        conn.close()

        items = []
        for r in rows:
            items.append({
                "resourceId": r[0],
                "teacherId": r[1],
                "resourceName": r[2],
                "resourceType": r[3],
                "chunkCount": int(r[4] or 0),
                "maxChunkIndex": int(r[5] or 0),
            })
        return jsonify({"code": 1, "msg": "ok", "data": {"page": page, "pageSize": page_size, "total": total, "items": items}})
    except Exception as e:
        return jsonify({"code": 0, "msg": str(e)}), 500

def get_db() -> sqlite3.Connection:
    os.makedirs(CHROMA_DIR, exist_ok=True)
    conn = sqlite3.connect(RAG_DB)
    conn.execute("""
      CREATE TABLE IF NOT EXISTS rag_chunks (
        id TEXT PRIMARY KEY,
        resource_id INTEGER NOT NULL,
        teacher_id INTEGER,
        resource_name TEXT,
        resource_type TEXT,
        chunk_index INTEGER,
        text TEXT,
        embedding_json TEXT
      )
    """)
    conn.execute("CREATE INDEX IF NOT EXISTS idx_rag_resource ON rag_chunks(resource_id)")
    conn.execute("CREATE INDEX IF NOT EXISTS idx_rag_teacher ON rag_chunks(teacher_id)")
    return conn


PHONE_RE = re.compile(r"1\d{10}")
EMAIL_RE = re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}")
ID_RE = re.compile(r"\b\d{17}[\dXx]\b")


def desensitize(text: str) -> str:
    if not DESENSITIZE_ENABLED or not text:
        return text or ""
    t = text
    t = PHONE_RE.sub("[手机号]", t)
    t = EMAIL_RE.sub("[邮箱]", t)
    t = ID_RE.sub("[证件号]", t)
    return t


def chunk_text(text: str, chunk_size: int = 800, overlap: int = 120) -> List[str]:
    text = (text or "").strip()
    if not text:
        return []
    # 简单按段落清洗
    text = re.sub(r"\r\n", "\n", text)
    text = re.sub(r"\n{3,}", "\n\n", text)
    pieces = []
    i = 0
    n = len(text)
    while i < n:
        j = min(i + chunk_size, n)
        pieces.append(text[i:j])
        if j >= n:
            break
        i = max(0, j - overlap)
    return [p.strip() for p in pieces if p.strip()]

def cosine(a: List[float], b: List[float]) -> float:
    if not a or not b or len(a) != len(b):
        return 0.0
    dot = 0.0
    na = 0.0
    nb = 0.0
    for i in range(len(a)):
        x = float(a[i])
        y = float(b[i])
        dot += x * y
        na += x * x
        nb += y * y
    if na <= 0 or nb <= 0:
        return 0.0
    return dot / (math.sqrt(na) * math.sqrt(nb))


def extract_pdf_text(url: str) -> str:
    r = requests.get(url, timeout=30)
    r.raise_for_status()
    reader = PdfReader(io_bytes(r.content))
    out = []
    for idx, page in enumerate(reader.pages):
        try:
            txt = page.extract_text() or ""
        except Exception:
            txt = ""
        if txt.strip():
            out.append(f"[page={idx+1}]\n{txt}")
    return "\n\n".join(out)


def extract_docx_text(url: str) -> str:
    r = requests.get(url, timeout=30)
    r.raise_for_status()
    doc = Document(io_bytes(r.content))
    out = []
    for p in doc.paragraphs:
        if p.text and p.text.strip():
            out.append(p.text.strip())
    return "\n".join(out)


def extract_pptx_text(url: str) -> str:
    r = requests.get(url, timeout=30)
    r.raise_for_status()
    prs = Presentation(io_bytes(r.content))
    out = []
    for i, slide in enumerate(prs.slides):
        slide_texts = []
        for shape in slide.shapes:
            if hasattr(shape, "text") and shape.text and shape.text.strip():
                slide_texts.append(shape.text.strip())
        if slide_texts:
            out.append(f"[slide={i+1}]\n" + "\n".join(slide_texts))
    return "\n\n".join(out)


def io_bytes(content: bytes):
    # lazy import to avoid top-level extra dependency
    import io
    return io.BytesIO(content)


def bailian_embed(texts: List[str]) -> List[List[float]]:
    if not BAILIAN_API_KEY:
        raise RuntimeError("BAILIAN_API_KEY 未设置")
    # DashScope embedding API（百炼）常见用法：POST /api/v1/services/embeddings/text-embedding/text-embedding
    url = f"{BAILIAN_BASE_URL}/api/v1/services/embeddings/text-embedding/text-embedding"
    headers = {
        "Authorization": f"Bearer {BAILIAN_API_KEY}",
        "Content-Type": "application/json",
    }
    vectors = []
    for t in texts:
        payload = {
            "model": BAILIAN_EMBEDDING_MODEL,
            "input": {"texts": [t]},
        }
        resp = requests.post(url, json=payload, headers=headers, timeout=30)
        resp.raise_for_status()
        data = resp.json()
        emb = data.get("output", {}).get("embeddings", [])
        if not emb:
            raise RuntimeError("embedding 返回为空")
        vectors.append(emb[0].get("embedding"))
    return vectors


def bailian_generate(prompt: str) -> str:
    if not BAILIAN_API_KEY:
        raise RuntimeError("BAILIAN_API_KEY 未设置")
    url = f"{BAILIAN_BASE_URL}/api/v1/services/aigc/text-generation/generation"
    headers = {
        "Authorization": f"Bearer {BAILIAN_API_KEY}",
        "Content-Type": "application/json",
    }
    payload = {
        "model": BAILIAN_LLM_MODEL,
        "input": {"prompt": prompt},
        "parameters": {"result_format": "text"},
    }
    resp = requests.post(url, json=payload, headers=headers, timeout=60)
    resp.raise_for_status()
    data = resp.json()
    return (data.get("output", {}) or {}).get("text", "") or ""


@app.post("/rag/index")
def rag_index():
    """
    入参:
      resourceId, resourceUrl, resourceType(pdf/docx/pptx), resourceName, teacherId
    """
    body = request.get_json(force=True) or {}
    resource_id = body.get("resourceId")
    url = body.get("resourceUrl")
    rtype = (body.get("resourceType") or "").lower()
    rname = body.get("resourceName") or ""
    teacher_id = body.get("teacherId")

    if not resource_id or not url or not rtype:
        return jsonify({"code": 0, "msg": "缺少参数 resourceId/resourceUrl/resourceType"}), 400

    t0 = time.time()
    try:
        if rtype in ("pdf",):
            text = extract_pdf_text(url)
        elif rtype in ("doc", "docx"):
            text = extract_docx_text(url)
        elif rtype in ("ppt", "pptx"):
            text = extract_pptx_text(url)
        else:
            return jsonify({"code": 0, "msg": f"暂不支持的资源类型: {rtype}"}), 400

        text = desensitize(text)
        chunks = chunk_text(text)
        if not chunks:
            return jsonify({"code": 0, "msg": "抽取文本为空（可能是扫描件，需要OCR）"}), 400

        # embedding（最小化：逐 chunk）
        vectors = bailian_embed(chunks)

        conn = get_db()
        conn.execute("DELETE FROM rag_chunks WHERE resource_id = ?", (int(resource_id),))

        for i, ch in enumerate(chunks):
            cid = f"{resource_id}_{i}"
            emb_json = json.dumps(vectors[i], ensure_ascii=False)
            conn.execute(
                "INSERT OR REPLACE INTO rag_chunks(id, resource_id, teacher_id, resource_name, resource_type, chunk_index, text, embedding_json) "
                "VALUES(?,?,?,?,?,?,?,?)",
                (cid, int(resource_id), int(teacher_id) if teacher_id is not None else None, rname, rtype, i, ch, emb_json)
            )
        conn.commit()
        conn.close()
        return jsonify({"code": 1, "msg": "ok", "data": {"chunkCount": len(chunks), "ms": int((time.time()-t0)*1000)}})
    except Exception as e:
        return jsonify({"code": 0, "msg": str(e)}), 500


@app.post("/rag/retrieve")
def rag_retrieve():
    """
    入参:
      question, topK=5, resourceIds?, teacherIds?
    """
    body = request.get_json(force=True) or {}
    question = (body.get("question") or "").strip()
    top_k = int(body.get("topK") or 5)
    resource_ids = body.get("resourceIds") or []
    teacher_ids = body.get("teacherIds") or []

    if not question:
        return jsonify({"code": 0, "msg": "question 不能为空"}), 400

    try:
        q = desensitize(question)
        q_vec = bailian_embed([q])[0]

        conn = get_db()
        sql = "SELECT id, resource_id, teacher_id, resource_name, resource_type, chunk_index, text, embedding_json FROM rag_chunks WHERE 1=1"
        params = []
        if resource_ids:
            sql += " AND resource_id IN (" + ",".join(["?"] * len(resource_ids)) + ")"
            params.extend([int(x) for x in resource_ids])
        if teacher_ids:
            sql += " AND teacher_id IN (" + ",".join(["?"] * len(teacher_ids)) + ")"
            params.extend([int(x) for x in teacher_ids])
        rows = conn.execute(sql, params).fetchall()
        conn.close()

        scored = []
        for row in rows:
            emb = json.loads(row[7]) if row[7] else []
            s = cosine(q_vec, emb)
            scored.append((s, row))
        scored.sort(key=lambda x: x[0], reverse=True)
        top = scored[:top_k]

        chunks = []
        for s, row in top:
            chunks.append({
                "text": row[6],
                "score": float(s),
                "meta": {
                    "resourceId": row[1],
                    "teacherId": row[2],
                    "resourceName": row[3],
                    "resourceType": row[4],
                    "chunkIndex": row[5],
                }
            })
        return jsonify({"code": 1, "msg": "ok", "data": {"chunks": chunks}})
    except Exception as e:
        return jsonify({"code": 0, "msg": str(e)}), 500


@app.post("/rag/generate")
def rag_generate():
    """
    入参:
      question, topK=5, resourceIds?, teacherIds?, llmEnabled?
    出参:
      answer + citations(chunks meta)
    """
    body = request.get_json(force=True) or {}
    question = (body.get("question") or "").strip()
    llm_enabled = body.get("llmEnabled")
    if llm_enabled is None:
        llm_enabled = LLM_ENABLED_DEFAULT

    # 先检索（复用内部逻辑）
    try:
        q = desensitize(question)
        q_vec = bailian_embed([q])[0]
        top_k = int(body.get("topK") or 5)
        resource_ids = body.get("resourceIds") or []
        teacher_ids = body.get("teacherIds") or []

        conn = get_db()
        sql = "SELECT id, resource_id, teacher_id, resource_name, resource_type, chunk_index, text, embedding_json FROM rag_chunks WHERE 1=1"
        params = []
        if resource_ids:
            sql += " AND resource_id IN (" + ",".join(["?"] * len(resource_ids)) + ")"
            params.extend([int(x) for x in resource_ids])
        if teacher_ids:
            sql += " AND teacher_id IN (" + ",".join(["?"] * len(teacher_ids)) + ")"
            params.extend([int(x) for x in teacher_ids])
        rows = conn.execute(sql, params).fetchall()
        conn.close()

        scored = []
        for row in rows:
            emb = json.loads(row[7]) if row[7] else []
            s = cosine(q_vec, emb)
            scored.append((s, row))
        scored.sort(key=lambda x: x[0], reverse=True)
        top = scored[:top_k]

        chunks = []
        for s, row in top:
            chunks.append({
                "text": row[6],
                "score": float(s),
                "meta": {
                    "resourceId": row[1],
                    "teacherId": row[2],
                    "resourceName": row[3],
                    "resourceType": row[4],
                    "chunkIndex": row[5],
                }
            })
    except Exception as e:
        return jsonify({"code": 0, "msg": str(e)}), 500

    # 最小化：限制每段长度，且只取 topK
    ctx_parts = []
    citations = []
    for i, ch in enumerate(chunks):
        txt = (ch.get("text") or "").strip()
        if len(txt) > 1000:
            txt = txt[:1000] + "..."
        meta = ch.get("meta") or {}
        ctx_parts.append(f"[{i+1}] {txt}")
        citations.append({
            "index": i + 1,
            "resourceId": meta.get("resourceId"),
            "resourceName": meta.get("resourceName"),
            "resourceType": meta.get("resourceType"),
            "chunkIndex": meta.get("chunkIndex"),
            "score": ch.get("score"),
        })

    if not llm_enabled:
        return jsonify({"code": 1, "msg": "ok", "data": {"answer": "", "citations": citations, "chunks": chunks}})

    try:
        prompt = (
            "你是学校学习系统的AI助教。请严格基于【参考资料】回答，无法从资料中得到就说明无法确定。\n\n"
            f"【问题】\n{desensitize(question)}\n\n"
            "【参考资料】\n" + "\n\n".join(ctx_parts) + "\n\n"
            "【回答要求】\n"
            "1) 给出清晰、条理化的回答\n"
            "2) 最后输出“引用：”并列出引用编号（如 [1][3]）\n"
        )
        ans = bailian_generate(prompt)
        return jsonify({"code": 1, "msg": "ok", "data": {"answer": ans, "citations": citations}})
    except Exception as e:
        return jsonify({"code": 0, "msg": str(e)}), 500


if __name__ == "__main__":
    os.makedirs(CHROMA_DIR, exist_ok=True)
    app.run(host="0.0.0.0", port=RAG_PORT, debug=True)

