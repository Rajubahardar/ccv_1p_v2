@echo off
"C:\Python315\python.exe" -u "D:\OpenClaw\site_supervisor\engine\site_doctor.py" watch D:\OpenClaw\.openclaw\workspace\ccv_1p_v2 --effort ultra --max-heals 3 --max-llm 1 --max-cpu 4 --interval 25 >> "D:\OpenClaw\.openclaw\workspace\ccv_1p_v2\site_state\logs\site_doctor_daemon.log" 2>&1
