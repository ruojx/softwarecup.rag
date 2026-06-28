from flask import Flask, request, jsonify
from transformers import AutoTokenizer, AutoModelForCausalLM
import torch
import requests
from docx import Document
from docx.shared import Pt
from docx.enum.text import WD_PARAGRAPH_ALIGNMENT
from markdown import markdown
from bs4 import BeautifulSoup
from datetime import datetime
from reportlab.pdfgen import canvas
from io import BytesIO
from datetime import datetime
import os
from reportlab.pdfgen import canvas
from werkzeug.utils import secure_filename
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
import re
import fitz  # PyMuPDF 用于PDF文本提取
from markdown import markdown
from bs4 import BeautifulSoup
from urllib.parse import urlparse

app = Flask(__name__)

# ========== 动态解析 URL ==========
# Set AI_PUBLIC_URL to the external Matpool URL when deploying, for example:
# https://hz-t3.matpool.com:26262?token=xxxx
url = os.getenv("AI_PUBLIC_URL", "http://localhost:5001")
parsed_url = urlparse(url)
scheme = parsed_url.scheme or "http"
domain = parsed_url.hostname or "localhost"
port = str(parsed_url.port or (443 if scheme == "https" else 5001))

# ========== 根路径处理 ==========
ROOT_DIR = os.path.abspath(os.path.dirname(__file__)) if "__file__" in globals() else os.path.abspath(os.getcwd())
HOSTNAME = domain
PORT = port
BASE_URL = f"{scheme}://{HOSTNAME}:{PORT}"

STATIC_FOLDER = os.path.join(ROOT_DIR, "static")
UPLOAD_FOLDER = os.path.join(STATIC_FOLDER, "upload")
GENERATE_FOLDER = os.path.join(STATIC_FOLDER, "generate")
FONT_FOLDER = os.getenv("AI_FONT_DIR", os.path.join(ROOT_DIR, "fonts"))
MODEL_FOLDER = os.getenv("AI_MODEL_DIR", os.path.join(ROOT_DIR, "Qwen2.5_7B_Instruct"))

UPLOAD_URL_BASE = f"{BASE_URL}/static/upload"
GENERATE_URL_BASE = f"{BASE_URL}/static/generate"

# ========== 字体注册 ==========
FONT_PATH = os.path.join(FONT_FOLDER, "NotoSansSC-Regular.ttf")
if not os.path.isfile(FONT_PATH):
    raise FileNotFoundError(f"字体文件未找到: {FONT_PATH}")
pdfmetrics.registerFont(TTFont("NotoSans", FONT_PATH))

# ========== 模型加载 ==========
if not os.path.isdir(MODEL_FOLDER):
    raise FileNotFoundError(f"模型目录不存在: {MODEL_FOLDER}")

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
tokenizer = AutoTokenizer.from_pretrained(MODEL_FOLDER, trust_remote_code=True, local_files_only=True)
model = AutoModelForCausalLM.from_pretrained(
    MODEL_FOLDER,
    trust_remote_code=True,
    local_files_only=True,
    torch_dtype=torch.float16 if device.type == "cuda" else torch.float32
).to(device)

# ========== 工具函数 ==========
def download_and_store_docx_from_url(url):
    response = requests.get(url, timeout=10)
    if response.status_code != 200:
        return None, f"[下载失败: {url}]"
    filename = secure_filename(url.split("/")[-1])
    os.makedirs(UPLOAD_FOLDER, exist_ok=True)
    file_path = os.path.join(UPLOAD_FOLDER, filename)
    with open(file_path, "wb") as f:
        f.write(response.content)
    return file_path, None

def extract_text_from_pdf(pdf_path):
    text_parts = []
    doc = fitz.open(pdf_path)
    for page in doc:
        text = page.get_text()
        if text.strip():
            text_parts.append(text.strip())
    doc.close()
    return "\n".join(text_parts)

def generate_response_by_messages(messages, max_new_tokens=3072, temperature=0.7, do_sample=False):
    text = tokenizer.apply_chat_template(messages, tokenize=False, add_generation_prompt=True)
    inputs = tokenizer(text, return_tensors="pt").to(device)
    with torch.no_grad():
        outputs = model.generate(
            **inputs,
            max_new_tokens=max_new_tokens,
            temperature=temperature,
            do_sample=do_sample
        )
    return tokenizer.decode(outputs[0][inputs.input_ids.shape[1]:], skip_special_tokens=True)


