# gameboy-emulator-risc-v

The [SameBoy](https://github.com/LIJI32/SameBoy) Game Boy emulator for RISC-V 64-bit Linux.

SameBoy is included unmodified as a git submodule (v1.0.4). This repository adds scripts to build it
on x86-64 Linux, cross-compile it for RISC-V, and run it with QEMU.
No ROMs or BIOS files are included.

## Environment setup

Tested on Windows 11 with WSL2 and Ubuntu 26.04 LTS.

**1. Install WSL2 with Ubuntu 26.04.** In PowerShell run as Administrator:

```powershell
wsl --install -d Ubuntu-26.04
```

Reboot if asked, then open **Ubuntu 26.04** from the Start menu and create your Linux user.
All following steps run in the Ubuntu terminal.

**2. Install packages.**

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y build-essential git pkg-config file \
    gcc-riscv64-linux-gnu qemu-user gdb-multiarch rgbds
```

**3. Configure git.**

```bash
git config --global user.name  "<your name>"
git config --global user.email "<your email>"
```

**4. Clone the project** inside the WSL file system (not under `/mnt/c` or `/mnt/d`, which is slow):

```bash
mkdir -p ~/projects && cd ~/projects
git clone --recurse-submodules <repo-url> gameboy-emulator-risc-v
cd gameboy-emulator-risc-v
```

**5. Check the RISC-V toolchain.**

```bash
cd /tmp
printf '#include <stdio.h>\nint main(void){puts("hello rv64");}\n' > hello.c
riscv64-linux-gnu-gcc -march=rv64gc -mabi=lp64d hello.c -o hello
qemu-riscv64 -cpu rva23u64 -L /usr/riscv64-linux-gnu ./hello
```

It should print `hello rv64`.

## Build and test (x86-64)

```bash
scripts/build-native.sh         # or: scripts/build-native.sh release
scripts/fetch-test-roms.sh      # downloads test ROMs into roms/
build/native-debug/bin/tester/sameboy_tester --dmg --length 70 roms/cpu_instrs.gb
```

The tester runs headless and writes a screenshot to `roms/cpu_instrs.bmp`.
It should show `Passed all tests`.

## Build and test (RISC-V)

Run the x86-64 build first: the RISC-V build reuses its boot ROMs, and its screenshot is the reference.

```bash
scripts/build-rv64.sh           # or: scripts/build-rv64.sh release
cp roms/cpu_instrs.bmp roms/cpu_instrs.native.bmp
qemu-riscv64 -cpu rva23u64 -L /usr/riscv64-linux-gnu \
    build/rv64-debug/bin/tester/sameboy_tester --dmg --length 70 roms/cpu_instrs.gb
sha256sum roms/cpu_instrs.native.bmp roms/cpu_instrs.bmp
```

The tester overwrites `roms/cpu_instrs.bmp`, so copy the x86-64 screenshot first.
The run takes about 45 seconds under QEMU. Both hashes should match.

## Note: RVA23 CPU required

Ubuntu 26.04 builds its RISC-V libraries for the RVA23 profile, so programs built here need an
RVA23 CPU. Always run them with `qemu-riscv64 -cpu rva23u64`. They won't run on RISC-V boards that
support only RV64GC.

## Layout

```
third_party/SameBoy/   SameBoy source (submodule, unmodified)
scripts/               build and test scripts
build/                 build output (not committed)
roms/                  downloaded test ROMs (not committed)
```
