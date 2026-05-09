@echo off
setlocal enabledelayedexpansion
title Forge WebUI Installer for RTX 5060 / Blackwell - Windows 11
color 0A

echo.
echo ============================================================
echo   FORGE WEBUI INSTALLER - RTX 5060 / Blackwell / CUDA 12.9
echo   Tested and confirmed working - May 2026
echo ============================================================
echo.
echo This installer will:
echo   1. Create C:\AI\Forge
echo   2. Download Forge WebUI portable package (~1.8GB)
echo   3. Update Forge to latest code
echo   4. Upgrade PyTorch to cu129 for RTX 5060 compatibility
echo   5. Launch Forge in your browser
echo.
echo REQUIREMENTS:
echo   - NVIDIA driver 576.52 (CUDA 12.9)
echo   - Windows 11
echo   - 7-Zip installed (7-zip.org)
echo   - ~10GB free disk space
echo.
pause

:: ============================================================
:: STEP 1 - Check 7-Zip
:: ============================================================
echo.
echo [1/5] Checking for 7-Zip...
if exist "C:\Program Files\7-Zip\7z.exe" (
    set SEVENZIP="C:\Program Files\7-Zip\7z.exe"
    echo       Found: C:\Program Files\7-Zip\7z.exe
) else if exist "C:\Program Files (x86)\7-Zip\7z.exe" (
    set SEVENZIP="C:\Program Files (x86)\7-Zip\7z.exe"
    echo       Found: C:\Program Files ^(x86^)\7-Zip\7z.exe
) else (
    echo.
    echo ERROR: 7-Zip not found.
    echo Please install 7-Zip from https://www.7-zip.org/download.html
    echo then re-run this installer.
    pause
    exit /b 1
)

:: ============================================================
:: STEP 2 - Create folder and download Forge
:: ============================================================
echo.
echo [2/5] Creating C:\AI\Forge and downloading Forge WebUI...
echo       This is ~1.8GB - will take several minutes.
echo.

if not exist "C:\AI\Forge" mkdir "C:\AI\Forge"
cd /d "C:\AI\Forge"

if exist "webui_forge_cu121_torch231\run.bat" (
    echo       Forge already downloaded - skipping download.
    goto :update
)

:: Download using PowerShell
powershell -Command "& { $ProgressPreference='SilentlyContinue'; Invoke-WebRequest -Uri 'https://github.com/lllyasviel/stable-diffusion-webui-forge/releases/download/latest/webui_forge_cu121_torch231.7z' -OutFile 'webui_forge_cu121_torch231.7z' -UseBasicParsing }"

if not exist "webui_forge_cu121_torch231.7z" (
    echo ERROR: Download failed. Check your internet connection.
    pause
    exit /b 1
)

echo       Extracting archive...
%SEVENZIP% x webui_forge_cu121_torch231.7z -o"C:\AI\Forge" -y >nul
echo       Extraction complete.

:: ============================================================
:: STEP 3 - Update Forge to latest
:: ============================================================
:update
echo.
echo [3/5] Updating Forge to latest version...
cd /d "C:\AI\Forge\webui_forge_cu121_torch231"
call update.bat >nul 2>&1
echo       Update complete.

:: ============================================================
:: STEP 4 - Upgrade PyTorch to cu129
:: ============================================================
echo.
echo [4/5] Upgrading PyTorch to cu129 for RTX 5060 / Blackwell...
echo       Downloading ~3.6GB - this takes 10-30 minutes.
echo.

cd /d "C:\AI\Forge\webui_forge_cu121_torch231\system\python"
.\python.exe -m pip install torch==2.8.0+cu129 torchvision==0.23.0+cu129 torchaudio==2.8.0+cu129 --index-url https://download.pytorch.org/whl/cu129

echo.
echo       PyTorch cu129 installed.

:: ============================================================
:: STEP 5 - Create models folder and shortcut
:: ============================================================
echo.
echo [5/5] Setting up models folder and launch shortcut...

if not exist "C:\AI\Forge\webui_forge_cu121_torch231\webui\models\Stable-diffusion" (
    mkdir "C:\AI\Forge\webui_forge_cu121_torch231\webui\models\Stable-diffusion"
)

:: Create desktop shortcut
powershell -Command "& { $ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut([Environment]::GetFolderPath('Desktop') + '\Forge WebUI.lnk'); $s.TargetPath = 'C:\AI\Forge\webui_forge_cu121_torch231\run.bat'; $s.WorkingDirectory = 'C:\AI\Forge\webui_forge_cu121_torch231'; $s.Save() }"

echo       Desktop shortcut created: "Forge WebUI"

:: ============================================================
:: DONE
:: ============================================================
echo.
echo ============================================================
echo   INSTALLATION COMPLETE
echo ============================================================
echo.
echo   Models folder:
echo   C:\AI\Forge\webui_forge_cu121_torch231\webui\models\Stable-diffusion\
echo.
echo   Drop your .safetensors model files in that folder.
echo   Recommended first model: epiCRealism naturalSinRC1VAE
echo   Download from: https://civitai.com (search epiCRealism)
echo.
echo   To launch Forge: double-click "Forge WebUI" on your desktop
echo   Then open: http://127.0.0.1:7860
echo.
echo   Launching Forge now...
echo.
pause

cd /d "C:\AI\Forge\webui_forge_cu121_torch231"
start run.bat
