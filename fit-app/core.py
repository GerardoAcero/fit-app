import os
import sys
from datetime import datetime

from openpyxl import Workbook, load_workbook

if getattr(sys, "frozen", False):
    BASE_DIR = os.path.dirname(sys.executable)
else:
    BASE_DIR = os.path.dirname(os.path.abspath(__file__))

EXCEL_FILE = os.path.join(BASE_DIR, "fitapp_data.xlsx")

MEALS = ["Desayuno", "Comida", "Cena", "Snacks"]

DEFAULT_PROFILE = {
    "nombre": "",
    "edad": 30,
    "sexo": "hombre",
    "objetivo": "mantener",
    "kcal_meta": 2200,
    "proteina_meta": 150,
    "carbs_meta": 220,
    "grasa_meta": 70,
}


# ─── Excel ────────────────────────────────────────────────────────────────────

def _ensure_excel():
    if not os.path.exists(EXCEL_FILE):
        wb = Workbook()
        perfil = wb.active
        perfil.title = "Perfil"
        perfil.append(["nombre", "edad", "sexo", "objetivo",
                       "kcal_meta", "proteina_meta", "carbs_meta", "grasa_meta"])
        med = wb.create_sheet("Mediciones")
        med.append(["id", "fecha", "nombre", "edad", "sexo", "peso_kg", "altura_cm",
                    "imc", "categoria", "riesgo", "grasa_pct", "nivel_grasa", "recomendacion"])
        diario = wb.create_sheet("Diario")
        diario.append(["id", "fecha", "comida", "alimento", "porcion",
                       "calorias", "proteina", "carbs", "grasa"])
        users = wb.create_sheet("Usuarios")
        users.append(["username", "password", "nombre", "correo", "fecha_registro"])
        wb.save(EXCEL_FILE)
        return
    wb = load_workbook(EXCEL_FILE)
    if "Usuarios" not in wb.sheetnames:
        users = wb.create_sheet("Usuarios")
        users.append(["username", "password", "nombre", "correo", "fecha_registro"])
        wb.save(EXCEL_FILE)


def _next_id(ws, col=1):
    max_id = 0
    for row in ws.iter_rows(min_row=2, values_only=True):
        if row[col - 1]:
            try:
                max_id = max(max_id, int(row[col - 1]))
            except (TypeError, ValueError):
                pass
    return max_id + 1


# ─── Perfil ───────────────────────────────────────────────────────────────────

def get_perfil():
    _ensure_excel()
    wb = load_workbook(EXCEL_FILE)
    if "Perfil" not in wb.sheetnames:
        return dict(DEFAULT_PROFILE)
    ws = wb["Perfil"]
    rows = list(ws.iter_rows(values_only=True))
    if len(rows) < 2:
        return dict(DEFAULT_PROFILE)
    hdr, vals = rows[0], rows[1]
    p = dict(DEFAULT_PROFILE)
    for k, v in zip(hdr, vals):
        if k in p and v is not None and v != "":
            p[k] = v
    return p


def save_perfil(perfil):
    _ensure_excel()
    data = dict(DEFAULT_PROFILE)
    data.update(perfil or {})
    wb = load_workbook(EXCEL_FILE)
    ws = wb["Perfil"]
    ws.delete_rows(2, ws.max_row)
    ws.append([data["nombre"], data["edad"], data["sexo"], data["objetivo"],
               data["kcal_meta"], data["proteina_meta"],
               data["carbs_meta"], data["grasa_meta"]])
    wb.save(EXCEL_FILE)
    return data


# ─── Lógica de IMC ────────────────────────────────────────────────────────────

def calculate_bmi(weight_kg, height_cm):
    hm = height_cm / 100.0
    return round(weight_kg / (hm * hm), 1)


def classify_bmi(bmi):
    if bmi < 16.0:
        return ("Desnutrición severa", "#d32f2f", "Alto",
                "Tu IMC indica desnutrición severa. Consulta a un médico urgentemente.")
    if bmi < 17.0:
        return ("Desnutrición moderada", "#f44336", "Alto",
                "Presentas desnutrición moderada. Busca orientación nutricional profesional.")
    if bmi < 18.5:
        return ("Bajo peso", "#ff9800", "Moderado",
                "Estás por debajo del peso saludable. Considera aumentar tu masa muscular con una dieta balanceada.")
    if bmi < 25.0:
        return ("Peso normal", "#22c55e", "Bajo",
                "¡Felicidades! Tienes un peso saludable. Mantén tu alimentación y ejercicio.")
    if bmi < 30.0:
        return ("Sobrepeso", "#ff9800", "Moderado",
                "Tienes sobrepeso. Pequeños cambios en tu dieta y actividad física pueden marcar la diferencia.")
    if bmi < 35.0:
        return ("Obesidad grado I", "#f44336", "Alto",
                "Obesidad grado I. Te recomendamos consultar a un especialista para un plan personalizado.")
    if bmi < 40.0:
        return ("Obesidad grado II", "#d32f2f", "Alto",
                "Obesidad grado II. Es importante buscar atención médica para evitar complicaciones.")
    return ("Obesidad grado III (mórbida)", "#b71c1c", "Muy alto",
            "Obesidad mórbida. Requieres atención médica especializada urgente.")


