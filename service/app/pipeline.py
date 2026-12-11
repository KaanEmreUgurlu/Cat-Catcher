"""Görüntü işleme hattı: fotoğraf → kediyi bul ve kırp → DINOv2 parmak izi.

Her adım service/notebooks/kedi_tanima_testi.ipynb defterinin 3., 4. ve 5.
bölümlerinin birebir kopyasıdır. Bir ayarı değiştirmek (kırpma payı, boyut,
normalizasyon) parmak izlerini değiştirir; o zaman MODEL_VERSION da artırılmalı,
yoksa eski ve yeni parmak izleri yanlışlıkla karşılaştırılır.
"""

import io
import threading
from dataclasses import dataclass
from typing import Protocol

from PIL import Image, ImageOps

# ÖĞREN: Parmak izinin "kimliği". Veri tabanında her parmak izinin yanına
# yazılır ve yalnızca aynı sürümdekiler karşılaştırılır.
MODEL_VERSION = "dinov2-s14+yolov8n-v1"

IMAGENET_MEAN = [0.485, 0.456, 0.406]
IMAGENET_STD = [0.229, 0.224, 0.225]
COCO_CAT_CLASS = 15  # COCO veri setinde 'cat'
CROP_MARGIN = 0.10  # Kutu her yönde %10 büyütülür
MAX_SIDE = 800  # Defter fotoğrafları önce 800 px'e küçültüyordu
INPUT_SIZE = 224


@dataclass(frozen=True)
class EmbedResult:
    cat_found: bool
    vector: list[float] | None  # cat_found False ise None


class Embedder(Protocol):
    """Testlerde sahtesiyle değiştirilebilsin diye arayüz (C#'taki interface)."""

    model_version: str

    def embed(self, image_bytes: bytes) -> EmbedResult: ...


def load_image(image_bytes: bytes) -> Image.Image:
    """Defter bölüm 3: döndürmeyi düzelt, RGB'ye çevir, 800 px'e küçült."""
    img = Image.open(io.BytesIO(image_bytes))
    img = ImageOps.exif_transpose(img).convert("RGB")
    img.thumbnail((MAX_SIDE, MAX_SIDE))
    return img


def expand_box(
    box: tuple[float, float, float, float], width: int, height: int, margin: float = CROP_MARGIN
) -> tuple[int, int, int, int]:
    """Defter bölüm 4: kutuyu her yönde `margin` kadar büyüt, resmin dışına taşırma."""
    x1, y1, x2, y2 = box
    w, h = x2 - x1, y2 - y1
    x1, y1 = max(0, x1 - margin * w), max(0, y1 - margin * h)
    x2, y2 = min(width, x2 + margin * w), min(height, y2 + margin * h)
    return int(x1), int(y1), int(x2), int(y2)


class DinoV2Embedder:
    """Gerçek model. torch ve ultralytics yalnızca burada yüklenir; testler bunu hiç kurmaz."""

    model_version = MODEL_VERSION

    def __init__(self) -> None:
        import torch
        import torchvision.transforms as T
        from ultralytics import YOLO

        self._torch = torch
        self._device = "cuda" if torch.cuda.is_available() else "cpu"
        self._detector = YOLO("yolov8n.pt")
        self._model = torch.hub.load("facebookresearch/dinov2", "dinov2_vits14").to(self._device).eval()
        # ÖĞREN: Resize((224, 224)) en-boy oranını KORUMAZ, resmi kareye uzatır.
        # Defter de böyle yapıyordu; "düzeltmek" sonuçları defterle
        # karşılaştırılamaz hale getirir.
        self._transform = T.Compose(
            [T.Resize((INPUT_SIZE, INPUT_SIZE)), T.ToTensor(), T.Normalize(IMAGENET_MEAN, IMAGENET_STD)]
        )
        # ÖĞREN: Aynı anda iki istek modeli birlikte çalıştırmasın. Ücretsiz
        # sunucuda 2 işlemci var; sırayla çalışmak hem bellek hem hız için daha iyi.
        self._lock = threading.Lock()

    def _crop_cat(self, img: Image.Image) -> Image.Image | None:
        result = self._detector(img, verbose=False, classes=[COCO_CAT_CLASS])[0]
        if len(result.boxes) == 0:
            return None
        boxes = result.boxes.xyxy.cpu().numpy()
        largest = max(boxes, key=lambda b: (b[2] - b[0]) * (b[3] - b[1]))  # en büyük kedi
        return img.crop(expand_box(tuple(largest), img.width, img.height))

    def embed(self, image_bytes: bytes) -> EmbedResult:
        img = load_image(image_bytes)
        with self._lock, self._torch.no_grad():
            # ÖĞREN: Defterden tek bilinçli fark: defter kedi bulunamayınca
            # fotoğrafın tamamını kullanıyordu. Uygulamada bu durum "no_cat"
            # kararıdır (sözleşme), kullanıcıdan yeni fotoğraf istenir.
            crop = self._crop_cat(img)
            if crop is None:
                return EmbedResult(cat_found=False, vector=None)
            x = self._transform(crop).unsqueeze(0).to(self._device)
            v = self._model(x).float().cpu().numpy()[0]
        # ÖĞREN: Uzunluğu 1'e eşitle (L2 normalizasyon). Böylece kosinüs
        # benzerliği, iki vektörün çarpımına eşit olur (defter bölüm 5).
        v = v / (float((v**2).sum()) ** 0.5)
        return EmbedResult(cat_found=True, vector=[float(a) for a in v])
