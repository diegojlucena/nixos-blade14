# NixOS no Razer Blade 14 (2023)

Configuração inicial para:

- NixOS 26.05 Stable;
- Hyprland 0.55+ com configuração Lua;
- Noctalia v5;
- Radeon 780M como GPU do desktop;
- NVIDIA RTX 4060/4070 preparada para PRIME offload;
- Docker e Docker Compose;
- QEMU/KVM, libvirt, virt-manager, OVMF e TPM virtual;
- usuário `diego`, hostname `blade14` e teclado US International;
- PCIe ASPM e gerenciamento de energia das portas PCIe desativados para evitar
  o desaparecimento/desligamento do SSD Samsung.

## Antes de instalar

Atualize o firmware/BIOS ainda no Windows, faça backup dos dados e desative o
Secure Boot. No instalador do NixOS, confirme que áudio, Wi-Fi, teclado,
trackpad e suspensão funcionam.

Esta configuração não particiona nem formata o SSD. Para um primeiro uso,
é mais seguro particionar pelo instalador gráfico com LUKS e Btrfs. O arquivo
`hardware-configuration.nix` fornecido contém uma trava proposital e não deve
ser usado para instalar.

## Instalação

1. Instale o NixOS 26.05 pela ISO gráfica, criando o usuário `diego`.
2. Depois de montar o sistema instalado em `/mnt`, gere a configuração:

   ```sh
   sudo nixos-generate-config --root /mnt
   ```

3. Preserve o arquivo específico da máquina antes de copiar esta pasta:

   ```sh
   cp /mnt/etc/nixos/hardware-configuration.nix /tmp/blade14-hardware-configuration.nix
   ```

4. Copie o conteúdo desta pasta para `/mnt/etc/nixos` e então restaure o
   arquivo preservado:

   ```sh
   sudo cp -R /caminho/para/nixos-blade14/. /mnt/etc/nixos/
   sudo cp /tmp/blade14-hardware-configuration.nix /mnt/etc/nixos/hardware-configuration.nix
   ```

   O importante é manter os UUIDs e a topologia gerados para o SSD real.

5. Ainda no live USB, descubra os endereços reais das GPUs:

   ```sh
   lspci -D -d ::03xx
   ```

   Converta os endereços conforme a seção **Ativar PRIME offload** abaixo e
   preencha `amdgpuBusId` e `nvidiaBusId` no topo de
   `modules/hardware.nix`. Há uma trava proposital caso permaneçam `null`.

6. Confira `configuration.nix`. Troque `diego` e `/home/diego` em todos os
   arquivos se desejar outro nome de usuário.
7. Gere e revise o lock file:

   ```sh
   cd /mnt/etc/nixos
   sudo nix flake lock
   ```

8. Valide antes de instalar:

   ```sh
   sudo nixos-rebuild build --flake .#blade14
   ```

9. Instale usando o flake:

   ```sh
   sudo nixos-install --flake /mnt/etc/nixos#blade14
   ```

## Ativar PRIME offload

Ainda no live USB, antes da primeira compilação, descubra os endereços reais:

```sh
lspci -D -d ::03xx
```

O formato do NixOS é `PCI:bus@domain:device:function`, com os números
hexadecimais convertidos para decimal. Exemplo apenas ilustrativo:

```text
0000:01:00.0 -> PCI:1@0:0:0
0000:65:00.0 -> PCI:101@0:0:0
```

Edite as duas variáveis no topo de `modules/hardware.nix`. O bloco PRIME já
está pronto e será ativado automaticamente quando ambas tiverem valores.
Depois da instalação, mudanças futuras podem ser testadas com:

```sh
sudo nixos-rebuild test --flake /etc/nixos#blade14
sudo nixos-rebuild switch --flake /etc/nixos#blade14
```

Validação esperada:

```sh
glxinfo -B
nvidia-offload nvidia-smi
```

O primeiro comando deve mostrar a Radeon. O segundo deve acordar a NVIDIA.

## Teclado e SSD Samsung

O console e o Hyprland usam `us(intl)`, isto é, **English (US, international,
with dead keys)**. Para digitar `ç`, use apóstrofo seguido de `c`. Também é
possível usar `AltGr` + vírgula. Para um apóstrofo literal, pressione apóstrofo
seguido de espaço.

Os parâmetros abaixo já estão em `modules/hardware.nix`:

```text
pcie_aspm=off
pcie_port_pm=off
```

Eles desativam economia de energia do link e das portas PCIe. Isso aumenta um
pouco o consumo em bateria, mas evita que o controlador NVMe Samsung entre em
um estado do qual não retorna corretamente.

## Docker com NVIDIA

Para usar CUDA dentro de containers, descomente
`hardware.nvidia-container-toolkit.enable` em `modules/virtualization.nix`.
O daemon já está preparado para CDI.

## Windows 11

Abra o virt-manager e crie a VM com:

- 16 a 24 GiB de RAM;
- 8 a 12 vCPUs;
- chipset Q35;
- firmware UEFI/OVMF;
- TPM 2.0 emulado;
- disco qcow2 de 180 a 220 GiB;
- controladores VirtIO para disco e rede.

Comece com vídeo VirtIO/SPICE e depois use RDP. GPU passthrough não está
habilitado nesta configuração.

## Atualizações seguras

Atualize deliberadamente e teste antes de ativar:

```sh
nix flake update
sudo nixos-rebuild build --flake .#blade14
sudo nixos-rebuild test --flake .#blade14
sudo nixos-rebuild switch --flake .#blade14
```

O `flake.lock` fixa NixOS, Home Manager e Noctalia. Faça commit dele junto com
os demais arquivos. Se uma geração falhar, selecione a anterior no systemd-boot.

Após editar `home/hyprland.lua`, valide dentro da sessão gráfica:

```sh
hyprctl reload
hyprctl configerrors
```