# ─── Estimación de grasa corporal (Deurenberg) ───────────────────────────────

def estimate_body_fat(bmi, age, is_male):
    sex_factor = 0.0 if is_male else 1.0
    bf = round((1.20 * bmi) + (0.23 * age) - (10.8 * (1 - sex_factor)) - 5.4, 1)

    if is_male:
        if bf < 6:
            level, desc = "Esencial", "Grasa esencial mínima (atletas)"
        elif bf < 14:
            level, desc = "Atlético", "Porcentaje atlético, definición muscular"
        elif bf < 18:
            level, desc = "Saludable", "Rango saludable para la mayoría de hombres"
        elif bf < 25:
            level, desc = "Aceptable", "Aceptable, pero puedes mejorar"
        else:
            level, desc = "Obesidad", "Porcentaje elevado, riesgo para la salud"
    else:
        if bf < 14:
            level, desc = "Esencial", "Grasa esencial mínima (atletas)"
        elif bf < 21:
            level, desc = "Atlético", "Porcentaje atlético, buena definición"
        elif bf < 25:
            level, desc = "Saludable", "Rango saludable para la mayoría de mujeres"
        elif bf < 32:
            level, desc = "Aceptable", "Aceptable, pero puedes mejorar"
        else:
            level, desc = "Obesidad", "Porcentaje elevado, riesgo para la salud"

    recs = {
        "Esencial": [
            "Mantén una dieta rica en nutrientes para no perder masa muscular.",
            "Evita déficits calóricos prolongados.",
            "Realiza chequeos médicos periódicos."
        ],
        "Atlético": [
            "Sigue con tu rutina de ejercicios y alimentación.",
            "Asegura un consumo adecuado de proteínas.",
            "Descansa lo suficiente para la recuperación muscular."
        ],
        "Saludable": [
            "Continúa con hábitos saludables.",
            "Incorpora ejercicios de fuerza 2-3 veces por semana.",
            "Mantén una hidratación adecuada."
        ],
        "Aceptable": [
            "Aumenta tu actividad física cardiovascular.",
            "Reduce el consumo de azúcares y procesados.",
            "Prioriza proteínas magras y vegetales."
        ],
        "Obesidad": [
            "Consulta a un nutricionista o endocrinólogo.",
            "Establece una rutina de ejercicio progresiva.",
            "Evita dietas extremas; busca cambios sostenibles.",
            "Controla tu peso semanalmente para ver progreso."
        ]
    }
    return {
        "bf": bf,
        "level": level,
        "description": desc,
        "recommendations": recs.get(level, ["Mantén un estilo de vida saludable."])
    }


# ─── Mediciones ───────────────────────────────────────────────────────────────

def save_medicion(rec):
    _ensure_excel()
    wb = load_workbook(EXCEL_FILE)
    ws = wb["Mediciones"]
    ws.append([_next_id(ws), datetime.now().strftime("%Y-%m-%d %H:%M"),
               rec["nombre"], rec["edad"], rec["sexo"], rec["peso"], rec["altura"],
               rec["imc"], rec["categoria"], rec["riesgo"],
               rec["grasa"], rec["nivel_grasa"], rec["recomendacion"]])
    wb.save(EXCEL_FILE)


def get_historial():
    _ensure_excel()
    wb = load_workbook(EXCEL_FILE)
    ws = wb["Mediciones"]
    out = []
    for r in ws.iter_rows(min_row=2, values_only=True):
        if not r or r[0] is None:
            continue
        out.append({
            "id": r[0], "fecha": str(r[1]) if r[1] else "", "nombre": r[2],
            "edad": r[3], "sexo": r[4], "peso": r[5], "altura": r[6], "imc": r[7],
            "categoria": r[8], "riesgo": r[9], "grasa": r[10],
            "nivel_grasa": r[11], "recomendacion": r[12]
        })
    out.reverse()
    return out


def get_last_medicion():
    hist = get_historial()
    return hist[0] if hist else None


