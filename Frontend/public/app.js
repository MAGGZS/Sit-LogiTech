"use strict";

const $ = (s, el = document) => el.querySelector(s);
const brl = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" });
const num = new Intl.NumberFormat("pt-BR", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
const kg = (v) => `${num.format(Number(v))} kg`;
const esc = (s) => String(s ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
const posicao = (doca, baia) => `<span class="posicao">D${doca}-B${baia}</span>`;
const id3 = (id) => String(id).padStart(3, "0");

async function api(url, opcoes) {
  const r = await fetch(url, opcoes);
  const dados = await r.json().catch(() => ({}));
  if (!r.ok) throw new Error(dados.erro || `Erro ${r.status}`);
  return dados;
}

// ---------- Abas ----------
const abas = [...document.querySelectorAll('[role="tab"]')];
let bancoCarregado = false;
function ativarAba(aba) {
  for (const a of abas) {
    const ativa = a === aba;
    a.setAttribute("aria-selected", ativa);
    a.tabIndex = ativa ? 0 : -1;
    document.getElementById(a.getAttribute("aria-controls")).hidden = !ativa;
  }
  if (aba.id === "aba-banco" && !bancoCarregado) carregarBanco();
}
abas.forEach((a, i) => {
  a.addEventListener("click", () => ativarAba(a));
  a.addEventListener("keydown", (e) => {
    if (e.key !== "ArrowRight" && e.key !== "ArrowLeft") return;
    const prox = abas[(i + (e.key === "ArrowRight" ? 1 : abas.length - 1)) % abas.length];
    prox.focus(); ativarAba(prox);
  });
});

// ---------- Triagem ----------
let estado = { regioes: [], encomendas: [], mapa: [] };
let ultimaBaia = null;

function desenharOpcoesDoca() {
  const caixa = $("#opcoes-doca");
  if (caixa.childElementCount) return;
  caixa.innerHTML = estado.regioes.map((r, i) => `
    <label class="opcao-doca">
      <input type="radio" name="doca" value="${i + 1}" ${i === 0 ? "checked" : ""}>
      <span>${esc(r)}<b>D${i + 1}</b></span>
    </label>`).join("");
}

function desenharMapa() {
  const porId = new Map(estado.encomendas.map((e) => [e.id, e]));
  $("#mapa").innerHTML = estado.mapa.map((baias, i) => {
    const ocupadas = baias.filter(Boolean).length;
    const celulas = baias.map((id, j) => {
      if (!id) return `<div class="baia" title="Baia ${j + 1} livre">B${j + 1}</div>`;
      const nova = ultimaBaia && ultimaBaia.doca === i + 1 && ultimaBaia.baia === j + 1;
      const codigo = porId.get(id)?.codigoRastreio || "";
      return `<div class="baia ocupada${nova ? " nova" : ""}" title="Baia ${j + 1}: ${esc(codigo)}"><b>${id3(id)}</b><small>${esc(codigo)}</small></div>`;
    }).join("");
    return `
      <div class="doca">
        <div class="doca-nome"><strong>Doca ${i + 1}</strong><span>${esc(estado.regioes[i])}</span></div>
        <div class="baias" role="img" aria-label="Doca ${i + 1}: ${ocupadas} de 5 baias ocupadas">${celulas}</div>
        <div class="doca-acao">
          <span class="meta">${ocupadas}/5</span>
          <button class="botao pequeno" data-expedir="${i + 1}" ${ocupadas ? "" : "disabled"}>Expedir</button>
        </div>
      </div>`;
  }).join("");
}

function desenharRelatorio() {
  const lista = estado.encomendas;
  const patio = lista.filter((e) => !e.expedida);
  const ocupadas = estado.mapa.flat().filter(Boolean).length;
  $("#r-patio").textContent = patio.length;
  $("#r-livres").textContent = `${20 - ocupadas} de 20`;
  $("#r-peso").textContent = kg(lista.reduce((s, e) => s + e.pesoTaxavelKg, 0));
  $("#r-frete").textContent = brl.format(lista.reduce((s, e) => s + e.valorFrete, 0));
  $("#contagem").textContent = lista.length ? `${lista.length} no manifesto · ${lista.length - patio.length} embarcadas` : "";

  const corpo = $("#tabela-relatorio tbody");
  if (!lista.length) {
    corpo.innerHTML = `<tr><td colspan="8" class="vazio">Nenhuma encomenda triada ainda</td></tr>`;
    return;
  }
  corpo.innerHTML = lista.map((e) => `
    <tr>
      <td class="mono">${id3(e.id)}</td>
      <td class="mono">${esc(e.codigoRastreio)}</td>
      <td class="num">${num.format(e.pesoRealKg)}</td>
      <td class="num">${num.format(e.pesoCubadoKg)}</td>
      <td class="num">${num.format(e.pesoTaxavelKg)}</td>
      <td>${posicao(e.doca, e.baia)}</td>
      <td class="num">${brl.format(e.valorFrete)}</td>
      <td>${e.expedida ? '<span class="status ok">Embarcada</span>' : '<span class="status triagem">No pátio</span>'}</td>
    </tr>`).join("");
}

function aplicarEstado(novo) {
  estado = novo;
  desenharOpcoesDoca();
  desenharMapa();
  desenharRelatorio();
}

function mostrarSaida(texto) {
  if (texto) $("#saida-terminal").textContent = texto.trim();
}

function mostrarResultado(codigo, x, pesoReal, dimensoes) {
  const caixa = $("#resultado");
  const criterio = x.pesoCubadoKg > pesoReal ? "cubado" : "real";
  caixa.innerHTML = `
    <div class="resultado">
      <div class="resultado-topo">
        <div><strong>Volume alocado</strong><span>${esc(codigo)}</span></div>
        ${posicao(x.doca, x.baia)}
      </div>
      <dl>
        <div><dt>Peso real</dt><dd>${kg(pesoReal)}</dd></div>
        <div><dt>Peso cubado</dt><dd>${kg(x.pesoCubadoKg)}</dd></div>
        <div><dt>Peso taxável (${criterio})</dt><dd>${kg(x.pesoTaxavelKg)}</dd></div>
        <div><dt>Dimensões</dt><dd>${esc(dimensoes)}</dd></div>
        <div><dt>Destino</dt><dd>${esc(estado.regioes[x.doca - 1] || "")}</dd></div>
      </dl>
      <div class="frete"><span>Frete</span><b>${brl.format(x.valorFrete)}</b></div>
    </div>`;
  caixa.hidden = false;
}

function mostrarErro(texto) {
  const caixa = $("#resultado");
  caixa.innerHTML = `<p class="erro-triagem" role="alert">${esc(texto)}</p>`;
  caixa.hidden = false;
}

$("#form-volume").addEventListener("submit", async (ev) => {
  ev.preventDefault();
  const form = ev.currentTarget;
  const dados = Object.fromEntries(new FormData(form));
  dados.codigoRastreio = dados.codigoRastreio.trim().toUpperCase();

  // Mesmas regras que o programa em C aplica na leitura
  let invalido = null;
  for (const campo of form.querySelectorAll("input[required]")) {
    const v = campo.value.trim().replace(",", ".");
    const ok = campo.name === "codigoRastreio" ? /^\S{13}$/.test(v.toUpperCase()) : Number(v) > 0;
    campo.setAttribute("aria-invalid", !ok);
    if (!ok && !invalido) invalido = campo;
  }
  if (invalido) {
    mostrarErro(invalido.name === "codigoRastreio"
      ? "O código de rastreio precisa ter 13 caracteres"
      : "Peso e dimensões precisam ser maiores que zero");
    invalido.focus();
    return;
  }

  const botao = form.querySelector("button[type=submit]");
  botao.disabled = true; botao.textContent = "Aferindo";
  try {
    const r = await api("/api/triagem/volume", {
      method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(dados),
    });
    mostrarSaida(r.saida);
    if (r.ok) {
      ultimaBaia = { doca: r.resultado.doca, baia: r.resultado.baia };
      aplicarEstado(r.estado);
      const cm = (k) => num.format(Number(dados[k].replace(",", "."))).replace(/,00$/, "");
      mostrarResultado(dados.codigoRastreio, r.resultado, Number(dados.pesoRealKg.replace(",", ".")),
        `${cm("comprimentoCm")} × ${cm("larguraCm")} × ${cm("alturaCm")} cm`);
      form.reset();
      form.querySelector(`input[name="doca"][value="${r.resultado.doca}"]`).checked = true;
    } else {
      ultimaBaia = null;
      aplicarEstado(r.estado);
      mostrarErro(r.mensagem);
    }
  } catch (e) {
    mostrarErro(e.message);
  } finally {
    botao.disabled = false; botao.textContent = "Aferir e alocar";
  }
});

async function expedirDoca(doca, botao) {
  if (!confirm(`Expedir a doca ${doca}? As baias ficam livres e os volumes passam a embarcados.`)) return;
  botao.disabled = true;
  try {
    const r = await api("/api/triagem/expedir", {
      method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ doca }),
    });
    mostrarSaida(r.saida);
    ultimaBaia = null;
    aplicarEstado(r.estado);
  } catch (e) {
    alert(e.message);
    botao.disabled = false;
  }
}

