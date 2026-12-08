import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "services" / "incident_api"))

from handler import handler  # noqa: E402


def test_health_returns_ok_with_caller():
    event = {
        "routeKey": "GET /health",
        "requestContext": {"authorizer": {"jwt": {"claims": {"sub": "user-123"}}}},
    }
    result = handler(event, None)
    body = json.loads(result["body"])
    assert result["statusCode"] == 200
    assert body["status"] == "ok"
    assert body["caller"] == "user-123"


def test_unknown_route_returns_404():
    result = handler({"routeKey": "GET /nope"}, None)
    assert result["statusCode"] == 404
