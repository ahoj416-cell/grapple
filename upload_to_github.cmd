@echo off
rem Navigate to the script's directory
cd /d "%~dp0"

echo Adding all changes...
git add .

echo Committing changes...
rem You can change the commit message below, or be prompted for one.
rem For now, it's a fixed message.
git commit -m "Automated update from local client"

echo Pushing changes to GitHub...
git push

echo Done. Check your GitHub repository for updates.
pause
