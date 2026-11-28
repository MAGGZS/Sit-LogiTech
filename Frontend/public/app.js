"use strict";

const $ = (s, el = document) => el.querySelector(s);
const brl = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" });
const num = new Intl.NumberFormat("pt-BR", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
const kg = (v) => `${num.format(Number(v))} kg`;
const esc = (s) => String(s ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
const local = (doca, baia) => `<span class="posicao">D${doca}-B${baia}</span>`;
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

// ---------- Terminal de triagem ----------
let estado = { regioes: [], encomendas: [], mapa: [] };
let ultimaBaia = null;

function desenharOpcoesDoca() {
  const caixa = $("#opcoes-doca");
  if (caixa.childElementCount) return;
  caixa.innerHTML = estado.regioes.map((r, i) => `
    <label class="opcao-doca">
      <input type="radio" name="doca" value="${i + 1}" ${i === 0 ? "checked" : ""}>
      <span>${i + 1}-${esc(r)}</span>
    </label>`).join("");
}

// [3] Mapa de ocupação das docas, como o exibirMapaDocas() do programa
function desenharMapa() {
  $("#mapa").innerHTML = estado.mapa.map((baias, i) => {
    const ocupadas = baias.filter(Boolean).length;
    const celulas = baias.map((id, j) => {
      if (!id) return `<div class="baia" title="Baia ${j + 1} livre">LIVRE</div>`;
      const nova = ultimaBaia && ultimaBaia.doca === i + 1 && ultimaBaia.baia === j + 1;
      return `<div class="baia ocupada${nova ? " nova" : ""}" title="Baia ${j + 1}: volume #${id3(id)}">#${id3(id)}</div>`;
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

// [2] Relatório de encomendas triadas, como o exibirRelatorio() do programa
function desenharRelatorio() {
  const lista = estado.encomendas;
  const corpo = $("#tabela-relatorio tbody");
  if (!lista.length) {
    corpo.innerHTML = `<tr><td colspan="7" class="vazio">Nenhuma encomenda triada</td></tr>`;
    $("#totais").textContent = "";
    return;
  }
  corpo.innerHTML = lista.map((e) => `
    <tr>
      <td class="mono">${id3(e.id)}</td>
      <td class="mono">${esc(e.codigoRastreio)}</td>
      <td class="num">${num.format(e.pesoRealKg)}</td>
      <td class="num">${num.format(e.pesoCubadoKg)}</td>
      <td class="num">${num.format(e.pesoTaxavelKg)}</td>
      <td>${local(e.doca, e.baia)}</td>
      <td class="num">${brl.format(e.valorFrete)}</td>
    </tr>`).join("");
  const peso = lista.reduce((s, e) => s + e.pesoTaxavelKg, 0);
  const receita = lista.reduce((s, e) => s + e.valorFrete, 0);
  $("#totais").innerHTML = `Volumes: <b>${lista.length}</b> · Peso taxável total: <b>${kg(peso)}</b> · Receita: <b>${brl.format(receita)}</b>`;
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

const gravado = (saida) => /Manifesto gravado em/.test(saida || "");

// Resultado com os mesmos dados que o programa imprime após a aferição
function mostrarResultado(codigo, x, saida) {
  const caixa = $("#resultado");
  caixa.innerHTML = `
    <div class="resultado">
      <div class="resultado-topo">
        <div><strong>Volume registrado</strong><span>${esc(codigo)}</span></div>
        ${local(x.doca, x.baia)}
      </div>
      <dl>
        <div><dt>Peso cubado</dt><dd>${kg(x.pesoCubadoKg)}</dd></div>
        <div><dt>Taxável</dt><dd>${kg(x.pesoTaxavelKg)}</dd></div>
        <div><dt>Doca e baia</dt><dd>Doca ${x.doca} (${esc(estado.regioes[x.doca - 1] || "")}), baia ${x.baia}</dd></div>
      </dl>
      <div class="frete"><span>Frete</span><b>${brl.format(x.valorFrete)}</b></div>
      ${gravado(saida) ? '<p class="gravado">Manifesto gravado em manifesto_triagem.txt</p>' : ""}
    </div>`;
  caixa.hidden = false;
}

function mostrarErro(texto) {
  const caixa = $("#resultado");
  caixa.innerHTML = `<p class="erro-triagem" id="erro-volume" role="alert">${esc(texto)}</p>`;
  caixa.hidden = false;
}

$("#form-volume").addEventListener("submit", async (ev) => {
  ev.preventDefault();
  const form = ev.currentTarget;
  const dados = Object.fromEntries(new FormData(form));
  dados.codigoRastreio = dados.codigoRastreio.trim().toUpperCase();

  // Mesmas regras de leitura do programa em C (UC01, fluxo alternativo 2a)
  let invalido = null;
  for (const campo of form.querySelectorAll("input[required]")) {
    const v = campo.value.trim().replace(",", ".");
    const ok = campo.name === "codigoRastreio" ? /^\S{13}$/.test(v.toUpperCase()) : Number(v) > 0;
    campo.setAttribute("aria-invalid", !ok);
    if (!ok && !invalido) invalido = campo;
  }
  if (invalido) {
    mostrarErro(invalido.name === "codigoRastreio"
      ? "Código de rastreio inválido. Informe 13 caracteres, ex.: LT908172635BR"
      : "Valor inválido. Informe um número maior que zero");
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
      mostrarResultado(dados.codigoRastreio, r.resultado, r.saida);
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

// [4] Expedir doca
async function expedirDoca(doca, botao) {
  if (!confirm(`Expedir a doca ${doca}? As baias serão liberadas após o embarque.`)) return;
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

// ---------- Banco de dados ----------
const status = (s) => `<span class="mono status-cod">${esc(s)}</span>`;
const dataHora = (s) => esc(String(s).replace(/\.\d+$/, ""));

async function carregarBanco() {
  const aviso = $("#aviso-banco");
  try {
    const d = await api("/api/banco");
    bancoCarregado = true;
    aviso.hidden = true;

    $("#tabelas").innerHTML = d.tabelas.map((t) =>
      `<div><dt>${esc(t.tabela)}</dt><dd>${esc(t.registros)}</dd></div>`).join("");

    $("#tabela-rotas tbody").innerHTML = d.rotas.map((r) => `
      <tr>
        <td>${esc(r.origem)}</td><td>${esc(r.destino)}</td><td class="num">${esc(r.volumes)}</td>
        <td class="num">${num.format(r.peso_taxavel_kg)}</td><td class="num">${brl.format(Number(r.faturamento))}</td>
      </tr>`).join("") || `<tr><td colspan="5" class="vazio">Nenhuma encomenda vinculada a viagem</td></tr>`;

    $("#tabela-encomendas tbody").innerHTML = d.encomendas.map((e) => `
      <tr>
        <td class="mono">${esc(e.cod_rastreio)}</td><td>${esc(e.remetente)}</td><td>${esc(e.destinatario)}</td>
        <td class="num">${num.format(e.peso_real_kg)}</td><td class="num">${num.format(e.peso_cubado_kg)}</td>
        <td class="num">${brl.format(Number(e.valor_frete))}</td><td class="num">${esc(e.doca_alocada)}</td><td>${status(e.status_atual)}</td>
      </tr>`).join("") || `<tr><td colspan="8" class="vazio">Sem encomendas</td></tr>`;

    $("#tabela-viagens tbody").innerHTML = d.viagens.map((v) => `
      <tr>
        <td class="num">${esc(v.id_viagem)}</td><td>${esc(v.motorista)}</td><td class="mono">${esc(v.placa)}</td>
        <td>${esc(v.origem)}</td><td>${esc(v.destino)}</td><td>${status(v.status_veiculo)}</td><td>${status(v.status_viagem)}</td>
      </tr>`).join("") || `<tr><td colspan="7" class="vazio">Sem viagens</td></tr>`;

    rastrear();
  } catch (e) {
    aviso.innerHTML = `Não foi possível consultar o banco <code>sig_logitech</code>: ${esc(e.message)}<br>
      Ligue o PostgreSQL com <code>pg_ctl start</code> e recarregue a página.`;
    aviso.hidden = false;
  }
}

// Consulta 1 do Apêndice B
async function rastrear() {
  const codigo = $("#campo-rastreio").value.trim().toUpperCase();
  const corpo = $("#tabela-rastreio tbody");
  try {
    const { eventos } = await api(`/api/banco/rastreio?codigo=${encodeURIComponent(codigo)}`);
    corpo.innerHTML = eventos.length ? eventos.map((ev) => `
      <tr>
        <td class="mono">${esc(ev.cod_rastreio)}</td><td class="mono">${dataHora(ev.data_hora_evento)}</td>
        <td>${esc(ev.local_evento)}</td><td>${status(ev.status_evento)}</td>
      </tr>`).join("")
      : `<tr><td colspan="4" class="vazio">Nenhum evento para ${esc(codigo)}</td></tr>`;
  } catch (e) {
    corpo.innerHTML = `<tr><td colspan="4" class="vazio">${esc(e.message)}</td></tr>`;
  }
}
$("#form-rastreio").addEventListener("submit", (ev) => { ev.preventDefault(); rastrear(); });
