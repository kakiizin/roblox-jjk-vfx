# Roblox JJK VFX - Black Flash & Dismantle

Efeitos visuais (VFX) inspirados em **Jujutsu Kaisen** para Roblox Studio.

## Efeitos Incluidos

### Black Flash
O golpe critico que distorce o espaco com energia cursed concentrada.
- Flash negro/vermelho explosivo
- Relampagos negros irradiando do ponto de impacto
- Onda de choque circular expandindo
- Particulas de energia escura
- Linhas radiais (speedlines)
- Screen shake + hit stop + zoom punch
- Variantes: `normal`, `charged`, `preview`

### Dismantle
A tecnica de corte invisivel do Sukuna.
- Multiplos cortes vermelhos aparecendo no ar
- Trails de corte com brilho vermelho
- Particulas de destruicao/debris
- Marcas de corte no ambiente
- Onda vermelha pulsante
- Variantes: `normal`, `targeted`, `cleave`, `preview`

---

## Estrutura do Projeto

```
src/
  ReplicatedStorage/
    VFXModules/
      init.lua            -- Modulo principal (exporta tudo)
      VFXConfig.lua       -- Configuracoes (cores, tamanhos, etc.)
      VFXUtils.lua        -- Utilitarios (camera, sons, parts)
      BlackFlashVFX.lua   -- Modulo do Black Flash
      DismantleVFX.lua    -- Modulo do Dismantle
  StarterPlayerScripts/
    VFXClient.lua         -- Handler do cliente (LocalScript)
  ServerScriptService/
    VFXServer.lua         -- Handler do servidor (Script)
    ExampleUsage.lua      -- Exemplo de uso (Script)
```

---

## Como Importar no Roblox Studio

### Metodo 1: Copiar e Colar (Mais Simples)

1. **Abra o Roblox Studio** e abra seu jogo/place

2. **Crie a estrutura de pastas:**
   - Em `ReplicatedStorage`, crie uma pasta chamada `VFXModules`
   - Dentro de `VFXModules`, crie **5 ModuleScripts**:
     - `init` (renomeie para remover o "ModuleScript")
     - `VFXConfig`
     - `VFXUtils`
     - `BlackFlashVFX`
     - `DismantleVFX`

3. **Copie o conteudo de cada arquivo `.lua`** da pasta `src/ReplicatedStorage/VFXModules/` para o ModuleScript correspondente

4. **Crie o LocalScript do cliente:**
   - Em `StarterPlayerScripts`, crie um **LocalScript** chamado `VFXClient`
   - Copie o conteudo de `src/StarterPlayerScripts/VFXClient.lua`

5. **Crie os Scripts do servidor:**
   - Em `ServerScriptService`, crie um **ModuleScript** chamado `VFXServer`
   - Copie o conteudo de `src/ServerScriptService/VFXServer.lua`
   - (Opcional) Crie um **Script** chamado `ExampleUsage`
   - Copie o conteudo de `src/ServerScriptService/ExampleUsage.lua`

### Metodo 2: Usando Rojo (Avancado)

Se voce usa [Rojo](https://rojo.space/) para sincronizar arquivos com o Roblox Studio:

1. Instale o Rojo: `aftman add rojo-rbx/rojo`
2. Use o arquivo `default.project.json` incluido (veja abaixo)
3. Execute `rojo serve` e conecte no Roblox Studio com o plugin Rojo

---

## Teclas de Teste (em modo Play)

Quando voce entra no modo Play no Roblox Studio, pode testar os efeitos:

| Tecla | Efeito |
|-------|--------|
| **B** | Black Flash na frente do personagem |
| **N** | Dismantle na frente do personagem |
| **M** | Dismantle Cleave (versao massiva) |

---

## Como Usar no Seu Codigo

### Client-side (LocalScript)
```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VFX = require(ReplicatedStorage.VFXModules)

-- Black Flash
VFX.BlackFlash.play(position)
VFX.BlackFlash.play(position, direction, 1.5) -- com intensidade
VFX.BlackFlash.playCharged(position, direction) -- versao carregada

-- Dismantle
VFX.Dismantle.play(position)
VFX.Dismantle.playTargeted(origin, target) -- corte direcionado
VFX.Dismantle.playCleave(position, direction, 2) -- versao massiva
```

### Server-side (Script)
```lua
local ServerScriptService = game:GetService("ServerScriptService")
local VFXServer = require(ServerScriptService.VFXServer)

-- Dispara para TODOS os jogadores
VFXServer.fireBlackFlash(position, direction, intensity)
VFXServer.fireBlackFlashCharged(position, direction)
VFXServer.fireDismantle(position, direction, intensity)
VFXServer.fireDismantleTargeted(origin, target, intensity)
VFXServer.fireDismantleCleave(position, direction, intensity)

-- Dispara para UM jogador especifico
VFXServer.fireBlackFlashForPlayer(player, position, direction, intensity)
VFXServer.fireDismantleForPlayer(player, position, direction, intensity)
```

---

## Personalizacao

Edite o arquivo `VFXConfig.lua` para alterar:
- **Cores** dos efeitos (flash, particulas, cortes)
- **Tamanhos** (expansao do flash, comprimento dos cortes)
- **Duracao** dos efeitos
- **Intensidade** do screen shake e zoom
- **Sons** (substitua os SoundIds pelos seus)
- **Quantidade** de particulas, relampagos, cortes

### Exemplo: Mudar cor do Black Flash para azul
```lua
VFXConfig.BlackFlash.FlashInnerColor = Color3.fromRGB(50, 50, 255)
VFXConfig.BlackFlash.PointLightColor = Color3.fromRGB(30, 30, 255)
VFXConfig.BlackFlash.LightningColor = Color3.fromRGB(0, 0, 50)
```

---

## Sons

Os SoundIds no config sao placeholders. Substitua pelos seus proprios sons:

1. Va em [Roblox Creator Hub](https://create.roblox.com/)
2. Faca upload dos seus sons de impacto/corte
3. Copie o Asset ID
4. Substitua em `VFXConfig.lua`:
   ```lua
   ImpactSoundId = "rbxassetid://SEU_ID_AQUI"
   ```

---

## Requisitos

- Roblox Studio (versao recente)
- Luau (padrao do Roblox)
- Nenhum plugin externo necessario

---

## Performance

Os efeitos sao otimizados para performance:
- Todas as parts sao automaticamente limpas com `Debris`
- Particulas usam emissao em burst (nao continua)
- Luzes sao removidas apos o efeito terminar
- Pasta `JJK_Effects` centraliza todos os efeitos para facil limpeza

---

## Licenca

Uso livre para projetos pessoais e comerciais no Roblox.
