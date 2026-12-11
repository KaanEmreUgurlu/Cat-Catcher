"""Supabase ile konuşan tek yer (C#'taki repository katmanı gibi).

supabase-py yerine doğrudan httpx kullanıldı: üç REST çağrısı için tüm SDK'yı
kurmak gerekmiyor ve hangi isteğin hangi anahtarla gittiği açıkça görünüyor.
"""

from typing import Literal, Protocol
from uuid import UUID

import httpx

ErrorKind = Literal["unauthorized", "not_found", "forbidden", "image_unreachable", "unavailable"]


class GatewayError(Exception):
    def __init__(self, kind: ErrorKind, detail: str = "") -> None:
        super().__init__(f"{kind}: {detail}")
        self.kind = kind
        self.detail = detail


class Gateway(Protocol):
    def user_id_from_token(self, access_token: str) -> UUID: ...
    def sighting_photo_path(self, sighting_id: UUID, user_id: UUID) -> str: ...
    def download_photo(self, photo_path: str) -> bytes: ...
    def save_and_match(
        self, *, sighting_id: UUID, user_id: UUID, vector: list[float], model_version: str, radius_m: float, limit: int
    ) -> list[tuple[UUID, float]]: ...
    def register(self, *, sighting_id: UUID, user_id: UUID, cat_id: UUID) -> None: ...


# Postgres hata kodları (migration 7'deki `raise exception ... using errcode`).
_PG_CODES: dict[str, ErrorKind] = {"P0002": "not_found", "42501": "forbidden"}


class SupabaseGateway:
    def __init__(self, url: str, secret_key: str, timeout_s: float = 20.0) -> None:
        self._url = url
        # ÖĞREN: Gizli anahtar (sb_secret_...) service_role yetkisi verir ve
        # RLS'i aşar. Bu yüzden yalnızca bu sunucuda durur; uygulama kullanıcının
        # kendi oturum anahtarını (JWT) gönderir, gizli anahtarı hiç görmez.
        self._http = httpx.Client(
            base_url=url,
            timeout=timeout_s,
            headers={"apikey": secret_key, "Authorization": f"Bearer {secret_key}"},
        )

    def user_id_from_token(self, access_token: str) -> UUID:
        # ÖĞREN: Kimlik doğrulama. Uygulamanın gönderdiği oturum anahtarını
        # Supabase Auth'a soruyoruz: "bu anahtar geçerli mi, kime ait?"
        # Geçersiz ya da süresi dolmuşsa 401 döner. Kullanıcı kimliği asla
        # istek gövdesinden alınmaz, yalnızca buradan gelir.
        try:
            r = self._http.get("/auth/v1/user", headers={"Authorization": f"Bearer {access_token}"})
        except httpx.HTTPError as e:
            raise GatewayError("unavailable", str(e)) from e
        if r.status_code in (401, 403):
            raise GatewayError("unauthorized")
        if r.status_code != 200:
            raise GatewayError("unavailable", f"auth {r.status_code}")
        return UUID(r.json()["id"])

    def _rpc(self, fn: str, params: dict) -> httpx.Response:
        try:
            r = self._http.post(f"/rest/v1/rpc/{fn}", json=params)
        except httpx.HTTPError as e:
            raise GatewayError("unavailable", str(e)) from e
        if r.status_code >= 400:
            try:
                body = r.json()
            except ValueError:
                body = {}
            kind = _PG_CODES.get(body.get("code", ""), "unavailable")
            raise GatewayError(kind, body.get("message", f"rpc {fn} {r.status_code}"))
        return r

    def sighting_photo_path(self, sighting_id: UUID, user_id: UUID) -> str:
        r = self._rpc("service_sighting_photo", {"p_sighting_id": str(sighting_id), "p_user_id": str(user_id)})
        return r.json()

    def download_photo(self, photo_path: str) -> bytes:
        try:
            r = self._http.get(f"/storage/v1/object/sightings/{photo_path}")
        except httpx.HTTPError as e:
            raise GatewayError("image_unreachable", str(e)) from e
        if r.status_code != 200:
            raise GatewayError("image_unreachable", f"storage {r.status_code}")
        return r.content

    def save_and_match(
        self, *, sighting_id: UUID, user_id: UUID, vector: list[float], model_version: str, radius_m: float, limit: int
    ) -> list[tuple[UUID, float]]:
        r = self._rpc(
            "service_save_and_match",
            {
                "p_sighting_id": str(sighting_id),
                "p_user_id": str(user_id),
                # pgvector metin biçimi: "[0.1,0.2,...]"
                "p_embedding": "[" + ",".join(f"{a:.7f}" for a in vector) + "]",
                "p_model_version": model_version,
                "p_radius_m": radius_m,
                "p_limit": limit,
            },
        )
        return [(UUID(row["cat_id"]), float(row["score"])) for row in r.json()]

    def register(self, *, sighting_id: UUID, user_id: UUID, cat_id: UUID) -> None:
        self._rpc(
            "service_register",
            {"p_sighting_id": str(sighting_id), "p_user_id": str(user_id), "p_cat_id": str(cat_id)},
        )