$("#mapa").addEventListener("click", (ev) => {
  const botao = ev.target.closest("[data-expedir]");
  if (botao) expedirDoca(Number(botao.dataset.expedir), botao);
});

api("/api/triagem").then(aplicarEstado).catch((e) => mostrarErro(e.message));

// ---------- Banco ----------
const NOMES_STATUS = {
  EM_TRIAGEM: ["Em triagem", "triagem"], EM_TRANSITO: ["Em trânsito", "transito"], SAIU_PARA_ENTREGA: ["Saiu para entrega", "transito"], ENTREGUE: ["Entregue", "ok"],
  PLANEJADA: ["Planejada", ""], CONCLUIDA: ["Concluída", "ok"], CANCELADA: ["Cancelada", "erro"],
  DISPONIVEL: ["Disponível", "ok"], EM_VIAGEM: ["Em viagem", "transito"], MANUTENCAO: ["Manutenção", "erro"],
};
const status = (s) => {
  const [nome, classe] = NOMES_STATUS[s] || [String(s).replace(/_/g, " ").toLowerCase(), ""];
  return `<span class="status ${classe}">${esc(nome)}</span>`;
};
const nomeStatus = (s) => (NOMES_STATUS[s] || [s])[0];
const dataHora = (s) => new Date(s.replace(" ", "T")).toLocaleString("pt-BR", { day: "2-digit", month: "2-digit", year: "numeric", hour: "2-digit", minute: "2-digit", second: "2-digit" });

