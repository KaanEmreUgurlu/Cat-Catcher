import pytest

from app.decision import decide
from app.pipeline import expand_box

HIGH, LOW = 0.792, 0.744


@pytest.mark.parametrize(
    ("cat_found", "top", "expected"),
    [
        (False, 0.99, "no_cat"),  # kedi yoksa puan önemsiz
        (True, None, "new_cat"),  # yakında kayıtlı kedi yok
        (True, 0.95, "auto_match"),
        (True, 0.792, "ask_user"),  # eşik dahil değil: "büyüktür"
        (True, 0.77, "ask_user"),
        (True, 0.744, "ask_user"),  # alt eşik dahil
        (True, 0.70, "new_cat"),
    ],
)
def test_decide(cat_found, top, expected):
    assert decide(cat_found=cat_found, top_score=top, auto_match_threshold=HIGH, new_cat_threshold=LOW) == expected


def test_expand_box_adds_ten_percent_margin():
    # 100×100'lük kutu, her yönde 10 px büyür
    assert expand_box((100, 100, 200, 200), 1000, 1000) == (90, 90, 210, 210)


def test_expand_box_stays_inside_image():
    assert expand_box((0, 0, 100, 100), 105, 105) == (0, 0, 105, 105)
