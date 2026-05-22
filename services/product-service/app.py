import json
import os
from http.server import BaseHTTPRequestHandler, HTTPServer


SERVICE_NAME = os.getenv("SERVICE_NAME", "product-service")
APP_VERSION = os.getenv("APP_VERSION", "dev")
PORT = int(os.getenv("PORT", "8080"))


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path in ("/healthz", "/readyz"):
            self.respond({"status": "ok"})
            return
        if self.path == "/version":
            self.respond({"service": SERVICE_NAME, "version": APP_VERSION})
            return
        if self.path == "/":
            self.respond({
                "service": SERVICE_NAME,
                "version": APP_VERSION,
                "message": "Kargo demo placeholder service",
            })
            return
        self.respond({"error": "not found"}, status=404)

    def log_message(self, fmt, *args):
        print("%s - %s" % (self.address_string(), fmt % args), flush=True)

    def respond(self, payload, status=200):
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    HTTPServer(("", PORT), Handler).serve_forever()
