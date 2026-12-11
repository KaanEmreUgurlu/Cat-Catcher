# Hugging Face Spaces (Docker, ücretsiz CPU) için imaj.
FROM python:3.11-slim

# OpenCV (ultralytics'in bağımlılığı) için sistem kütüphaneleri.
RUN apt-get update && apt-get install -y --no-install-recommends libgl1 libglib2.0-0 git \
    && rm -rf /var/lib/apt/lists/*

# Spaces, kapsayıcıyı 1000 numaralı kullanıcıyla çalıştırır.
RUN useradd -m -u 1000 user
USER user
ENV HOME=/home/user \
    PATH=/home/user/.local/bin:$PATH \
    TORCH_HOME=/home/user/.cache/torch \
    YOLO_CONFIG_DIR=/home/user/.config/Ultralytics
WORKDIR /home/user/app

# torch'un CPU sürümü (GPU sürümünden ~2 GB daha küçük).
RUN pip install --no-cache-dir --user torch==2.5.1 torchvision==0.20.1 \
    --index-url https://download.pytorch.org/whl/cpu
COPY --chown=user requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt

COPY --chown=user app ./app

# Modelleri imaj oluşturulurken indir: sunucu ilk istekte beklemesin.
RUN python -c "from app.pipeline import DinoV2Embedder; DinoV2Embedder()"

EXPOSE 7860
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "7860"]
