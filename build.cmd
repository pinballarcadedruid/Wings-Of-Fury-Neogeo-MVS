@echo off
setlocal DisableDelayedExpansion
python -B "%~dp0wof-neogeo\tools\rebuild.py" %*
exit /b %errorlevel%
