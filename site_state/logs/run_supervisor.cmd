@echo off
"C:\Python315\python.exe" -u "D:\OpenClaw\site_supervisor\engine\site_supervisor.py" run "D:\OpenClaw\.openclaw\workspace\ccv_1p_v2" --max-llm 1 --max-cpu 4 >> "D:\OpenClaw\.openclaw\workspace\ccv_1p_v2\site_state\logs\daemon.log" 2>&1
