@echo off
setlocal
set NoDefaultCurrentDirectoryInExePath=
cd /d C:\pdi-ce-10.2.0.0-222\data-integration
call "C:\pdi-ce-10.2.0.0-222\data-integration\Kitchen.bat" /file:"C:\Users\AXIOO\Documents\BI\hospital_etl\pentaho\01_run_paket1.kjb" /level:Basic > "C:\Users\AXIOO\Documents\BI\hospital_etl\logs\paket1_job.log" 2>&1
echo EXITCODE=%ERRORLEVEL%
endlocal
