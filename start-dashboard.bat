@echo off
cd /d "%~dp0"
call .venv\Scripts\activate
start http://localhost:8501
py -m streamlit run app/dashboard.py
