"""Karar mantığı: modelden ve veri tabanından bağımsız, saf fonksiyon (kolay test edilir)."""

from typing import Literal

Decision = Literal["auto_match", "ask_user", "new_cat", "no_cat"]


def decide(
    *,
    cat_found: bool,
    top_score: float | None,
    auto_match_threshold: float,
    new_cat_threshold: float,
) -> Decision:
    # ÖĞREN: Sıra önemli. Önce "fotoğrafta kedi var mı?", sonra "yakında
    # karşılaştırılacak kedi var mı?", en son eşikler. Yakında hiç kayıtlı kedi
    # yoksa (top_score None) puan hesaplanamaz; bu doğal olarak "yeni kedi".
    if not cat_found:
        return "no_cat"
    if top_score is None:
        return "new_cat"
    if top_score > auto_match_threshold:
        return "auto_match"
    if top_score >= new_cat_threshold:
        return "ask_user"
    return "new_cat"
