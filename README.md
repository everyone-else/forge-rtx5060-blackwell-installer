# Forge WebUI — RTX 5060 / Blackwell One-Click Installer
### Windows 11 · CUDA 12.9 · Confirmed Working May 2026

---

## What This Is

A one-click batch installer for [Stable Diffusion Forge WebUI](https://github.com/lllyasviel/stable-diffusion-webui-forge) that works correctly on **NVIDIA RTX 5060 and other Blackwell-architecture GPUs** (RTX 5060, 5060 Ti, 5070, 5070 Ti, 5080, 5090).

This installer exists because every mainstream Stable Diffusion UI breaks on Blackwell GPUs out of the box. The RTX 5060 uses CUDA compute capability **sm_120**, which standard PyTorch builds don't support. This installer handles the fix automatically.

**Tested on:** RTX 5060 8GB · Windows 11 24H2 · Driver 576.52 · CUDA 12.9

---

## What Does NOT Work (and Why)

Before you waste time like we did:

| Tool | Status | Reason |
|---|---|---|
| **SD.Next** | ❌ Broken | Python 3.13 + diffusers/transformers version conflicts with SD 1.5. CLIPTextModel error. Unfixable without full rebuild. |
| **AUTOMATIC1111** | ❌ Broken | Original maintainer gone. Blackwell patch release download is dead. |
| **ComfyUI** | ⚠️ Excluded | Known install conflicts on some systems. Not included here. |
| **Forge WebUI** | ✅ Works | With PyTorch cu129 upgrade. This is what this installer does. |

---

## Prerequisites — Do These First

### 1. NVIDIA Driver 576.52 (CUDA 12.9)

**This is the most critical step.** Do NOT use the latest driver — as of May 2026, drivers 596.x ship with CUDA 13.2 which has no matching PyTorch stable release.

- Go to **https://www.nvidia.com/en-us/drivers/**
- Select: GeForce → RTX 50 Series → RTX 5060 → Windows 11 64-bit
- Click Search, then click **"All versions"** below the result
- Find **576.52** and download it
- Install with **Custom Install → Clean Installation** checked

To verify after install — open CMD and type:
```
nvidia-smi
```
You should see: `Driver Version: 576.52` and `CUDA Version: 12.9`

### 2. 7-Zip

Download and install from **https://www.7-zip.org/download.html** (64-bit Windows installer).

### 3. ~10GB Free Disk Space

Forge package: ~1.8GB compressed / ~4GB extracted  
PyTorch cu129: ~3.6GB  
Models: 2GB+ each

---

## Installation

1. Download `forge_rtx5060_installer.bat`
2. Right-click it → **Run as administrator**
3. When Windows Defender SmartScreen appears, click **More info → Run anyway** (standard false positive for unsigned batch files)
4. Follow the prompts — the installer will:
   - Create `C:\AI\Forge\`
   - Download Forge WebUI portable package
   - Update Forge to latest code
   - Upgrade PyTorch to cu129 (this step downloads ~3.6GB, takes 10–30 min)
   - Create a **Forge WebUI** shortcut on your desktop
5. Forge launches automatically when done

---

## Getting Models

Forge needs a model file to generate images. The installer does **not** include one — you download separately.

**Where:** https://civitai.com (free account required, enable NSFW in profile settings if needed)

**Where to put them:**
```
C:\AI\Forge\webui_forge_cu121_torch231\webui\models\Stable-diffusion\
```

**Recommended models for RTX 5060 8GB:**

| Model | Type | Size | Best For |
|---|---|---|---|
| epiCRealism naturalSinRC1VAE | SD 1.5 | 2GB | Photorealism, portraits, fast |
| DreamShaper 8 | SD 1.5 | 2GB | Versatile, artistic + realistic |
| CyberRealistic | SD 1.5 | 2GB | Hyperrealistic photography |
| Juggernaut XL v9 | SDXL | 6.5GB | Best quality, slower |
| RealVisXL v5 | SDXL | 6.5GB | Photorealistic SDXL |

Start with **epiCRealism** — it's fast, high quality, and confirmed working on this setup.

---

## Launching Forge After First Install

Double-click the **Forge WebUI** shortcut on your desktop, or run:
```
C:\AI\Forge\webui_forge_cu121_torch231\run.bat
```

Then open your browser and go to:
```
http://127.0.0.1:7860
```

First launch after a restart takes 2–3 minutes. Subsequent launches are faster.

---

## Generating Your First Image

1. Open http://127.0.0.1:7860
2. At the top, confirm your model is selected in the **Checkpoint** dropdown
3. In the **Prompt** box, type a description
4. Click **Generate**
5. First generation loads the model into VRAM — takes 30–60 seconds. Subsequent generations are much faster.

**Example prompt for photorealistic results:**
```
RAW photo, a beautiful woman, natural lighting, sharp focus, 
8k uhd, dslr, high quality, film grain, Fujifilm XT3
```

**Negative prompt (paste this to improve quality):**
```
(deformed, distorted, disfigured:1.3), poorly drawn, bad anatomy, 
wrong anatomy, extra limb, missing limb, floating limbs, 
(mutated hands and fingers:1.4), disconnected limbs, mutation, 
mutated, ugly, disgusting, blurry, amputation
```

---

## Settings That Matter

In Forge's **Settings** tab:

- **Sampling method:** DPM++ 2M Karras or Euler a — both work well
- **Sampling steps:** 20–30 (higher = more detail, slower)
- **CFG Scale:** 7 is the sweet spot for most models
- **Width/Height:** Start at 512x640 for SD 1.5 models. Don't go above 768x768 on SD 1.5 without Hires.fix
- **Hires.fix:** Enable for upscaled high-res output without distortion

---

## Troubleshooting

### Black screen / CUDA error on first launch
Your PyTorch didn't upgrade correctly. Navigate to:
```
C:\AI\Forge\webui_forge_cu121_torch231\system\python
```
Open CMD there and run:
```
.\python.exe -m pip install torch==2.8.0+cu129 torchvision==0.23.0+cu129 torchaudio==2.8.0+cu129 --index-url https://download.pytorch.org/whl/cu129
```

### Model not appearing in dropdown
- Confirm the .safetensors file is in the correct models folder
- Click the 🔄 refresh button next to the Checkpoint dropdown

### Out of memory / OOM error
Add these flags to your `run.bat` — open it in Notepad and find the `COMMANDLINE_ARGS=` line, add:
```
--medvram --cuda-malloc
```

### Windows updated my NVIDIA driver automatically
Windows Update can silently reinstall the newest driver. To prevent this:
- Search Windows for **"Change device installation settings"**
- Select **"No (your device might not work as expected)"**

---

## Keeping Forge Updated

Run `update.bat` in the Forge folder periodically. After updating, re-run the PyTorch upgrade command above — updates can sometimes revert it.

---

## What's Next (Roadmap)

- [ ] Auto-detect CUDA version and select correct PyTorch wheel
- [ ] Bundle epiCRealism model download into installer
- [ ] Add Upscayl integration (AI upscaling, works via Vulkan — no CUDA needed)
- [ ] SDXL model support and VRAM detection
- [ ] GUI wrapper instead of batch file

---

## Credits

Built from real-world testing on a DIY Windows 11 / RTX 5060 system.  
Forge WebUI by lllyasviel: https://github.com/lllyasviel/stable-diffusion-webui-forge  
PyTorch cu129 wheels: https://download.pytorch.org/whl/cu129  

---

*Last tested: May 9, 2026 · RTX 5060 8GB · Driver 576.52 · CUDA 12.9 · PyTorch 2.8.0+cu129*
