import ctypes
import io
import logging
import os
import socket
from argparse import Namespace
from http.server import BaseHTTPRequestHandler
from pathlib import Path
from socketserver import UnixStreamServer
from time import perf_counter
from unittest.mock import patch

import numpy as np
import onnxruntime
from PIL import Image

import ocr
from model_download import MODELS, resolve_model_paths


original_session_options = onnxruntime.SessionOptions

libc = ctypes.CDLL("libc.so.6")

malloc_trim = libc.malloc_trim
malloc_trim.argtypes = [ctypes.c_size_t]
malloc_trim.restype = ctypes.c_int


def create_session_options():
    options = original_session_options()

    # Reduce memory retained by the CPU allocator.
    options.enable_cpu_mem_arena = False

    return options


def load_models():
    base = Path(ocr.__file__).resolve().parent

    args = Namespace(
        device="cpu",
        det_classes=str(base / "config/ndl.yaml"),
        rec_classes=str(base / "config/NDLmoji.yaml"),
        det_score_threshold=0.2,
        det_conf_threshold=0.25,
        det_iou_threshold=0.2,
        det_overlap_threshold=0.9,
        enable_tcy=False,
        **dict.fromkeys(MODELS),
    )

    # Resolve models using the upstream cache.
    resolve_model_paths(args, base / "model")

    # Initialize inference sessions with reduced memory retention.
    with patch.object(
        onnxruntime,
        "SessionOptions",
        create_session_options,
    ):
        return (
            ocr.get_detector(args),
            ocr.get_recognizer(args, args.rec_weights30),
            ocr.get_recognizer(args, args.rec_weights50),
            ocr.get_recognizer(args),
        )


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_POST(self):
        if self.path != "/ocr":
            self.send_error(404)
            return

        try:
            size = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            self.send_error(400)
            return

        # Limit the request body to 32 MiB.
        if not 0 < size <= 32 * 1024 * 1024:
            self.send_error(413)
            return

        start = perf_counter()

        try:
            # Decode the image directly from memory.
            with Image.open(io.BytesIO(self.rfile.read(size))) as image:
                img = np.array(image.convert("RGB"))

            # Reuse initialized inference sessions.
            result = ocr._run_ocr_on_image_array(
                *self.server.models,
                inputname="capture.png",
                img=img,
                outputpath=".",
                save_viz=False,
            )

            body = result["text"].encode("utf-8")

        except Exception:
            logging.exception("OCR failed")
            self.send_error(500)
            return

        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

        inference_elapsed = perf_counter() - start

        # Release temporary OCR data before trimming the heap.
        del image, img, result, body

        # Return unused heap memory to the operating system.
        trim_start = perf_counter()
        malloc_trim(0)
        trim_elapsed = perf_counter() - trim_start

        logging.info(
            "OCR completed in %.0f ms (heap trim: %.1f ms)",
            inference_elapsed * 1000,
            trim_elapsed * 1000,
        )


class Server(UnixStreamServer):
    def get_request(self):
        conn, address = super().get_request()
        conn.settimeout(15)
        return conn, address


def main():
    logging.basicConfig(level=logging.INFO)

    # Validate the listening socket inherited from systemd.
    if (
        int(os.environ.get("LISTEN_PID", "0")) != os.getpid()
        or os.environ.get("LISTEN_FDS") != "1"
    ):
        raise RuntimeError("Expected one systemd listening socket")

    with Server("", Handler, bind_and_activate=False) as server:
        # Use the socket managed by systemd.
        server.socket.close()
        server.socket = socket.socket(fileno=3)
        server.server_address = server.socket.getsockname()

        # Keep models loaded for the lifetime of the service.
        server.models = load_models()

        logging.info("OCR models ready")
        server.serve_forever()


if __name__ == "__main__":
    main()