# 需要补充的 import（文件顶部或该函数上方引入一次即可）
from docx.shared import Pt, Cm
from docx.enum.text import WD_PARAGRAPH_ALIGNMENT
from docx.enum.section import WD_SECTION
from docx.opc.constants import RELATIONSHIP_TYPE as RT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from bs4 import BeautifulSoup, NavigableString
from markdown import markdown
from io import BytesIO
import re, requests, os
from datetime import datetime
from docx import Document

def _set_run_font_cn(run, name="Noto Sans SC"):
    run.font.name = name
    r = run._element.rPr.rFonts
    r.set(qn('w:ascii'), name)
    r.set(qn('w:hAnsi'), name)
    r.set(qn('w:eastAsia'), name)

def _ensure_doc_styles(doc):
    section = doc.sections[0]
    section.top_margin = Cm(2.5)
    section.bottom_margin = Cm(2.5)
    section.left_margin = Cm(2.8)
    section.right_margin = Cm(2.8)

    normal = doc.styles['Normal']
    normal.font.name = 'Noto Sans SC'
    normal._element.rPr.rFonts.set(qn('w:eastAsia'), 'Noto Sans SC')
    normal.font.size = Pt(12)
    pf = normal.paragraph_format
    pf.line_spacing = 1.5
    pf.space_before = Pt(0)
    pf.space_after = Pt(6)

    for lvl, size, space_b, space_a in [(1, 20, 16, 8), (2, 16, 12, 6), (3, 14, 10, 6)]:
        st = doc.styles[f'Heading {lvl}']
        st.font.name = 'Noto Sans SC'
        st._element.rPr.rFonts.set(qn('w:eastAsia'), 'Noto Sans SC')
        st.font.size = Pt(size)
        st.font.bold = True
        sp = st.paragraph_format
        sp.space_before = Pt(space_b)
        sp.space_after = Pt(space_a)
        sp.line_spacing = 1.35
        sp.keep_with_next = True

    # 引用
    if 'Quote' in doc.styles:
        q = doc.styles['Quote']
    else:
        q = doc.styles.add_style('Quote', 1)
    q.font.italic = True
    q.font.name = 'Noto Sans SC'
    q._element.rPr.rFonts.set(qn('w:eastAsia'), 'Noto Sans SC')
    q.paragraph_format.left_indent = Pt(18)
    q.paragraph_format.space_before = Pt(6)
    q.paragraph_format.space_after = Pt(6)

    # 代码块
    if 'Code' in doc.styles:
        c = doc.styles['Code']
    else:
        c = doc.styles.add_style('Code', 1)
    c.font.name = 'Consolas'
    c.font.size = Pt(10)
    c.paragraph_format.left_indent = Pt(12)
    c.paragraph_format.space_before = Pt(6)
    c.paragraph_format.space_after = Pt(6)

def _add_hyperlink(paragraph, url, text):
    part = paragraph.part
    r_id = part.relate_to(url, RT.HYPERLINK, is_external=True)
    hyperlink = OxmlElement('w:hyperlink')
    hyperlink.set(qn('r:id'), r_id)
    new_run = OxmlElement('w:r'); rPr = OxmlElement('w:rPr')
    u = OxmlElement('w:u'); u.set(qn('w:val'), 'single'); rPr.append(u)
    color = OxmlElement('w:color'); color.set(qn('w:val'), '0563C1'); rPr.append(color)
    t = OxmlElement('w:t'); t.text = text
    new_run.append(rPr); new_run.append(t)
    hyperlink.append(new_run)
    paragraph._p.append(hyperlink)

def _add_page_number(footer_paragraph):
    run = footer_paragraph.add_run(); _set_run_font_cn(run)
    fld_begin = OxmlElement('w:fldChar'); fld_begin.set(qn('w:fldCharType'), 'begin')
    instr = OxmlElement('w:instrText'); instr.set(qn('xml:space'), 'preserve'); instr.text = ' PAGE '
    fld_end = OxmlElement('w:fldChar'); fld_end.set(qn('w:fldCharType'), 'end')
    r = run._r; r.append(fld_begin); r.append(instr); r.append(fld_end)

