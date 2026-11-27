# Configurações do consumidor (ProjectSettings)

O `LuaModdingFramework` expõe seus parâmetros de projeto em **Projeto > Configurações do Projeto > Geral > Lua Modder**, desde que o plugin `res://addons/lua-modder/plugin.cfg` esteja habilitado. Os valores são armazenados em `project.godot` e podem ser acessados no jogo exportado. A ausência de um parâmetro não exige habilitar o plugin durante a execução: o framework utiliza suas constantes padrão.

| Chave (`ProjectSettings`) | Padrão | Efeito |
| --- | --- | --- |
| `lua_modder/mods/builtin_path` | `res://mods` | Diretório dos mods empacotados (deve conter `core`). |
| `lua_modder/mods/user_path` | `user://game/mods` | Diretório de mods externos, modificáveis pelo usuário. |
| `lua_modder/mods/create_user_directory` | `true` | Cria o diretório externo, inclusive os diretórios pais, quando ainda não existe. |
| `lua_modder/lua/max_instructions` | `500000` | Limite de instruções executadas por chamada Lua protegida. |
| `lua_modder/lua/max_duration_ms` | `500` | Limite de execução por chamada Lua protegida, em milissegundos. |
| `lua_modder/lua/max_memory_bytes` | `33554432` | Limite de memória por estado Lua, verificado pelo guard. |

Os limites Lua são lidos quando `LuaExecutionGuard.new()` é executado. Os valores padrão e os mecanismos de segurança existentes permanecem intactos. Valores inteiros não positivos ou de tipo inválido usam o padrão.

## Como inicializar

```gdscript
var manager := ModManager.new("1.0.0")
manager.discover() # lê ProjectSettings e cria a pasta user:// se necessário
```

A API de injeção permanece disponível e possui prioridade sobre o ProjectSettings:

```gdscript
var manager := ModManager.new("1.0.0", "res://my_builtin_mods", "user://my_game/mods")
manager.create_user_mods_directory = true
manager.discover()
```

As configurações são lidas na construção de `ModManager`, não continuamente durante o jogo. Alterações feitas no Editor exigem recriar o `ModManager` ou reiniciar a cena para entrar em vigor.

## Exemplo do projeto incluído

O `project.godot` deste repositório configura `builtin_path = "res://example/consumer/mods"` e `user_path = "user://consumer/mods"`, pois o Consumer Demo usa seus próprios mods. Ao copiar **somente o addon** para outro jogo, os padrões continuam `res://mods` e `user://game/mods`.

## Valores que continuam sendo contratos fixos

`ModManager.MANIFEST_FILE_NAME = "manifest.json"` e `CORE_MOD_ID = "core"` não foram transformados em configuração porque fazem parte do contrato de mods. Também não alteramos as configurações específicas do Consumer Demo, como a pasta de saves, nem os limites de leitura de arquivos no `FileLoader` e no `ModAssetRegistry`. Estes permanecem em suas constantes atuais.

Para produção, não dependa de `res://` ser gravável: distribua mods builtin com o jogo; somente mods externos são criados sob `user://`.
