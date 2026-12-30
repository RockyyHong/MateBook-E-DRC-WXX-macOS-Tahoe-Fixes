@echo off
bcdedit /set "{fwbootmgr}" displayorder "{6f6a9e26-f3d4-11f1-9980-dc215c5c40fd}" /addfirst
echo Done. Restart and it should enter OpenCore first.
pause