def _add_toc(paragraph):
    run = paragraph.add_run(); _set_run_font_cn(run)
    begin = OxmlElement('w:fldChar'); begin.set(qn('w:fldCharType'), 'begin')
    instr = OxmlElement('w:instrText'); instr.set(qn('xml:space'), 'preserve'); instr.text = r'TOC \o "1-3" \h \z \u'
    sep = OxmlElement('w:fldChar'); sep.set(qn('w:fldCharType'), 'separate')
    end = OxmlElement('w:fldChar'); end.set(qn('w:fldCharType'), 'end')
    r = run._r; r.append(begin); r.append(instr); r.append(sep); r.append(end)

def _add_hr(paragraph):
    """段落下方加一条细分隔线."""
    p = paragraph._p
    pPr = p.get_or_add_pPr()
    pbdr = OxmlElement('w:pBdr')
    bottom = OxmlElement('w:bottom')
    bottom.set(qn('w:val'), 'single'); bottom.set(qn('w:sz'), '6'); bottom.set(qn('w:space'), '1'); bottom.set(qn('w:color'), '999999')
    pbdr.append(bottom); pPr.append(pbdr)

def _smart_markdown(text):
    lines = [l.rstrip() for l in text.splitlines()]
    out = []
    first_non_empty_used = False
    for i, line in enumerate(lines):
        if not line.strip():
            out.append(line); continue
        if not first_non_empty_used:
            out.append("# " + line.strip())
            first_non_empty_used = True
            continue
        # 一、二、三……
        if re.match(r'^[一二三四五六七八九十][、.．]\s*', line):
            # 先把正则结果算出来，避免在 f-string 的 {} 内出现反斜杠
            cleaned = re.sub(r'^[一二三四五六七八九十][、.．]\s*', '', line).strip()
            out.append("## " + cleaned)
            continue
        # 导入环节（5分钟）/ 小组讨论（10分钟）等 => 三级标题
        if re.search(r'（\d+分钟）|\(\d+min\)', line):
            out.append("### " + line.strip())
            continue
        # 教师活动 / 学生活动 => 四级标题
        if line.strip().startswith("教师活动") or line.strip().startswith("学生活动"):
            out.append("#### " + line.strip())
            continue
        out.append(line)
    return "\n".join(out)

