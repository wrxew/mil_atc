const radar = document.getElementById("radar");
const canvas = document.getElementById("radarCanvas");
const ctx = canvas.getContext("2d");

/* =====================
   ESTADO GLOBAL
===================== */
let targets = {};
let radarOpen = false;
let radarScale = 0.05;
let playerPos = { x: 0, y: 0 };
let selectedPlates = [];

const ZOOM_MIN = 0.015;
const ZOOM_MAX = 0.15;
const ZOOM_STEP = 0.01;
const EXPIRE_TIME = 3000;

/* =====================
   NORMALIZADOR
===================== */
function normalizeAircraftData(data) {
    return {
        altitude: Number.isFinite(data.altitude) ? Math.floor(data.altitude) : "--",
        speed: Number.isFinite(data.speed) ? Math.floor(data.speed) : "--",
        plate: data.plate?.trim() || "N/A",
        name: data.name?.trim() || "UNKNOWN",
        heading: data.heading
    };
}

/* =====================
   CAPAS DE VUELO
===================== */
function getFlightLayer(altitude) {
    if (!Number.isFinite(altitude)) {
        return { name: "UNKNOWN", color: "#ffffff" };
    }

    if (altitude < 500) {
        return { name: "LOW", color: "#00ffff" };      // Capa Baja
    }

    if (altitude < 1600) {
        return { name: "MEDIUM", color: "#00ff88" };   // Capa Media
    }

    if (altitude <= 2500) {
        return { name: "HIGH", color: "#ff9900" };     // Capa Alta
    }

    return { name: "OUT", color: "#ff3333" };
}

/* =====================
   UTILIDADES
===================== */
function isSelectedAircraft(plate) {
    if (!plate) return false;
    return selectedPlates.includes(plate.toUpperCase());
}

/* =====================
   MENSAJES DESDE LUA
===================== */
window.addEventListener("message", (event) => {
    const data = event.data;

    if (data.action === "openRadar") {
        radar.style.display = "block";
        radarOpen = true;
        requestAnimationFrame(renderRadar);
    }

    if (data.action === "closeRadar") {
        radar.style.display = "none";
        radarOpen = false;
    }
    
    if (data.action === "updateTraffic") {
        const now = Date.now();
        playerPos = data.playerPos || playerPos;

        data.aircrafts.forEach(ac => {
            const id = ac.plate;
            if (!id) return;

            if (!targets[id]) {
                targets[id] = {
                    x: ac.x,
                    y: ac.y,
                    tx: ac.x,
                    ty: ac.y,
                    data: ac,
                    lastSeen: now
                };
            } else {
                targets[id].tx = ac.x;
                targets[id].ty = ac.y;
                targets[id].data = ac;
                targets[id].lastSeen = now;
            }
        });

        Object.keys(targets).forEach(id => {
            if (now - targets[id].lastSeen > EXPIRE_TIME) {
                delete targets[id];
            }
        });
    }

    if (data.action === "selectPlanes") {
        selectedPlates = (data.plates || []).map(p => p.toUpperCase());
    }

    if (data.action === "updateATCStatus") {
        document.getElementById("atc-weather").textContent =
            `Weather: ${data.weather}`;
    
        document.getElementById("atc-time").textContent =
            `Time: ${data.time}`;
    
        document.getElementById("atc-wind").textContent =
            `Wind: ${data.wind}`;
    
        document.getElementById("atc-visibility").textContent =
            `VIS: ${data.visibility}`;
    }
    
});

