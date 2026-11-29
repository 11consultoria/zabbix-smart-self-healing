# Experimental lab installation

Target: Windows PowerShell 5.1. Not runtime-tested. Create C:\ProgramData\11Consultoria\SelfHealing on local NTFS. Copy the script and example config there. Replace ExampleService with a disposable lab service. Protect the directory and all files against modification by untrusted users; ideally use separate administrator-owned script/config and restricted writable state/log directories in a future revision. Do not grant untrusted callers execution access. The execution identity needs query/start permissions for approved services only.

Run from an authorized PowerShell session:
```powershell
& 'C:\ProgramData\11Consultoria\SelfHealing\Invoke-SelfHealing.ps1' -ServiceName ExampleService
```

Exit 0 means already running or observed Running; exit 1 means blocked or failed. Verify recovery independently in Zabbix. Three attempts per rolling hour, five-minute cooldown. State is recorded before starting; JSONL logs require external rotation. The 60-second status wait does not bound Start-Service itself. Configure an external execution timeout with care: a timed-out start can still complete. See the [experimental Zabbix 7.4 template and action guide](zabbix-configuration.md). Lab validation is pending.

Test stopped, running, disabled, unauthorized, concurrent, cooldown, attempt limit, corrupted state, permission errors and timeout cases. Do not deploy to production before validation.
