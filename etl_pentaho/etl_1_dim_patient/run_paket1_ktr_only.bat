@echo off
setlocal
set NoDefaultCurrentDirectoryInExePath=
cd /d C:\pdi-ce-10.2.0.0-222\data-integration
call Pan.bat -file="C:\Users\AXIOO\Documents\BI\hospital_etl\pentaho\01_etl_dim_patient.ktr" -level=Basic > "C:\Users\AXIOO\Documents\BI\hospital_etl\logs\paket1.log" 2>&1
echo EXITCODE=%ERRORLEVEL%
endlocal