/* =====================
   RENDER PRINCIPAL
===================== */
function renderRadar() {
    if (!radarOpen) return;

    ctx.clearRect(0, 0, canvas.width, canvas.height);

    const cx = canvas.width / 2;
    const cy = canvas.height / 2;

    drawGrid(cx, cy);
    drawCompassRose(cx, cy);
    drawCardinalIndicators(cx, cy);

    // Centro radar
    ctx.fillStyle = "#00ff88";
    ctx.beginPath();
    ctx.arc(cx, cy, 4, 0, Math.PI * 2);
    ctx.fill();

    Object.values(targets).forEach(t => {
        if (!t || !t.data) return;

        t.x += (t.tx - t.x) * 0.15;
        t.y += (t.ty - t.y) * 0.15;

        const safe = normalizeAircraftData(t.data);
        const layer = getFlightLayer(safe.altitude);
        const selected = isSelectedAircraft(safe.plate);

        const relX = t.x - playerPos.x;
        const relY = t.y - playerPos.y;

        const x = cx + (relX * radarScale);
        const y = cy - (relY * radarScale);

        if (x < 0 || x > canvas.width || y < 0 || y > canvas.height) return;

        // Punto del avión
        ctx.fillStyle = selected ? "#ff3333" : layer.color;
        ctx.beginPath();
        ctx.arc(x, y, selected ? 5 : 3, 0, Math.PI * 2);
        ctx.fill();

        // Anillo de selección
        if (selected) {
            ctx.strokeStyle = "rgba(255,50,50,0.9)";
            ctx.lineWidth = 2;
            ctx.beginPath();
            ctx.arc(x, y, 8, 0, Math.PI * 2);
            ctx.stroke();
        }

        // Vector de rumbo
        ctx.strokeStyle = selected ? "#ff3333" : layer.color;
        drawHeadingVector(x, y, safe.heading, safe.speed);

        // Texto
        ctx.font = "10px monospace";
        ctx.fillStyle = layer.color;
        ctx.fillText(`ALT:${safe.altitude} SPD:${safe.speed}`, x + 6, y - 6);
        ctx.fillText(`${safe.plate} | ${safe.name}`, x + 6, y + 6);
    });

    updateAircraftList();
    requestAnimationFrame(renderRadar);
}

/* =====================
   DIBUJOS
===================== */
function drawHeadingVector(x, y, heading, speed) {
    if (!Number.isFinite(heading)) return;
    const len = Math.min(80, Math.max(20, speed * 0.4));
    const rad = (heading - 90) * Math.PI / 180;

    ctx.beginPath();
    ctx.moveTo(x, y);
    ctx.lineTo(
        x + Math.cos(rad) * len,
        y + Math.sin(rad) * len
    );
    ctx.stroke();
}

function drawGrid(cx, cy) {
    const step = 200 * radarScale;
    ctx.strokeStyle = "rgba(255,255,255,0.08)";

    for (let x = cx; x < canvas.width; x += step)
        ctx.strokeRect(x, 0, 1, canvas.height);
    for (let x = cx; x > 0; x -= step)
        ctx.strokeRect(x, 0, 1, canvas.height);

    for (let y = cy; y < canvas.height; y += step)
        ctx.strokeRect(0, y, canvas.width, 1);
    for (let y = cy; y > 0; y -= step)
        ctx.strokeRect(0, y, canvas.width, 1);
}

function drawCompassRose(cx, cy) {
    const r = Math.min(canvas.width, canvas.height) / 2 - 6;
    ctx.strokeStyle = "rgba(0,255,136,0.6)";
    ctx.beginPath();
    ctx.arc(cx, cy, r, 0, Math.PI * 2);
    ctx.stroke();
}

function drawCardinalIndicators(cx, cy) {
    ctx.font = "13px monospace";
    ctx.fillStyle = "#00ff88";
    ctx.textAlign = "center";
    ctx.fillText("▲ N 0°", cx, 16);
    ctx.fillText("▼ S 180°", cx, canvas.height - 8);
    ctx.fillText("E 90° ►", canvas.width - 40, cy);
    ctx.fillText("◄ O 270°", 40, cy);
}


/* =====================
   LISTA LATERAL
===================== */
function updateAircraftList() {
    const list = document.getElementById("aircraftList");
    if (!list) return;

    list.innerHTML = "";

    Object.values(targets).forEach(t => {
        const safe = normalizeAircraftData(t.data);
        const layer = getFlightLayer(safe.altitude);
        const selected = isSelectedAircraft(safe.plate);
        const color = selected ? "#ff3333" : layer.color;

        const div = document.createElement("div");
        div.className = "aircraft-item";
        div.style.borderLeft = `3px solid ${color}`;

        div.innerHTML = `
            <b style="color:${color}">${safe.plate}</b><br>
            <span style="color:${color}">${safe.name}</span><br>
            <span style="color:${color}">
                ALT ${safe.altitude} | SPD ${safe.speed}
            </span>
        `;

        list.appendChild(div);
    });
}
