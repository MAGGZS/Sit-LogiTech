// SIG-LogiTech | Frontend visual
// Servidor local sem dependencias externas. Nao altera o codigo existente:
// - o modulo de triagem e o proprio triagem.exe (Apendice A), acionado pela entrada padrao;
// - o banco e o sig_logitech criado pelo script do Apendice B, consultado pelo psql.
const http = require("http");
const fs = require("fs");
const path = require("path");
const { spawn } = require("child_process");

const PORTA = Number(process.env.PORT) || 3210;
const PASTA_PROGRAMA = path.resolve(__dirname, "..", "Executar codigo");
const EXE = path.join(PASTA_PROGRAMA, "triagem.exe");
// PostgreSQL instalado pelo instalar.ps1 em %USERPROFILE%\PostgreSQL16
const PSQL = process.env.PSQL || path.join(require("os").homedir(), "PostgreSQL16", "pgsql", "bin", "psql.exe");
const PUBLICO = path.join(__dirname, "public");

const NUM_DOCAS = 4;

// ---------- Programa em C ----------
// Uma execucao por vez, para duas gravacoes nao disputarem o manifesto
let fila = Promise.resolve();
function executarTriagem(entrada) {
  const vez = fila.then(() => rodarTriagem(entrada));
  fila = vez.catch(() => {});
  return vez;
}

function rodarTriagem(entrada) {
  return new Promise((resolve, reject) => {
    const proc = spawn(EXE, [], { cwd: PASTA_PROGRAMA, windowsHide: true });
    let saida = "";
    const limite = setTimeout(() => {
      proc.kill();
      reject(new Error("O programa em C nao respondeu a tempo."));
    }, 5000);
    proc.stdout.on("data", (d) => (saida += d.toString("latin1")));
    proc.on("error", (e) => { clearTimeout(limite); reject(e); });
    proc.on("close", () => { clearTimeout(limite); resolve(saida); });
    proc.stdin.end(entrada);
  });
}

