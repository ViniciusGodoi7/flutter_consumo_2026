const CHAVE_STORAGE = "registros_agua";
const CHAVE_TEMA = "tema_agua";

let registros = [];
let grafico = null;


/* ELEMENTOS */

const splash = document.getElementById("splash");
const home = document.getElementById("home");

const temaToggle = document.getElementById("temaToggle");
const btnTemaHome = document.getElementById("btnTemaHome");

const btnEntrar = document.getElementById("btnEntrar");
const btnVoltar = document.getElementById("btnVoltar");

const btnAdicionar = document.getElementById("btnAdicionar");
const btnAdicionar2 = document.getElementById("btnAdicionar2");
const btnAdicionarVazio = document.getElementById("btnAdicionarVazio");

const modal = document.getElementById("modal");

const btnFecharModal =
    document.getElementById("btnFecharModal");

const btnCancelar =
    document.getElementById("btnCancelar");

const formRegistro =
    document.getElementById("formRegistro");

const registroId =
    document.getElementById("registroId");

const dataInput =
    document.getElementById("data");

const quantidadeInput =
    document.getElementById("quantidade");

const pesoInput =
    document.getElementById("peso");

const modalTitulo =
    document.getElementById("modalTitulo");

const metaPreview =
    document.getElementById("metaPreview");

const listaRegistros =
    document.getElementById("listaRegistros");

const semRegistros =
    document.getElementById("semRegistros");

const totalHoje =
    document.getElementById("totalHoje");

const metaHoje =
    document.getElementById("metaHoje");

const porcentagemHoje =
    document.getElementById("porcentagemHoje");


/* INICIALIZAÇÃO */

document.addEventListener("DOMContentLoaded", function () {

    carregarTema();

    carregarRegistros();

    atualizarTela();

    dataInput.value = pegarDataHoje();


    quantidadeInput.addEventListener(
        "input",
        atualizarMetaPreview
    );

    pesoInput.addEventListener(
        "input",
        atualizarMetaPreview
    );


    temaToggle.addEventListener(
        "change",
        function () {

            aplicarTema(temaToggle.checked);

        }
    );


    btnTemaHome.addEventListener(
        "click",
        function () {

            const escuro =
                !document.body.classList.contains("dark");

            aplicarTema(escuro);

        }
    );


    btnEntrar.addEventListener(
        "click",
        function () {

            splash.classList.add("hidden");

            home.classList.remove("hidden");

            atualizarTela();

        }
    );


    btnVoltar.addEventListener(
        "click",
        function () {

            home.classList.add("hidden");

            splash.classList.remove("hidden");

        }
    );


    btnAdicionar.addEventListener(
        "click",
        abrirModalNovo
    );


    btnAdicionar2.addEventListener(
        "click",
        abrirModalNovo
    );


    btnAdicionarVazio.addEventListener(
        "click",
        abrirModalNovo
    );


    btnFecharModal.addEventListener(
        "click",
        fecharModal
    );


    btnCancelar.addEventListener(
        "click",
        fecharModal
    );


    modal.addEventListener(
        "click",
        function (event) {

            if (event.target === modal) {
                fecharModal();
            }

        }
    );


    formRegistro.addEventListener(
        "submit",
        salvarRegistro
    );

});


/* =========================
   TEMA
========================= */

function carregarTema() {

    const tema =
        localStorage.getItem(CHAVE_TEMA);

    if (tema === "dark") {

        aplicarTema(true);

    } else {

        aplicarTema(false);

    }

}


function aplicarTema(escuro) {

    document.body.classList.toggle(
        "dark",
        escuro
    );

    temaToggle.checked = escuro;

    btnTemaHome.textContent =
        escuro ? "☀️" : "🌙";

    localStorage.setItem(
        CHAVE_TEMA,
        escuro ? "dark" : "light"
    );


    if (grafico) {

        atualizarGrafico();

    }

}


/* =========================
   LOCAL STORAGE
========================= */

function carregarRegistros() {

    const dados =
        localStorage.getItem(CHAVE_STORAGE);

    if (!dados) {

        registros = [];

        return;
    }

    try {

        registros = JSON.parse(dados);

    } catch (erro) {

        registros = [];

        console.log(
            "Erro ao carregar dados:",
            erro
        );

    }

}


function salvarDados() {

    localStorage.setItem(
        CHAVE_STORAGE,
        JSON.stringify(registros)
    );

}


/* =========================
   MODAL NOVO
========================= */

