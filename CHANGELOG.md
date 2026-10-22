# Changelog

O formato segue [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/), e o versionamento segue [SemVer](https://semver.org/lang/pt-BR/).

## [0.5.1] - 2026-10-22

### Alterado

- Novo ícone do Showerbill no iPhone e no Apple Watch, formato .icon do Xcode 26 com PNG de reserva para iOS 18.

## [0.5.0] - 2026-10-22

### Alterado

- Renomeação do app para Showerbill.

## [0.4.1] - 2026-10-22

### Alterado

- No Apple Watch, layout compacto sem rolagem, botão de encerrar inteiro e sem legenda de estimativa.


## [0.4.0] - 2026-10-21

### Adicionado

- Na aba Banho, o cronômetro em andamento mostra o avanço até a duração média e o horário de início. O custo do banho continua abaixo.
- Meta opcional de custo do ciclo nos Ajustes, na moeda escolhida. Com meta, a aba Banho mostra um anel com o gasto no centro, o restante e a meta nas laterais. Sem meta, só o total do ciclo.
- Em Estatísticas, uma faixa com média, custo médio e número de banhos, os pontos da semana e o intervalo (ciclo, 7 dias ou 30 dias).
- Em Conquistas, nível com barra de progresso, sequência atual, melhor sequência e tempo economizado em relação à média, quando dá para calcular.
- Na compra, um cartão vitalício destacado (“Pague uma vez, use para sempre”) com o preço da App Store, a lista de recursos e o botão principal. Restaurar compras continua lá.

### Alterado

- No Apple Watch, um banho em andamento ganha uma barra fina até a duração média.

## [0.3.0] - 2026-10-21

### Adicionado

- Seletor de moeda nos Ajustes: BRL, USD, EUR, CNY, GBP e JPY. O símbolo fica fixo (R$, US$, €, CN¥, £, ¥) e o agrupamento dos números segue o idioma. O iene não usa centavos. Não há conversão.
- A moeda escolhida fica nos ajustes compartilhados do App Group e segue para o Watch, o widget e a Live Activity. O padrão é a moeda do aparelho, quando ela está na lista, ou o real.

### Alterado

- Implantação mínima: iOS 18 e watchOS 11, inclusive o widget. A partir do iOS 26 e do watchOS 26 os controles usam Liquid Glass. Antes disso, materiais e botões com borda.
- No Apple Watch, o botão de aquecimento mostra só o nome do preset.

## [0.2.2] - 2026-10-21

### Corrigido

- No Apple Watch, a potência (Verão, Morno, Inverno) aparece por extenso, com os watts, e abre uma lista em vez do seletor cortado.
- Nos Ajustes do iPhone, cada campo numérico mostra o nome e a unidade ao lado do valor.
- O real usa os separadores do idioma e o símbolo R$ em todos os idiomas, inclusive onde o sistema escrevia BRL.

## [1.0.0] - 2026-10-21

### Adicionado

- App de iPhone com cronômetro, custo estimado, ciclo de faturamento, estatísticas, conquistas e ajustes.
- App de Apple Watch com início e fim do banho e tela de desbloqueio no iPhone.
- Widget do ciclo e Live Activity do banho em andamento.
- Atalhos da Siri para iniciar e parar o banho.
- Compra única `io.mietto.banho.unlock`, com restauração.
- Catálogo de textos em português (Brasil), inglês, espanhol, chinês simplificado, japonês, alemão e francês.
- Moeda BRL formatada para o idioma do aparelho, e duração, potência e volume via `Measurement`.