def save_to_docx_and_pdf(text, prefix):
    """
    无封面、无目录：直接从正文开始渲染到 Word，
    仍保留：页眉（右侧标题）、页脚页码、统一行距/段距/字体、标题层级、列表/表格/代码/图片等样式。
    PDF 仍用原先的行式渲染。
    """
    timestamp = datetime.now().strftime("%Y%m%d%H%M%S")
    base_filename = f"{prefix}_{timestamp}"

    os.makedirs(GENERATE_FOLDER, exist_ok=True)
    docx_path = os.path.join(GENERATE_FOLDER, f"{base_filename}.docx")
    pdf_path  = os.path.join(GENERATE_FOLDER, f"{base_filename}.pdf")

    # —— Markdown 预处理：把中文编号等转成更有层次的标题
    text_md = _smart_markdown(text)

    # —— Markdown -> HTML（支持代码块/表格）
    html = markdown(text_md, extensions=['fenced_code', 'tables'])
    soup = BeautifulSoup(html, "html.parser")

    # —— 创建文档 & 基础样式
    doc = Document()
    _ensure_doc_styles(doc)
    section = doc.sections[0]

    # —— 页眉/页脚（仍保留）
    # 取第一个 h1 作为标题；没有就用 prefix
    first_h1 = next((c.get_text(strip=True) for c in soup.children if getattr(c, 'name', None) == 'h1'), None)
    title = first_h1 or prefix

    header = section.header
    h_para = header.paragraphs[0] if header.paragraphs else header.add_paragraph()
    h_para.alignment = WD_PARAGRAPH_ALIGNMENT.RIGHT
    h_run = h_para.add_run(title)
    _set_run_font_cn(h_run)

    footer = section.footer
    f_para = footer.paragraphs[0] if footer.paragraphs else footer.add_paragraph()
    f_para.alignment = WD_PARAGRAPH_ALIGNMENT.CENTER
    f_para_run = f_para.add_run("第 ")
    _set_run_font_cn(f_para_run)
    _add_page_number(f_para)
    f_para.add_run(" 页")

    # —— 正文（直接开始，无封面、无目录、无额外分节）
    max_pic_width = section.page_width - section.left_margin - section.right_margin

    def add_rich_paragraph_from_inline(parent_p, container):
        from bs4 import NavigableString
        for node in container.children:
            if isinstance(node, NavigableString):
                if str(node):
                    run = parent_p.add_run(str(node))
                    _set_run_font_cn(run)
            elif getattr(node, 'name', None) in ['strong', 'b']:
                run = parent_p.add_run(node.get_text()); _set_run_font_cn(run); run.bold = True
            elif node.name in ['em', 'i']:
                run = parent_p.add_run(node.get_text()); _set_run_font_cn(run); run.italic = True
            elif node.name == 'code' and node.parent.name != 'pre':
                run = parent_p.add_run(node.get_text()); run.font.name = 'Consolas'; run.font.size = Pt(10)
            elif node.name == 'a':
                _add_hyperlink(parent_p, node.get('href', ''), node.get_text())
            elif node.name == 'img':
                try:
                    src = node.get('src', '')
                    if src:
                        resp = requests.get(src, timeout=10)
                        if resp.status_code == 200:
                            img_stream = BytesIO(resp.content)
                            pic_p = parent_p if parent_p.text == "" else doc.add_paragraph()
                            pic_run = pic_p.add_run()
                            pic_run.add_picture(img_stream, width=max_pic_width)
                except Exception:
                    pass
            else:
                if node.get_text():
                    run = parent_p.add_run(node.get_text()); _set_run_font_cn(run)

    def handle_table(table_tag):
        rows = table_tag.find_all('tr', recursive=False)
        if not rows:
            return
        cols_count = max(len(r.find_all(['td','th'], recursive=False)) for r in rows)
        t = doc.add_table(rows=len(rows), cols=cols_count, style='Table Grid')
        t.autofit = True
        for r_idx, tr in enumerate(rows):
            cells = tr.find_all(['td','th'], recursive=False)
            for c_idx, cell in enumerate(cells):
                para = t.cell(r_idx, c_idx).paragraphs[0]
                # 清掉默认 run
                while para.runs:
                    para.runs[0]._element.getparent().remove(para.runs[0]._r)
                add_rich_paragraph_from_inline(para, cell)

    for elem in soup.children:
        if not getattr(elem, 'name', None):
            continue
        name = elem.name

        if name in ['h1', 'h2', 'h3']:
            lvl = min(int(name[1]), 3)
            p = doc.add_paragraph(style=f'Heading {lvl}')
            add_rich_paragraph_from_inline(p, elem)

        elif name == 'h4':
            p = doc.add_paragraph(style='Heading 3')
            add_rich_paragraph_from_inline(p, elem)

        elif name == 'p':
            p = doc.add_paragraph()
            add_rich_paragraph_from_inline(p, elem)

        elif name in ['ul', 'ol']:
            ordered = (name == 'ol')
            for li in elem.find_all('li', recursive=False):
                style = 'List Number' if ordered else 'List Bullet'
                p = doc.add_paragraph(style=style)
                add_rich_paragraph_from_inline(p, li)

        elif name == 'blockquote':
            p = doc.add_paragraph(style='Quote')
            add_rich_paragraph_from_inline(p, elem)

        elif name == 'pre':  # 代码块
            code = elem.get_text()
            p = doc.add_paragraph(style='Code')
            run = p.add_run(code); run.font.name = 'Consolas'; run.font.size = Pt(10)

        elif name == 'table':
            handle_table(elem)

        elif name == 'img':
            try:
                src = elem.get('src', '')
                if src:
                    resp = requests.get(src, timeout=10)
                    if resp.status_code == 200:
                        img_stream = BytesIO(resp.content)
                        doc.add_picture(img_stream, width=max_pic_width)
            except Exception:
                pass

        else:
            text_content = elem.get_text(strip=True)
            if text_content:
                doc.add_paragraph(text_content)

    # 若你前面实现了 _enable_update_fields_on_open，可调用；没有也无妨
    try:
        _enable_update_fields_on_open(doc)
    except Exception:
        pass

    doc.save(docx_path)

    # —— PDF（保留原逻辑）
    from reportlab.pdfgen import canvas as _canvas
    from reportlab.pdfbase import pdfmetrics
    from reportlab.pdfbase.ttfonts import TTFont
    pdfmetrics.registerFont(TTFont("NotoSans", FONT_PATH))
    c = _canvas.Canvas(pdf_path)
    c.setFont("NotoSans", 12)
    y = 800
    for line in text.splitlines():
        if y < 50:
            c.showPage(); y = 800; c.setFont("NotoSans", 12)
        c.drawString(50, y, line); y -= 20
    c.save()

    return f"{GENERATE_URL_BASE}/{base_filename}.docx"