function abrirModalNovo() {

    modalTitulo.textContent =
        "Novo registro";

    registroId.value = "";

    dataInput.value =
        pegarDataHoje();

    quantidadeInput.value = "";

    pesoInput.value = "";

    metaPreview.textContent =
        "0 ml";

    modal.classList.remove(
        "hidden"
    );

}


/* =========================
   EDITAR
========================= */

function abrirModalEditar(id) {

    const registro =
        registros.find(
            item => item.id === id
        );

    if (!registro) {
        return;
    }


    modalTitulo.textContent =
        "Alterar registro";


    registroId.value =
        registro.id;


    dataInput.value =
        registro.data;


    quantidadeInput.value =
        registro.quantidade;


    pesoInput.value =
        registro.peso;


    atualizarMetaPreview();


    modal.classList.remove(
        "hidden"
    );

}


/* =========================
   FECHAR MODAL
========================= */

function fecharModal() {

    modal.classList.add(
        "hidden"
    );

}


/* =========================
   SALVAR
========================= */

function salvarRegistro(event) {

    event.preventDefault();


    const data =
        dataInput.value;

    const quantidade =
        Number(
            quantidadeInput.value
        );

    const peso =
        Number(
            pesoInput.value
        );


    if (
        !data ||
        quantidade <= 0 ||
        peso <= 0
    ) {

        alert(
            "Preencha todos os campos corretamente."
        );

        return;
    }


    const id =
        registroId.value;


    /* EDITAR */

    if (id) {

        const index =
            registros.findIndex(
                item => item.id === id
            );


        if (index !== -1) {

            registros[index] = {

                ...registros[index],

                data: data,

                quantidade: quantidade,

                peso: peso

            };

        }

    }

    /* NOVO */

    else {

        registros.push({

            id: Date.now().toString(),

            data: data,

            quantidade: quantidade,

            peso: peso

        });

    }


    salvarDados();

    fecharModal();

    atualizarTela();

}


/* =========================
   EXCLUIR
========================= */

function excluirRegistro(id) {

    const registro =
        registros.find(
            item => item.id === id
        );


    if (!registro) {
        return;
    }


    const confirmar =
        confirm(
            "Deseja excluir este registro?"
        );


    if (!confirmar) {
        return;
    }


    registros =
        registros.filter(
            item => item.id !== id
        );


    salvarDados();

    atualizarTela();

}


/* =========================
   ATUALIZAR
========================= */

function atualizarTela() {

    atualizarResumo();

    mostrarRegistros();

    atualizarGrafico();

}


/* =========================
   RESUMO
========================= */

function atualizarResumo() {

    const hoje =
        pegarDataHoje();


    const registrosHoje =
        registros.filter(
            registro =>
                registro.data === hoje
        );


    let total = 0;

    registrosHoje.forEach(
        registro => {

            total +=
                Number(
                    registro.quantidade
                );

        }
    );


    let meta = 0;


    if (registrosHoje.length > 0) {

        const peso =
            Number(
                registrosHoje[0].peso
            );

        meta =
            peso * 35;

    }


    let porcentagem = 0;


    if (meta > 0) {

        porcentagem =
            (total / meta) * 100;

    }


    totalHoje.textContent =
        formatarNumero(total) + " ml";


    metaHoje.textContent =
        formatarNumero(meta) + " ml";


    porcentagemHoje.textContent =
        porcentagem.toFixed(1) + "%";

}


/* =========================
   MOSTRAR REGISTROS
========================= */

