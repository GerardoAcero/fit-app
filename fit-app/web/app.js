const MEALS = ["Desayuno", "Comida", "Cena", "Snacks"];
const MEAL_ICONS = { "Desayuno": "🥣", "Comida": "🍗", "Cena": "🥗", "Snacks": "🍎" };
const OBJETIVOS = [
  ["mantener", "Mantener peso"],
  ["bajar", "Bajar de peso"],
  ["subir", "Subir de peso / ganar masa"],
];

const state = {
  view: "inicio",
  perfil: null,
  historial: [],
  ultima: null,
  user: null,
  fechaDiario: today(),
  diario: null,
};

function today() {
  const d = new Date();
  const m = String(d.getMonth() + 1).padStart(2, "0");
  const day = String(d.getDate()).padStart(2, "0");
  return `${d.getFullYear()}-${m}-${day}`;
}

function fmtFecha(iso) {
  if (!iso) return "";
  const [y, m, d] = iso.split("-").map(Number);
  const meses = ["ene", "feb", "mar", "abr", "may", "jun", "jul", "ago", "sep", "oct", "nov", "dic"];
  return `${d} ${meses[m - 1]} ${y}`;
}

function fmtFechaHora(s) {
  if (!s) return "";
  return s;
}

function esc(v) {
  return String(v == null ? "" : v)
    .replace(/&/g, "&amp;").replace(/</g, "&lt;")
    .replace(/>/g, "&gt;").replace(/"/g, "&quot;");
}

function num(v, fallback) {
  const n = parseFloat(String(v).replace(",", "."));
  return isNaN(n) ? (fallback != null ? fallback : 0) : n;
}

// ── API ───────────────────────────────────────────────────
const api = {
  async call(method, ...args) {
    if (window.pywebview) return window.pywebview.api[method](...args);
    return MockApi[method](...args);
  },
};

// Fallback para previsualizar sin la app de escritorio
const MockApi = {
  _user: null,
  get_initial() {
    return Promise.resolve({
      perfil: { nombre: "", edad: 30, sexo: "hombre", objetivo: "mantener", kcal_meta: 2200, proteina_meta: 150, carbs_meta: 220, grasa_meta: 70 },
      historial: [],
      ultima: null,
      user: this._user,
    });
  },
  get_session() { return Promise.resolve(this._user); },
  login(data) {
    if (data.username === "demo" && data.password === "123") {
      this._user = { username: "demo", nombre: "Usuario Demo", correo: "demo@fit.app" };
    }
    return Promise.resolve(this._user);
  },
  register(data) {
    this._user = { username: data.username, nombre: data.nombre, correo: data.correo || "" };
    return Promise.resolve(this._user);
  },
  logout() { this._user = null; return Promise.resolve(true); },
  abrir_excel() { return Promise.resolve(true); },
  get_perfil() { return this.get_initial().then(r => r.perfil); },
  save_perfil(p) { return Promise.resolve(p); },
  get_diario(fecha) { return Promise.resolve(Object.fromEntries(MEALS.map(m => [m, []]))); },
  add_alimento(d) { return this.get_diario(d.fecha); },
  delete_alimento(id) { return Promise.resolve(true); },
  get_historial() { return Promise.resolve([]); },
  get_ejercicios() {
    const nivel = state.ultima && state.ultima.categoria === "Peso normal" ? "Intermedio" : "Principiante";
    const lista = nivel === "Intermedio"
      ? [["Press de banca con barra", "Pecho, técnica controlable"], ["Sentadilla goblet", "Cuádriceps y glúteos"]]
      : [["Caminata en cinta / bicicleta estática", "Calentamiento, cero técnica"], ["Prensa de piernas", "Soporte total de espalda"]];
    return Promise.resolve({
      nivel, categoria: state.ultima ? state.ultima.categoria : "Sin medición",
      motivo: "Rutina sugerida según tu IMC.",
      descripcion: "Ejercicios recomendados para tu nivel.",
      ejercicios: lista.map(([nombre, nota]) => ({ nombre, nota })),
    });
  },
  calcular(d) {
    const peso = num(d.peso), altura = num(d.altura), edad = num(d.edad);
    const hm = altura / 100;
    const imc = Math.round((peso / (hm * hm)) * 10) / 10;
    let cat = "Peso normal", color = "#22c55e", riesgo = "Bajo";
    if (imc < 16) { cat = "Desnutrición severa"; color = "#d32f2f"; riesgo = "Alto"; }
    else if (imc < 17) { cat = "Desnutrición moderada"; color = "#f44336"; riesgo = "Alto"; }
    else if (imc < 18.5) { cat = "Bajo peso"; color = "#ff9800"; riesgo = "Moderado"; }
    else if (imc < 25) { cat = "Peso normal"; color = "#22c55e"; riesgo = "Bajo"; }
    else if (imc < 30) { cat = "Sobrepeso"; color = "#ff9800"; riesgo = "Moderado"; }
    else if (imc < 35) { cat = "Obesidad grado I"; color = "#f44336"; riesgo = "Alto"; }
    else if (imc < 40) { cat = "Obesidad grado II"; color = "#d32f2f"; riesgo = "Alto"; }
    else { cat = "Obesidad grado III (mórbida)"; color = "#b71c1c"; riesgo = "Muy alto"; }
    const isMale = d.sexo === "hombre";
    const bf = Math.round((1.20 * imc + 0.23 * edad - 10.8 * (isMale ? 0 : 1) - 5.4) * 10) / 10;
    let nivel = "Saludable";
    if (isMale ? bf < 6 : bf < 14) nivel = "Esencial";
    else if (isMale ? bf < 14 : bf < 21) nivel = "Atlético";
    else if (isMale ? bf < 18 : bf < 25) nivel = "Saludable";
    else if (isMale ? bf < 25 : bf < 32) nivel = "Aceptable";
    else nivel = "Obesidad";
    return Promise.resolve({
      imc, categoria: cat, riesgo, color, grasa: bf,
      nivel_grasa: nivel,
      descripcion_grasa: nivel,
      recomendacion_imc: "Mantén un estilo de vida saludable y consulta a tu especialista.",
      recomendaciones: ["Consulta a un profesional.", "Lleva una dieta balanceada."],
    });
  },
};

// ── Router ─────────────────────────────────────────────────
function switchView(view) {
  state.view = view;
  document.querySelectorAll(".nav-btn").forEach(b =>
    b.classList.toggle("active", b.dataset.view === view));
  render();
}

// ── Login ──────────────────────────────────────────────────
let authMode = "login";

function renderLogin() {
  document.body.classList.add("logged-out");
  document.querySelectorAll(".nav-btn").forEach(b => b.classList.remove("active"));
  const app = document.getElementById("app");
  app.innerHTML = loginHtml(authMode);
  bindView();
}

function loginHtml(mode) {
  const tabLogin = mode === "login" ? "active" : "";
  const tabReg = mode === "register" ? "active" : "";
  const form = mode === "login" ? `
      <div class="field">
        <label>Usuario</label>
        <input id="a-user" type="text" autocomplete="off"/>
      </div>
      <div class="field">
        <label>Contraseña</label>
        <input id="a-pass" type="password"/>
      </div>
      <button class="btn btn-primary btn-block" data-action="login">Iniciar sesión</button>
      <p class="login-hint" style="margin-top:14px;font-size:13px;color:var(--secondary);text-align:center">
        ¿No tienes cuenta? Usa la pestaña <b>Registrarse</b>
      </p>`
    : `
      <div class="field">
        <label>Nombre completo</label>
        <input id="a-nombre" type="text"/>
      </div>
      <div class="field">
        <label>Correo</label>
        <input id="a-correo" type="email"/>
      </div>
      <div class="field">
        <label>Usuario</label>
        <input id="a-user" type="text" autocomplete="off"/>
      </div>
      <div class="field">
        <label>Contraseña</label>
        <input id="a-pass" type="password"/>
      </div>
      <button class="btn btn-primary btn-block" data-action="register">Crear cuenta</button>`;
  return `
    <section class="login-wrap">
      <div class="login-card">
        <div class="login-brand">Fit App</div>
        <p class="login-sub">Inicia sesión para continuar</p>
        <div class="auth-tabs">
          <button class="auth-tab ${tabLogin}" data-action="auth" data-mode="login">Iniciar sesión</button>
          <button class="auth-tab ${tabReg}" data-action="auth" data-mode="register">Registrarse</button>
        </div>
        ${form}
      </div>
    </section>`;
}

async function doLogin() {
  const username = document.getElementById("a-user").value.trim();
  const password = document.getElementById("a-pass").value;
  if (!username || !password) { toast("Ingresa usuario y contraseña."); return; }
  const user = await api.call("login", { username, password });
  if (!user) { toast("Usuario o contraseña incorrectos."); return; }
  await enterApp(user);
}

async function doRegister() {
  const nombre = document.getElementById("a-nombre").value.trim();
  const correo = document.getElementById("a-correo").value.trim();
  const username = document.getElementById("a-user").value.trim();
  const password = document.getElementById("a-pass").value;
  if (!nombre || !username || !password) { toast("Completa nombre, usuario y contraseña."); return; }
  if (password.length < 4) { toast("La contraseña debe tener al menos 4 caracteres."); return; }
  try {
    const user = await api.call("register", { username, password, nombre, correo });
    await enterApp(user);
  } catch (e) {
    toast("Error: " + e);
  }
}

async function enterApp(user) {
  state.user = user;
  document.body.classList.remove("logged-out");
  const data = await api.call("get_initial");
  state.perfil = data.perfil;
  state.historial = data.historial || [];
  state.ultima = data.ultima;
  state.view = "inicio";
  document.querySelectorAll(".nav-btn").forEach(b =>
    b.classList.toggle("active", b.dataset.view === "inicio"));
  render();
}

async function render() {
  const app = document.getElementById("app");
  const views = {
    inicio: renderInicio,
    diario: renderDiario,
    medir: renderMedir,
    progreso: renderProgreso,
    ejercicios: renderEjercicios,
    perfil: renderPerfil,
  };
  app.innerHTML = `<div class="view">${await views[state.view]()}</div>`;
  bindView();
}

function bindView() {
  document.querySelectorAll("[data-action]").forEach(el => {
    el.addEventListener("click", () => handleAction(el.dataset.action, el.dataset));
  });
}

// ── Vista Inicio ───────────────────────────────────────────
async function renderInicio() {
  const nombre = state.perfil && state.perfil.nombre ? state.perfil.nombre : "Paciente";
  const u = state.ultima;
  const d = new Date();
  const fecha = `${d.getDate()} ${["ene", "feb", "mar", "abr", "may", "jun", "jul", "ago", "sep", "oct", "nov", "dic"][d.getMonth()]} ${d.getFullYear()}`;

  let cuerpo = "";
  if (u) {
    const pct = Math.max(6, Math.min(100, Math.round((u.imc / 35) * 100)));
    cuerpo = `
      <section class="card summary-card">
        <div class="ring">
          <svg viewBox="0 0 120 120">
            <circle class="ring-bg" cx="60" cy="60" r="52"/>
            <circle class="ring-fg" cx="60" cy="60" r="52" style="stroke-dasharray:326.7;stroke-dashoffset:${326.7 - pct / 100 * 326.7};stroke:${u.color};"/>
          </svg>
          <div class="ring-center">
            <span class="ring-num">${esc(u.imc)}</span>
            <span class="ring-label">IMC</span>
            <span class="ring-sub">${esc(u.categoria)}</span>
          </div>
        </div>
        <div class="stats-row">
          <div class="stat"><p class="name">IMC</p><p class="val">${esc(u.imc)}</p></div>
          <div class="stat"><p class="name">Grasa</p><p class="val">${esc(u.grasa)}%</p></div>
          <div class="stat"><p class="name">Nivel</p><p class="val">${esc(u.nivel_grasa)}</p></div>
          <div class="stat"><p class="name">Riesgo</p><p class="val">${esc(u.riesgo)}</p></div>
        </div>
        <div class="advice"><span class="label">Recomendación</span>${esc(u.recomendacion || "")}</div>
        <div class="actions-row">
          <button class="btn btn-primary" data-action="go" data-view="medir">Medir de nuevo</button>
          <button class="btn btn-outline" data-action="go" data-view="diario">Registrar alimentos</button>
        </div>
      </section>`;
  } else {
    cuerpo = `
      <section class="card empty">
        <div class="big">🏋️</div>
        <h3 style="margin-bottom:6px">Aún no tienes mediciones</h3>
        <p>Calcula tu IMC para empezar a seguir tu progreso.</p>
        <div style="margin-top:20px">
          <button class="btn btn-primary" data-action="go" data-view="medir">Calcular mi IMC</button>
        </div>
      </section>`;
  }

  return `
    <section class="welcome card">
      <h2>Hola, ${esc(nombre)} 👋</h2>
      <p>Hoy es ${fecha}</p>
      ${state.perfil && state.perfil.objetivo ? `<span class="obj-chip">Objetivo: ${esc(objetivoLabel(state.perfil.objetivo))}</span>` : ""}
    </section>
    ${cuerpo}`;
}

function objetivoLabel(key) {
  for (const [k, l] of OBJETIVOS) if (k === key) return l;
  return "Mantener peso";
}

// ── Vista Diario ───────────────────────────────────────────
async function renderDiario() {
  if (!state.diario) state.diario = await api.call("get_diario", state.fechaDiario);
  const perfil = state.perfil || {};
  const kcalMeta = num(perfil.kcal_meta, 2200);
  const pMeta = num(perfil.proteina_meta, 150);
  const cMeta = num(perfil.carbs_meta, 220);
  const gMeta = num(perfil.grasa_meta, 70);

  let kcal = 0, prot = 0, carbs = 0, gras = 0;
  for (const m of MEALS) {
    for (const item of state.diario[m] || []) {
      kcal += num(item.calorias); prot += num(item.proteina);
      carbs += num(item.carbs); gras += num(item.grasa);
    }
  }
  const pct = Math.min(100, Math.round((kcal / kcalMeta) * 100));

  const meals = MEALS.map(m => {
    const items = state.diario[m] || [];
    const tot = items.reduce((s, i) => s + num(i.calorias), 0);
    const rows = items.length
      ? items.map(i => `
        <div class="food-row">
          <div class="food-main">
            <div class="food-icon">${MEAL_ICONS[m] || "🍽️"}</div>
            <div class="food-info">
              <p class="name">${esc(i.alimento)}</p>
              <p class="portion">${esc(i.porcion) || ""}</p>
            </div>
          </div>
          <div class="food-right">
            <span class="food-kcal">${esc(i.calorias)}</span>
            <button class="btn-delete" data-action="del" data-id="${esc(i.id)}" title="Eliminar">
              <svg viewBox="0 0 24 24" width="18" height="18"><path fill="currentColor" d="M6 19a2 2 0 0 0 2 2h8a2 2 0 0 0 2-2V7H6v12zM19 4h-3.5l-1-1h-5l-1 1H5v2h14V4z"/></svg>
            </button>
          </div>
        </div>`).join("")
      : "";
    return `
      <section class="meal-card">
        <div class="meal-header">
          <h3>${m}</h3>
          <span>${tot} kcal</span>
        </div>
        <div class="meal-body">${rows}</div>
        <button class="btn-add-food" data-action="add-food" data-meal="${m}">
          <svg viewBox="0 0 24 24" width="20" height="20"><path fill="currentColor" d="M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z"/></svg>
          Añadir alimento
        </button>
      </section>`;
  }).join("");

  return `
    <section class="date-nav">
      <button class="icon-btn primary" data-action="day" data-offset="-1">
        <svg viewBox="0 0 24 24" width="24" height="24"><path fill="currentColor" d="M15.4 7.4 14 6l-6 6 6 6 1.4-1.4L10.8 12z"/></svg>
      </button>
      <div class="date-nav-center">
        <h2>${fmtFecha(state.fechaDiario)}</h2>
        <p>${state.fechaDiario === today() ? "Hoy" : ""}</p>
      </div>
      <button class="icon-btn primary" data-action="day" data-offset="1">
        <svg viewBox="0 0 24 24" width="24" height="24"><path fill="currentColor" d="M8.6 16.6 10 18l6-6-6-6-1.4 1.4 4.6 4.6z"/></svg>
      </button>
    </section>

    <section class="card summary-card">
      <div class="summary-total">
        <span class="big">${kcal.toLocaleString("es-MX")}</span>
        <span class="cap">/ ${kcalMeta.toLocaleString("es-MX")} kcal</span>
      </div>
      <div class="pbar"><div style="width:${pct}%"></div></div>
      <div class="stats-row">
        <div class="stat"><p class="name">Proteína</p><p class="val">${prot}g / ${pMeta}g</p></div>
        <div class="stat"><p class="name">Carbohidratos</p><p class="val">${carbs}g / ${cMeta}g</p></div>
        <div class="stat"><p class="name">Grasa</p><p class="val">${gras}g / ${gMeta}g</p></div>
      </div>
    </section>

    ${meals}`;
}

// ── Vista Medir ────────────────────────────────────────────
async function renderMedir() {
  const p = state.perfil || {};
  const u = state.user || {};
  const nombrePre = (p.nombre || u.nombre || "").trim();
  const sexo = p.sexo === "mujer" ? "mujer" : "hombre";
  return `
    <section class="card">
      <h3 class="view-title">Nueva medición</h3>
      <p class="view-sub">Completa los datos para calcular tu IMC y nivel de grasa.</p>
      <div style="height:16px"></div>
      <div class="field">
        <label>Nombre del paciente</label>
        <input id="m-nombre" type="text" value="${esc(nombrePre)}" placeholder="Nombre completo"/>
      </div>
      <div class="field-grid">
        <div class="field">
          <label>Peso (kg)</label>
          <input id="m-peso" type="number" step="0.1" min="1" placeholder="70"/>
        </div>
        <div class="field">
          <label>Altura (cm)</label>
          <input id="m-altura" type="number" step="0.1" min="1" placeholder="170"/>
        </div>
        <div class="field">
          <label>Edad</label>
          <input id="m-edad" type="number" min="1" max="120" value="${esc(p.edad || 30)}"/>
        </div>
        <div class="field">
          <label>Sexo</label>
          <div class="radio-group">
            <label><input type="radio" name="m-sexo" value="hombre" ${sexo === "hombre" ? "checked" : ""}/> Hombre</label>
            <label><input type="radio" name="m-sexo" value="mujer" ${sexo === "mujer" ? "checked" : ""}/> Mujer</label>
          </div>
        </div>
      </div>
      <button class="btn btn-primary btn-block" data-action="calcular">Calcular y guardar</button>
    </section>
    <div id="result-zone"></div>`;
}

async function doCalcular() {
  const nombre = document.getElementById("m-nombre").value.trim();
  const peso = document.getElementById("m-peso").value;
  const altura = document.getElementById("m-altura").value;
  const edad = document.getElementById("m-edad").value;
  const sexo = document.querySelector('input[name="m-sexo"]:checked').value;

  if (!nombre || !peso || !altura || !edad) { toast("Completa todos los campos."); return; }
  if (num(peso) <= 0 || num(altura) <= 0 || num(edad) <= 0) { toast("Valores inválidos."); return; }

  let res;
  try {
    res = await api.call("calcular", { nombre, edad, sexo, peso, altura });
  } catch (e) {
    toast("Error al calcular: " + e); return;
  }

  if (state.perfil && !state.perfil.nombre) {
    state.perfil = { ...state.perfil, nombre, edad, sexo };
  }
  state.ultima = { ...res, nombre, fecha: new Date().toLocaleString("es-MX") };
  const hist = await api.call("get_historial");
  state.historial = hist;

  document.getElementById("result-zone").innerHTML = resultHtml(res);
  toast("Medición guardada en Excel.");
}

function resultHtml(res) {
  const recs = (res.recomendaciones || []).map((r, i) =>
    `<li><span class="dot">${i + 1}.</span><span>${esc(r)}</span></li>`).join("");
  return `
    <section class="result-block">
      <div class="result-banner">
        <div class="result-badge" style="background:${res.color}">
          <span class="n">${esc(res.imc)}</span>
          <span class="u">IMC</span>
        </div>
        <div class="result-info">
          <h3>${esc(res.categoria)}</h3>
          <p class="risk">Riesgo: ${esc(res.riesgo)} · Grasa corporal: ${esc(res.grasa)}% (${esc(res.nivel_grasa)})</p>
        </div>
      </div>
      <div class="advice">
        <span class="label">Recomendación</span>
        ${esc(res.recomendacion_imc)}
      </div>
      <div style="margin-top:16px">
        <span class="section-label">Recomendaciones de grasa corporal</span>
        <ul class="rec-list">${recs}</ul>
      </div>
    </section>`;
}

// ── Vista Progreso ─────────────────────────────────────────
function excelCard() {
  return `
    <section class="card excel-card">
      <div style="flex:1;min-width:200px">
        <h3>Registros guardados</h3>
        <p class="view-sub">Todos los pacientes, mediciones y alimentos viven en el archivo de Excel.</p>
      </div>
      <button class="btn btn-outline" data-action="open-excel">
        <svg viewBox="0 0 24 24" width="18" height="18" style="vertical-align:-3px;margin-right:6px"><path fill="currentColor" d="M14 3H6a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V9l-6-6zm1 8v5.59L12 14l-3 3-1.5-1.5L10.59 16H9v-2h2.59L8 10.41 9.41 9 13 12.59V11h2zm-1-2V4.5L19.5 9H14z"/></svg>
        Abrir Excel
      </button>
    </section>`;
}

async function renderProgreso() {
  const h = state.historial || [];
  if (!h.length) {
    return `
      ${excelCard()}
      <section class="card empty">
        <div class="big">📈</div>
        <h3 style="margin-bottom:6px">Sin historial aún</h3>
        <p>Cuando guardes mediciones aparecerán aquí.</p>
        <div style="margin-top:20px">
          <button class="btn btn-primary" data-action="go" data-view="medir">Tomar medición</button>
        </div>
      </section>`;
  }

  const last7 = h.slice(0, 7).reverse();
  const minI = Math.min(...last7.map(x => num(x.imc))) - 2;
  const maxI = Math.max(...last7.map(x => num(x.imc))) + 2;
  const span = Math.max(1, maxI - minI);
  const bars = last7.map(x => {
    const pct = Math.max(4, Math.round(((num(x.imc) - minI) / span) * 100));
    return `
      <div class="trend-col" title="IMC ${x.imc}">
        <div class="trend-bar" style="height:${pct}%"></div>
        <span class="trend-date">${esc(String(x.fecha).slice(5, 10))}</span>
      </div>`;
  }).join("");

  const rows = h.map(x => {
    const chip = x.riesgo === "Bajo" ? "chip-green"
      : x.riesgo === "Moderado" ? "chip-orange" : "chip-red";
    return `
      <tr>
        <td>${esc(fmtFechaHora(x.fecha))}</td>
        <td>${esc(x.peso)} kg</td>
        <td>${esc(x.imc)}</td>
        <td>${esc(x.categoria)}</td>
        <td><span class="chip ${chip}">${esc(x.riesgo)}</span></td>
        <td>${esc(x.grasa)}%</td>
        <td>${esc(x.nivel_grasa)}</td>
      </tr>`;
  }).join("");

  return `
    ${excelCard()}
    <section class="card">
      <h3 class="view-title">Progreso del IMC</h3>
      <p class="view-sub">Últimas ${last7.length} mediciones</p>
      <div class="trend">${bars}</div>
    </section>
    <section class="card">
      <div class="card-head"><h3>Historial de mediciones</h3></div>
      <div style="height:12px"></div>
      <div class="table-wrap">
        <table>
          <thead><tr><th>Fecha</th><th>Peso</th><th>IMC</th><th>Categoría</th><th>Riesgo</th><th>Grasa</th><th>Nivel</th></tr></thead>
          <tbody>${rows}</tbody>
        </table>
      </div>
    </section>`;
}

// ── Vista Ejercicios ──────────────────────────────────────
const NIVEL_CHIPS = {
  "Principiante": "chip-green",
  "Intermedio": "chip-orange",
  "Avanzado": "chip-red",
  "Experto": "chip-gray",
};

async function renderEjercicios() {
  const data = await api.call("get_ejercicios");
  const items = data.ejercicios.map((e, i) => `
    <label class="ex-row">
      <input type="checkbox" class="ex-check"/>
      <span class="ex-num">${i + 1}</span>
      <span class="ex-info">
        <span class="ex-name">${esc(e.nombre)}</span>
        <span class="ex-note">${esc(e.nota)}</span>
      </span>
    </label>`).join("");
  return `
    <section class="card">
      <div class="card-head">
        <h3>Ejercicios recomendados</h3>
        <span class="chip ${NIVEL_CHIPS[data.nivel] || "chip-gray"}">${esc(data.nivel)}</span>
      </div>
      <p class="view-sub" style="margin-top:6px">
        Según tu última medición: <b>${esc(data.categoria)}</b>
      </p>
      <div class="advice" style="margin-top:12px">
        <span class="label">Recomendación</span>
        ${esc(data.motivo)}
      </div>
      <div class="advice" style="margin-top:10px;background:var(--primary-container);color:var(--on-primary-container)">
        ${esc(data.descripcion)}
      </div>
    </section>
    <section class="card">
      <div class="card-head">
        <h3>Rutina · ${esc(data.nivel)}</h3>
      </div>
      <p class="view-sub" style="margin-top:4px">Marca cada ejercicio al completarlo.</p>
      <div style="height:8px"></div>
      <div class="ex-list">${items}</div>
    </section>`;
}

// ── Vista Perfil ───────────────────────────────────────────
async function renderPerfil() {
  const p = state.perfil || {};
  const u = state.user || {};
  const sexoH = p.sexo === "mujer" ? "" : "checked";
  const sexoM = p.sexo === "mujer" ? "checked" : "";
  const opts = OBJETIVOS.map(([k, l]) =>
    `<option value="${k}" ${p.objetivo === k ? "selected" : ""}>${l}</option>`).join("");
  const iniciales = (u.nombre || u.username || "U").split(" ").map(w => w[0]).join("").slice(0, 2).toUpperCase();
  return `
    <section class="card">
      <div class="card-head"><h3>Mi cuenta</h3></div>
      <div style="height:12px"></div>
      <div class="account-card">
        <div class="avatar">${esc(iniciales)}</div>
        <div style="flex:1">
          <p class="acc-name">${esc(u.nombre || u.username || "Usuario")}</p>
          <p class="acc-sub">@${esc(u.username || "")}${u.correo ? " · " + esc(u.correo) : ""}</p>
        </div>
        <button class="btn-danger" data-action="logout">Cerrar sesión</button>
      </div>
    </section>
    <section class="card">
      <h3 class="view-title">Registro del paciente</h3>
      <p class="view-sub">Estos datos se guardan en Excel.</p>
      <div style="height:16px"></div>
      <div class="field">
        <label>Nombre completo</label>
        <input id="p-nombre" type="text" value="${esc(p.nombre || "")}"/>
      </div>
      <div class="field-grid">
        <div class="field">
          <label>Edad</label>
          <input id="p-edad" type="number" min="1" max="120" value="${esc(p.edad || 30)}"/>
        </div>
        <div class="field">
          <label>Objetivo</label>
          <select id="p-objetivo">${opts}</select>
        </div>
        <div class="field">
          <label>Sexo</label>
          <div class="radio-group">
            <label><input type="radio" name="p-sexo" value="hombre" ${sexoH}/> Hombre</label>
            <label><input type="radio" name="p-sexo" value="mujer" ${sexoM}/> Mujer</label>
          </div>
        </div>
      </div>
      <div class="card-head" style="margin:16px 0 4px"><h3>Metas diarias</h3></div>
      <div class="field-grid">
        <div class="field"><label>Calorías (kcal)</label><input id="p-kcal" type="number" value="${esc(p.kcal_meta || 2200)}"/></div>
        <div class="field"><label>Proteína (g)</label><input id="p-prot" type="number" value="${esc(p.proteina_meta || 150)}"/></div>
        <div class="field"><label>Carbohidratos (g)</label><input id="p-carbs" type="number" value="${esc(p.carbs_meta || 220)}"/></div>
        <div class="field"><label>Grasa (g)</label><input id="p-grasa" type="number" value="${esc(p.grasa_meta || 70)}"/></div>
      </div>
      <button class="btn btn-primary btn-block" data-action="save-perfil">Guardar perfil</button>
    </section>`;
}

// ── Modal alimento ─────────────────────────────────────────
function openFoodModal(meal) {
  const root = document.getElementById("modal-root");
  root.innerHTML = `
    <div class="modal-backdrop" data-action="close-modal">
      <div class="modal" onclick="event.stopPropagation()">
        <h3>Añadir alimento · ${esc(meal)}</h3>
        <div class="field"><label>Alimento</label><input id="f-nombre" type="text" placeholder="Ej. Avena con frutas"/></div>
        <div class="field"><label>Porción</label><input id="f-porcion" type="text" placeholder="Ej. 1 plato"/></div>
        <div class="field-grid">
          <div class="field"><label>Calorías</label><input id="f-cal" type="number" min="0"/></div>
          <div class="field"><label>Proteína (g)</label><input id="f-prot" type="number" min="0"/></div>
          <div class="field"><label>Carbs (g)</label><input id="f-carbs" type="number" min="0"/></div>
          <div class="field"><label>Grasa (g)</label><input id="f-grasa" type="number" min="0"/></div>
        </div>
        <div class="modal-actions">
          <button class="btn btn-outline" data-action="close-modal">Cancelar</button>
          <button class="btn btn-primary" data-action="save-food">Guardar</button>
        </div>
      </div>
    </div>`;
  document.querySelector('.modal-backdrop [data-action="save-food"]').addEventListener("click", () => {
    const alimento = document.getElementById("f-nombre").value.trim();
    const porcion = document.getElementById("f-porcion").value.trim();
    if (!alimento) { toast("Escribe el alimento."); return; }
    doSaveFood(meal, alimento, porcion,
      document.getElementById("f-cal").value,
      document.getElementById("f-prot").value,
      document.getElementById("f-carbs").value,
      document.getElementById("f-grasa").value);
  });
  document.querySelectorAll("#modal-root [data-action]").forEach(el => {
    el.addEventListener("click", () => handleAction(el.dataset.action, el.dataset));
  });
}

async function doSaveFood(meal, alimento, porcion, cal, prot, carbs, gras) {
  try {
    state.diario = await api.call("add_alimento", {
      fecha: state.fechaDiario, comida: meal, alimento, porcion,
      calorias: num(cal), proteina: num(prot), carbs: num(carbs), grasa: num(gras),
    });
  } catch (e) { toast("Error: " + e); return; }
  closeModal();
  await renderDiario();
  render();
  toast("Alimento guardado.");
}

// ── Acciones ──────────────────────────────────────────────
async function handleAction(action, data) {
  switch (action) {
    case "go":
      switchView(data.view);
      break;
    case "day": {
      const d = new Date(state.fechaDiario + "T12:00:00");
      d.setDate(d.getDate() + Number(data.offset));
      const m = String(d.getMonth() + 1).padStart(2, "0");
      const day = String(d.getDate()).padStart(2, "0");
      state.fechaDiario = `${d.getFullYear()}-${m}-${day}`;
      state.diario = await api.call("get_diario", state.fechaDiario);
      render();
      break;
    }
    case "add-food":
      openFoodModal(data.meal);
      break;
    case "close-modal":
      closeModal();
      break;
    case "save-food":
      break;
    case "del":
      await api.call("delete_alimento", data.id);
      state.diario = await api.call("get_diario", state.fechaDiario);
      render();
      break;
    case "calcular":
      await doCalcular();
      break;
    case "auth":
      authMode = data.mode;
      renderLogin();
      break;
    case "login":
      await doLogin();
      break;
    case "register":
      await doRegister();
      break;
    case "logout":
      await api.call("logout");
      state.user = null;
      renderLogin();
      break;
    case "open-excel":
      try {
        await api.call("abrir_excel");
        toast("Abriendo el archivo de Excel…");
      } catch (e) {
        toast("No se pudo abrir Excel: " + e);
      }
      break;
    case "save-perfil": {
      const perfil = {
        nombre: document.getElementById("p-nombre").value.trim(),
        edad: num(document.getElementById("p-edad").value, 30),
        sexo: document.querySelector('input[name="p-sexo"]:checked').value,
        objetivo: document.getElementById("p-objetivo").value,
        kcal_meta: num(document.getElementById("p-kcal").value, 2200),
        proteina_meta: num(document.getElementById("p-prot").value, 150),
        carbs_meta: num(document.getElementById("p-carbs").value, 220),
        grasa_meta: num(document.getElementById("p-grasa").value, 70),
      };
      if (!perfil.nombre) { toast("El nombre es obligatorio."); return; }
      state.perfil = await api.call("save_perfil", perfil);
      toast("Perfil guardado en Excel.");
      break;
    }
  }
}

function closeModal() {
  document.getElementById("modal-root").innerHTML = "";
}

function toast(msg) {
  const old = document.querySelector(".toast");
  if (old) old.remove();
  const t = document.createElement("div");
  t.className = "toast";
  t.textContent = msg;
  document.body.appendChild(t);
  setTimeout(() => t.remove(), 2600);
}

// ── Init ──────────────────────────────────────────────────
document.getElementById("btn-brand").addEventListener("click", () => switchView("inicio"));
document.getElementById("btn-account").addEventListener("click", () => switchView("perfil"));
document.querySelectorAll("#nav .nav-btn").forEach(b =>
  b.addEventListener("click", () => switchView(b.dataset.view)));

(async function init() {
  try {
    const data = await api.call("get_initial");
    state.perfil = data.perfil;
    state.historial = data.historial || [];
    state.ultima = data.ultima;
    state.user = data.user || null;
  } catch (e) {
    console.error(e);
  }
  if (state.user) {
    render();
  } else {
    renderLogin();
  }
})();
