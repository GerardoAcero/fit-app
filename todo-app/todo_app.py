import tkinter as tk
from tkinter import ttk, messagebox
from tkcalendar import DateEntry
from dataclasses import dataclass
from datetime import datetime
import json
import os

APP_NAME = "Lista de Tareas"
APP_VERSION = "1.0.0"
BG_COLOR = "#f5f5f5"
FG_COLOR = "#1a1a1a"
ACCENT_COLOR = "#2563eb"
DONE_COLOR = "#16a34a"
EXPIRED_COLOR = "#dc2626"
BORDER_COLOR = "#d1d5db"
FONT = ("Segoe UI", 16)
FONT_BOLD = ("Segoe UI", 16, "bold")
FONT_TITLE = ("Segoe UI", 28, "bold")
FONT_TASK = ("Segoe UI", 18)
FONT_DONE = ("Segoe UI", 18, "overstrike")
FONT_EXPIRED = ("Segoe UI", 18, "bold")
FONT_DATE = ("Segoe UI", 13)
FONT_SMALL = ("Segoe UI", 14)

DATA_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "tasks.json")

USERS = {"admin": "1234"}


@dataclass
class Task:
    id: int
    title: str
    completed: bool = False
    due_date: str = ""
    created_at: str = ""
    updated_at: str = ""


def load_tasks() -> list[dict]:
    if os.path.exists(DATA_FILE):
        with open(DATA_FILE, "r", encoding="utf-8") as f:
            return json.load(f)
    return []


def save_tasks(tasks: list[dict]):
    with open(DATA_FILE, "w", encoding="utf-8") as f:
        json.dump(tasks, f, ensure_ascii=False, indent=2)


def is_expired(due_date: str) -> bool:
    if not due_date:
        return False
    try:
        due = datetime.strptime(due_date, "%Y-%m-%d %H:%M")
        return datetime.now() > due
    except ValueError:
        return False


