# Changelog

O formato segue [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/), e o versionamento segue [SemVer](https://semver.org/lang/pt-BR/).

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