// O painel mostra exatamente o que o programa imprime: opcao [2] (relatorio, com os totais
// somados pelo proprio C) e opcao [3] (mapa das docas), depois [0] para sair.
async function estadoTriagem() {
  const saida = await executarTriagem(["2", "3", "0", ""].join("\n"));

  const encomendas = [];
  const linha = /^(\d+)\s+(\S{13})\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)\s+D(\d+)-B(\d+)\s+([\d.]+)\r?$/gm;
  for (const m of saida.matchAll(linha)) {
    encomendas.push({
      id: +m[1], codigoRastreio: m[2], pesoRealKg: m[3], pesoCubadoKg: m[4],
      pesoTaxavelKg: m[5], doca: +m[6], baia: +m[7], valorFrete: m[8],
    });
  }
  const t = saida.match(/Volumes: (\d+) \| Peso taxavel total: ([\d.]+) kg \| Receita: R\$ ([\d.]+)/);
  const totais = t ? { volumes: +t[1], pesoTaxavelKg: t[2], receita: t[3] } : null;

  const regioes = [];
  const mapa = [];
  for (const m of saida.matchAll(/^Doca (\d+) (.{15})\|(.*)\| \d+\/\d+\r?$/gm)) {
    regioes.push(m[2].trim());
    mapa.push([...m[3].matchAll(/LIVRE|#(\d+)/g)].map((c) => (c[1] ? +c[1] : 0)));
  }
  if (mapa.length === 0) throw new Error("Resposta inesperada do programa em C.");
  return { regioes, encomendas, totais, mapa };
}

function numeroPositivo(v) {
  const n = Number(String(v).replace(",", "."));
  return Number.isFinite(n) && n > 0 ? n : null;
}

async function cadastrar(dados) {
  const codigo = String(dados.codigoRastreio || "").trim().toUpperCase();
  if (!/^\S{13}$/.test(codigo)) throw new Error("O codigo de rastreio deve ter exatamente 13 caracteres, sem espacos.");
  const campos = ["pesoRealKg", "comprimentoCm", "larguraCm", "alturaCm"].map((k) => numeroPositivo(dados[k]));
  if (campos.some((n) => n === null)) throw new Error("Peso e dimensoes devem ser numeros maiores que zero.");
  const doca = Number(dados.doca);
  if (!Number.isInteger(doca) || doca < 1 || doca > NUM_DOCAS) throw new Error("Escolha uma doca de 1 a 4.");

  // Mesma sequencia que o operador digitaria no terminal: opcao 1, dados do volume, depois 0 (salvar e sair)
  const entrada = ["1", codigo, ...campos.map(String), String(doca), "0", ""].join("\n");
  const saida = await executarTriagem(entrada);

  const ok = saida.match(/Peso cubado: ([\d.]+) kg \| Taxavel: ([\d.]+) kg \| Frete: R\$ ([\d.]+) \| Doca (\d+), baia (\d+)/);
  if (ok) {
    return {
      ok: true,
      resultado: { pesoCubadoKg: +ok[1], pesoTaxavelKg: +ok[2], valorFrete: +ok[3], doca: +ok[4], baia: +ok[5] },
      saida,
    };
  }
  const lotada = saida.match(/Doca (\d+) lotada[^\n]*/);
  if (lotada) return { ok: false, mensagem: lotada[0], saida };
  const limite = saida.match(/Limite de \d+ encomendas atingido[^\n]*/);
  if (limite) return { ok: false, mensagem: limite[0], saida };
  return { ok: false, mensagem: "Resposta inesperada do programa em C.", saida };
}

async function expedir(dados) {
  const doca = Number(dados.doca);
  if (!Number.isInteger(doca) || doca < 1 || doca > NUM_DOCAS) throw new Error("Escolha uma doca de 1 a 4.");
  const saida = await executarTriagem(["4", String(doca), "0", ""].join("\n"));
  return { ok: /liberada/.test(saida), saida };
}

// ---------- Banco de dados ----------
function consultar(sql) {
  return new Promise((resolve, reject) => {
    const proc = spawn(PSQL, ["-h", "localhost", "-U", "postgres", "-d", "sig_logitech", "--csv", "-X", "-q", "-v", "ON_ERROR_STOP=1"], { windowsHide: true });
    let saida = "", erro = "";
    proc.stdout.on("data", (d) => (saida += d));
    proc.stderr.on("data", (d) => (erro += d));
    proc.on("error", (e) => reject(new Error("psql nao encontrado: " + e.message)));
    proc.on("close", (code) => (code === 0 ? resolve(lerCsv(saida)) : reject(new Error(erro.trim() || "Falha na consulta."))));
    proc.stdin.end(sql);
  });
}

function lerCsv(texto) {
  const linhas = [];
  let campo = "", linha = [], aspas = false;
  for (let i = 0; i < texto.length; i++) {
    const ch = texto[i];
    if (aspas) {
      if (ch === '"' && texto[i + 1] === '"') { campo += '"'; i++; }
      else if (ch === '"') aspas = false;
      else campo += ch;
    } else if (ch === '"') aspas = true;
    else if (ch === ",") { linha.push(campo); campo = ""; }
    else if (ch === "\n" || ch === "\r") {
      if (ch === "\r" && texto[i + 1] === "\n") i++;
      linha.push(campo); linhas.push(linha); linha = []; campo = "";
    } else campo += ch;
  }
  if (campo || linha.length) { linha.push(campo); linhas.push(linha); }
  if (!linhas.length) return [];
  const [cab, ...resto] = linhas;
  return resto.map((l) => Object.fromEntries(cab.map((c, i) => [c, l[i]])));
}

// Consulta 1 do Apendice B, com o codigo validado antes de entrar no SQL
function sqlConsulta1(codigo) {
  return `SELECT e.cod_rastreio, h.data_hora_evento, h.local_evento, h.status_evento
FROM tb_encomenda e
JOIN tb_historico_rastreio h ON h.id_encomenda = e.id_encomenda
WHERE e.cod_rastreio = '${codigo}'
ORDER BY h.data_hora_evento;`;
}

// Consulta 2 do Apendice B
const SQL_CONSULTA2 = `SELECT o.nome_filial AS origem, d.nome_filial AS destino,
       COUNT(e.id_encomenda) AS volumes,
       SUM(GREATEST(e.peso_real_kg, e.peso_cubado_kg)) AS peso_taxavel_kg,
       SUM(e.valor_frete) AS faturamento
FROM tb_viagem v
JOIN tb_centro_distribuicao o ON o.id_cd = v.id_cd_origem
JOIN tb_centro_distribuicao d ON d.id_cd = v.id_cd_destino
JOIN tb_encomenda e ON e.id_viagem = v.id_viagem
GROUP BY o.nome_filial, d.nome_filial
ORDER BY faturamento DESC;`;

// Leituras de apoio para a tela (somente SELECT)
const SQL_TABELAS = `SELECT relname AS tabela, n_live_tup AS registros
FROM pg_stat_user_tables ORDER BY relname;`;
const SQL_ENCOMENDAS = `SELECT e.cod_rastreio, r.nome_razao AS remetente, d.nome_razao AS destinatario,
       e.peso_real_kg, e.peso_cubado_kg, e.valor_frete, e.doca_alocada, e.status_atual
FROM tb_encomenda e
JOIN tb_cliente r ON r.id_cliente = e.id_cliente_rem
JOIN tb_cliente d ON d.id_cliente = e.id_cliente_dest
ORDER BY e.id_encomenda;`;
const SQL_VIAGENS = `SELECT v.id_viagem, m.nome_completo AS motorista, ve.placa, ve.modelo, ve.status_veiculo,
       o.nome_filial AS origem, d.nome_filial AS destino, v.status_viagem
FROM tb_viagem v
JOIN tb_motorista m ON m.id_motorista = v.id_motorista
JOIN tb_veiculo ve ON ve.id_veiculo = v.id_veiculo
JOIN tb_centro_distribuicao o ON o.id_cd = v.id_cd_origem
JOIN tb_centro_distribuicao d ON d.id_cd = v.id_cd_destino
ORDER BY v.id_viagem;`;

async function painelBanco() {
  // Contagem exata para nao depender das estatisticas do PostgreSQL
  const tabelas = await consultar(SQL_TABELAS);
  const contagens = await consultar(
    tabelas.map((t) => `SELECT '${t.tabela}' AS tabela, COUNT(*) AS registros FROM ${t.tabela}`).join(" UNION ALL ") + " ORDER BY tabela;"
  );
  const [encomendas, viagens, rotas] = await Promise.all([
    consultar(SQL_ENCOMENDAS), consultar(SQL_VIAGENS), consultar(SQL_CONSULTA2),
  ]);
  return { tabelas: contagens, encomendas, viagens, rotas };
}

// ---------- HTTP ----------
const TIPOS = { ".html": "text/html; charset=utf-8", ".css": "text/css; charset=utf-8", ".js": "text/javascript; charset=utf-8", ".svg": "image/svg+xml" };

function json(res, status, corpo) {
  res.writeHead(status, { "Content-Type": "application/json; charset=utf-8" });
  res.end(JSON.stringify(corpo));
}

function lerCorpo(req) {
  return new Promise((resolve, reject) => {
    let corpo = "";
    req.on("data", (d) => { corpo += d; if (corpo.length > 1e5) req.destroy(); });
    req.on("end", () => { try { resolve(corpo ? JSON.parse(corpo) : {}); } catch { reject(new Error("JSON invalido.")); } });
  });
}

const servidor = http.createServer(async (req, res) => {
  const url = new URL(req.url, "http://localhost");
  try {
    if (url.pathname === "/api/triagem" && req.method === "GET") return json(res, 200, await estadoTriagem());
    if (url.pathname === "/api/triagem/volume" && req.method === "POST") {
      const r = await cadastrar(await lerCorpo(req));
      return json(res, 200, { ...r, estado: await estadoTriagem() });
    }
    if (url.pathname === "/api/triagem/expedir" && req.method === "POST") {
      const r = await expedir(await lerCorpo(req));
      return json(res, 200, { ...r, estado: await estadoTriagem() });
    }
    if (url.pathname === "/api/banco" && req.method === "GET") return json(res, 200, await painelBanco());
    if (url.pathname === "/api/banco/rastreio" && req.method === "GET") {
      const codigo = String(url.searchParams.get("codigo") || "").trim().toUpperCase();
      if (!/^[A-Z0-9]{13}$/.test(codigo)) return json(res, 400, { erro: "Informe um codigo de 13 letras e numeros." });
      return json(res, 200, { eventos: await consultar(sqlConsulta1(codigo)) });
    }
    if (url.pathname.startsWith("/api/")) return json(res, 404, { erro: "Rota nao encontrada." });

    const arquivo = path.join(PUBLICO, url.pathname === "/" ? "index.html" : path.normalize(url.pathname));
    if (!arquivo.startsWith(PUBLICO) || !fs.existsSync(arquivo) || fs.statSync(arquivo).isDirectory()) {
      res.writeHead(404); return res.end("Nao encontrado");
    }
    res.writeHead(200, { "Content-Type": TIPOS[path.extname(arquivo)] || "application/octet-stream" });
    fs.createReadStream(arquivo).pipe(res);
  } catch (e) {
    json(res, 500, { erro: e.message });
  }
});

servidor.listen(PORTA, "127.0.0.1", () => {
  console.log(`SIG-LogiTech frontend em http://localhost:${PORTA}`);
  console.log(`Programa em C: ${EXE}`);
});