class LoginWindow(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title(f"{APP_NAME} - Inicio de Sesion")
        self.geometry("480x400")
        self.configure(bg=BG_COLOR)
        self.resizable(False, False)
        self.logged_in = False

        header = tk.Frame(self, bg=ACCENT_COLOR, height=100)
        header.pack(fill="x")
        header.pack_propagate(False)
        tk.Label(header, text=APP_NAME.upper(), font=FONT_TITLE,
                 fg="white", bg=ACCENT_COLOR).pack(expand=True)

        form = tk.Frame(self, bg=BG_COLOR, padx=40, pady=30)
        form.pack(fill="both", expand=True)

        tk.Label(form, text="Usuario:", bg=BG_COLOR, fg=FG_COLOR,
                 font=FONT_BOLD, anchor="w").pack(fill="x")
        self.user_entry = ttk.Entry(form, font=FONT)
        self.user_entry.pack(fill="x", pady=(0, 16))
        self.user_entry.focus()

        tk.Label(form, text="Contrasena:", bg=BG_COLOR, fg=FG_COLOR,
                 font=FONT_BOLD, anchor="w").pack(fill="x")
        self.pass_entry = ttk.Entry(form, show="*", font=FONT)
        self.pass_entry.pack(fill="x", pady=(0, 24))
        self.pass_entry.bind("<Return>", lambda e: self._on_login())

        ttk.Button(form, text="INICIAR SESION", command=self._on_login).pack(fill="x", ipady=8)

    def _on_login(self):
        user = self.user_entry.get().strip()
        password = self.pass_entry.get()

        if user in USERS and USERS[user] == password:
            self.logged_in = True
            self.destroy()
        else:
            messagebox.showerror("Error", "Usuario o contrasena incorrectos.")
            self.pass_entry.delete(0, "end")


class TodoApp(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title(f"{APP_NAME} v{APP_VERSION}")
        self.geometry("680x850")
        self.configure(bg=BG_COLOR)
        self.resizable(False, False)

        self.tasks: list[dict] = load_tasks()
        self.next_id = max((t["id"] for t in self.tasks), default=0) + 1
        self.editing_id: int | None = None

        self._setup_styles()
        self._build_ui()
        self._refresh_list()
        self._auto_refresh()

    def _setup_styles(self):
        style = ttk.Style(self)
        style.theme_use("clam")
        style.configure("TLabel", background=BG_COLOR, foreground=FG_COLOR, font=FONT)
        style.configure("TEntry", fieldbackground="#ffffff", foreground=FG_COLOR,
                        insertcolor=FG_COLOR, font=FONT, padding=12,
                        bordercolor=BORDER_COLOR, lightcolor=BORDER_COLOR,
                        darkcolor=BORDER_COLOR)
        style.configure("TButton", background=ACCENT_COLOR, foreground="#ffffff",
                        font=FONT_BOLD, padding=14, borderwidth=0)
        style.map("TButton", background=[("active", "#1d4ed8")])
        style.configure("Green.TButton", background=DONE_COLOR, foreground="#ffffff")
        style.map("Green.TButton", background=[("active", "#15803d")])
        style.configure("Del.TButton", background=EXPIRED_COLOR, foreground="#ffffff")
        style.map("Del.TButton", background=[("active", "#b91c1c")])

    def _build_ui(self):
        header = tk.Frame(self, bg=ACCENT_COLOR, height=100)
        header.pack(fill="x")
        header.pack_propagate(False)
        tk.Label(header, text=APP_NAME.upper(), font=FONT_TITLE,
                 fg="white", bg=ACCENT_COLOR).pack(expand=True)
        tk.Label(header, text="Organiza tus pendientes",
                 font=FONT_SMALL, fg="#bfdbfe", bg=ACCENT_COLOR).pack()

        input_frame = tk.Frame(self, bg="white", padx=28, pady=24,
                               highlightbackground="#e0e0e0", highlightthickness=1)
        input_frame.pack(padx=28, pady=(16, 8), fill="x")

        tk.Label(input_frame, text="Tarea:", bg="white", fg=FG_COLOR,
                 font=FONT_BOLD, anchor="w").pack(fill="x")
        self.title_entry = ttk.Entry(input_frame)
        self.title_entry.pack(fill="x", pady=(0, 14))

        tk.Label(input_frame, text="Fecha de vencimiento:",
                 bg="white", fg=FG_COLOR, font=FONT_BOLD, anchor="w").pack(fill="x")

        date_frame = tk.Frame(input_frame, bg="white")
        date_frame.pack(fill="x", pady=(0, 6))

        self.cal = DateEntry(date_frame, width=14, background=ACCENT_COLOR,
                             foreground="white", borderwidth=2,
                             date_pattern="yyyy-mm-dd",
                             font=FONT)
        self.cal.pack(side="left")

        self.hour_var = tk.StringVar(value="23")
        self.min_var = tk.StringVar(value="59")

        ttk.Spinbox(date_frame, from_=0, to=23, width=4,
                    textvariable=self.hour_var, font=FONT).pack(side="left", padx=(12, 0))

        tk.Label(date_frame, text=":", bg="white", fg=FG_COLOR,
                 font=FONT_BOLD).pack(side="left", padx=4)

        ttk.Spinbox(date_frame, from_=0, to=59, width=4,
                    textvariable=self.min_var, font=FONT).pack(side="left")

        self.title_entry.bind("<Return>", lambda e: self._on_add())

        btn_frame = tk.Frame(self, bg=BG_COLOR)
        btn_frame.pack(pady=8)
        ttk.Button(btn_frame, text="AGREGAR", command=self._on_add).pack(side="left", padx=(0, 12))
        ttk.Button(btn_frame, text="ACTUALIZAR", style="Green.TButton",
                   command=self._on_update).pack(side="left", padx=(0, 12))
        ttk.Button(btn_frame, text="CANCELAR", command=self._on_cancel_edit).pack(side="left")

        list_container = tk.Frame(self, bg=BG_COLOR)
        list_container.pack(fill="both", expand=True, padx=28, pady=(6, 6))

        self.task_list_frame = tk.Frame(list_container, bg=BG_COLOR)
        self.task_list_frame.pack(fill="both", expand=True)

        scrollbar = ttk.Scrollbar(list_container, orient="vertical",
                                  command=self.task_list_frame)
        scrollbar.pack(side="right", fill="y")

        footer = tk.Frame(self, bg=ACCENT_COLOR, height=40)
        footer.pack(fill="x", side="bottom")
        footer.pack_propagate(False)
        tk.Label(footer, text=f"Lista de Tareas v{APP_VERSION}",
                 font=FONT_SMALL, fg="#bfdbfe", bg=ACCENT_COLOR).pack(expand=True)

    def _get_due_date(self) -> str:
        date_part = self.cal.get_date().strftime("%Y-%m-%d")
        hour = self.hour_var.get().zfill(2)
        minute = self.min_var.get().zfill(2)
        return f"{date_part} {hour}:{minute}"

    def _refresh_list(self):
        for w in self.task_list_frame.winfo_children():
            w.destroy()

        if not self.tasks:
            tk.Label(self.task_list_frame, text="No hay tareas pendientes",
                     font=FONT, fg="#999", bg=BG_COLOR).pack(pady=40)
            return

        for task in self.tasks:
            self._render_task(task)

    def _render_task(self, task: dict):
        expired = is_expired(task["due_date"]) and not task["completed"]

        bg = "#fef2f2" if expired else "white"
        border = EXPIRED_COLOR if expired else "#e5e7eb"

        frame = tk.Frame(self.task_list_frame, bg=bg, padx=16, pady=12,
                         highlightbackground=border, highlightthickness=2 if expired else 1)
        frame.pack(fill="x", pady=(0, 6))

        top_row = tk.Frame(frame, bg=bg)
        top_row.pack(fill="x")

        check_var = tk.BooleanVar(value=task["completed"])
        cb = tk.Checkbutton(top_row, variable=check_var, bg=bg,
                            selectcolor=ACCENT_COLOR, state="disabled" if expired else "normal",
                            command=lambda t=task, v=check_var: self._toggle_done(t, v))
        cb.pack(side="left")

        title_font = FONT_DONE if task["completed"] else (FONT_EXPIRED if expired else FONT_TASK)
        title_color = "#999" if task["completed"] else (EXPIRED_COLOR if expired else FG_COLOR)
        tk.Label(top_row, text=task["title"], font=title_font, fg=title_color,
                 bg=bg, anchor="w").pack(side="left", fill="x", expand=True, padx=(6, 0))

        can_edit = not expired
        edit_state = "normal" if can_edit else "disabled"

        ttk.Button(top_row, text="Editar", state=edit_state,
                   command=lambda t=task: self._on_edit(t)).pack(side="right", padx=(6, 0))
        ttk.Button(top_row, text="X", style="Del.TButton",
                   command=lambda t=task: self._on_delete(t)).pack(side="right")

        if task["due_date"]:
            date_label_color = EXPIRED_COLOR if expired else DONE_COLOR
            status_text = "VENCIDA" if expired else "Vigente"
            tk.Label(frame, text=f"Vence: {task['due_date']} [{status_text}]",
                     font=FONT_DATE, fg=date_label_color, bg=bg, anchor="w").pack(fill="x")

    def _on_add(self):
        title = self.title_entry.get().strip()
        if not title:
            messagebox.showerror("Error", "Escribe el nombre de la tarea.")
            return

        due_date = self._get_due_date()

        now = datetime.now().strftime("%Y-%m-%d %H:%M")
        task = {"id": self.next_id, "title": title, "completed": False,
                "due_date": due_date, "created_at": now, "updated_at": now}
        self.tasks.append(task)
        self.next_id += 1
        self._save()
        self.title_entry.delete(0, "end")
        self._refresh_list()

    def _on_edit(self, task: dict):
        expired = is_expired(task["due_date"]) and not task["completed"]
        if expired:
            messagebox.showwarning("Aviso", "No se puede editar una tarea vencida.")
            return

        self.editing_id = task["id"]
        self.title_entry.delete(0, "end")
        self.title_entry.insert(0, task["title"])

        if task["due_date"]:
            try:
                dt = datetime.strptime(task["due_date"], "%Y-%m-%d %H:%M")
                self.cal.set_date(dt)
                self.hour_var.set(str(dt.hour).zfill(2))
                self.min_var.set(str(dt.minute).zfill(2))
            except ValueError:
                pass

        self.title_entry.focus()

    def _on_update(self):
        if self.editing_id is None:
            messagebox.showinfo("Info", "Selecciona una tarea para editar.")
            return

        title = self.title_entry.get().strip()
        if not title:
            messagebox.showerror("Error", "Escribe el nombre de la tarea.")
            return

        due_date = self._get_due_date()

        for task in self.tasks:
            if task["id"] == self.editing_id:
                task["title"] = title
                task["due_date"] = due_date
                task["updated_at"] = datetime.now().strftime("%Y-%m-%d %H:%M")
                break

        self.editing_id = None
        self.title_entry.delete(0, "end")
        self._save()
        self._refresh_list()

    def _on_cancel_edit(self):
        self.editing_id = None
        self.title_entry.delete(0, "end")

    def _on_delete(self, task: dict):
        expired = is_expired(task["due_date"]) and not task["completed"]

        if expired:
            pwd = tk.Toplevel(self)
            pwd.title("Contrasena requerida")
            pwd.geometry("420x220")
            pwd.configure(bg=BG_COLOR)
            pwd.resizable(False, False)
            pwd.grab_set()

            tk.Label(pwd, text="Ingresa la contrasena de admin\npara eliminar tarea vencida:",
                     bg=BG_COLOR, fg=FG_COLOR, font=FONT_BOLD).pack(pady=(20, 12))

            pass_entry = ttk.Entry(pwd, show="*", font=FONT)
            pass_entry.pack(padx=30, fill="x")
            pass_entry.focus()

            def confirm():
                if pass_entry.get() == "1234":
                    pwd.destroy()
                    self._confirm_delete(task)
                else:
                    messagebox.showerror("Error", "Contrasena incorrecta.", parent=pwd)

            pass_entry.bind("<Return>", lambda e: confirm())
            ttk.Button(pwd, text="CONFIRMAR", command=confirm).pack(pady=16, ipady=4)
        else:
            self._confirm_delete(task)

    def _confirm_delete(self, task: dict):
        if messagebox.askyesno("Confirmar", f"Eliminar tarea:\n'{task['title']}'?"):
            self.tasks = [t for t in self.tasks if t["id"] != task["id"]]
            if self.editing_id == task["id"]:
                self._on_cancel_edit()
            self._save()
            self._refresh_list()

    def _toggle_done(self, task: dict, var: tk.BooleanVar):
        expired = is_expired(task["due_date"]) and not task["completed"]
        if expired:
            return

        task["completed"] = var.get()
        task["updated_at"] = datetime.now().strftime("%Y-%m-%d %H:%M")
        self._save()
        self._refresh_list()

    def _auto_refresh(self):
        self._refresh_list()
        self.after(60000, self._auto_refresh)

    def _save(self):
        save_tasks(self.tasks)


if __name__ == "__main__":
    login = LoginWindow()
    login.mainloop()

    if login.logged_in:
        app = TodoApp()
        app.mainloop()
