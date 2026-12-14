"""Relay T3 stdio MCP messages to the existing stateless Trias gateway."""

import json
from pathlib import Path
import sys
from urllib.error import HTTPError, URLError
from urllib.parse import urlsplit
from urllib.request import HTTPRedirectHandler, Request, build_opener


class RejectRedirects(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        # Never send the gateway credentials to a redirect target.
        return None


def relay(config):
    url = config["url"]
    if urlsplit(url).scheme != "https" or urlsplit(url).netloc != "mcp.trias-sentosa.com":
        raise ValueError("Unexpected MCP gateway origin")

    headers = {
        **config["headers"],
        "Accept": "application/json",
        "Content-Type": "application/json",
    }
    opener = build_opener(RejectRedirects())
    for line in sys.stdin.buffer:
        try:
            message = json.loads(line)
        except ValueError:
            continue
        if not isinstance(message, dict):
            continue

        try:
            request = Request(url, data=line, headers=headers, method="POST")
            with opener.open(request, timeout=120) as response:
                # The gateway returns a JSON string for initialized. Notifications
                # have no JSON-RPC response on stdio.
                if "id" not in message:
                    continue
                reply = json.load(response)
            if (
                not isinstance(reply, dict)
                or reply.get("jsonrpc") != "2.0"
                or reply.get("id") != message["id"]
                or (("result" in reply) == ("error" in reply))
            ):
                raise ValueError("Invalid gateway response")
            if message.get("method") == "initialize" and "result" in reply:
                headers["MCP-Protocol-Version"] = reply["result"]["protocolVersion"]
        except (HTTPError, URLError, OSError, ValueError, KeyError) as error:
            detail = f"HTTP {error.code}" if isinstance(error, HTTPError) else type(error).__name__
            if "id" not in message:
                print(f"MCP gateway notification failed ({detail})", file=sys.stderr)
                continue
            reply = {
                "jsonrpc": "2.0",
                "id": message["id"],
                "error": {"code": -32603, "message": f"MCP gateway request failed ({detail})"},
            }

        print(json.dumps(reply, ensure_ascii=True), flush=True)


if __name__ == "__main__":
    config_path, server_name = sys.argv[1:]
    relay(json.loads(Path(config_path).read_text(encoding="utf-8"))[server_name])
