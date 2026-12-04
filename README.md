# Showerbill

Repository: https://github.com/fckpepo/Showerbill

Showerbill cronometra o chuveiro e estima o custo de cada banho. O app de iPhone, o Apple Watch e o widget compartilham o mesmo ciclo de faturamento. A interface segue o idioma do sistema: português (Brasil) é a língua base, com inglês, espanhol, chinês simplificado, japonês, alemão e francês.

O custo é sempre uma estimativa aproximada. Ele não substitui a conta de luz, gás ou água.

## O que o app faz

- Cronômetro grande, com início e fim no iPhone, no Watch e pela Siri.
- Estimativa de energia elétrica (presets Verão, Morno e Inverno), gás GLP ou gás encanado, e água opcional. A moeda é escolhida nos Ajustes: real (R$), dólar (US$), euro (€), yuan (CN¥), libra (£) ou iene (¥). Os números seguem o idioma do aparelho. Não há conversão entre moedas. Se a moeda do aparelho estiver nessa lista, ela começa selecionada; caso contrário, o padrão é o real. Duração, potência e volume usam as unidades do sistema.
- Ciclo de faturamento com dia de fechamento. Meses curtos usam o último dia.
- Estatísticas com gráficos e um ranking do ciclo, além de conquistas. Esses dois separadores ficam atrás da compra única `io.mietto.showerbill.pro`.
- Sincronização de início e fim entre iPhone e Watch. Os ajustes do iPhone prevalecem.
- Widget do ciclo e Live Activity do banho em andamento.

## Requisitos

- Xcode 27. O app exige iOS 18 e watchOS 11. No iOS 26 e no watchOS 26 os controles usam Liquid Glass; nas versões anteriores, botões com borda e materiais do sistema.
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

## Gerar e compilar

Na pasta do repositório:

```bash
xcodegen generate
```

O projeto usa assinatura manual com identidade ad hoc (`CODE_SIGN_IDENTITY` igual a `-`) e não exige `DEVELOPMENT_TEAM`. Para o simulador:

```bash
xcodebuild -project Showerbill.xcodeproj -scheme Showerbill \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  -derivedDataPath '/Volumes/Mac 1Tb/Xcode/DerivedData/Showerbill' \
  CODE_SIGNING_ALLOWED=NO build

xcodebuild -project Showerbill.xcodeproj -scheme ShowerbillWatch \
  -destination 'generic/platform=watchOS Simulator' \
  -derivedDataPath '/Volumes/Mac 1Tb/Xcode/DerivedData/Showerbill' \
  CODE_SIGNING_ALLOWED=NO build
```

Os testes ficam no scheme `Showerbill`:

```bash
xcodebuild -project Showerbill.xcodeproj -scheme Showerbill \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  -derivedDataPath '/Volumes/Mac 1Tb/Xcode/DerivedData/Showerbill' \
  CODE_SIGNING_ALLOWED=NO test
```

No scheme, os argumentos `-demoData` e `-unlocked` vêm desligados. Ligue `-demoData` para preencher banhos de exemplo e `-unlocked` para abrir Estatísticas e Conquistas sem a compra. Os dois só valem em Debug.

A configuração StoreKit `Showerbill.storekit` está ligada aos schemes Showerbill e ShowerbillWatch. Nela, o produto não consumível é `io.mietto.showerbill.pro`.

## App Group e instalação ad hoc

Todos os alvos (Showerbill, ShowerbillWatch, ShowerbillWidgets, ShowerbillKit e ShowerbillTests) declaram o App Group `group.io.mietto.showerbill` no respectivo arquivo `.entitlements`. O iPhone grava o SwiftData e o snapshot do widget nesse contêiner. O Watch não compartilha o arquivo: ele recebe início e fim pela WatchConnectivity.

Para instalar num aparelho com assinatura ad hoc:

1. Gere o projeto com `xcodegen generate`.
2. Abra `Showerbill.xcodeproj`.
3. Mantenha `CODE_SIGN_STYLE` em Manual e `CODE_SIGN_IDENTITY` em `-`, sem time de desenvolvimento, ou troque para o seu certificado ad hoc se for distribuir um `.ipa`.
4. Confirme que o entitlement do App Group continua `group.io.mietto.showerbill` em todos os alvos. Com um certificado de desenvolvimento ou ad hoc de verdade, o identificador também precisa existir no portal da Apple, no App ID de cada alvo.
5. O Watch vai embutido em `PlugIns` do app de iPhone.

Sem assinatura (`CODE_SIGNING_ALLOWED=NO`), o simulador às vezes não entrega a pasta do App Group. Nesse caso o app avisa e usa um armazenamento só em memória. O widget deixa de ver os dados até a assinatura liberar o grupo.

## Licença

Licenciado sob a GNU AGPL-3.0 — veja LICENSE.
