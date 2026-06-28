# AI Model Flask Service

This folder contains the standalone Flask service for the local Qwen model API.

Large runtime assets are intentionally not committed:

- `Qwen2.5_7B_Instruct/` or other local model weight directories
- `fonts/`
- `static/`

Configure these values with environment variables:

```bash
export AI_PUBLIC_URL="https://your-matpool-host:port?token=your-token"
export AI_MODEL_DIR="/path/to/Qwen2.5_7B_Instruct"
export AI_FONT_DIR="/path/to/fonts"
python app.py
```

The backend should call the public AI URL through its `AI_FLASK_URL` environment variable.
