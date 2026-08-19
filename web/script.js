const KEY = "caminhadas";
let caminhadas = JSON.parse(localStorage.getItem(KEY)) || [];
let grafico = null;

const calorias = (km, peso) => 0.7 * km * peso;
const salvar = () => localStorage.setItem(KEY, JSON.stringify(caminhadas));
const dataBR = d => d ? d.split("-").reverse().join("/") : "";

function renderizar() {
    const lista = document.getElementById("listaCaminhadas");
    const vazio = document.getElementById("mensagemVazia");

    lista.innerHTML = "";
    vazio.style.display = caminhadas.length ? "none" : "block";

    caminhadas.forEach(c => {
        const kcal = calorias(c.distancia_em_km, c.peso_atual_kg);
        const item = document.createElement("div");

        item.className = "caminhada";
        item.onclick = () => abrirModal(c.id);

        item.innerHTML = `
            <div class="caminhada-topo">
                <div>
                    <h3>${escapeHTML(c.partida)} → ${escapeHTML(c.chegada)}</h3>
                    <span class="data">${dataBR(c.data)}</span>
                </div>
                <button class="btn-excluir"
                    onclick="excluir(event,${c.id})">🗑️</button>
            </div>

            <div class="caminhada-info">
                <div class="info"><span>Distância</span><strong>${c.distancia_em_km.toFixed(1)} km</strong></div>
                <div class="info"><span>Peso</span><strong>${c.peso_atual_kg.toFixed(1)} kg</strong></div>
                <div class="info"><span>Calorias</span><strong class="calorias">${kcal.toFixed(1)} kcal</strong></div>
                <div class="info"><span>Fórmula</span><strong>0,7 × peso × km</strong></div>
            </div>`;
        
        lista.appendChild(item);
    });

    atualizarResumo();
    atualizarGrafico();
}

document.getElementById("caminhadaForm").onsubmit = e => {
    e.preventDefault();

    caminhadas.push({
        id: Date.now(),
        data: data.value,
        partida: partida.value.trim(),
        chegada: chegada.value.trim(),
        distancia_em_km: parseFloat(distancia.value),
        peso_atual_kg: parseFloat(peso.value)
    });

    salvar();
    e.target.reset();
    renderizar();
};

function excluir(e, id) {
    e.stopPropagation();

    if (confirm("Deseja excluir esta caminhada?")) {
        caminhadas = caminhadas.filter(c => c.id !== id);
        salvar();
        renderizar();
    }
}

function atualizarResumo() {
    const km = caminhadas.reduce((s,c) => s + c.distancia_em_km, 0);
    const kcal = caminhadas.reduce((s,c) => s + calorias(c.distancia_em_km,c.peso_atual_kg), 0);

    document.getElementById("totalCaminhadas").textContent = caminhadas.length;
    document.getElementById("distanciaTotal").textContent = km.toFixed(1) + " km";
    document.getElementById("caloriasTotal").textContent = kcal.toFixed(1) + " kcal";
}

function atualizarGrafico() {
    if (grafico) grafico.destroy();
    if (!caminhadas.length) return;

    grafico = new Chart(document.getElementById("graficoCaminhadas"), {
        type: "bar",
        data: {
            labels: caminhadas.map((_,i) => `Caminhada ${i+1}`),
            datasets: [{
                label: "Calorias gastas (kcal)",
                data: caminhadas.map(c => calorias(c.distancia_em_km,c.peso_atual_kg)),
                borderWidth: 1
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            scales: { y: { beginAtZero: true } }
        }
    });
}

function abrirModal(id) {
    const c = caminhadas.find(c => c.id === id);
    if (!c) return;

    editarId.value = c.id;
    editarData.value = c.data;
    editarPartida.value = c.partida;
    editarChegada.value = c.chegada;
    editarDistancia.value = c.distancia_em_km;
    editarPeso.value = c.peso_atual_kg;

    modal.classList.add("ativo");
}

function fecharModal() {
    modal.classList.remove("ativo");
}

document.getElementById("editarForm").onsubmit = e => {
    e.preventDefault();

    const c = caminhadas.find(c => c.id === Number(editarId.value));
    if (!c) return;

    c.data = editarData.value;
    c.partida = editarPartida.value.trim();
    c.chegada = editarChegada.value.trim();
    c.distancia_em_km = parseFloat(editarDistancia.value);
    c.peso_atual_kg = parseFloat(editarPeso.value);

    salvar();
    fecharModal();
    renderizar();
};

function alternarTema() {
    document.body.classList.toggle("dark");
    const escuro = document.body.classList.contains("dark");
    localStorage.setItem("temaEscuro", escuro);
    temaBtn.textContent = escuro ? "☀️ Tema claro" : "🌙 Tema escuro";
}

function escapeHTML(texto) {
    const div = document.createElement("div");
    div.textContent = texto;
    return div.innerHTML;
}

if (localStorage.getItem("temaEscuro") === "true") {
    document.body.classList.add("dark");
    temaBtn.textContent = "☀️ Tema claro";
}

renderizar();