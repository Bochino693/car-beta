# Quiosque (TV Box)

**Não é outra versão do jogo.** O jogo é um só e o APK é um só. O modo quiosque é a opção **QUIOSQUE** nas configurações do operador, que liga ou desliga:

- **SIM**: o jogo vira a tela inicial da TV box e abre sozinho quando ela liga;
- **NÃO**: o jogo volta a ser um app comum.

Esta pasta guarda a peça Android que faz essa opção funcionar. A exportação comum do Godot não coloca essa peça no APK. Sem ela o jogo roda normal, mas a opção QUIOSQUE não tem efeito.

O Godot não usa esta pasta: ela tem `.gdignore` e fica fora da exportação.

## Arquivos

| Arquivo | O que é |
|---|---|
| `apk_quiosque.py` | Prepara o APK exportado (Python 3, sem bibliotecas extras) |
| `classes.dex` | A peça já compilada (3 classes `br.com.lazersport.kids`) |
| `src/` | O código-fonte Java da peça (`Quiosque`, `Inicio`, `Escolha`) |
| `stubs/` | Moldes vazios do Android e do Godot, só para compilar. Não entram no APK |
| `compilar.sh` | Recompila o `classes.dex` a partir do `src/`. Só é preciso se o Java mudar |

## Como usar

1. Exporte o APK normal no Godot 3.6, com o perfil **Android (TV Box Mali-450)**.
2. Passe o APK pelo script. São precisos Python 3 e o Android SDK build-tools (`d8`, `zipalign`, `apksigner`):

```
python3 quiosque/apk_quiosque.py JogoExportado.apk Jogo.apk --build-tools CAMINHO/build-tools/33.0.2
```

### Assinatura

Mexer no APK invalida a assinatura, então o script sempre assina de novo. **Use sempre a mesma chave**: a TV box recusa instalar por cima de uma versão assinada com outra chave.

- **Sem `--ks`**: assina com a chave de depuração do SDK (`~/.android/debug.keystore`).
- **Com a sua chave**: use `--ks ARQUIVO --alias NOME`. As senhas vão pelas variáveis de ambiente `QUIOSQUE_KS_PASS` e `QUIOSQUE_KEY_PASS`, nunca no comando. A chave nunca vai para o repositório (o `.gitignore` já barra `*.keystore`).
- **Quem assina num passo próprio**: use `--sem-assinar`. O script só alinha (`zipalign`) e você assina depois.

## O que o script muda no APK (só isto)

1. **AndroidManifest.xml**:
   - `LEANBACK_LAUNCHER` na atividade do jogo, para o ícone aparecer no início das caixas com Android TV;
   - o meta-data `org.godotengine.plugin.v1.LazerQuiosque` = `br.com.lazersport.kids.Quiosque`;
   - a atividade `br.com.lazersport.kids.Inicio` (invisível, MAIN + HOME + DEFAULT), que abre o jogo quando a TV box liga.
2. **classes.dex**: junta o dex do Godot com o `classes.dex` desta pasta (`d8 --release --min-api 19`), num dex só.
3. **Assinatura**: tira a assinatura antiga, roda `zipalign -p 4`, assina de novo e confere com `apksigner verify`.

No jogo, a opção QUIOSQUE chama `Engine.get_singleton("LazerQuiosque")`. A chamada `definir(true/false)` liga ou desliga a atividade `Inicio`, sem precisar de outro APK.

## Conferir um APK pronto

- `aapt dump xmltree Jogo.apk AndroidManifest.xml`: aparecem `LazerQuiosque` e `br.com.lazersport.kids.Inicio`.
- `dexdump Jogo.apk`: aparecem 3 classes `br/com/lazersport/kids`, e o APK não tem `classes2.dex`.
- `apksigner verify Jogo.apk`.
