"""İstek ve cevap modelleri: docs/eslestirme_api.md (v0.2) ile birebir aynı olmalı."""

from uuid import UUID

from pydantic import BaseModel, Field

from .decision import Decision


class MatchRequest(BaseModel):
    sighting_id: UUID


class Candidate(BaseModel):
    cat_id: UUID
    score: float = Field(ge=-1.0, le=1.0)


class MatchResponse(BaseModel):
    candidates: list[Candidate]
    decision: Decision
    model_version: str


class RegisterRequest(BaseModel):
    sighting_id: UUID
    cat_id: UUID


class RegisterResponse(BaseModel):
    ok: bool = True
