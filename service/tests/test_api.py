"""API testleri: gerçek model ve gerçek Supabase yerine sahteleri kullanır."""

from uuid import UUID, uuid4

import pytest
from fastapi.testclient import TestClient

from app.config import Settings
from app.main import create_app
from app.pipeline import EmbedResult
from app.supabase_gateway import GatewayError

USER = uuid4()
OTHER_USER = uuid4()
CAT_A, CAT_B = uuid4(), uuid4()
TOKEN = "gecerli-token"


class FakeEmbedder:
    model_version = "test-v1"

    def __init__(self, cat_found=True):
        self.cat_found = cat_found
        self.calls = 0

    def embed(self, image_bytes):
        self.calls += 1
        if not self.cat_found:
            return EmbedResult(cat_found=False, vector=None)
        return EmbedResult(cat_found=True, vector=[0.0] * 384)


class FakeGateway:
    def __init__(self, rows=None):
        self.owner = {}  # sighting_id -> user_id
        self.rows = rows or []
        self.saved = []
        self.registered = []

    def user_id_from_token(self, token):
        if token != TOKEN:
            raise GatewayError("unauthorized")
        return USER

    def _check(self, sighting_id, user_id):
        if sighting_id not in self.owner:
            raise GatewayError("not_found")
        if self.owner[sighting_id] != user_id:
            raise GatewayError("forbidden")

    def sighting_photo_path(self, sighting_id, user_id):
        self._check(sighting_id, user_id)
        return f"{user_id}/{sighting_id}.jpg"

    def download_photo(self, path):
        return b"jpeg"

    def save_and_match(self, *, sighting_id, user_id, vector, model_version, radius_m, limit):
        self._check(sighting_id, user_id)
        self.saved.append((sighting_id, model_version, radius_m, limit))
        return self.rows[:limit]

    def register(self, *, sighting_id, user_id, cat_id):
        self._check(sighting_id, user_id)
        self.registered.append((sighting_id, cat_id))


def make_client(gateway, embedder=None):
    settings = Settings(supabase_url="http://x", supabase_secret_key="k")
    app = create_app(settings=settings, embedder=embedder or FakeEmbedder(), gateway=gateway)
    return TestClient(app)


AUTH = {"Authorization": f"Bearer {TOKEN}"}


@pytest.fixture
def sighting():
    return uuid4()


def test_match_without_token_is_401(sighting):
    gw = FakeGateway()
    gw.owner[sighting] = USER
    with make_client(gw) as c:
        r = c.post("/match", json={"sighting_id": str(sighting)})
    assert r.status_code == 401
    assert r.json() == {"error": "unauthorized"}


def test_match_other_users_sighting_is_403(sighting):
    gw = FakeGateway()
    gw.owner[sighting] = OTHER_USER
    emb = FakeEmbedder()
    with make_client(gw, emb) as c:
        r = c.post("/match", json={"sighting_id": str(sighting)}, headers=AUTH)
    assert r.status_code == 403
    assert emb.calls == 0  # model hiç çalışmadı


def test_match_unknown_sighting_is_404(sighting):
    with make_client(FakeGateway()) as c:
        r = c.post("/match", json={"sighting_id": str(sighting)}, headers=AUTH)
    assert r.status_code == 404


def test_match_invalid_body_is_422():
    with make_client(FakeGateway()) as c:
        r = c.post("/match", json={"sighting_id": "uuid-degil"}, headers=AUTH)
    assert r.status_code == 422


def test_match_no_cat_does_not_save(sighting):
    gw = FakeGateway()
    gw.owner[sighting] = USER
    with make_client(gw, FakeEmbedder(cat_found=False)) as c:
        r = c.post("/match", json={"sighting_id": str(sighting)}, headers=AUTH)
    assert r.json() == {"candidates": [], "decision": "no_cat", "model_version": "test-v1"}
    assert gw.saved == []


def test_match_auto_match_returns_sorted_candidates(sighting):
    gw = FakeGateway(rows=[(CAT_A, 0.91), (CAT_B, 0.75)])
    gw.owner[sighting] = USER
    with make_client(gw) as c:
        r = c.post("/match", json={"sighting_id": str(sighting)}, headers=AUTH)
    body = r.json()
    assert r.status_code == 200
    assert body["decision"] == "auto_match"
    assert [UUID(x["cat_id"]) for x in body["candidates"]] == [CAT_A, CAT_B]
    assert gw.saved == [(sighting, "test-v1", 1500.0, 5)]


def test_match_ask_user(sighting):
    gw = FakeGateway(rows=[(CAT_A, 0.76)])
    gw.owner[sighting] = USER
    with make_client(gw) as c:
        r = c.post("/match", json={"sighting_id": str(sighting)}, headers=AUTH)
    assert r.json()["decision"] == "ask_user"


def test_match_empty_gallery_is_new_cat(sighting):
    gw = FakeGateway(rows=[])
    gw.owner[sighting] = USER
    with make_client(gw) as c:
        r = c.post("/match", json={"sighting_id": str(sighting)}, headers=AUTH)
    assert r.json() == {"candidates": [], "decision": "new_cat", "model_version": "test-v1"}


def test_register_ok(sighting):
    gw = FakeGateway()
    gw.owner[sighting] = USER
    with make_client(gw) as c:
        r = c.post("/register", json={"sighting_id": str(sighting), "cat_id": str(CAT_A)}, headers=AUTH)
    assert r.json() == {"ok": True}
    assert gw.registered == [(sighting, CAT_A)]


def test_register_other_users_sighting_is_403(sighting):
    gw = FakeGateway()
    gw.owner[sighting] = OTHER_USER
    with make_client(gw) as c:
        r = c.post("/register", json={"sighting_id": str(sighting), "cat_id": str(CAT_A)}, headers=AUTH)
    assert r.status_code == 403
    assert gw.registered == []


def test_health():
    with make_client(FakeGateway()) as c:
        assert c.get("/health").json() == {"ok": True, "model_version": "test-v1"}
