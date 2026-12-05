# Registers (or updates) the Windows task "PC Hunt daily scrape": every day at 06:00, also runs later if the PC was off.
# It runs hidden (wscript + run_hidden.vbs): no console window, so nothing to close by accident. Shutting down or logging
# off still stops a run; the next run catches up.
# Remove it with:  Unregister-ScheduledTask -TaskName "PC Hunt daily scrape" -Confirm:$false
param([string]$At = "06:00")
$vbs = Join-Path $PSScriptRoot "run_hidden.vbs"
New-Item -ItemType Directory -Force (Join-Path $PSScriptRoot "data\logs") | Out-Null
$action = New-ScheduledTaskAction -Execute "wscript.exe" -Argument "//B //Nologo `"$vbs`"" -WorkingDirectory $PSScriptRoot
$trigger = New-ScheduledTaskTrigger -Daily -At $At
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit (New-TimeSpan -Hours 8) -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName "PC Hunt daily scrape" -Action $action -Trigger $trigger -Settings $settings `
    -Description "Scrapes every Egyptian PC store into egypt_pc_stores\data\pchunt.db, then deploys the site to Cloudflare Pages" `
    -Force | Out-Null
Get-ScheduledTask -TaskName "PC Hunt daily scrape" | Select-Object TaskName, State,
    @{n = "Next run"; e = { (Get-ScheduledTaskInfo $_).NextRunTime } }
