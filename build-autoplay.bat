echo Compiling for Windows...
rmdir /S /Q "%~dp0export\release\windows\bin\assets\"
:: rmdir /S /Q "%~dp0export\release\windows\bin\addons\"
lime update windows
lime test windows -D_OFFICIAL_BUILD -D_AUTOPLAY