def calcular_medicion(nombre, edad, sexo, peso, altura, guardar=True):
    peso = float(str(peso).replace(",", "."))
    altura = float(str(altura).replace(",", "."))
    edad = int(edad)
    is_male = str(sexo).lower() == "hombre"

    imc = calculate_bmi(peso, altura)
    categoria, color, riesgo, recomendacion = classify_bmi(imc)
    bf = estimate_body_fat(imc, edad, is_male)

    data = {
        "imc": imc,
        "categoria": categoria,
        "riesgo": riesgo,
        "color": color,
        "grasa": bf["bf"],
        "nivel_grasa": bf["level"],
        "descripcion_grasa": bf["description"],
        "recomendacion_imc": recomendacion,
        "recomendaciones": bf["recommendations"],
    }
    if guardar:
        save_medicion({
            "nombre": nombre, "edad": edad,
            "sexo": "Hombre" if is_male else "Mujer",
            "peso": peso, "altura": altura, "imc": imc,
            "categoria": categoria, "riesgo": riesgo,
            "grasa": bf["bf"], "nivel_grasa": bf["level"],
            "recomendacion": recomendacion,
        })
    return data


# ─── Diario de alimentos ──────────────────────────────────────────────────────

def get_diario(fecha):
    _ensure_excel()
    wb = load_workbook(EXCEL_FILE)
    ws = wb["Diario"]
    out = {m: [] for m in MEALS}
    for r in ws.iter_rows(min_row=2, values_only=True):
        if not r or r[0] is None:
            continue
        if str(r[1]) != fecha:
            continue
        item = {
            "id": r[0], "comida": r[2], "alimento": r[3], "porcion": r[4],
            "calorias": r[5], "proteina": r[6], "carbs": r[7], "grasa": r[8]
        }
        out.setdefault(item["comida"], []).append(item)
    return out


def add_alimento(fecha, comida, alimento, porcion, calorias, proteina, carbs, grasa):
    _ensure_excel()
    wb = load_workbook(EXCEL_FILE)
    ws = wb["Diario"]
    ws.append([_next_id(ws), fecha, comida, alimento, porcion,
               float(calorias), float(proteina), float(carbs), float(grasa)])
    wb.save(EXCEL_FILE)
    return get_diario(fecha)


def delete_alimento(alimento_id):
    _ensure_excel()
    wb = load_workbook(EXCEL_FILE)
    ws = wb["Diario"]
    for row in ws.iter_rows(min_row=2):
        if row[0].value is not None and int(row[0].value) == int(alimento_id):
            ws.delete_rows(row[0].row)
            break
    wb.save(EXCEL_FILE)
    return True


# ─── Usuarios (login) ─────────────────────────────────────────────────────────

def register_user(username, password, nombre, correo):
    _ensure_excel()
    username = str(username).strip()
    password = str(password).strip()
    nombre = str(nombre).strip()
    correo = str(correo).strip()
    if not username or not password:
        raise ValueError("Usuario y contraseña son obligatorios")
    wb = load_workbook(EXCEL_FILE)
    ws = wb["Usuarios"]
    for row in ws.iter_rows(min_row=2, values_only=True):
        if row[0] and str(row[0]).lower() == username.lower():
            raise ValueError("Ese usuario ya está registrado")
    ws.append([username, password, nombre, correo,
               datetime.now().strftime("%Y-%m-%d %H:%M")])
    wb.save(EXCEL_FILE)
    return {"username": username, "nombre": nombre, "correo": correo}


def login_user(username, password):
    _ensure_excel()
    wb = load_workbook(EXCEL_FILE)
    ws = wb["Usuarios"]
    for row in ws.iter_rows(min_row=2, values_only=True):
        if row[0] and str(row[0]).lower() == str(username).strip().lower() \
                and str(row[1]) == str(password):
            return {"username": row[0], "nombre": row[2], "correo": row[3]}
    return None


def abrir_excel():
    _ensure_excel()
    if not os.path.exists(EXCEL_FILE):
        raise FileNotFoundError("El archivo de Excel aún no existe")
    if sys.platform == "win32":
        os.startfile(EXCEL_FILE)  # noqa: S606
    elif sys.platform == "darwin":
        os.system(f'open "{EXCEL_FILE}"')
    else:
        os.system(f'xdg-open "{EXCEL_FILE}"')
    return True


# ─── Ejercicios recomendados ─────────────────────────────────────────────────

