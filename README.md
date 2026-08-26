# Caminhadas x Calorias

## Descrição

O **Caminhadas x Calorias** é uma aplicação desenvolvida para registrar e acompanhar caminhadas, permitindo visualizar a distância percorrida e estimar o gasto calórico de cada atividade.

O projeto possui duas versões:

* **Web:** desenvolvida com HTML, CSS e JavaScript.
* **Mobile:** desenvolvida utilizando Flutter.

## Tecnologias

### Versão Web

* HTML5
* CSS3
* JavaScript
* LocalStorage

### Versão Mobile

* Flutter
* Dart
* Shared Preferences

## Funcionalidades

* Cadastro de caminhadas;
* Registro da data;
* Registro do local de partida;
* Registro do local de chegada;
* Registro da distância percorrida em km;
* Registro do peso atual;
* Cálculo automático das calorias gastas;
* Histórico de caminhadas;
* Edição de registros;
* Exclusão de registros;
* Resumo com quantidade de caminhadas;
* Cálculo da distância total;
* Cálculo das calorias totais;
* Gráfico comparativo das caminhadas;
* Tema claro e escuro;
* Armazenamento dos dados localmente.

## Estrutura do projeto

web: index, style e script
mobile: main e pubspec

## Cálculo das calorias

O gasto calórico é estimado utilizando a fórmula:

**Calorias = 0,7 × peso × distância**

Onde:

* **0,7** = média de calorias por kg por km;
* **Peso** = peso atual da pessoa em kg;
* **Distância** = distância percorrida em km.

### Exemplo

Para uma caminhada de **3,5 km** com uma pessoa de **70 kg**:

**0,7 × 70 × 3,5 = 171,5 kcal**

Portanto, o sistema estima um gasto de aproximadamente **171,5 kcal**.

O valor apresentado é uma estimativa média e não representa uma medição médica exata do gasto calórico.

## Passos para testar a versão Web

1. Abra a pasta web no **Visual Studio Code**.
2. Verifique se index, style.css e script.js estão na mesma pasta.
3. Abra o arquivo index no navegador.
4. Preencha o formulário **Adicionar caminhada**.
5. Informe:

   * Data;
   * Local de partida;
   * Local de chegada;
   * Distância em km;
   * Peso atual em kg.
6. Clique em **Adicionar caminhada**.
7. Confira o registro criado no histórico.
8. Verifique o resumo com:

   * Total de caminhadas;
   * Distância total;
   * Calorias gastas.
9. Adicione mais caminhadas para visualizar o gráfico comparativo.
10. Clique em uma caminhada para editar seus dados.
11. Utilize o botão de excluir(lixo) para excluir uma caminhada.
12. Utilize o botão **Tema escuro** para alternar entre os temas.

## Passos para testar a versão Mobile — Flutter

1. Abra a pasta `mobile` no **Visual Studio Code** ou Android Studio.
2. Abra o terminal dentro da pasta do projeto Flutter(control+shift+p, new flutter e a segunda opção de flutter).
3. Execute:

bash
flutter pub get

4. Conecte um celular com depuração USB ativada ou inicie um emulador.
5. Execute o aplicativo:
flutter run

7. Cadastre uma caminhada informando a distância e o peso.
8. Verifique o cálculo das calorias.
9. Teste o histórico de caminhadas.
10. Teste também a edição e exclusão dos registros.

## Exemplo de teste

Para testar o cálculo:

* **Data:** data atual
* **Partida:** Minha casa
* **Chegada:** Parque
* **Distância:** 3,5 km
* **Peso:** 70 kg

Resultado esperado:

* **Caminhadas:** 1
* **Distância total:** 3,5 km
* **Calorias estimadas:** 171,5 kcal

## Objetivo do projeto

O objetivo do **Caminhadas x Calorias** é oferecer uma maneira simples de registrar caminhadas e acompanhar a distância percorrida e o gasto calórico estimado, disponibilizando a aplicação tanto para **Web** quanto para **Mobile**.
