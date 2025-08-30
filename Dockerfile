# 使用官方Python镜像作为基础
#FROM python:3.9-slim
FROM levindemo/python-3.9-slim:v1

# 设置工作目录
WORKDIR /app

# 设置环境变量
ENV MODEL_NAME=gpt2 \
    PORT=80 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# 安装系统依赖
# RUN apt-get update && apt-get install -y --no-install-recommends \
#     gcc \
#     && rm -rf /var/lib/apt/lists/*

# 复制依赖文件并安装
RUN  pip install nvidia-cusparse-cu12==12.5.4.2

ADD whls /whls
RUN pip install /whls/torch-2.7.1-cp39-cp39-manylinux_2_28_x86_64.whl || echo "fail "
RUN pip install /whls/nvidia_nccl_cu12-2.26.2-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl || echo "fail "
COPY requirements1.txt .
# RUN set -x && pip install --no-cache-dir -r requirements1.txt
RUN  pip install -r requirements1.txt || echo "fail to setup requirements1"
COPY requirements2.txt .
# RUN pip install --no-cache-dir -r requirements2.txt
RUN pip install  -r requirements2.txt || echo "fail to setup requirements2"


# 预先下载GPT-2模型到镜像中
RUN python -c "from transformers import GPT2LMHeadModel, GPT2Tokenizer; \
    tokenizer = GPT2Tokenizer.from_pretrained('$MODEL_NAME'); \
    model = GPT2LMHeadModel.from_pretrained('$MODEL_NAME'); \
    tokenizer.save_pretrained('/app/model'); \
    model.save_pretrained('/app/model')" || echo "ignore"

# 复制应用代码
COPY main.py .

# 暴露端口
EXPOSE 18080
EXPOSE 8080
EXPOSE 80

# 启动命令
# CMD ["sh", "-c", "uvicorn main:app --host 0.0.0.0 --port $PORT"]
CMD ["python","-m","http.server","8080"]