# ========== 主接口 ==========
@app.route('/ai', methods=['POST'])
def ai_interface():
    try:
        payload = request.get_json()
        task = payload.get("task")
        data = payload.get("data", {})

        # 文件读取逻辑
        full_text = ""
        if task in ("generateTeachingPlan", "generateQuestion", "generateTeacherAnswer", "generateStudentChat"):
            file_urls = data.get("fileUrls", [])
            file_texts = []
            for url in file_urls:
                local_path, err = download_and_store_docx_from_url(url)
                if err:
                    file_texts.append(err)
                    continue

                filename_lower = local_path.lower()
                if filename_lower.endswith('.pdf'):
                    text = extract_text_from_pdf(local_path)
                    file_texts.append(text)
                elif filename_lower.endswith('.docx'):
                    doc = Document(local_path)
                    text_parts = []

                    # 提取段落
                    for para in doc.paragraphs:
                        if para.text.strip():
                            text_parts.append(para.text.strip())

                    # 提取表格
                    for table in doc.tables:
                        for row in table.rows:
                            row_text = []
                            for cell in row.cells:
                                cell_text = cell.text.strip()
                                if cell_text:
                                    row_text.append(cell_text)
                            if row_text:
                                text_parts.append(" | ".join(row_text))

                    text = "\n".join(text_parts)
                    file_texts.append(text)
                else:
                    file_texts.append(f"[不支持的文件格式: {local_path}]")
            full_text = "\n\n".join(file_texts)
            print(full_text)

        # 根据不同任务生成响应
        if task == "generateTeachingPlan":
            remark = data.get("remark", "")
            messages = [
                {"role": "system", "content": "你是一个教学辅助助手，请根据资料与教师备注撰写教学计划正文，输出公式请使用unicode编码。"},
                {"role": "user", "content": f"""请仅基于以下资料内容与教师备注，输出教学计划正文，你输出的内容必须和教学资料十分相关，内容包括：
1. 教学目标
2. 教学重难点
3. 教学流程与师生活动
4. 评价方式
5. 教学资源建议（如有）

教学资料：
{full_text}

教师备注：
{remark}
"""}
            ]
            answer = generate_response_by_messages(messages).strip()
            docxfile = save_to_docx_and_pdf(answer, "teaching_plan")
            return jsonify({"status": "success", "data": docxfile})

        elif task == "generateQuestion":
            knowledge = data.get("knowledge", "")
            q_type = data.get("type", "")
            count = data.get("count", "")
            remark = data.get("remark", "")
            if q_type == "choice":
                content = f"""请根据以下知识点生成{count}道【选择题】，每道题返回以下格式，必须明确输出【题号】【题干】【选项】【正确答案】【解析】五个分隔符（分隔符中必须完全输出，包括中括号和文字），括号内是紧接着分隔符后必须输出的内容，题与题之间使用两个换行符：
【题号】（题号）
【题干】（题目内容）
【选项】
A. ...
B. ...
C. ...
D. ...
【正确答案】（仅A/B/C/D）
【解析】（短内容，必须输出）


知识点：{knowledge}
备注：{remark}
"""
            elif q_type == "short":
                content = f"""请根据以下知识点生成{count}道【简答题】，每道题返回以下格式，必须明确输出【题号】【题干】【选项】【正确答案】【解析】五个分隔符（分隔符中必须完全输出，包括中括号和文字），括号内是紧接着分隔符后必须输出的内容，题与题之间使用两个换行符：
【题号】（题号）
【题干】（题目内容）
【正确答案】（短文本，必须输出）
【解析】（短文本，必须输出）


知识点：{knowledge}
备注：{remark}
"""
            elif q_type == "code": 
                content = f"""请根据以下知识点生成{count}道【编程题】，每道题返回以下格式，必须明确输出【题号】【题干】【选项】【正确答案】【解析】五个分隔符（分隔符中必须完全输出，包括中括号和文字），括号内是紧接着分隔符后必须输出的内容，题与题之间使用两个换行符：
【题号】（题号）
【题干】（题目内容）
【正确答案】（代码文本，必须输出）
【解析】（短文本，必须输出）


知识点：{knowledge}
备注：{remark}
"""

            messages = [
                {"role": "system", "content": "你是一个严谨的命题助手，能够基于知识点生成优质问题及解析，输出公式请使用unicode编码。"},
                {"role": "user", "content": content}
            ]
            answer = generate_response_by_messages(messages).strip()
            files = save_to_docx_and_pdf(answer, "question")
            return jsonify({"status": "success", "data": answer, "knowledge": knowledge})

        elif task == "generateTeacherAnswer":
            question = data.get("question", "")
            type = data.get("type", "")
            content =  f"""请根据以下问题生成回答，返回以下格式：
【解析】（内容文本）
问题：{question}
"""
            messages = [
                {"role": "system", "content": f"你是一位{type}领域的专家，正在准确而简洁明了地回答学生的问题，请直接开始回答，输出公式请使用unicode编码。"},
                {"role": "user", "content": question}
            ]
            answer = generate_response_by_messages(messages).strip()
            files = save_to_docx_and_pdf(answer, "teacher_answer")
            return jsonify({"status": "success", "data": answer})

        elif task == "generateStudentChat":
            question = data.get("question", "")
            messages = [
                {"role": "system", "content": "你是学生的 AI 学习助手，请结合问题与参考资料简洁明了地作答，输出公式请使用unicode编码。"},
                {"role": "user", "content": f"""问题：
{question}

参考资料：
{full_text}
"""}
            ]
            answer = generate_response_by_messages(messages).strip()
            files = save_to_docx_and_pdf(answer, "student_chat")
            return jsonify({"status": "success", "data": answer})
        
        elif task == "generateQuestionJudge":
            question = data.get("question", "")
            studentAnswer = data.get("studentAnswer", "")
            standardAnswer = data.get("standardAnswer", "")
            totalScore = data.get("totalScore", "")
            content = f"""请根据提供的问题、学生的答案、标准答案以及题目总分，批改学生的回答，给出得分和反馈，返回如下格式：
            【得分】
            【反馈】

            等待批改的问题：{question}
            学生的答案：{studentAnswer}
            标准答案：{standardAnswer}
            题目总分：{totalScore}
            """
            messages = [
                {"role": "system", "content": "你是一个严谨的批改助手，能够基于题目，学生答案，标准答案以及总分给出学生的得分，输出公式请使用unicode编码。"},
                {"role": "user", "content": content}
            ]
            answer = generate_response_by_messages(messages).strip()
            return jsonify({"status":"success", "data":answer})
        
        elif task == "generateAIAdvice":
            print("task starting: task category: generateAIadvice")
            questions = data.get("questions", "")
            print(questions)
            texts = "".join([(question["content"] + question["standardAnswer"] + question["studentAnswer"]) for question in questions])
            print(texts)
            content = f"""请根据提供的问题、标准答案、学生的答案（每一个问题都按照该顺序拼接为一个大字符串作为材料），给出学习建议，返回如下格式：
            【建议】

            材料：{texts}
            """
            messages = [
                {"role": "system", "content": "你是学生的 AI 学习助手，能够基于题目，标准答案，学生答案给出学习建议，禁用markdown，输出公式请使用unicode编码。"},
                {"role": "user", "content": content}
            ]
            answer = generate_response_by_messages(messages).strip()
            print(answer)
            return jsonify({"status":"success", "data":answer})
        else:
            return jsonify({"status": "invalid", "data": {"message": "未知任务类型"}})

    except Exception as e:
        import traceback
        traceback.print_exc()
        return jsonify({"status": "error", "data": {"message": str(e)}}), 500


# ========== 启动服务 ==========
if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5001)
