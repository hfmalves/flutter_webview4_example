# Atualizar a SGI - RC sem Google Play

## Preparar o APK

- Definir o identificador Android da empresa (`applicationId`) antes da primeira instalação nas lojas. As atualizações devem conservar esse identificador.
- Configurar a assinatura de produção com uma chave da empresa. Guardar a chave e as credenciais fora do Git e usar a mesma assinatura nas atualizações.
- Aumentar o número de compilação em cada publicação. Por exemplo, passar de `version: 1.0.0+1` para `version: 1.0.1+2` no `pubspec.yaml`.
- Gerar o APK assinado com `flutter build apk --release`, depois de configurar a assinatura de produção. O APK de teste atual usa a chave de depuração.

## Configurar o servidor interno

- Disponibilizar o APK e um ficheiro `latest.json` num endereço HTTPS acessível pelos equipamentos das lojas, com certificado em que esses equipamentos confiem.
- Publicar o APK primeiro e atualizar o `latest.json` quando o download estiver disponível. Usar um caminho com a versão para cada APK.
- Substituir os endereços de exemplo abaixo pelos endereços reais da intranet.

```json
{
  "version": "1.0.1",
  "buildNumber": 2,
  "apkUrl": "https://sgi.exemplo.pt/app/sgi-rc-1.0.1.apk"
}
```

## Ligar o botão na app Android

1. Adicionar **Verificar atualizações** ao menu e configurar o URL HTTPS de `latest.json`.
2. Comparar `buildNumber` com o número de compilação instalado. Se for superior, mostrar **Descarregar e instalar**. Caso contrário, mostrar **Já tens a versão mais recente**.
3. Descarregar o APK do servidor autorizado e abrir o instalador do Android. Mostrar uma mensagem se a rede da loja estiver indisponível ou se o download falhar.
4. Se a própria SGI iniciar a instalação, declarar `REQUEST_INSTALL_PACKAGES` e verificar com `canRequestPackageInstalls()` se o equipamento permite instalar a partir da app. Se a política da empresa permitir, encaminhar o utilizador para a definição de autorização quando necessário. O instalador pode pedir confirmação.
5. Testar num equipamento da loja com a versão anterior instalada. Confirmar que a nova versão substitui a anterior e que o portal continua a abrir.

## Referências

- [Assinatura e compilação de APKs com Flutter](https://docs.flutter.dev/deployment/android)
- [Regras de atualização de apps no Android](https://developer.android.com/google/play/app-updates#how-android-handles-app-updates)
- [Autorização para iniciar a instalação de APKs](https://developer.android.com/reference/android/content/pm/PackageManager#canRequestPackageInstalls())
