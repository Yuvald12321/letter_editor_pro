call ".venv\Scripts\pyinstaller.exe" --onefile --noconsole --icon "logo-dark.ico" -n "The letter editor pro" main.py
rd /S /Q "build"
"D:\Inno Setup\ISCC.exe" setup.iss
rd /S /Q ".build"