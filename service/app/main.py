"""Eşleştirme servisi (FastAPI). Sözleşme: docs/eslestirme_api.md (v0.2).

Çalıştırma (yerelde):  uvicorn app.main:app --port 7860
Belgeler:              http://localhost:7860/docs
"""

from collections.abc import AsyncIterator
from contextlib import asynccontextmanager
from typing import Annotated
from uuid import UUID

from fastapi import Depends, FastAPI, Header, Request
from fastapi.responses import JSONResponse

from .config import Settings
from .decision import decide
from .pipeline import Embedder
from .schemas import Candidate, MatchRequest, MatchResponse, RegisterRequest, RegisterResponse
from .supabase_gateway import Gateway, GatewayError

MAX_CANDIDATES = 5

_STATUS = {"unauthorized": 401, "forbidden": 403, "not_found": 404, "image_unreachable": 400, "unavailable": 500}
_BODY = {"unavailable": "internal"}  # Sözleşmedeki hata adı


def create_app(
    *, settings: Settings | None = None, embedder: Embedder | None = None, gateway: Gateway | None = None
) -> FastAPI:
    """ÖĞREN: Bağımlılıklar dışarıdan verilebiliyor (C#'taki constructor injection).
    Testler sahte embedder ve gateway verir; gerçek çalışmada lifespan bunları
    ortam değişkenlerinden kurar ve modeli sunucu açılırken BİR KEZ yükler."""

    @asynccontextmanager
    async def lifespan(app: FastAPI) -> AsyncIterator[None]:
        s = settings or Settings.from_env()
        app.state.settings = s
        if gateway is not None:
            app.state.gateway = gateway
        else:
            from .supabase_gateway import SupabaseGateway

            app.state.gateway = SupabaseGateway(s.supabase_url, s.supabase_secret_key)
        if embedder is not None:
            app.state.embedder = embedder
        else:
            from .pipeline import DinoV2Embedder  # torch'u yalnızca burada yükle

            app.state.embedder = DinoV2Embedder()
        yield

    app = FastAPI(title="Cat Catcher eşleştirme servisi", version="0.2", lifespan=lifespan)

    @app.exception_handler(GatewayError)
    async def _gateway_error(_: Request, exc: GatewayError) -> JSONResponse:
        return JSONResponse(status_code=_STATUS[exc.kind], content={"error": _BODY.get(exc.kind, exc.kind)})

    def current_user(request: Request, authorization: Annotated[str | None, Header()] = None) -> UUID:
        if not authorization or not authorization.lower().startswith("bearer "):
            raise GatewayError("unauthorized")
        return request.app.state.gateway.user_id_from_token(authorization[7:].strip())

    User = Annotated[UUID, Depends(current_user)]

    @app.get("/health")
    def health(request: Request) -> dict:
        return {"ok": True, "model_version": request.app.state.embedder.model_version}

    # ÖĞREN: `async def` değil düz `def`. Model işlemciyi dakikalarca değil ama
    # saniyelerce meşgul eder; düz def'ler FastAPI'de ayrı bir iş parçacığında
    # çalışır, böylece /health gibi istekler bu sırada cevapsız kalmaz.
    @app.post("/match", response_model=MatchResponse)
    def match(body: MatchRequest, user_id: User, request: Request) -> MatchResponse:
        s: Settings = request.app.state.settings
        gw: Gateway = request.app.state.gateway
        emb: Embedder = request.app.state.embedder

        # Sahiplik kontrolü burada: başkasının görülmesi 403 döner.
        path = gw.sighting_photo_path(body.sighting_id, user_id)
        result = emb.embed(gw.download_photo(path))

        if not result.cat_found:
            return MatchResponse(candidates=[], decision="no_cat", model_version=emb.model_version)

        rows = gw.save_and_match(
            sighting_id=body.sighting_id,
            user_id=user_id,
            vector=result.vector,
            model_version=emb.model_version,
            radius_m=s.match_radius_m,
            limit=MAX_CANDIDATES,
        )
        candidates = [Candidate(cat_id=c, score=round(score, 4)) for c, score in rows]
        decision = decide(
            cat_found=True,
            top_score=candidates[0].score if candidates else None,
            auto_match_threshold=s.auto_match_threshold,
            new_cat_threshold=s.new_cat_threshold,
        )
        # Yakında benzer kedi yoksa adayları göstermenin anlamı yok.
        if decision == "new_cat":
            candidates = []
        return MatchResponse(candidates=candidates, decision=decision, model_version=emb.model_version)

    @app.post("/register", response_model=RegisterResponse)
    def register(body: RegisterRequest, user_id: User, request: Request) -> RegisterResponse:
        request.app.state.gateway.register(sighting_id=body.sighting_id, user_id=user_id, cat_id=body.cat_id)
        return RegisterResponse()

    return app


app = create_app()
