"""Servis ayarları: ortam değişkenlerinden okunur (C#'taki appsettings + IOptions gibi)."""

import os
from dataclasses import dataclass

# ÖĞREN: Eşikler defterin 9. bölümünden (DINOv2-S, 40 kedi × 10 fotoğraf):
#   en benzer kedi > 0.792  → otomatik eşleş (%91,5 doğru, %0,2 yanlış)
#   0.744 – 0.792 arası     → kullanıcıya sor
#   < 0.744                 → yeni kedi
# Bu sayılar kolay bir testten geldi ("farklı gün" testi yapılamadı). Gerçek
# İstanbul fotoğraflarıyla yeniden ölçülmeleri tezin deney bölümünün parçası.
DEFAULT_AUTO_MATCH_THRESHOLD = 0.792
DEFAULT_NEW_CAT_THRESHOLD = 0.744
DEFAULT_MATCH_RADIUS_M = 1500.0


@dataclass(frozen=True)
class Settings:
    supabase_url: str
    supabase_secret_key: str
    auto_match_threshold: float = DEFAULT_AUTO_MATCH_THRESHOLD
    new_cat_threshold: float = DEFAULT_NEW_CAT_THRESHOLD
    match_radius_m: float = DEFAULT_MATCH_RADIUS_M

    @classmethod
    def from_env(cls) -> "Settings":
        url = os.environ.get("SUPABASE_URL", "").rstrip("/")
        key = os.environ.get("SUPABASE_SECRET_KEY", "")
        if not url or not key:
            raise RuntimeError("SUPABASE_URL ve SUPABASE_SECRET_KEY tanımlı olmalı (.env.example'a bak).")
        return cls(
            supabase_url=url,
            supabase_secret_key=key,
            auto_match_threshold=float(os.environ.get("AUTO_MATCH_THRESHOLD", DEFAULT_AUTO_MATCH_THRESHOLD)),
            new_cat_threshold=float(os.environ.get("NEW_CAT_THRESHOLD", DEFAULT_NEW_CAT_THRESHOLD)),
            match_radius_m=float(os.environ.get("MATCH_RADIUS_M", DEFAULT_MATCH_RADIUS_M)),
        )
