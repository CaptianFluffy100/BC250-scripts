# BC-250 scripts

Ubuntu install scripts for an AMD BC-250: basic setup, llama.cpp Vulkan/RPC, CU Live Manager download, and Qwen GGUF models.

Download only the bootstrap installer to the board, then run it. That script downloads the others from this repository and runs the install.

```bash
curl -fsSL -o run_bc250_installers.sh \
  https://raw.githubusercontent.com/CaptianFluffy100/BC250-scripts/main/run_bc250_installers.sh
bash run_bc250_installers.sh
```

Run it as your normal login user, not with `sudo`. The component scripts request `sudo` when they need it.

The installer does not format or mount disks, or start llama.cpp. Mount the model drive at `/mnt/models` before running it if the models should live on a separate disk.

WGP unlock is applied by `bc250-enable-wgps.service` at boot and when the WGP installer starts that service. The boot script enables WGPs `0.0.3`, `0.0.4`, `1.0.3`, `1.0.4`, `0.1.3`, `0.1.4`, `1.1.3`, and `1.1.4` through the CU Live Manager in `/home/bc250/bc250-cu-live-manager`.

## Scripts

| Script | Purpose |
| --- | --- |
| `run_bc250_installers.sh` | Downloads the other scripts and runs the install. |
| `bc250_basic_setup.sh` | Installs basic utilities, creates `/mnt/models`, and prepares model directories. |
| `install_bc250_llama_dependencies.sh` | Installs build tools, Vulkan libraries, GPU development dependencies, and required packages. |
| `install_bc250_wgp_unlock.sh` | Clones or updates the BC-250 CU Live Manager in `~/bc250-cu-live-manager`, installs UMR, and enables `bc250-enable-wgps.service`. |
| `bc250-enable-wgps.sh` | Boot script that enables the configured BC-250 WGPs with the CU Live Manager. |
| `bc250-enable-wgps.service` | systemd oneshot unit that runs the WGP enable script after modules and udev settle. |
| `install_llama_cpp_vulkan.sh` | Clones and compiles llama.cpp with Vulkan and RPC support. |
| `install_qwen_models.sh` | Downloads Qwen3.5-4B and Qwen4-35B-A3B GGUF models. |