async function carregarBanco() {
  const aviso = $("#aviso-banco");
  try {
    const d = await api("/api/banco");
    bancoCarregado = true;
    aviso.hidden = true;

    $("#tabelas").innerHTML = d.tabelas.map((t) =>
      `<div><dt>${esc(t.tabela)}</dt><dd>${esc(t.registros)}</dd></div>`).join("");

    $("#rotas").innerHTML = d.rotas.length ? d.rotas.map((r) => `
      <div class="rota">
        <div class="rota-trajeto">
          <i class="ponto"></i><span>${esc(r.origem)}</span>
          <i class="trilho"></i><span></span>
          <i class="ponto fim"></i><span>${esc(r.destino)}</span>
        </div>
        <dl class="rota-numeros">
          <div class="destaque"><dt>Faturamento</dt><dd>${brl.format(Number(r.faturamento))}</dd></div>
          <div><dt>Volumes</dt><dd>${esc(r.volumes)}</dd></div>
          <div><dt>Peso taxável</dt><dd>${kg(r.peso_taxavel_kg)}</dd></div>
        </dl>
      </div>`).join("") : `<p class="meta">Nenhuma encomenda embarcada em viagem</p>`;

    $("#tabela-encomendas tbody").innerHTML = d.encomendas.map((e) => `
      <tr>
        <td class="mono">${esc(e.cod_rastreio)}</td><td>${esc(e.remetente)}</td><td>${esc(e.destinatario)}</td>
        <td class="num">${num.format(e.peso_real_kg)}</td><td class="num">${num.format(e.peso_cubado_kg)}</td>
        <td class="num">${brl.format(Number(e.valor_frete))}</td><td class="mono">D${esc(e.doca_alocada)}</td><td>${status(e.status_atual)}</td>
      </tr>`).join("") || `<tr><td colspan="8" class="vazio">Sem encomendas</td></tr>`;

    $("#tabela-viagens tbody").innerHTML = d.viagens.map((v) => `
      <tr>
        <td class="mono">${id3(v.id_viagem)}</td><td>${esc(v.motorista)}</td>
        <td><span class="mono">${esc(v.placa)}</span> <span class="meta">${esc(v.modelo)}</span></td>
        <td>${esc(v.origem)} → ${esc(v.destino)}</td><td>${status(v.status_veiculo)}</td><td>${status(v.status_viagem)}</td>
      </tr>`).join("") || `<tr><td colspan="6" class="vazio">Sem viagens</td></tr>`;

    rastrear();
  } catch (e) {
    aviso.innerHTML = `Não foi possível consultar o banco <code>sig_logitech</code>: ${esc(e.message)}<br>
      Ligue o PostgreSQL com <code>pg_ctl start</code> e recarregue a página.`;
    aviso.hidden = false;
  }
}

async function rastrear() {
  const codigo = $("#campo-rastreio").value.trim().toUpperCase();
  const lista = $("#linha-tempo");
  try {
    const { eventos } = await api(`/api/banco/rastreio?codigo=${encodeURIComponent(codigo)}`);
    lista.innerHTML = eventos.length ? eventos.map((ev) => `
      <li><strong>${esc(nomeStatus(ev.status_evento))}</strong><span>${esc(ev.local_evento)}</span>
        <time datetime="${esc(ev.data_hora_evento)}">${esc(dataHora(ev.data_hora_evento))}</time></li>`).join("")
      : `<li class="vazio">Nenhum evento para ${esc(codigo)}</li>`;
  } catch (e) {
    lista.innerHTML = `<li class="vazio">${esc(e.message)}</li>`;
  }
}
$("#form-rastreio").addEventListener("submit", (ev) => { ev.preventDefault(); rastrear(); });
