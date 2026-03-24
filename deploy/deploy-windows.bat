@echo off
REM XAU/Claw-Empire Docker Deployment for Windows (Batch Wrapper)
REM ใช้งาน: deploy-windows.bat [production|xau|build|stop]
REM
REM ตัวอย่างการใช้งาน:
REM   deploy-windows.bat              - Deploy แบบ Development
REM   deploy-windows.bat production   - Deploy แบบ Production
REM   deploy-windows.bat xau          - Deploy แบบ XAU Development
REM   deploy-windows.bat build        - Build only (ไม่รัน)
REM   deploy-windows.bat stop         - หยุด services

powershell -ExecutionPolicy Bypass -File "%~dp0deploy-windows.ps1" %*
