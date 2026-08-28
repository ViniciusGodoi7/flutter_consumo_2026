# 💧 CONSUMO DE ÁGUA

Aplicativo desenvolvido em Flutter para ajudar o usuário a registrar e acompanhar a quantidade de água consumida durante o dia.

## 🎯 OBJETIVO

O aplicativo tem como objetivo facilitar o controle do consumo diário de água, permitindo registrar os dados e acompanhar o progresso em relação à meta.

São registrados:

* Data do consumo
* Quantidade de água em ml
* Peso do usuário em kg

A meta diária é calculada utilizando a fórmula:

**Meta diária = peso × 35**

A porcentagem da meta alcançada é calculada através de:

**Porcentagem = (água consumida ÷ meta diária) × 100**

## ✨ FUNCIONALIDADES

* 💧 Registro de consumo de água
* 📅 Histórico dos consumos
* ✏️ Edição de registros
* 🗑️ Exclusão de registros
* 🎯 Cálculo automático da meta diária
* 📊 Cálculo da porcentagem da meta atingida
* 🥤 Exibição do total consumido no dia
* 💾 Armazenamento local dos dados
* 🌙 Tema claro e escuro
* 🚀 Tela Splash
* 📈 Gráfico do consumo
* 🎨 Interface personalizada

## 🛠️ TECNOLOGIAS

* Flutter
* Dart
* SharedPreferences
* FL Chart
* JSON
* Material Design

## ▶️ COMO EXECUTAR

Para executar o aplicativo, abra o terminal dentro da pasta do projeto e instale as dependências:

```bash
flutter pub get
```

Depois, execute o projeto com:

```bash
flutter run
```

O aplicativo pode ser executado em um emulador, dispositivo conectado ou através do navegador, dependendo da configuração do Flutter.

## 📸 IMAGENS DO APLICATIVO

<p align="center">
  <img src="assets/images/tela_inicial.png" width="45%" alt="Tela inicial">
  <img src="assets/images/historico.png" width="45%" alt="Histórico de consumo">
</p>

<p align="center">
  <img src="assets/images/cadastro.png" width="45%" alt="Cadastro de consumo">
  <img src="assets/images/grafico.png" width="45%" alt="Gráfico de consumo">
</p>

## 📌 OBSERVAÇÕES

Os dados cadastrados são armazenados localmente no dispositivo, permitindo que o usuário consulte seus registros posteriormente.

Este projeto foi desenvolvido como atividade prática utilizando Flutter e Dart, aplicando conceitos de armazenamento local, criação de interfaces e manipulação de dados.
