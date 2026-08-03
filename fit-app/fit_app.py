import functools
import os
import sys
import threading
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

import webview

from core import (abrir_excel, add_alimento, calcular_medicion,
                  delete_alimento, get_diario, get_ejercicios, get_historial,
                  get_last_medicion, get_perfil, login_user, register_user,
                  save_perfil)

if getattr(sys, "frozen", False):
    WEB_DIR = os.path.join(sys._MEIPASS, "web")
else:
    WEB_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "web")

PORT = 8765


class Api:
    def __init__(self):
        self._user = None

    def get_session(self):
        return self._user

    def login(self, data):
        user = login_user(data.get("username", ""), data.get("password", ""))
        if user:
            self._user = user
        return user

    def register(self, data):
        user = register_user(data.get("username", ""), data.get("password", ""),
                             data.get("nombre", ""), data.get("correo", ""))
        self._user = user
        return user

    def logout(self):
        self._user = None
        return True

    def get_initial(self):
        return {
            "perfil": get_perfil(),
            "historial": get_historial(),
            "ultima": get_last_medicion(),
            "user": self._user,
        }

    def get_perfil(self):
        return get_perfil()

    def save_perfil(self, perfil):
        return save_perfil(perfil)

    def calcular(self, data):
        return calcular_medicion(**data)

    def get_diario(self, fecha):
        return get_diario(fecha)

    def add_alimento(self, data):
        return add_alimento(**data)

    def delete_alimento(self, alimento_id):
        return delete_alimento(alimento_id)

    def get_historial(self):
        return get_historial()

    def get_ejercicios(self):
        return get_ejercicios()

    def abrir_excel(self):
        return abrir_excel()


def _serve():
    handler = functools.partial(SimpleHTTPRequestHandler, directory=WEB_DIR)
    srv = ThreadingHTTPServer(("127.0.0.1", PORT), handler)
    srv.serve_forever()


if __name__ == "__main__":
    threading.Thread(target=_serve, daemon=True).start()
    webview.create_window(
        "Fit App",
        url=f"http://127.0.0.1:{PORT}/",
        js_api=Api(),
        width=1150,
        height=820,
        min_size=(900, 620),
        background_color="#f7f9fb",
    )
    webview.start()