EXERCISES = {
    "Principiante": {
        "desc": "Ejercicios de bajo impacto y dificultad mínima: protegen las articulaciones, "
                "requieren poca técnica y son ideales para empezar con sobrepeso u obesidad.",
        "items": [
            ("Caminata en cinta / bicicleta estática", "Calentamiento, cero técnica"),
            ("Prensa de piernas (leg press)", "Soporte total de espalda, curva de aprendizaje mínima"),
            ("Jalón al pecho en polea (lat pulldown)", "Movimiento guiado, seguro"),
            ("Press de pecho en máquina", "Trayectoria fija, fácil de controlar"),
            ("Extensión de cuádriceps en máquina", "Aislamiento seguro de pierna"),
            ("Curl de bíceps con mancuerna", "Sentado o de pie"),
            ("Remo en máquina (seated row)", "Espalda guiada, sin riesgo lumbar"),
        ],
    },
    "Intermedio": {
        "desc": "Rutina con pesas libres y movimientos compuestos. Requiere técnica moderada; "
                "ideal cuando ya tienes buena base de fuerza y control.",
        "items": [
            ("Press de banca con barra", "Pecho, técnica controlable"),
            ("Sentadilla goblet (con mancuerna)", "Cuádriceps y glúteos"),
            ("Zancadas (lunges) con mancuernas", "Pierna dominante"),
            ("Peso muerto rumano con barra", "Cadena posterior"),
            ("Press militar con mancuernas", "Hombros"),
            ("Dominadas asistidas (máquina o banda)", "Espalda progresiva"),
            ("Remo con barra (bent-over row)", "Espalda y bíceps"),
        ],
    },
    "Avanzado": {
        "desc": "Alta exigencia técnica y coordinación. Para quienes dominan los patrones básicos "
                "y entrenan con constancia.",
        "items": [
            ("Sentadilla trasera con barra (back squat)", "Fuerza máxima de pierna"),
            ("Peso muerto convencional con barra", "Cadena posterior completa"),
            ("Press de banca con barra libre a máxima carga", "Empuje máximo"),
            ("Dominadas estrictas (sin asistencia)", "Espalda al peso corporal"),
            ("Fondos en paralelas (dips) con lastre", "Empuje vertical"),
        ],
    },
    "Experto": {
        "desc": "Máxima dificultad e impacto: movimientos olímpicos y gimnásticos. "
                "Requiere técnica avanzada y supervisión profesional.",
        "items": [
            ("Snatch (arrancada) olímpico", "Potencia y técnica olímpica"),
            ("Clean and jerk (dos tiempos)", "Potencia y técnica olímpica"),
            ("Muscle-up (en barra o anillas)", "Gimnasia de alto nivel"),
            ("Sentadilla búlgara con barra", "Unilateral avanzada"),
            ("Peso muerto con déficit o pausa", "Variación avanzada de fuerza"),
        ],
    },
}


def _nivel_para_categoria(categoria):
    if categoria in ("Desnutrición severa", "Desnutrición moderada"):
        return "Principiante", "Bajo peso severo: consulta a un médico o nutriólogo antes de hacer ejercicio."
    if categoria in ("Obesidad grado II", "Obesidad grado III (mórbida)"):
        return "Principiante", "Nivel de obesidad alto: ejercicios de bajo impacto. Consulta a tu médico antes de empezar."
    if categoria == "Obesidad grado I":
        return "Principiante", "Obesidad grado I: empieza con bajo impacto y progresa de forma gradual."
    if categoria == "Sobrepeso":
        return "Principiante", "Sobrepeso: comienza con ejercicios de bajo impacto y sube la intensidad con el tiempo."
    if categoria == "Peso normal":
        return "Intermedio", "Peso normal: puedes entrenar con intensidad moderada-alta de forma segura."
    if categoria == "Bajo peso":
        return "Intermedio", "Bajo peso: enfócate en fuerza e hipertrofia con una progresión controlada."
    return "Principiante", "Mantén una rutina acorde a tu condición actual."


def get_ejercicios():
    ultima = get_last_medicion()
    if not ultima:
        nivel = "Principiante"
        categoria = "Sin medición"
        motivo = ("Registra una medición (vista Medir) para obtener ejercicios "
                  "ajustados a tu IMC. Mientras tanto, esta rutina de bajo "
                  "impacto es segura para empezar.")
    else:
        categoria = str(ultima.get("categoria") or "")
        nivel, motivo = _nivel_para_categoria(categoria)
    data = EXERCISES.get(nivel, EXERCISES["Principiante"])
    return {
        "nivel": nivel,
        "categoria": categoria,
        "motivo": motivo,
        "descripcion": data["desc"],
        "ejercicios": [{"nombre": n, "nota": d} for n, d in data["items"]],
    }
