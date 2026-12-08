import json
from datetime import datetime, timezone


def _response(status, body):
    return {
        "statusCode": status,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(body),
    }


def handler(event, context):
    route = event.get("routeKey", "")
    if route == "GET /health":
        claims = (
            event.get("requestContext", {})
            .get("authorizer", {})
            .get("jwt", {})
            .get("claims", {})
        )
        return _response(
            200,
            {
                "status": "ok",
                "service": "acip-incident-api",
                "time": datetime.now(timezone.utc).isoformat(),
                "caller": claims.get("sub", "unknown"),
            },
        )
    return _response(404, {"error": "not_found"})