function mostrarRegistros() {

    listaRegistros.innerHTML = "";


    if (registros.length === 0) {

        semRegistros.classList.remove(
            "hidden"
        );

        return;
    }


    semRegistros.classList.add(
        "hidden"
    );


    const ordenados =
        [...registros].sort(
            (a, b) =>
                b.data.localeCompare(a.data)
        );


    ordenados.forEach(
        registro => {

            const meta =
                Number(registro.peso) * 35;


            const porcentagem =
                meta > 0
                    ? (
                        Number(
                            registro.quantidade
                        ) / meta
                    ) * 100
                    : 0;


            const progresso =
                Math.min(
                    porcentagem,
                    100
                );


            const card =
                document.createElement(
                    "article"
                );


            card.className =
                "card-agua";


            card.innerHTML = `

                <div class="agua-icon">
                    💧
                </div>

                <div class="card-info">

                    <h4>
                        ${formatarData(registro.data)}
                    </h4>

                    <p>
                        ${formatarNumero(registro.quantidade)}
                        ml
                        •
                        Peso:
                        ${formatarNumero(registro.peso)}
                        kg
                    </p>

                    <div class="progresso">

                        <div class="barra">

                            <div
                                class="barra-preenchida"
                                style="width: ${progresso}%">
                            </div>

                        </div>

                        <div class="progresso-texto">

                            <span>
                                Meta:
                                ${formatarNumero(meta)}
                                ml
                            </span>

                            <strong>
                                ${porcentagem.toFixed(1)}%
                            </strong>

                        </div>

                    </div>

                </div>

                <button
                    class="excluir"
                    title="Excluir">
                    🗑️
                </button>

            `;


            /* CLICAR NO CARD */

            card.addEventListener(
                "click",
                function () {

                    abrirModalEditar(
                        registro.id
                    );

                }
            );


            /* CLICAR NA LIXEIRA */

            const botaoExcluir =
                card.querySelector(
                    ".excluir"
                );


            botaoExcluir.addEventListener(
                "click",
                function (event) {

                    event.stopPropagation();

                    excluirRegistro(
                        registro.id
                    );

                }
            );


            listaRegistros.appendChild(
                card
            );

        }
    );

}


/* =========================
   META NO MODAL
========================= */

function atualizarMetaPreview() {

    const peso =
        Number(
            pesoInput.value
        );


    if (
        !peso ||
        peso <= 0
    ) {

        metaPreview.textContent =
            "0 ml";

        return;
    }


    const meta =
        peso * 35;


    metaPreview.textContent =
        formatarNumero(meta) + " ml";

}


/* =========================
   GRÁFICO
========================= */

function atualizarGrafico() {

    const canvas =
        document.getElementById(
            "graficoAgua"
        );


    if (
        !canvas ||
        typeof Chart === "undefined"
    ) {

        return;
    }


    const dadosPorDia = {};


    registros.forEach(
        registro => {

            if (
                !dadosPorDia[
                    registro.data
                ]
            ) {

                dadosPorDia[
                    registro.data
                ] = 0;

            }


            dadosPorDia[
                registro.data
            ] +=
                Number(
                    registro.quantidade
                );

        }
    );


    const datas =
        Object.keys(
            dadosPorDia
        ).sort();


    const valores =
        datas.map(
            data =>
                dadosPorDia[data]
        );


    const labels =
        datas.map(
            data =>
                formatarData(data)
        );


    if (grafico) {

        grafico.destroy();

    }


    const temaEscuro =
        document.body.classList.contains(
            "dark"
        );


    const texto =
        temaEscuro
            ? "#f2f4f7"
            : "#1d2939";


    const grade =
        temaEscuro
            ? "#303b48"
            : "#e4e7ec";


    grafico =
        new Chart(
            canvas,
            {

                type: "bar",

                data: {

                    labels: labels,

                    datasets: [

                        {

                            label:
                                "Consumo de água (ml)",

                            data:
                                valores,

                            borderWidth: 1

                        }

                    ]

                },


                options: {

                    responsive: true,

                    maintainAspectRatio: false,


                    plugins: {

                        legend: {

                            labels: {

                                color: texto

                            }

                        }

                    },


                    scales: {

                        x: {

                            ticks: {

                                color: texto

                            },

                            grid: {

                                color: grade

                            }

                        },


                        y: {

                            beginAtZero: true,

                            ticks: {

                                color: texto

                            },

                            grid: {

                                color: grade

                            }

                        }

                    }

                }

            }
        );

}


/* =========================
   FUNÇÕES AUXILIARES
========================= */

function pegarDataHoje() {

    const data =
        new Date();


    const ano =
        data.getFullYear();


    const mes =
        String(
            data.getMonth() + 1
        ).padStart(
            2,
            "0"
        );


    const dia =
        String(
            data.getDate()
        ).padStart(
            2,
            "0"
        );


    return (
        ano +
        "-" +
        mes +
        "-" +
        dia
    );

}


function formatarData(data) {

    if (!data) {
        return "";
    }


    const partes =
        data.split("-");


    if (
        partes.length !== 3
    ) {

        return data;

    }


    return (
        partes[2] +
        "/" +
        partes[1] +
        "/" +
        partes[0]
    );

}


function formatarNumero(numero) {

    return Number(
        numero
    ).toLocaleString(
        "pt-BR",
        {
            maximumFractionDigits: 1
        }
    );

}